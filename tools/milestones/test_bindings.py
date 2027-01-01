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
function findButton(caption)
    for _, child in ipairs(milestoneManager.panel.children) do
        if child.text == caption and (child.Click or child.enabled == false) then return child end
    end
end
function button(caption)
    local control = assert(findButton(caption), 'missing button: ' .. caption)
    control:Click()
end
function chooseDestination(destinationId)
    local destination = GetMilestoneCatalogueRecord(destinationId)
    for _, child in ipairs(milestoneManager.panel.children) do
        if child.TextChanged then
            child:SetText(destination.names.EN)
            child:TextChanged()
            button(MilestoneCatalogueCaption(destination))
            return
        end
    end
    error('missing search input')
end
function advance()
    local panel = milestoneManager.panel
    if panel.Update then panel:Update() end
end
function skillList()
    for _, child in ipairs(milestoneManager.panel.children) do
        if child.items then return child end
    end
    error('missing skill list')
end
function locationTrigger(command)
    assert(milestoneManager.page == 'single' and not milestoneManager.request)
    assert(findButton(LC.milestoneConfirm).enabled == false and findButton(LC.milestoneSearch))
    local face, first, edge
    for _, child in ipairs(milestoneManager.panel.children) do
        assert(not child.items)
        if child.children and child.children[1].text == LC.milestoneUseLocation then
            face = child
            assert(face.mouseVisible == false and face.children[1].mouseVisible == false)
            edge = face.left
        elseif child.shortcut and child.shortcut.kind == Turbine.UI.Lotro.ShortcutType.Alias then
            assert(child.shortcut.data == command and child.top == face.top and child.height == face.height)
            assert(child.left <= edge and child.left >= face.left)
            first = first or child
            edge = child.left + child.width
        end
    end
    assert(first and edge == face.left + face.width)
    return first
