"""Production entry points in fresh Lua 5.1 sessions, with simulated LOTRO I/O."""

import re
import unittest
from pathlib import Path

from lotro_test_environment import (
    check_skill_metadata,
    compile_sources,
    copy_lua,
    create_environment,
    execute_source,
    load_main,
)

root = Path(__file__).resolve().parents[2]


def session(
    lang="English", disk=None, character="Alpha", mode="callback", names_mode="callback"
):
    lua = create_environment(root, language=lang, disk=disk)
    lua.globals().character, lua.globals().loadMode = character, mode
    lua.globals().nameLoadMode = names_mode
    load_main(lua, root)
    lua.execute("""
one, three = TravelShortcuts[1], TravelShortcuts[2]
a, b = one.skill.id, three.skill.id
function click(sc) TrackMilestoneQuickslotClick(sc) end
function combat(text, category)
    ChatLogHandler(nil, {Message = text, ChatType = category or Turbine.ChatType.PlayerCombat})
end
function use(name)
    combat('DifferentPlayer applied a <rgb=#FFFF00>benefit</rgb> with ' .. name .. ' on DifferentPlayer.')
end
function id(skill) return MilestoneTracking.DestinationId(skill) end
function assign(skill, dest) return MilestoneTracking.Assign(skill, dest, MilestoneTracking.Version(skill)) end
function button(caption)
    for _, child in ipairs(milestoneManager.panel.children) do
        if child.text == caption and child.Click then child:Click() return end
    end
    error('missing button: ' .. caption)
end
function advance() if milestoneManager.Update then milestoneManager:Update() end end
function skillList()
    for _, child in ipairs(milestoneManager.panel.children) do
        if child.items then return child end
    end
    error('missing skill list')
end
function selectSkill(id)
    for _, row in ipairs(skillList().items) do
        local qs = row.children[1]
        if qs.shortcut.skill and qs.shortcut.skill.id == id then
            qs:MouseDown({Button = 1})
            button(LC.milestoneReviewSelected)
            return
        end
    end
    error('missing quickslot')
end
""")
    return lua


class MilestoneBindingsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        compile_sources(root)
        seed = session()
        seed.execute("assert(assign(a, 194) and assign(b, 154))")
        cls.disk = copy_lua(seed.globals().disk)

    def test_native_picker_rows_and_location_capture(self):
        picker = session()
        picker.execute("""
local existing = {}
for _, sc in ipairs(TravelShortcuts) do existing[sc.skill.id] = true end
for _, definition in ipairs(TravelInfo.gen.skills) do
    if definition.milestoneSlot and not existing[definition.id] then
        table.insert(TravelShortcuts, shortcutFor(definition, true))
    end
end
-- Main-window order has no effect on the identification picker.
TravelShortcuts[1], TravelShortcuts[2] = TravelShortcuts[2], TravelShortcuts[1]
assert(assign(b, 154))
combat('This location is now bound to your milestone skill.', Turbine.ChatType.Standard)
local rows = skillList().items
assert(#rows == 11 and milestoneManager.height > milestoneManager.width)
for i, row in ipairs(rows) do
    local icon, face = unpack(row.children)
    assert(icon.shortcut.skill.milestoneSlot == i and icon.left < face.left)
    assert(face.mouseVisible == false)
    local edge = face.left
    for tile = 3, #row.children do
        local capture = row.children[tile]
        assert(capture.left <= edge and capture.width == capture.height and capture.shortcut.data == '/loc')
        edge = capture.left + capture.width
    end
    assert(edge == face.left + face.width)
end
local firstFace, thirdFace = rows[1].children[2], rows[3].children[2]
assert(firstFace.children[1].text == one.skill.name and firstFace.children[2].text == LC.milestoneNone)
assert(thirdFace.children[1].text == three.skill.name and thirdFace.children[2].text == MilestoneTracking.Label(b))
local icon, capture = rows[1].children[1], rows[1].children[#rows[1].children]
local native = icon.shortcut
icon:MouseDown({Button = 2})
assert(icon.shortcut == native)
icon:MouseDown({Button = 1})
assert(not icon.shortcut and not milestoneManager.request)
icon:MouseUp({Button = 1})
icon:Update()
assert(icon.shortcut == native)
local loc = 'You are on Test server Test at r1 lx752 ly928 ox100.0 oy40.0 oz20.0 h0.0'
capture:MouseDown({Button = 2})
combat(loc, Turbine.ChatType.Standard)
assert(not milestoneManager.request)
capture:MouseDown({Button = 1})
capture:MouseUp({Button = 1})
combat(loc, Turbine.ChatType.Say)
assert(not milestoneManager.request.received)
combat(loc, Turbine.ChatType.Standard)
assert(milestoneManager.page == 'skills' and not id(a))
advance()
assert(milestoneManager.page == 'review')
button(LC.milestoneConfirm)
assert(id(a) == '194' and id(b) == '154' and not milestoneManager)

Turbine.UI.Display.GetHeight = function() return 480 end
TravelCommand:Execute('trav', 'milestones')
assert(skillList().scrollbar and milestoneManager.height <= 480)
capture = skillList().items[3].children[3]
capture:MouseDown({Button = 1})
capture:DragDrop()
combat(loc, Turbine.ChatType.Standard)
assert(not milestoneManager.request)
capture:MouseDown({Button = 1})
capture:MouseUp({Button = 1})
combat(loc:gsub(' ox', ' cInside ox'), Turbine.ChatType.Standard)
advance()
assert(milestoneManager.page == 'edit' and milestoneManager.id == b)
button(LC.milestoneBack)
capture = skillList().items[3].children[3]
capture:MouseDown({Button = 1})
capture:MouseUp({Button = 1})
now = now + 2.1
advance()
assert(milestoneManager.page == 'edit' and milestoneManager.id == b)
local fallback
for _, child in ipairs(milestoneManager.panel.children) do if child.shortcut then fallback = child end end
fallback:MouseDown({Button = 1})
local cmd = fallback.shortcut.data:sub(7):gsub(';loc', 'Eriador: The Shire: 31.4S, 71.1W')
TravelCommand:Execute('trav', cmd)
advance()
assert(milestoneManager.page == 'review' and id(b) == '154')
""")

    def test_named_success_confirms_existing_destination_without_a_twii_click(self):
        lua = session()
        lua.execute("""
local message = 'Kyareth applied a benefit with Return to Maergrind, The Noble Gate (Gundabad) on Kyareth.'
Player.GetName = function() return 'Kyareth' end
-- Recreate the provisional state of the destination before this report.
MilestoneData.records[309].nameStatus = 'redbookLandmarkCandidate'
assert(assign(a, 194))
combat(message)
assert(not MilestoneNames.Get(309) and id(a) == '194' and not id(b))
assert(assign(b, 309) and MilestoneTracking.Label(b):match('^Near '))
local version = MilestoneTracking.Version(b)
local characterWrites = count('save', 'Character')
combat(message, Turbine.ChatType.Say)
assert(MilestoneTracking.Label(b):match('^Near '))
combat(message)
assert(MilestoneTracking.Label(b) == 'Maergrind, The Noble Gate (Gundabad)')
assert(id(a) == '194' and id(b) == '309' and MilestoneTracking.Version(b) == version)
assert(count('save', 'Character') == characterWrites)
assert(MilestoneNames.Get(309) == MilestoneTracking.Label(b))
""")
        reloaded = session(disk=copy_lua(lua.globals().disk))
        self.assertEqual(reloaded.eval("MilestoneNames.Get(309)"), "Maergrind, The Noble Gate (Gundabad)")

    def test_observed_names_survive_reload_and_other_characters(self):
        learned = session()
        learned.execute("""
assert(assign(b, 343))
local catalogueName = MilestoneData.records[343].names.EN
click(three)
use('Return to Kol Sákla (Parth Rhavas, the Lothfold)')
assert(id(b) == '343')
assert(MilestoneTracking.Label(b) == 'Kol Sákla (Parth Rhavas, the Lothfold)')
assert(MilestoneData.records[343].names.EN == catalogueName)
local collection = disk.__account.TravelWindowII_MilestoneNames
assert(collection.names['343'].EN.latest == 'Kol Sákla (Parth Rhavas, the Lothfold)')
assert(collection.names['343'].EN.seen['Kol Sákla (Parth Rhavas, the Lothfold)'])
verifyNumericWire(disk.Alpha[expectedStoreKey])
assert(assign(a, nil))
click(one)
use('Return to An Unlisted Stone (A Territory)')
assert(not id(a) and MilestoneTracking.Label(a) == 'An Unlisted Stone (A Territory)')
assert(assign(a, 2))
assert(disk.__account.TravelWindowII_MilestoneNames.names['2'].EN.latest == 'An Unlisted Stone (A Territory)')
local writes = count('save', 'Account')
click(one)
use('Return to An Unlisted Stone (A Territory)')
assert(count('save', 'Account') == writes)
assert(ResolveMilestoneCatalogueDestination('Kol Sákla (Parth Rhavas, the Lothfold)') == 343)
""")
        disk = copy_lua(learned.globals().disk)
        reloaded = session("English", disk, names_mode="both")
        self.assertEqual(
            reloaded.eval("MilestoneTracking.Label(b)"),
            "Kol Sákla (Parth Rhavas, the Lothfold)",
        )
        other = session("German", disk, character="Beta")
        other.execute("""
assert(not id(b))
assert(assign(b, 343))
assert(MilestoneTracking.Label(b) == 'Kol Sákla (Parth Rhavas, the Lothfold)')
MilestoneNames.Observe(343, 'Kol Sákla (Parth Rhavas)', 'DE')
assert(MilestoneTracking.Label(b) == 'Kol Sákla (Parth Rhavas)')
MilestoneNames.Observe(343, 'Kol Sákla (Neu)', 'DE')
assert(disk.__account.TravelWindowII_MilestoneNames.names['343'].DE.seen['Kol Sákla (Parth Rhavas)'])
assert(disk.Alpha[expectedStoreKey].bindings[tostring(tonumber(b))] == '343')
""")

    def test_observed_name_storage_failures(self):
        names = session(disk=self.disk, names_mode="deferred")
        names.execute("""
assert(assign(a, 194))
MilestoneNames.Observe(194, 'A real name (The Shire)', 'EN')
assert(count('save', 'Account') == 0)
finishLoad()
assert(disk.__account.TravelWindowII_MilestoneNames.names['194'].EN.latest == 'A real name (The Shire)')
nameSaveMode = 'deferredThrow'
MilestoneNames.Observe(194, 'Second name (The Shire)', 'EN')
MilestoneNames.Observe(194, 'Third name (The Shire)', 'EN')
assert(#writes == 1 and MilestoneNames.Status() == 'writeUnknown')
nameSaveMode = 'immediate'
finishWrite(true)
assert(MilestoneNames.Status() == 'ready' and #writes == 0)
local entry = disk.__account.TravelWindowII_MilestoneNames.names['194'].EN
assert(entry.latest == 'Third name (The Shire)' and entry.seen['Second name (The Shire)'])
nameSaveMode = 'fail'
MilestoneNames.Observe(194, 'Fourth name (The Shire)', 'EN')
assert(MilestoneNames.Status() == 'unsaved')
nameSaveMode = 'immediate'
MilestoneNames.Save()
assert(MilestoneNames.Status() == 'ready')
local saved = disk.__account.TravelWindowII_MilestoneNames
saved.names['194'].EN.latest = 12
MilestoneNames.Load()
finishLoad()
assert(MilestoneNames.Status() == 'invalid')
MilestoneNames.Observe(194, 'Pending name (The Shire)', 'EN')
assert(saved.names['194'].EN.latest == 12)
saved.names['194'].EN.latest = 'Fourth name (The Shire)'
MilestoneNames.Load()
finishLoad()
assert(MilestoneNames.Status() == 'ready')
local recovered = disk.__account.TravelWindowII_MilestoneNames.names['194'].EN
assert(recovered.latest == 'Pending name (The Shire)' and recovered.seen['A real name (The Shire)'])
""")
        fresh = session(names_mode="immediate")
        fresh.execute("""
assert(MilestoneNames.Status() == 'loading')
MilestoneNames.Observe(194, 'New name (The Shire)', 'EN')
assert(count('save', 'Account') == 0)
assert(MilestoneNames.Initialize())
assert(disk.__account.TravelWindowII_MilestoneNames.names['194'].EN.latest == 'New name (The Shire)')
""")
        late = session(names_mode="deferred")
        late.execute("""
MilestoneNames.Observe(194, 'First native name (The Shire)', 'EN')
assert(MilestoneNames.Initialize())
finishLoad()
assert(MilestoneNames.Status() == 'ready')
assert(MilestoneNames.Get(194) == 'First native name (The Shire)')
""")

    def test_catalogue_has_unique_ids_and_localized_names(self):
        catalogue = session()
        data = catalogue.globals().MilestoneData
        records = list(data.records.values())
        self.assertTrue(records)
        self.assertEqual(len({record.id for record in records}), len(records))
        self.assertEqual(len({record.sourceMarkerId for record in records}), len(records))
        for record in records:
            with self.subTest(destination_id=record.id):
                self.assertGreater(record.id, 0)
                self.assertTrue(record.sourceMarkerId)
                territory = data.territories[record.territoryId]
                self.assertIsNotNone(territory)
                self.assertIsNotNone(data.worlds[record.worldRegion])
                for language in ("EN", "DE", "FR", "ES", "RU"):
                    for names in (record.names, territory):
                        name = names[language]
                        self.assertTrue(isinstance(name, str) and name, language)
                for coordinate in (record.latitude, record.longitude):
                    if record.indoors:
                        self.assertIsNone(coordinate)
                    else:
                        self.assertIsInstance(coordinate, (int, float))

    def test_redbook_indoor_and_candidate_evidence(self):
        redbook = session()
        redbook.execute("""
MilestoneData.territories[1] = {EN = 'Test Territory'}
MilestoneData.records = {
    {id = 101, worldRegion = 1, territoryId = 1, indoors = true,
        nameStatus = 'geoAreaFallback', names = {EN = 'Cellar'}},
    {id = 102, worldRegion = 1, territoryId = 1, latitude = 10, longitude = 10,
        nameStatus = 'redbookLandmarkCandidate', names = {EN = 'A landmark'}},
    {id = 103, worldRegion = 1, territoryId = 1, latitude = 20, longitude = 20,
        layer = 2, nameStatus = 'wikiCandidate', names = {EN = 'Shared name'}},
    {id = 104, worldRegion = 2, territoryId = 1, latitude = 20, longitude = 20,
        layer = 2, nameStatus = 'wikiCandidate', names = {EN = 'Shared name'}},
}
LC.milestoneIndoor = 'Indoor marker: %s'
""")
        execute_source(redbook, root, "src/MilestoneLocation.lua")
        redbook.execute("""
local cellar, candidate, firstPhase, secondPhase = unpack(MilestoneData.records)
assert(MilestoneCatalogueCaption(cellar):find('Indoor marker:', 1, true))
assert(IdentifyMilestoneLocation('Eriador: Test Territory: 0.0N, 0.0E') == nil)
assert(IdentifyMilestoneLocation('Eriador: Test Territory: 10.0N, 10.0E') == candidate)
assert(IdentifyMilestoneLocation('Rhovanion: Test Territory: 20.0N, 20.0E') == secondPhase)
assert(MilestoneCatalogueCaption(firstPhase) ~= MilestoneCatalogueCaption(secondPhase))
assert(ResolveMilestoneCatalogueDestination('Cellar (Test Territory)') == nil)
assert(ResolveMilestoneCatalogueDestination('Shared name (Test Territory)') == nil)
click(one)
use('Return to A landmark (Test Territory)')
assert(id(a) == '102' and MilestoneNames.Get(102) == 'A landmark (Test Territory)')
""")

    def test_locale_resources_and_saved_bindings(self):
        reference = session()
        english = {
            key: value
            for key, value in reference.globals().LC.items()
            if key.startswith("milestone")
        }
        self.assertTrue(english)
        english_name = reference.globals().MilestoneData.records[154].names.EN
        for language, locale in (
            ("English", "EN"),
            ("German", "DE"),
            ("French", "FR"),
            ("Spanish", "ES"),
            ("Russian", "RU"),
        ):
            with self.subTest(language=language):
                localized = session(language, self.disk, mode="both")
                self.assertEqual(
                    localized.globals().GLocale,
                    localized.globals().Turbine.Language[language],
                )
                localized.globals().expectedEnglishName = english_name
                localized.globals().expectedLocale = locale
                for key, text in english.items():
                    translated = localized.globals().LC[key]
                    self.assertIsInstance(translated, str)
                    self.assertTrue(translated, key)
                    self.assertEqual(
                        re.findall(r"%(?:\.\d+)?[dsf]", translated),
                        re.findall(r"%(?:\.\d+)?[dsf]", text),
                        key,
                    )
                localized.execute("""
for _, message in ipairs(messages) do
    assert(not message:find('WARNING: Translation key missing:', 1, true), message)
end
assert(id(a) == '194' and id(b) == '154' and count('save') == 0)
local localizedName = MilestoneData.records[194].names[expectedLocale]
assert(MilestoneTracking.Label(a):find(localizedName, 1, true))
assert(MilestoneData.records[154].names.EN == expectedEnglishName)
click(one)
use('Return to The Twenty-first Hall (Moria)')
assert(id(a) == '154' and id(b) == '154')
""")

    def test_bind_use_and_repair(self):
        lua = session()
        check_skill_metadata(root, lua)
        lua.execute("""
assert(MilestoneStore.Ready() and count('save') == 0 and not TravelDebugEnabled)
combat('This location is now bound to your milestone skill.', Turbine.ChatType.Say)
assert(not milestoneManager)
combat('This location is now bound to your milestone skill.', Turbine.ChatType.Standard)
assert(milestoneManager.page == 'skills')
selectSkill(b)
local qs
for _, child in ipairs(milestoneManager.panel.children) do if child.shortcut then qs = child end end
assert(qs.shortcut.kind == Turbine.UI.Lotro.ShortcutType.Alias)
qs:MouseDown({Button = 1})
TravelCommand:Execute('trav', 'milestone-location 999 Eriador: The Shire: 31.4S, 71.1W')
assert(milestoneManager.page == 'edit')
local cmd = qs.shortcut.data:sub(7):gsub(';loc', 'Eriador: The Shire: 31.4S, 71.1W')
TravelCommand:Execute('trav', cmd)
assert(not id(b) and count('save') == 0)
advance()
assert(milestoneManager.page == 'review' and not id(b))
button(LC.milestoneConfirm)
assert(not milestoneManager and id(b) == '194' and not id(a) and count('save') == 1)
click(three)
use('Return Home 3')
use('Return to The Twenty-first Hall (Moria)')
assert(id(b) == '194' and count('save') == 1)
click(three)
use('Return to The Twenty-first Hall (Moria)')
assert(id(b) == '154')
click(one)
use('Return to Hobbiton-Bywater (The Shire)')
assert(id(a) == '194' and id(b) == '154')
local n = count('save')
-- Recorded inline colour, local actor and recipient must all validate.
for _, body in ipairs({
    'AnotherPlayer applied a benefit with Return to Wrong (Place) on DifferentPlayer.',
    'DifferentPlayer applied a <rgb=#FFFF00>benefit with Return to Wrong (Place) on DifferentPlayer.',
    'DifferentPlayer applied a benefit with Return to Wrong (Place) on DifferentPlayer. extra'
}) do
    click(one)
    combat(body)
    assert(id(a) == '194' and count('save') == n)
end
click(one)
use('Return to Hobbiton-Bywater (The Shire)')
assert(count('save') == n)
click(one)
use('Return Home 3')
use('Return Home')
use('Return to The Twenty-first Hall (Moria)')
assert(id(a) == '194')
click(three)
click(shortcutFor(TravelInfo.rep.skills[1], true))
use('Return to Wrong (Place)')
assert(id(b) == '154')
click(one)
now = now + 31
use('Return to Wrong (Place)')
assert(id(a) == '194')
click(one)
combat('DifferentPlayer applied a benefit with Return to Wrong (Place) on SomeoneElse.')
combat('DifferentPlayer applied a benefit with Return to Wrong (Place) on DifferentPlayer.', Turbine.ChatType.Say)
assert(id(a) == '194')
TravelCommand:Execute('trav', 'milestones')
selectSkill(a)
button(LC.milestoneSearch)
milestoneManager:ConfirmDestination(2)
click(one)
use('Return to The Twenty-first Hall (Moria)')
button(LC.milestoneConfirm)
assert(id(a) == '154')
assert(assign(a, 194))
click(three)
use('Return to New Place (New Territory)')
assert(id(b) == '154' and MilestoneTracking.Label(b) == 'New Place (New Territory)')
local wire = disk.Alpha[expectedStoreKey]
verifyNumericWire(wire)
local change, rev = MilestoneTracking.Latest()
assert(MilestoneTracking.Undo(rev) and id(b) == '154')
assert(MilestoneTracking.Undo(rev) == false)
local _, before = MilestoneTracking.Latest()
assert(MilestoneTracking.Repair(a, b, false, before))
assert(id(a) == '154' and id(b) == '194')
local _, after = MilestoneTracking.Latest()
assert(MilestoneTracking.Undo(after) and id(a) == '194' and id(b) == '154')
assert(assign(a, 2))
local _, stamp = MilestoneTracking.Latest()
assert(MilestoneTracking.Repair(a, b, true, stamp) and id(a) == '194' and id(b) == '2')
local _, final = MilestoneTracking.Latest()
assert(MilestoneTracking.Undo(final) and id(a) == '2' and id(b) == '154')
assert(assign(a, 194))
local countBefore = count('save')
plugin.Unload()
assert(count('save') == countBefore)
verifyNumericWire(disk.Alpha[expectedStoreKey])
""")

    def test_store_callbacks_and_failures(self):
        lua = session(disk=self.disk, mode="deferred")
        lua.execute("""
assert(MilestoneStore.Status() == 'loading' and not assign(a, 2))
click(three)
use('Return to Michel Delving (The Shire)')
finishLoad()
assert(id(a) == '194' and id(b) == '2')
saveMode = 'deferred'
assert(assign(a, 2) and assign(b, 194))
assert(#writes == 1)
finishWrite(true)
assert(#writes == 1)
finishWrite(false)
assert(MilestoneStore.Status() == 'unsaved')
MilestoneStore.Save()
finishWrite(true)
assert(disk.Alpha[expectedStoreKey].bindings[tostring(tonumber(b))] == '194')
""")
        bad = session(disk={"Alpha": {"TravelWindowII_Milestones": {"schema": "2"}}})
        bad.execute(
            "assert(MilestoneStore.Status() == 'invalid' and not assign(a, 2) and count('save') == 0)"
        )
        fresh = session(mode="immediate")
        fresh.execute("""
assert(MilestoneStore.Status() == 'loading')
TravelCommand:Execute('trav', 'milestones')
button(LC.milestoneInitialize)
button(LC.milestoneConfirm)
assert(MilestoneStore.Ready() and count('save') == 0)
three.found = false
combat('This location is now bound to your milestone skill.', Turbine.ChatType.Standard)
assert(milestoneManager.page == 'skills' and #skillList().items == 1)
selectSkill(a)
button(LC.milestoneSearch)
local input
for _, child in ipairs(milestoneManager.panel.children) do if child.TextChanged then input = child end end
local destination = MilestoneData.records[194]
input:SetText(destination.names.EN)
input:TextChanged()
button(MilestoneCatalogueCaption(destination))
button(LC.milestoneCancel)
assert(not id(a))
""")

    def test_text_views_and_order(self):
        # Exercise the actual travel controls and their click handlers, including the
        # transparent quickslot used only by direct-travel pulldowns.
        ui = session(disk=self.disk)
        for module in (
            "OrendarUIMods/ComboBox",
            "TravelPulldownTab",
            "TravelGridTab",
            "TravelListTab",
        ):
            execute_source(ui, root, f"src/{module}.lua")
        ui.execute("""
function Turbine.UI.Control:GetSize() return 420, 32 end
function Turbine.UI.Control:SetIndex(value) self.index = value end
function Turbine.UI.Control:GetIndex() return self.index end
function Turbine.UI.Control:GetControls() return {Clear = function() end} end
function GetShortcutLabelFontConfig() return {font = 1, listItemHeight = 24} end
TravelWindowII.src.extensions = {DLabel = Turbine.UI.Control}
local function enabled() return true end
for _, sc in ipairs(TravelShortcuts) do
    sc.GetListLabel, sc.TravelTypeEnabled, sc.IsEnabled = TravelShortcut.GetListLabel, enabled, enabled
end
local parent = {dirty = true, MainPanel = {selectedPage = 1}}
local combo = setmetatable({selection = -1, labels = {}, quickslots = {}, itemHeight = 24,
    listBox = Turbine.UI.Control(), label = Turbine.UI.Label(), topLevelWindow = parent}, {__index = ComboBox})
local pull = {tabId = 1, parent = parent, pulldown = combo, quickslot = Turbine.UI.Lotro.Quickslot()}
combo.SelectedIndexChanged = function() pull.quickslot:SetShortcut(TravelShortcuts[combo:GetSelection()]) end
Settings.pulldownTravel = 1
TravelPulldownTab.UpdateLayout(pull)
assert(combo.labels[2]:GetText() == three:GetListLabel())
combo.quickslots[2]:MouseClick({Button = 1})
assert(pull.quickslot.shortcut == three)
use('Return to Michel Delving (The Shire)')
assert(id(b) == '2' and id(a) == '194')
SortByLabel()
TravelPulldownTab.UpdateLayout(pull)
assert(pull.quickslot.shortcut == three and combo.label:GetText() == three:GetListLabel())
assert(assign(b, 154))
local list = {row = 1, col = 1, itemWidth = 260, itemHeight = 24, quickslots = {}, labels = {},
    parent = parent, SubWindow = Turbine.UI.Control(), myScrollBar = {GetValue = function() return 0 end}}
TravelListTab.AddItem(list, three)
assert(list.quickslots[1].shortcut == three and list.labels[1]:GetText() == three:GetListLabel())
list.quickslots[1]:MouseClick({Button = 1})
use('Return to Michel Delving (The Shire)')
TravelListTab.ReloadLabels(list)
assert(list.labels[1]:GetText() == 'Michel Delving (The Shire) · Milestone 3')
assert(assign(b, 2))
assert(assign(a, 154))
assert(TravelShortcuts[1] == one, 'changing a destination must preserve the previous order')
SortByName()
assert(TravelShortcuts[1] == three, 'Michel Delving precedes The Twenty-first Hall')
SwapTravelSkill(1, 2)
assert(TravelShortcuts[1] == one)
SortByLabel()
assert(TravelShortcuts[1] == three, 'an explicit label sort uses the identified place')
SwapTravelSkill(1, 2)
assert(assign(a, 194) and assign(a, 154))
assert(TravelShortcuts[1] == one, 'manual order must survive subsequent observations')
Settings.useZoneNames = 0
assert(three:GetListLabel() == 'Michel Delving · Milestone 3')
assert(assign(a, 194))
SwapTravelSkill(1, 2)
local firstBeforeNameChange = TravelShortcuts[1]
click(three)
use('Return to A Native Destination (The Shire)')
TravelListTab.ReloadLabels(list)
assert(list.labels[1]:GetText() == 'A Native Destination · Milestone 3')
assert(TravelShortcuts[1] == firstBeforeNameChange)
""")
        execute_source(ui, root, "src/SettingsManager.lua")
        ui.execute("""
CreateSettingsConfig()
NavPanelShortcuts = {}
function PatchDataSave(scope, key, data) savedSettings = data end
SaveSettings()
assert(savedSettings.order[1] == b and savedSettings.order[2] == a)
assert(savedSettings.alphabeticalOrder == nil)
""")
        restored = create_environment(root, language="German")
        execute_source(restored, root, "src/SettingsManager.lua")
        restored.globals().savedSettings = restored.table_from(
            copy_lua(ui.globals().savedSettings), recursive=True
        )
        restored.execute("""
CreateSettingsConfig()
Plugins = {['Travel Window II'] = {GetVersion = function() return '4.12' end}}
InitDefaultSettings()
-- Older trial preferences may contain a sort mode alongside the saved IDs.
savedSettings.alphabeticalOrder = 'name'
SetSettings(savedSettings, Turbine.DataScope.Character)
function CheckSkills() end
InitShortcuts()
local order = GetTravelOrder(Turbine.DataScope.Character)
assert(order[1] == savedSettings.order[1] and order[2] == savedSettings.order[2])
assert(#order > 2, 'new skills follow the saved sequence')
""")

    def test_geography_and_saved_id_validation(self):
        edge = session()
        edge.execute("""
assert(IdentifyMilestoneLocation('Unknown: The Shire: 31.4S, 71.1W') == nil)
assert(IdentifyMilestoneLocation('Eriador: The Shire: 0.0S, 0.0W') == nil)
MilestoneData.records = {
    {id = 1, worldRegion = 1, latitude = 0, longitude = 0},
    {id = 2, worldRegion = 1, latitude = 0, longitude = 0.1}}
assert(IdentifyMilestoneLocation('Eriador: The Shire: 0.0S, 0.0W') == nil)
local legacy = {schema = '1', bindings = {[tostring(tonumber(a))] = '9999'}, history = {}}
assert(MilestoneTracking.Restore(legacy) and id(a) == '9999')
assert(MilestoneTracking.Label(a) == 'Destination #9999')
assert(assign(b, 154))
assert(disk.Alpha[expectedStoreKey].bindings[tostring(tonumber(a))] == '9999')
local bad = copy(legacy)
bad.history['1'] = {[tostring(tonumber(a))] = {before = '0', after = '194'}}
assert(not MilestoneTracking.Restore(bad) and id(b) == '154')
Settings.useMinWindow = 1
OpenMilestoneManager(false)
assert(milestoneManager.page == 'skills')
""")


if __name__ == "__main__":
    unittest.main(verbosity=2)