end
function selectSkill(id)
    for _, row in ipairs(skillList().items) do
        local qs = row.children[1]
        if qs.shortcut and qs.shortcut.skill and qs.shortcut.skill.id == id then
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

    def test_french_bind_prompt(self):
        lua = session("French")
        lua.execute("""
local bind = 'Cet endroit se trouve désormais dans votre compétence point de repère.'
combat(bind, Turbine.ChatType.Say)
assert(not milestoneManager)
Settings.milestoneSilentMode = 1
combat(bind, Turbine.ChatType.Standard)
assert(not milestoneManager)
Settings.milestoneSilentMode = 0
combat(bind, Turbine.ChatType.Standard)
assert(milestoneManager.fromBind and milestoneManager.page == 'skills')
button(LC.milestoneLater)
three.found = false
combat(bind, Turbine.ChatType.Standard)
assert(milestoneManager.fromBind and locationTrigger('/emp'))
assert(not id(a) and not id(b) and count('save') == 0)
""")

    def test_french_unbound_and_named_travel(self):
        lua = session("French")
        lua.execute("""
Player.GetName = function() return 'Basthelion' end
local unbound = "Vous n'êtes lié à aucun endroit."
local named = "Basthelion a appliqué un bénéfice avec Retourner à Siège de la guilde des maîtres d'équipage (Umbar) Basthelion."
click(three)
combat(unbound, Turbine.ChatType.Say)
assert(not MilestoneTracking.Label(b))
combat(unbound, Turbine.ChatType.Error)
combat(named)
assert(MilestoneTracking.Label(b) == 'Non lié' and not id(b))
assert(count('save') == 0 and count('save', 'Account') == 0)
click(three)
combat(named, Turbine.ChatType.Say)
combat((named:gsub('Basthelion%.$', 'Other.')))
assert(not id(b))
combat(named)
assert(id(b) == '337' and not id(a))
local names = disk.__account.TravelWindowII_MilestoneNames.names['337']
assert(names.FR.latest == "Siège de la guilde des maîtres d'équipage (Umbar)")
assert(not names.EN and not names.DE)
click(three)
combat(unbound, Turbine.ChatType.Error)
assert(id(b) == '337' and MilestoneTracking.Label(b) == names.FR.latest)
""")

    def test_french_return_home_consumes_only_the_first_skill_click(self):
        lua = session("French")
        lua.execute("""
Player.GetName = function() return 'Grotli' end
local generic = 'Grotli a appliqué un bénéfice avec Retour à la maison Grotli.'
local named = 'Grotli a appliqué un bénéfice avec Retourner à Celondim (Ered Luin) Grotli.'
assert(assign(a, 194))
local _, revision = MilestoneTracking.Latest()
click(one)
combat(generic)
combat(named)
assert(id(a) == '194' and MilestoneTracking.Version(a) == revision)
assert(count('save') == 1 and count('save', 'Account') == 0)
click(three)
combat(generic)
combat(named)
assert(id(b) == '141')
click(one)
combat(generic, Turbine.ChatType.Say)
combat((generic:gsub('^Grotli', 'Other')))
combat((generic:gsub('Grotli%.$', 'Other.')))
combat((generic:gsub('Retour à la maison', 'Autre compétence')))
combat(named)
assert(id(a) == '141')
""")

    def test_french_numbered_success_preserves_the_binding(self):
        lua = session("French")
        lua.execute("""
Player.GetName = function() return 'Kyariel' end
local generic = 'Kyariel a appliqué un bénéfice avec Retour à la maison 2 Kyariel.'
local named = 'Kyariel a appliqué un bénéfice avec Retourner à Celondim (Ered Luin) Kyariel.'
local two
for _, skill in ipairs(TravelInfo.gen.skills) do
    if skill.milestoneSlot == 2 then two = shortcutFor(skill, true) end
end
local key = two.skill.id
assert(assign(key, 194))
local _, revision = MilestoneTracking.Latest()
click(two)
combat(generic)
combat(named)
assert(id(key) == '194' and MilestoneTracking.Version(key) == revision)
assert(count('save') == 1 and count('save', 'Account') == 0)
click(one)
combat(generic)
combat(named)
assert(id(a) == '141')
""")

    def test_german_bind_and_named_travel(self):
        lua = session("German")
        lua.execute("""
local bind = 'Dieser Ort ist jetzt an Eure Markstein-Fertigkeit gebunden.'
local named = 'Der Hios wandte "Vorteil" mit "Zurück nach: Celondim (Ered Luin)" auf den Hios an.'
Player.GetName = function() return 'Hios' end
combat(bind, Turbine.ChatType.Say)
assert(not milestoneManager)
combat(bind, Turbine.ChatType.Standard)
assert(milestoneManager.fromBind)
button(LC.milestoneLater)
Settings.milestoneSilentMode = 1
click(one)
combat(bind, Turbine.ChatType.Standard)
combat(named)
assert(not milestoneManager and not id(a))
click(one)
combat(named, Turbine.ChatType.Say)
combat((named:gsub('Der Hios', 'Der Other')))
combat((named:gsub('den Hios', 'den Other')))
assert(not id(a))
combat(named)
assert(id(a) == '141' and not id(b))
local names = disk.__account.TravelWindowII_MilestoneNames.names['141']
assert(names.DE.latest == 'Celondim (Ered Luin)' and not names.EN)
click(three)
combat((named:gsub('Vorteil', '<rgb=#FFFF00>Vorteil</rgb>'):gsub('Celondim %(Ered Luin%)',
    'Hobbingen-Wasserau (Das Auenland)')))
assert(id(b) == '194')
""")

    def test_german_name_retains_language_through_loading_and_manual_identification(self):
        lua = session("German", mode="deferred")
        lua.execute("""
Player.GetName = function() return 'Hios' end
local name = 'Teststein (Ered Luin)'
local message = 'Der Hios wandte "Vorteil" mit "Zurück nach: ' .. name .. '" auf den Hios an.'
click(one)
combat(message)
finishLoad()
assert(not id(a) and MilestoneTracking.Label(a) == name)
assert(assign(a, 141))
local entry = disk.__account.TravelWindowII_MilestoneNames.names['141']
assert(entry.DE.latest == name and not entry.EN)
assert(ResolveMilestoneCatalogueDestination(name, nil, 'DE') == 141)
assert(not ResolveMilestoneCatalogueDestination(name, nil, 'EN'))
""")
        disk = copy_lua(lua.globals().disk)
        self.assertEqual(session("German", disk).eval("MilestoneTracking.Label(a)"), "Teststein (Ered Luin)")
        self.assertEqual(session("English", disk).eval("MilestoneTracking.Label(a)"), "Celondim (Ered Luin)")

    def test_german_generic_success_consumes_only_the_matching_click(self):
        lua = session("German")
        lua.execute("""
local first = 'Der Grotli wandte "Vorteil" mit "Zum 1. Heim zurückkehren" auf den Grotli an.'
local fourth = 'Der Basthelion wandte "Vorteil" mit "Zum 4. Heim zurückkehren" auf den Basthelion an.'
local four
for _, skill in ipairs(TravelInfo.gen.skills) do
    if skill.milestoneSlot == 4 then four = shortcutFor(skill, true) end
end
for _, entry in ipairs({{one, 'Grotli', first}, {four, 'Basthelion', fourth}}) do
    local skill, player, line = unpack(entry)
    Player.GetName = function() return player end
    local key = skill.skill.id
    assert(assign(key, 194))
    local writes = count('save')
    click(skill)
    combat(line)
    local named = 'Der ' .. player .. ' wandte "Vorteil" mit "Zurück nach: Celondim (Ered Luin)" auf den ' .. player .. ' an.'
    combat(named)
    assert(id(key) == '194' and count('save') == writes)
    click(three)
    combat(line)
    combat(named)
    assert(id(b) == '141')
    assert(assign(b, nil))
end
""")

    def test_german_unbound_is_explicit_and_session_only(self):
        lua = session("German")
        lua.execute("""
local failure = 'Ihr seid an keinen Ort gebunden.'
local named = 'Der Hios wandte "Vorteil" mit "Zurück nach: Celondim (Ered Luin)" auf den Hios an.'
Player.GetName = function() return 'Hios' end
combat(failure, Turbine.ChatType.Standard)
assert(not MilestoneTracking.Label(a))
click(one)
combat(failure, Turbine.ChatType.Say)
assert(not MilestoneTracking.Label(a))
now = now + 31
combat(failure, Turbine.ChatType.Standard)
assert(not MilestoneTracking.Label(a))
click(one)
combat('<rgb=#FF0000>' .. failure .. '</rgb>', Turbine.ChatType.Error)
combat(named)
assert(MilestoneTracking.Label(a) == 'Ungebunden' and not id(a))
assert(TravelShortcut.GetListLabel(one) == 'Ungebunden · Markstein 1')
TravelCommand:Execute('trav', 'milestones')
selectSkill(a)
assert(findButton(LC.milestoneForget).enabled == false)
button(LC.milestoneLater)
assert(not milestoneManager and not MilestoneTracking.Latest())
assert(count('save') == 0 and count('save', 'Account') == 0)
Settings.milestoneSilentMode = 1
combat('Dieser Ort ist jetzt an Eure Markstein-Fertigkeit gebunden.', Turbine.ChatType.Standard)
assert(not MilestoneTracking.Label(a))
click(one)
combat(failure, Turbine.ChatType.Standard)
click(one)
combat('Der Hios wandte "Vorteil" mit "Zum 1. Heim zurückkehren" auf den Hios an.')
assert(not MilestoneTracking.Label(a))
click(one)
combat(failure, Turbine.ChatType.Standard)
assert(assign(a, 194))
assert(not MilestoneNames.Get(194))
click(one)
combat(failure, Turbine.ChatType.Standard)
assert(id(a) == '194')
click(one)
now = now + 31
combat(named)
assert(id(a) == '194')
click(one)
combat(named)
assert(id(a) == '141')
""")

    def test_silent_mode_skips_bind_prompts_and_learns_from_travel(self):
        for single in (True, False):
            with self.subTest(single=single):
                lua = session()
                lua.globals().three.found = not single
                lua.execute("""
local bind = 'This location is now bound to your milestone skill.'
Settings.milestoneSilentMode = 1
click(one)
combat(bind, Turbine.ChatType.Standard)
assert(not milestoneManager)
-- A click before rebinding can no longer identify the new destination.
use('Return to Hobbiton-Bywater (The Shire)')
assert(not id(a) and count('save') == 0)
click(one)
use('Return to Michel Delving (The Shire)')
assert(not milestoneManager and id(a) == '2' and not id(b))
click(one)
use('Return Home')
assert(id(a) == '2' and count('save') == 1)
TravelCommand:Execute('trav', 'milestones')
assert(milestoneManager and not milestoneManager.fromBind)
button(LC.milestoneLater)
Settings.milestoneSilentMode = 0
combat(bind, Turbine.ChatType.Standard)
assert(milestoneManager and milestoneManager.fromBind)
""")

    def test_silent_mode_setting_round_trip(self):
        lua = create_environment(root)
        lua.execute("""
Plugins = {['Travel Window II'] = {GetVersion = function() return 'v4.13.0' end}}
CreateSettingsConfig()
InitDefaultSettings()
SetSettings({}, Turbine.DataScope.Character)
assert(Settings.milestoneSilentMode == 0)
Settings.milestoneSilentMode = 1
NavPanelShortcuts = {}
local saved
function SaveSettingsStrings(scope, data) saved = data end
SaveSettings()
assert(saved.milestoneSilentMode == '1')
InitDefaultSettings()
SetSettings(saved, Turbine.DataScope.Character)
assert(Settings.milestoneSilentMode == 1)
""")

    def test_first_bind_with_only_return_home_learned(self):
        for mini in (0, 1):
            with self.subTest(mini=mini):
                lua = session(mode="immediate")
                lua.globals().Settings.useMinWindow = mini
                lua.execute("""
three.found = false
combat('This location is now bound to your milestone skill.', Turbine.ChatType.Standard)
-- An unresolved first read requires explicit setup during the bind.
button(LC.milestoneInitialize)
button(LC.milestoneConfirm)
local capture = locationTrigger('/loc')
assert(milestoneManager.panel.children[1].shortcut == one and not id(a))
assert(findButton(LC.milestoneForget).enabled == false)
capture:MouseDown({Button = 1})
capture:MouseUp({Button = 1})
combat('You are on Test server Test at r1 lx752 ly928 ox100.0 oy40.0 oz20.0 h0.0', Turbine.ChatType.Standard)
advance()
assert(milestoneManager.page == 'review' and count('save') == 0)
assert(milestoneManager.panel.children[1].shortcut == one)
button(LC.milestoneConfirm)
assert(not milestoneManager and id(a) == '194' and not id(b) and count('save') == 1)
""")
                restored = session(disk=copy_lua(lua.globals().disk))
                restored.globals().Settings.useMinWindow = mini
                restored.execute("""
three.found = false
TravelCommand:Execute('trav', 'milestones')
assert(id(a) == '194' and locationTrigger('/loc'))
button(LC.milestoneSearch)
chooseDestination(2)
button(LC.milestoneConfirm)
assert(id(a) == '2' and locationTrigger('/loc'))
button(LC.milestoneUndo)
button(LC.milestoneConfirm)
assert(id(a) == '194' and not id(b))
""")

    def test_single_skill_location_retry_and_cancellation(self):
        for language, command in (("English", "/loc"), ("German", "/pos"), ("French", "/emp")):
            with self.subTest(language=language):
                lua = session(language, self.disk)
                lua.globals().command = command
                lua.execute("""
one.found = false
TravelCommand:Execute('trav', 'milestones')
local capture = locationTrigger(command)
assert(milestoneManager.panel.children[1].shortcut == three)
capture:MouseDown({Button = 2})
assert(not milestoneManager.request)
capture:MouseDown({Button = 1})
capture:DragDrop()
assert(not milestoneManager.request)
capture:MouseDown({Button = 1})
capture:MouseUp({Button = 1})
now = now + 2.1
advance()
capture = locationTrigger(command)
capture:MouseDown({Button = 1})
capture:MouseUp({Button = 1})
button(LC.milestoneSearch)
assert(not milestoneManager.request)
button(LC.milestoneBack)
capture:MouseDown({Button = 1})
assert(not milestoneManager.request)
capture = locationTrigger(command)
button(LC.milestoneForget)
button(LC.milestoneBack)
assert(locationTrigger(command) and id(b) == '154' and count('save') == 0)
button(LC.milestoneLater)
assert(not milestoneManager)
""")

    def test_unavailable_native_icon_leaves_other_skills_usable(self):
        lua = session()
        lua.execute("""
local create = Turbine.UI.Lotro.Quickslot
Turbine.UI.Lotro.Quickslot = function()
    local slot = create()
    local set = slot.SetShortcut
    function slot:SetShortcut(shortcut)
        if shortcut == one then error('unavailable skill') end
        set(self, shortcut)
    end
    return slot
end
TravelCommand:Execute('trav', 'milestones')
assert(not skillList().items[1].children[1].visible)
selectSkill(b)
assert(milestoneManager.page == 'review' and milestoneManager.id == b)
""")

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
assert(#rows == 11 and milestoneManager.window.height > milestoneManager.window.width)
for i, row in ipairs(rows) do
    local icon, face = unpack(row.children)
    assert(icon.shortcut.skill.milestoneSlot == i and icon.left < face.left)
    assert(icon.left == 0 and icon.top == 0 and icon.width == 36 and icon.height == 36)
    assert(row.height > icon.height and face.left > icon.width and face.height == icon.height)
    assert(face.mouseVisible == false)
    local edge = face.left
    for tile = 3, #row.children do
        local capture = row.children[tile]
        assert(capture.left <= edge and capture.width == 36 and capture.height == 36 and capture.shortcut.data == '/loc')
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
local reviewIcon, heading, currentLabel, current, recordLabel, proposed = unpack(milestoneManager.panel.children)
assert(reviewIcon.shortcut == one and reviewIcon.width == 36 and reviewIcon.height == 36)
assert(heading.text == string.format(LC.milestoneSlot, 1) and heading.left >= reviewIcon.left + reviewIcon.width)
reviewIcon:MouseDown({Button = 1})
assert(not reviewIcon.shortcut and not id(a) and milestoneManager.page == 'review')
reviewIcon:MouseUp({Button = 1})
reviewIcon:Update()
assert(reviewIcon.shortcut == one)
assert(currentLabel.text == LC.milestoneReviewCurrent and recordLabel.text == LC.milestoneReviewRecord)
assert(current.text == LC.milestoneNone and proposed.text == MilestoneCatalogueCaption(GetMilestoneCatalogueRecord(194)))
assert(current.left == proposed.left and current.width == proposed.width)
assert(current.top == currentLabel.top and proposed.top == recordLabel.top)
assert(currentLabel.top - (reviewIcon.top + reviewIcon.height) == 20)
assert(recordLabel.top - currentLabel.top == 32)
assert(findButton(LC.milestoneSearch).Click and findButton(LC.milestoneForget).enabled == false)
button(LC.milestoneConfirm)
assert(id(a) == '194' and id(b) == '154' and not milestoneManager)

Turbine.UI.Display.GetHeight = function() return 480 end
TravelCommand:Execute('trav', 'milestones')
assert(skillList().scrollbar and milestoneManager.window.height <= 480)
capture = skillList().items[3].children[3]
capture:MouseDown({Button = 1})
capture:DragDrop()
combat(loc, Turbine.ChatType.Standard)
assert(not milestoneManager.request)
capture:MouseDown({Button = 1})
capture:MouseUp({Button = 1})
combat(loc:gsub(' ox', ' cInside ox'), Turbine.ChatType.Standard)
advance()
local function checkNoMatch()
    assert(milestoneManager.page == 'review' and milestoneManager.id == b and not milestoneManager.request)
    assert(findButton(LC.milestoneConfirm).enabled == false and findButton(LC.milestoneForget).Click)
    for _, child in ipairs(milestoneManager.panel.children) do
        if child.text == LC.milestoneNoMatch then return end
    end
    error('missing location guidance')
end
checkNoMatch()
button(LC.milestoneLater)
TravelCommand:Execute('trav', 'milestones')
capture = skillList().items[3].children[3]
capture:MouseDown({Button = 1})
capture:MouseUp({Button = 1})
now = now + 2.1
advance()
checkNoMatch()
combat(loc, Turbine.ChatType.Standard)
advance()
checkNoMatch()
button(LC.milestoneSearch)
chooseDestination(2)
assert(milestoneManager.page == 'review' and id(b) == '154')
button(LC.milestoneConfirm)
assert(id(b) == '2')
""")

    def test_location_review_search_and_forget(self):
        for mini in (0, 1):
            with self.subTest(mini=mini):
                lua = session(disk=self.disk)
                lua.globals().Settings.useMinWindow = mini
                lua.execute("""
TravelCommand:Execute('trav', 'milestones')
local row = skillList().items[2].children[3]
row:MouseDown({Button = 1})
row:MouseUp({Button = 1})
combat('You are on Test server Test at r1 lx752 ly928 ox100.0 oy40.0 oz20.0 h0.0', Turbine.ChatType.Standard)
advance()
local function checkProposal(destination)
    assert(milestoneManager.page == 'review' and not milestoneManager.request)
    local controls = milestoneManager.panel.children
    assert(controls[1].shortcut == three and controls[4].text == MilestoneTracking.Label(b))
    assert(controls[6].text == MilestoneCatalogueCaption(GetMilestoneCatalogueRecord(destination)))
    assert(count('save') == 0 and id(b) == '154')
    for _, control in ipairs(controls) do
        assert(not control.shortcut or control.shortcut.kind ~= Turbine.UI.Lotro.ShortcutType.Alias)
    end
    assert(not findButton('Cancel') and not findButton('Use my location'))
    local confirm, search = findButton(LC.milestoneConfirm), findButton(LC.milestoneSearch)
    local forget, later = findButton(LC.milestoneForget), findButton(LC.milestoneLater)
    assert(confirm.top == search.top and confirm.left + confirm.width < search.left)
    assert(forget.top == later.top and forget.left + forget.width < later.left)
    assert(confirm.top + confirm.height < forget.top and forget.left == confirm.left)
end
checkProposal(194)
local oldConfirm = findButton(LC.milestoneConfirm)
button(LC.milestoneSearch)
assert(milestoneManager.page == 'search')
button(LC.milestoneBack)
checkProposal(194)
button(LC.milestoneSearch)
chooseDestination(2)
oldConfirm:Click()
checkProposal(2)
button(LC.milestoneForget)
assert(milestoneManager.panel.children[6].text == LC.milestoneNone and id(b) == '154')
button(LC.milestoneBack)
checkProposal(2)
button(LC.milestoneLater)
assert(not milestoneManager and count('save') == 0 and id(b) == '154')
""")

    def test_search_picks_up_new_account_names(self):
        lua = session()
        lua.execute("""
TravelCommand:Execute('trav', 'milestones')
selectSkill(a)
button(LC.milestoneSearch)
local name = 'Newly observed stone (The Shire)'
MilestoneNames.Observe(194, name, 'EN')
for _, child in ipairs(milestoneManager.panel.children) do
    if child.TextChanged then
        child:SetText('OBSERVED')
        child:TextChanged()
    end
end
button(name)
button(LC.milestoneConfirm)
assert(id(a) == '194')
""")

    def test_search_back_cannot_forget_a_newer_binding(self):
        lua = session(disk=self.disk)
        lua.execute("""
TravelCommand:Execute('trav', 'milestones')
selectSkill(b)
button(LC.milestoneSearch)
assert(assign(b, 2))
button(LC.milestoneBack)
button(LC.milestoneForget)
button(LC.milestoneConfirm)
assert(milestoneManager.page == 'skills' and id(b) == '2' and count('save') == 1)
""")

    def test_options_window_starts_in_classic_and_mini(self):
        lua = create_environment(root)
        execute_source(lua, root, "src/OptionsWindow.lua")
        lua.execute("""
Turbine.UI.BlendMode = {Undefined = 0}
TravelWindowII.src.OptionsPanel = Turbine.UI.Control
for _, mini in ipairs({0, 1}) do
    Settings.useMinWindow = mini
    local window = OptionsWindow()
    assert(not window:IsVisible() and window.Panel.parent == window)
    assert((window.closeButton ~= nil) == (mini == 1))
    if mini == 1 then
        local square = window.closeButton
        assert(square.width == 13 and square.height == 13)
        assert(square.left + square.width == window:GetWidth() - 2 and square.top == 2)
        window:SetVisible(true)
        square:MouseClick({Button = Turbine.UI.MouseButton.Left})
        assert(not window:IsVisible())
    end
end
""")

    def test_main_mini_close_does_not_depend_on_title_resize_events(self):
        lua = session()
        lua.execute("""
Settings.useMinWindow, Settings.hideOnStart, Settings.mode = 1, 0, TabId.LIST
Turbine.UI.BlendMode = {Overlay = 1}
-- The window resizes, but LOTRO need not deliver another SizeChanged for its label.
Turbine.UI.Label = class(Turbine.UI.Control)
function Turbine.UI.Label:Constructor() self.width = 50 end
function Turbine.UI.Label:SetSize(w, h) self.width, self.height = w, h end
SettingsMenu = function() return {} end
TravelWindowII.src.extensions = {DPanel = Turbine.UI.Control}
function Turbine.UI.Control:AddTab() end
TravelListTab, TravelGridTab = Turbine.UI.Control, Turbine.UI.Control
TravelCaroTab, TravelMapTab = Turbine.UI.Control, Turbine.UI.Control
TravelPulldownTab = function()
    return {pulldown = {dropDownWindow = {}}, ClosePulldown = function() end}
end
function TravelWindow:UpdateSettings() self:SetSize(1024, 840) end
local main = TravelWindow()
local square = main.closeButton
assert(square.width == 13 and square.height == 13)
assert(square.left + square.width == 1024 - 2 and square.top == 2)
for _, width in ipairs({120, 420, 1280}) do
    main:SetSize(width, 420)
    assert(square.left + square.width == width - 2)
end
assert(main:IsVisible())
square:MouseClick({Button = Turbine.UI.MouseButton.Left})
assert(not main:IsVisible())
""")

    def test_style_switch_preserves_the_active_milestone_page(self):
        lua = session(disk=self.disk)
        execute_source(lua, root, "src/OptionsPanel.lua")
        lua.execute("""
-- Exercise the options handler without constructing the unrelated travel views.
function TravelWindow()
    local window = Turbine.UI.Window()
    window.ReloadLabels = function() end
    return window
end
TravelWindowII.src.OptionsWindow = Turbine.UI.Window
travel, options = TravelWindow(), Turbine.UI.Window()
travel:SetVisible(true)
local function switch(mini)
    local manager = milestoneManager
    local old, page = manager.window, manager.panel
    OptionsPanel:SetMinimalUI(mini)
    local window = manager.window
    assert(travel:IsVisible() and options:IsVisible())
    assert(window ~= old and not old:IsVisible() and window:IsVisible())
    assert(old.left == window.left and old.top == window.top and old.height == window.height)
    assert(manager == milestoneManager and manager.panel == page and page.parent == window)
    assert((window.closeButton ~= nil) == mini)
end
TravelCommand:Execute('trav', 'milestones')
milestoneManager.window:SetPosition(110, 80)
switch(true)
selectSkill(b)
switch(false)
assert(milestoneManager.panel.children[1].shortcut == three)
button(LC.milestoneSearch)
local input
for _, child in ipairs(milestoneManager.panel.children) do if child.TextChanged then input = child end end
local destination = GetMilestoneCatalogueRecord(194)
input:SetText(destination.names.EN)
input:TextChanged()
switch(true)
assert(input:GetText() == destination.names.EN)
button(MilestoneCatalogueCaption(destination))
switch(false)
assert(milestoneManager.page == 'review' and id(b) == '154' and count('save') == 0)
button(LC.milestoneConfirm)
assert(id(b) == '194' and count('save') == 1)

local capture = skillList().items[1].children[3]
capture:MouseDown({Button = 1})
capture:MouseUp({Button = 1})
switch(true)
now = now + 3
advance()
assert(milestoneManager.page == 'review' and milestoneManager.id == a)
switch(false)
milestoneManager.window:Close()
assert(not milestoneManager)
OptionsPanel:SetMinimalUI(true)
assert(not milestoneManager)
""")

    def test_mini_close_dismisses_the_page_and_cancels_capture(self):
        lua = session(disk=self.disk, names_mode="deferred")
        lua.execute("""
Settings.useMinWindow = 1
local function open()
    TravelCommand:Execute('trav', 'milestones')
end
local function close(page)
    local manager = milestoneManager
    assert(manager.page == page)
    local window = manager.window
    local square = window.closeButton
    assert(square:IsVisible() and square.width == 13 and square.height == 13)
    assert(square.left == window.width - 15 and square.top == 2)
    local normal = square.backColor
    square:MouseEnter()
    assert(square.backColor ~= normal)
    square:MouseLeave()
    assert(square.backColor == normal)
    square:MouseClick({Button = Turbine.UI.MouseButton.Left})
    assert(not window:IsVisible() and not milestoneManager)
    assert(not manager.request and not manager.panel.updating and not manager.panel.Update)
end
open()
local capture = skillList().items[1].children[3]
capture:MouseDown({Button = 1})
capture:MouseUp({Button = 1})
assert(milestoneManager.panel.updating)
close('skills')
combat('You are on Test server Test at r1 lx752 ly928 ox100.0 oy40.0 oz20.0 h0.0', Turbine.ChatType.Standard)
assert(not milestoneManager)
open()
selectSkill(b)
close('review')
open()
selectSkill(b)
button(LC.milestoneSearch)
close('search')
open()
selectSkill(b)
button(LC.milestoneForget)
close('review')
open()
button(LC.milestoneNamesReview)
close('names')
one.found, three.found = false, false
open()
close('empty')
assert(id(a) == '194' and id(b) == '154' and count('save') == 0)
""")
        loading = session(mode="deferred")
        loading.execute("""
Settings.useMinWindow = 1
TravelCommand:Execute('trav', 'milestones')
assert(milestoneManager.page == 'storage')
milestoneManager.window.closeButton:MouseClick({Button = 1})
finishLoad()
assert(not milestoneManager)
""")

    def test_manual_review_tooltip_forget_and_undo(self):
        for mini in (0, 1):
            with self.subTest(mini=mini):
                lua = session(disk=self.disk)
                lua.globals().Settings.useMinWindow = mini
                lua.execute("""
TravelCommand:Execute('trav', 'milestones')
assert(milestoneManager.window.text == 'Milestone Bindings')
if Settings.useMinWindow == 1 then assert(milestoneManager.window.children[1].text == LC.milestoneTitle) end
selectSkill(b)
local icon, heading = unpack(milestoneManager.panel.children)
assert(icon.shortcut == three and heading.left >= icon.left + icon.width)
assert(heading.text == string.format(LC.milestoneSlot, 3))
assert(milestoneManager.panel.children[4].text == MilestoneTracking.Label(b))
assert(findButton(LC.milestoneConfirm).enabled == false)
assert(icon.top == heading.top and icon.height == heading.height)
icon:MouseDown({Button = Turbine.UI.MouseButton.Left})
assert(not icon.shortcut and not milestoneManager.request)
icon:MouseUp({Button = Turbine.UI.MouseButton.Left})
icon:Update()
assert(icon.shortcut == three and milestoneManager.page == 'review' and count('save') == 0)
button(LC.milestoneForget)
button(LC.milestoneBack)
assert(id(b) == '154' and milestoneManager.panel.children[1].shortcut == three)
button(LC.milestoneForget)
button(LC.milestoneConfirm)
assert(not id(b) and id(a) == '194')
assert(milestoneManager.page == 'skills')
button(LC.milestoneUndo)
button(LC.milestoneConfirm)
assert(id(b) == '154' and id(a) == '194')
""")

    def test_undo_older_two_skill_history(self):
        lua = session(disk=self.disk)
        lua.execute("""
local first, third = tostring(tonumber(a)), tostring(tonumber(b))
local saved = disk.Alpha[expectedStoreKey]
saved.history = {["1"] = {
    [first] = {before = "154", after = "194"},
    [third] = {before = "194", after = "154"}
}}
MilestoneStore.Load()
assert(MilestoneStore.Ready())
TravelCommand:Execute('trav', 'milestones')
button(LC.milestoneUndo)
local controls = milestoneManager.panel.children
assert(controls[1].shortcut ~= controls[7].shortcut)
assert(controls[4].left == controls[10].left and controls[6].left == controls[12].left)
assert(findButton(LC.milestoneConfirm).top > controls[12].top + controls[12].height)
button(LC.milestoneConfirm)
assert(id(a) == '154' and id(b) == '194')
""")

    def test_named_success_confirms_existing_destination_without_a_twii_click(self):
        lua = session()
        lua.execute("""
local message = 'Kyareth applied a benefit with Return to Maergrind, The Noble Gate (Gundabad) on Kyareth.'
local destination = 'Maergrind, The Noble Gate (Gundabad)'
Player.GetName = function() return 'Kyareth' end
-- Recreate the provisional state of the destination before this report.
GetMilestoneCatalogueRecord(309).nameStatus = 'unconfirmed'
assert(assign(a, 194))
combat(message)
assert(not MilestoneNames.Get(309) and id(a) == '194' and not id(b))
assert(assign(b, 309) and MilestoneTracking.Label(b) == destination)
local version = MilestoneTracking.Version(b)
local characterWrites = count('save', 'Character')
combat(message, Turbine.ChatType.Say)
assert(not MilestoneNames.Get(309))
combat(message)
assert(MilestoneTracking.Label(b) == destination)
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
local catalogueName = GetMilestoneCatalogueRecord(343).names.EN
click(three)
use('Return to Kol Sákla (Parth Rhavas, the Lothfold)')
assert(id(b) == '343')
assert(MilestoneTracking.Label(b) == 'Kol Sákla (Parth Rhavas, the Lothfold)')
assert(GetMilestoneCatalogueRecord(343).names.EN == catalogueName)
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

    def test_late_name_write_failure_offers_retry_in_open_picker(self):
        lua = session()
        lua.execute("""
nameSaveMode = 'deferred'
MilestoneNames.Observe(194, 'New name (The Shire)', 'EN')
TravelCommand:Execute('trav', 'milestones')
finishWrite(false)
button(LC.milestoneNamesReview)
button(LC.milestoneRetry)
finishWrite(true)
assert(MilestoneNames.Status() == 'ready' and not findButton(LC.milestoneNamesReview))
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
        for record in records:
            with self.subTest(destination_id=record.id):
                self.assertGreater(record.id, 0)
                self.assertIn(record.nameStatus, ("confirmed", "unconfirmed"))
                territory = data.territories[record.territoryId]
                self.assertIsNotNone(territory)
                self.assertIsNotNone(data.worlds[record.worldRegion])
                for language in ("EN", "DE", "FR", "ES", "RU"):
                    for names in (record.names, territory):
                        name = names[language]
                        self.assertTrue(isinstance(name, str) and name, language)
                    self.assertFalse(territory[language].endswith("[fp]"), language)
                for coordinate in (record.latitude, record.longitude):
                    if record.indoors:
                        self.assertIsNone(coordinate)
                    else:
                        self.assertIsInstance(coordinate, (int, float))

    def test_indoor_and_unconfirmed_catalogue_names(self):
        redbook = session()
        redbook.execute("""
MilestoneData.territories[1] = {EN = 'Test Territory'}
MilestoneData.records = {
    {id = 101, worldRegion = 1, territoryId = 1, indoors = true,
        nameStatus = 'unconfirmed', displayOnly = true, names = {EN = 'Cellar'}},
    {id = 102, worldRegion = 1, territoryId = 1, latitude = 10, longitude = 10,
        nameStatus = 'unconfirmed', names = {EN = 'A landmark'}},
    {id = 103, worldRegion = 1, territoryId = 1, latitude = 20, longitude = 20,
        nameStatus = 'unconfirmed', names = {EN = 'Shared name'}},
    {id = 104, worldRegion = 2, territoryId = 1, latitude = 20, longitude = 20,
        nameStatus = 'unconfirmed', names = {EN = 'Shared name'}},
}
LC.milestoneIndoor = 'Indoor marker: %s'
""")
        execute_source(redbook, root, "src/MilestoneLocation.lua")
        redbook.execute("""
local cellar, candidate, firstPhase, secondPhase = unpack(MilestoneData.records)
assert(GetMilestoneCatalogueDestination(cellar.id, true) == 'Cellar')
assert(GetMilestoneCatalogueDestination(candidate.id) == 'A landmark (Test Territory)')
assert(MilestoneCatalogueCaption(cellar):find('Indoor marker:', 1, true))
local function locate(region, lx, ly, offset)
    local matched, record = IdentifyMilestoneRawLocation(string.format(
        'You are on Test server Test at r%d lx%d ly%d ox%d oy%d oz20.0 h0.0', region, lx, ly, offset, offset))
    assert(matched)
    return record
end
assert(locate(1, 1464, 1240, 80) == nil)
assert(locate(1, 1568, 1344, 0) == candidate)
assert(locate(1, 1664, 1440, 80) == firstPhase)
assert(locate(2, 1664, 1440, 80) == secondPhase)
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
        english_name = reference.globals().GetMilestoneCatalogueRecord(154).names.EN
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
local localizedName = GetMilestoneCatalogueRecord(194).names[expectedLocale]
assert(MilestoneTracking.Label(a):find(localizedName, 1, true))
assert(GetMilestoneCatalogueRecord(154).names.EN == expectedEnglishName)
click(one)
use('Return to The Twenty-first Hall (Moria)')
assert(id(a) == '154' and id(b) == '154')
""")

    def test_bind_use_and_undo(self):
        lua = session()
        check_skill_metadata(root, lua)
        lua.execute("""
assert(MilestoneStore.Ready() and count('save') == 0 and not TravelDebugEnabled)
combat('This location is now bound to your milestone skill.', Turbine.ChatType.Say)
assert(not milestoneManager)
combat('This location is now bound to your milestone skill.', Turbine.ChatType.Standard)
assert(milestoneManager.page == 'skills')
local qs = skillList().items[2].children[3]
assert(qs.shortcut.kind == Turbine.UI.Lotro.ShortcutType.Alias)
qs:MouseDown({Button = 1})
qs:MouseUp({Button = 1})
combat('You are on Test server Test at r1 lx752 ly928 ox100.0 oy40.0 oz20.0 h0.0', Turbine.ChatType.Standard)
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
chooseDestination(2)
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
local countBefore = count('save')
plugin.Unload()
assert(count('save') == countBefore)
verifyNumericWire(disk.Alpha[expectedStoreKey])
""")

    def test_confirming_a_known_name_preserves_the_last_binding_edit(self):
        lua = session()
        lua.execute("""
assert(assign(a, 194))
local _, revision = MilestoneTracking.Latest()
click(one)
use('Return to Hobbiton-Bywater (The Shire)')
assert(MilestoneNames.Get(194) == 'Hobbiton-Bywater (The Shire)')
assert(count('save') == 1 and count('save', 'Account') == 1)
assert(MilestoneTracking.Undo(revision) and not id(a))
-- The opposite order also leaves just one edit to undo.
click(one)
use('Return to Hobbiton-Bywater (The Shire)')
_, revision = MilestoneTracking.Latest()
assert(assign(a, 194))
assert(MilestoneTracking.Undo(revision) and not id(a))
""")

    def test_late_save_preserves_the_next_skill_selection(self):
        lua = session()
        lua.execute("""
saveMode = 'deferred'
assert(assign(a, 194))
TravelCommand:Execute('trav', 'milestones')
skillList().items[2].children[1]:MouseDown({Button = Turbine.UI.MouseButton.Left})
finishWrite(true)
assert(findButton(LC.milestoneReviewSelected).visible)
button(LC.milestoneReviewSelected)
assert(milestoneManager.page == 'review' and milestoneManager.id == b)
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
TravelCommand:Execute('trav', 'milestones')
button(LC.milestoneRetry)
finishWrite(true)
assert(not findButton(LC.milestoneRetry))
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
assert(locationTrigger('/loc'))
button(LC.milestoneSearch)
chooseDestination(194)
button(LC.milestoneLater)
assert(not milestoneManager)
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
local origin = 'You are on Test server Test at r1 lx1464 ly1240 ox80 oy80 oz20.0 h0.0'
local function noMatch(message)
    local matched, record = IdentifyMilestoneRawLocation(message)
    assert(matched and not record)
end
noMatch(origin:gsub(' r1 ', ' r999 '))
noMatch(origin)
MilestoneData.records = {
    {id = 1, worldRegion = 1, latitude = 0, longitude = 0},
    {id = 2, worldRegion = 1, latitude = 0, longitude = 0.1}}
noMatch(origin)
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
