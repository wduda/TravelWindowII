"""Verify travel placements and character bindings through the simulated Map View."""

import tomllib
import unittest

from build_map_preview import collect_maps
from lotro_test_environment import copy_lua
from map_test_environment import ROOT, map_environment


class TravelMapPlacementTest(unittest.TestCase):
    def test_preview_keeps_all_skills_at_shared_positions(self):
        overview = collect_maps({})["Eriador"]
        frames = [frame["skills"] for frame in overview["reg"]]
        tinnudir = next(row for row in frames if any(s["destination"] == "Tinnudir" for s in row))
        self.assertCountEqual(
            [(s["source"], s["name"]) for s in tinnudir],
            [
                ("Hunter", "Guide to Evendim"),
                ("Warden", "Muster in Evendim"),
                ("Mariner", "Sail to Tinnudir"),
            ],
        )
        self.assertCountEqual(
            [s["source"] for row in frames for s in row if s["name"] == "Return to Bree"],
            ["Racial", "Rep"],
        )

    def test_class_destinations_share_positions_and_match_skill_input(self):
        g = map_environment().globals()
        source = tomllib.loads((ROOT / "data/skill_input.toml").read_text(encoding="utf-8-sig"))
        shared = {}
        for group in ("hunter", "warden", "mariner", "rep", "racials"):
            skills = {skill.id: skill for skill in g.TravelInfo[group].skills.values()}
            self.assertEqual(len(skills), len(g.TravelInfo[group].skills))
            self.assertCountEqual(skills.keys(), [item["id"] for item in source[group]])
            for item in source[group]:
                skill = skills[item["id"]]
                expected = sorted(
                    (g.MapType[pos["type"]], pos["x"], pos["y"]) for pos in item.get("map", [])
                )
                actual = sorted((pos[1], pos[2], pos[3]) for pos in skill.map.values()) if skill.map else []
                self.assertEqual(actual, expected, skill.name)
                for region, x, y in actual:
                    if region != g.MapType.NONE:
                        self.assertEqual((x % 5, y % 5), (0, 0), skill.name)
                if group in ("rep", "racials") or not actual or actual[0][0] == g.MapType.NONE:
                    continue
                # The English list label resolves Evendim to Tinnudir and distinguishes story phases.
                self.assertEqual(actual, shared.setdefault(skill.listLabel.casefold(), actual), skill.name)


class MilestoneMapPlacementTest(unittest.TestCase):
    def test_hatokali_fells_and_nashubu_fit_together(self):
        lua = map_environment()
        lua.execute("""
PlayerClass = Turbine.Gameplay.Class.Hunter
loadMode = 'callback'
MilestoneStore.Load()
openMap(false, MapType.HARADWAITH)
for slot, id in ipairs({118, 344, 322}) do assign(slot, id) end
local hanamiku = assert(findSlot(map.quickslots, 1))
local ingaruma = assert(findSlot(map.quickslots, 2))
local nashubu = assert(findSlot(map.quickslots, 3))
assert(hanamiku.posX < ingaruma.posX and hanamiku.posX < nashubu.posX)
assert(nashubu.posY < hanamiku.posY and hanamiku.posY < ingaruma.posY)
""")

    def test_catalogue_frames_clear_travel_skills_and_exits(self):
        lua = map_environment()
        lua.execute("""
openMap(false)
local placements = {}
for _, region in ipairs(map.regions) do placements[region] = {} end
for _, record in ipairs(MilestoneData.records) do
    for _, location in ipairs(record.map or {}) do
        local region, x, y = unpack(location)
        assert(not record.indoors and placements[region], record.id)
        assert(x % 5 == 0 and y % 5 == 0 and not placements[region][record.id], record.id)
        placements[region][record.id] = location
    end
end
for region, locations in pairs(placements) do
    assert(next(locations))
    map:SwitchRegion(region)
    for _, job in pairs(Turbine.Gameplay.Class) do
        PlayerClass = job
        for _, racial in ipairs(TravelInfo.racials.skills) do
            TravelInfo.racial = racial
            map:UpdateLayout()
            -- Check complete visible frames for each possible class and race combination.
            for i, slot in ipairs(map.quickslots) do
                local frame = slot.border
                local x, y = frame.left - map.mapLabel.left, frame.top
                assert(x >= 0 and y >= 0 and x + frame.width <= map.mapWidth and y + frame.height <= map.mapHeight)
                for j = 1, i - 1 do
                    local other = map.quickslots[j].border
                    assert(math.abs(frame.left - other.left) >= frame.width
                        or math.abs(frame.top - other.top) >= frame.height,
                        'Overlapping travel skills at ' .. x .. ', ' .. y .. ' on region ' .. region)
                end
                for _, exit in ipairs(map.regionHotspots) do
                    assert(x + frame.width <= exit.left or x >= exit.left + exit.width
                        or y + frame.height <= exit.top or y >= exit.top + exit.height)
                end
            end
            for id, location in pairs(locations) do
                assert(map:IsMilestonePlacementFree(location[2], location[3]),
                    'Blocked destination ' .. id .. ' on region ' .. region)
            end
        end
    end
end
""")

    def test_thorins_hall_racial_and_reputation_are_independent(self):
        lua = map_environment()
        lua.execute("""
local function byName(group, name)
    for _, skill in ipairs(group.skills) do
        if skill.name == name then return skill end
    end
    error(name)
end
local function frameFor(skill)
    for _, slot in ipairs(map.quickslots) do
        if slot:GetShortcut():GetData() == skill.id then return slot.border end
    end
end
PlayerClass = Turbine.Gameplay.Class.Hunter
local guide = byName(TravelInfo.hunter, "Guide to Thorin's Hall")
local rep = byName(TravelInfo.rep, "Return to Thorin's Gate")
local dwarf = byName(TravelInfo.racials, "Return to Thorin's Gate")
local stoutAxe = byName(TravelInfo.racials, "Travel to Thorin's Hall")
TravelInfo.racial = dwarf
rep.shortcut.found = false
openMap(false)
assert(frameFor(guide) and frameFor(rep))
local racial = assert(frameFor(dwarf))
TravelInfo.racial = stoutAxe
rep.shortcut.found = true
map:UpdateLayout()
assert(frameFor(stoutAxe).left == racial.left and frameFor(stoutAxe).top == racial.top)
assert(frameFor(guide) and frameFor(rep) and not frameFor(dwarf))
stoutAxe.shortcut.found = false
map:UpdateLayout()
assert(frameFor(rep) and not frameFor(stoutAxe))
""")

    def test_default_view_and_saved_character_modes(self):
        lua = map_environment()
        lua.execute("""
Plugins = {['Travel Window II'] = {GetVersion = function() return 'v5.0.0' end}}
Turbine.Engine.GetDate = function() return {DayOfWeek = 1} end
function PatchDataSave() end
local account, character
function PatchDataLoad(scope, key)
    if key ~= 'TravelWindowIISettings' then return end
    if scope == Turbine.DataScope.Account then return account end
    return character
end
LoadSettings()
assert(Settings.mode == TabId.MAP and Settings.mapViewRegion == MapType.ERIADOR)
account = {mode = tostring(TabId.GRID), hideOnStart = '1'}
character = {mapViewRegion = tostring(MapType.ROHAN)}
LoadSettings()
assert(Settings.mode == TabId.MAP and Settings.mapViewRegion == MapType.ROHAN)
assert(Settings.hideOnStart == 1)
SetSettings(AccountSettingsStrings, Turbine.DataScope.Account)
assert(Settings.mode == TabId.GRID)
for _, mode in pairs(TabId) do
    character = {mode = tostring(mode)}
    LoadSettings()
    assert(Settings.mode == mode)
end
""")

    def test_invalid_saved_region_and_rejected_native_shortcut(self):
        lua = map_environment()
        lua.execute("""
local setShortcut = Turbine.UI.Lotro.Quickslot.SetShortcut
Turbine.UI.Lotro.Quickslot.SetShortcut = function(self, shortcut)
    if shortcut == milestones[1] then error("skill unavailable") end
    setShortcut(self, shortcut)
end
openMap(false, 999)
assert(map.currentRegion == MapType.ERIADOR and map.regionHotspots[1])
assert(not findSlot(map.panelQuickslots, 1) and findSlot(map.panelQuickslots, 2))
Turbine.UI.Lotro.Quickslot.SetShortcut = setShortcut
map:UpdateLayout()
local tray = assert(findSlot(map.panelQuickslots, 1))
travel:ReloadLabels()
assert(findSlot(map.panelQuickslots, 1) == tray)
map:SwitchRegion(MapType.ROHAN)
assert(findSlot(map.panelQuickslots, 1) == tray)
""")

    def test_saved_maps_exits_and_cross_region_bindings(self):
        lua = map_environment()
        lua.execute("""
PlayerClass = Turbine.Gameplay.Class.Hunter
loadMode = 'callback'
MilestoneStore.Load()
-- A saved region is a MapType ID, independent of the region button order.
for _, sample in ipairs({
    {3, 2, 0x41008138}, {4, 22, 0x411C2DE4}, {5, 188, 0x411C2DE5},
    {6, 122, 0x41154336}, {7, 55, 0x4124BCD0}, {8, 343, 0x411A4333}
}) do
    local region, destination, artwork = unpack(sample)
    assign(1, destination)
    for _, mini in ipairs({false, true}) do
        openMap(mini, region)
        assert(map.mapLabel.background == artwork)
        local slot = assert(findSlot(map.quickslots, 1))
        local tray = assert(findSlot(map.panelQuickslots, 1))
        local position = GetMilestoneCatalogueRecord(destination).map[1]
        assert(slot.posX == position[2] and slot.posY == position[3])
        map.regionHotspots[1]:MouseClick({Button = Turbine.UI.MouseButton.Left})
        assert(Settings.mapViewRegion ~= region and slot.parent == nil)
        assert(findSlot(map.panelQuickslots, 1) == tray and not findSlot(map.quickslots, 1))
        map:SwitchRegion(region)
        resizeMap(1.25)
        local frame = findSlot(map.quickslots, 1).border
        assert(frame.left - map.mapLabel.left == math.floor(position[2] * 1.25))
        assert(frame.top - map.mapLabel.top == math.floor(position[3] * 1.25))
    end
end

map:SwitchRegion(MapType.ROHAN)
assign(1, 188) -- Thinglad belongs to the Great River despite the overlapping detail map.
assign(2, 218) -- Stangard is also shown on Rhovanion.
assert(findSlot(map.quickslots, 1) and findSlot(map.quickslots, 2))
map:SwitchRegion(MapType.RHOVANION)
assert(not findSlot(map.quickslots, 1) and findSlot(map.quickslots, 2))
assert(findSlot(map.panelQuickslots, 1) and findSlot(map.panelQuickslots, 2))
assign(1, 153) -- No verified Frostbluff position.
map:SwitchRegion(MapType.ERIADOR)
assert(findSlot(map.panelQuickslots, 1) and not findSlot(map.quickslots, 1))
map:SwitchRegion(MapType.GONDOR)
assign(1, 122)
assign(2, 213)
assert(findSlot(map.quickslots, 1) and findSlot(map.quickslots, 2))
map:SwitchRegion(MapType.HARADWAITH)
assert(not findSlot(map.quickslots, 1) and findSlot(map.quickslots, 2))
assert(findSlot(map.panelQuickslots, 1) and findSlot(map.panelQuickslots, 2))
""")

    def test_unbound_milestone_stays_in_the_tray_until_identified(self):
        lua = map_environment()
        lua.execute("""
Player.GetName = function() return 'Hios' end
loadMode = 'callback'
MilestoneStore.Load()
MilestoneNames.Load()
openMap(false)
local tray = assert(findSlot(map.panelQuickslots, 1))
local id = milestones[1]:GetData()
local errorText = 'You are not bound to any location.'
local success = 'Hios applied a benefit with Return to Celondim (Ered Luin) on Hios.'
HandleMilestoneChat(errorText, Turbine.ChatType.Error)
assert(not MilestoneTracking.Label(id))
tray:MouseClick({Button = Turbine.UI.MouseButton.Left})
HandleMilestoneChat(errorText, Turbine.ChatType.Say)
assert(not MilestoneTracking.Label(id))
HandleMilestoneChat('<rgb=#FF0000>' .. errorText .. '</rgb>', Turbine.ChatType.PlayerCombat)
HandleMilestoneChat(success, Turbine.ChatType.PlayerCombat)
assert(MilestoneTracking.Label(id) == 'Unbound')
assert(not findSlot(map.quickslots, 1) and findSlot(map.panelQuickslots, 1) == tray)
assert(count('save') == 0 and count('save', 'Account') == 0)
tray:MouseClick({Button = Turbine.UI.MouseButton.Left})
HandleMilestoneChat(success, Turbine.ChatType.PlayerCombat)
local placed = assert(findSlot(map.quickslots, 1))
placed:MouseClick({Button = Turbine.UI.MouseButton.Left})
HandleMilestoneChat(errorText, Turbine.ChatType.Error)
assert(MilestoneTracking.DestinationId(id) == '141' and findSlot(map.quickslots, 1) == placed)
assert(findSlot(map.panelQuickslots, 1) == tray)
""")

    def test_caption_only_changes_keep_the_native_map_slot(self):
        lua = map_environment()
        lua.execute("""
PlayerClass = Turbine.Gameplay.Class.Hunter
openMap(false)
map.regionButtons[1].Click()
loadMode = 'callback'
MilestoneStore.Load()
assign(1, 2)
local slot = assert(findSlot(map.quickslots, 1))
slot:MouseClick({Button = Turbine.UI.MouseButton.Left})
HandleMilestoneChat('DifferentPlayer applied a benefit with Return to New Place (The Shire) on DifferentPlayer.',
    Turbine.ChatType.PlayerCombat)
assert(MilestoneTracking.Label(milestones[1]:GetData()) == 'New Place (The Shire)')
assert(findSlot(map.quickslots, 1) == slot)
local _, revision = MilestoneTracking.Latest()
assert(MilestoneTracking.Undo(revision) and findSlot(map.quickslots, 1) == slot)
""")

    def test_binding_refresh_and_character_reload(self):
        lua = map_environment()
        lua.execute("""
PlayerClass = Turbine.Gameplay.Class.Hunter
openMap(false)
assert(Settings.mapViewRegion == 3 and map.mapLabel.background == 0x41008138)
assert(findSlot(map.panelQuickslots, 1) and not findSlot(map.quickslots, 1))
map.regionHotspots[1]:MouseClick({Button = Turbine.UI.MouseButton.Left})
assert(Settings.mapViewRegion == MapType.RHOVANION)
map.regionButtons[1].Click()
assert(Settings.mapViewRegion == MapType.ERIADOR)
loadMode = 'callback'
MilestoneStore.Load()

assign(1, 2)
local first = assert(findSlot(map.quickslots, 1))
assert(first:GetShortcut().kind == Turbine.UI.Lotro.ShortcutType.Skill)
local tray = assert(findSlot(map.panelQuickslots, 1))
local menuTarget
Menu = {AddRemoveQsOption = function(_, target) menuTarget = target end, ShowMenu = function() end}
first:MouseClick({Button = Turbine.UI.MouseButton.Right})
assert(menuTarget == milestones[1] and travel.visible == nil)
first:MouseClick({Button = Turbine.UI.MouseButton.Left})
assert(travel.visible == false)
HandleMilestoneChat('DifferentPlayer applied a benefit with Return to Bree (Bree-land) on DifferentPlayer.',
    Turbine.ChatType.PlayerCombat)
assert(MilestoneTracking.DestinationId(milestones[1]:GetData()) == '97' and first.parent == nil)
local rebound = assert(findSlot(map.quickslots, 1))
assert(first.posX ~= rebound.posX and findSlot(map.panelQuickslots, 1) == tray)
local _, revision = MilestoneTracking.Latest()
assert(MilestoneTracking.Undo(revision))
assert(findSlot(map.quickslots, 1).posX == first.posX)

assign(2, 138) -- Eregion side of Moria
assign(3, 22)  -- Rhovanion coordinate world
assign(4, 177) -- known interior
assign(5, 3)   -- Tales of Yore
assert(findSlot(map.quickslots, 2))
for slot = 3, 5 do assert(findSlot(map.panelQuickslots, slot)) end
map.regionHotspots[1]:MouseClick({Button = Turbine.UI.MouseButton.Left})
for _, slot in ipairs({1, 2, 4}) do assert(findSlot(map.panelQuickslots, slot) and not findSlot(map.quickslots, slot)) end
assert(findSlot(map.quickslots, 3) and findSlot(map.quickslots, 5))
map.regionButtons[1].Click()
assert(findSlot(map.quickslots, 1).posX == first.posX)
assert(findSlot(map.quickslots, 2))
for slot = 3, 5 do assert(findSlot(map.panelQuickslots, slot)) end

assign(1, 177)
assert(not findSlot(map.quickslots, 1) and findSlot(map.panelQuickslots, 1))
_, revision = MilestoneTracking.Latest()
assert(MilestoneTracking.Undo(revision))
assert(findSlot(map.quickslots, 1).posX == first.posX)

-- A name observed without a numeric match stays in the tray.
local unmatched = assert(findSlot(map.panelQuickslots, 6))
unmatched:MouseClick({Button = Turbine.UI.MouseButton.Left})
HandleMilestoneChat('DifferentPlayer applied a benefit with Return to Unknown Place (The Shire) on DifferentPlayer.',
    Turbine.ChatType.PlayerCombat)
assert(MilestoneTracking.Label(milestones[6]:GetData()) == 'Unknown Place (The Shire)')
assert(not findSlot(map.quickslots, 6) and findSlot(map.panelQuickslots, 6))
""")
        disk = copy_lua(lua.globals().disk)
        reload = map_environment(disk)
        reload.execute("""
PlayerClass = Turbine.Gameplay.Class.Hunter
openMap(false)
loadMode = 'deferred'
MilestoneStore.Load()
assert(findSlot(map.panelQuickslots, 1))
finishLoad()
assert(findSlot(map.quickslots, 1) and findSlot(map.panelQuickslots, 1))
""")
        other = map_environment(disk)
        other.execute("""
character, loadMode = 'Beta', 'callback'
openMap(true)
MilestoneStore.Load()
assert(findSlot(map.panelQuickslots, 1) and not findSlot(map.quickslots, 1))
assign(1, 141)
assert(findSlot(map.quickslots, 1) and findSlot(map.panelQuickslots, 1))
assert(MilestoneTracking.DestinationId(milestones[1]:GetData()) == '141')
assert(disk.Alpha[expectedStoreKey].bindings[tostring(tonumber(milestones[1]:GetData()))] == '2')
""")

    def test_full_frames_with_class_and_reputation_skills_and_resize(self):
        lua = map_environment()
        lua.execute("""
loadMode = 'callback'
MilestoneStore.Load()
for i, id in ipairs({2, 97, 141, 194}) do assign(i, id) end
for _, job in pairs(Turbine.Gameplay.Class) do
    PlayerClass = job
    for _, mini in ipairs({false, true}) do
        openMap(mini)
        for i = 1, 4 do
            local slot = assert(findSlot(map.quickslots, i))
            local x, y = slot.posX, slot.posY
            assert(x % 5 == 0 and y % 5 == 0)
            assert(x >= 3 and y >= 3 and x + 34 <= 1024 and y + 34 <= 768)
            if i == 3 then assert(x + 15.5 <= 355, 'Celondim center must stay west of the estuary') end
            for _, other in ipairs(map.quickslots) do
                assert(other == slot or math.abs(slot.posX - other.posX) >= 37
                    or math.abs(slot.posY - other.posY) >= 37)
            end
        end
        for _, scale in ipairs({1.25, 3, 1}) do
            resizeMap(scale)
            map:SetOpacityItems(0.65)
            for i = 1, 4 do
                local slot = assert(findSlot(map.quickslots, i))
                local border = slot.border
                assert(border.left - map.mapLabel.left == math.floor(slot.posX * scale))
                assert(border.top == math.floor(slot.posY * scale))
                assert(border.width == math.floor(31 * scale) and border.height == border.width)
                assert(slot.opacity == 0.65 and border.opacity == 0.65)
            end
        end
        milestones[1].hidden = true
        map:UpdateLayout()
        assert(not findSlot(map.quickslots, 1) and not findSlot(map.panelQuickslots, 1))
        milestones[1].hidden = false
    end
end

-- Only one skill can occupy a fixed frame. All others stay accessible.
for i = 1, #milestones do assign(i, 2) end
local inMap = 0
for i = 1, #milestones do
    local slot = findSlot(map.quickslots, i)
    if slot then
        inMap = inMap + 1
        for _, other in ipairs(map.quickslots) do
            assert(other == slot or math.abs(slot.posX - other.posX) >= 37
                or math.abs(slot.posY - other.posY) >= 37)
        end
    end
    assert(findSlot(map.panelQuickslots, i))
end
assert(inMap == 1)
""")

    def test_optional_tray_filter_only_omits_successful_map_placements(self):
        lua = map_environment()
        lua.execute("""
loadMode = 'callback'
MilestoneStore.Load()
openMap(false)
local original = {}
for i, slot in ipairs(map.panelQuickslots) do original[i] = slot:GetShortcut():GetData() end
assign(1, 2)
assign(2, 2)   -- same frame
assign(3, 177) -- indoor
assert(findSlot(map.quickslots, 1) and not findSlot(map.quickslots, 2))
for i, id in ipairs(original) do assert(map.panelQuickslots[i]:GetShortcut():GetData() == id) end

map.keepMappedMilestonesInTray = false
map:UpdateLayout()
assert(findSlot(map.quickslots, 1) and not findSlot(map.panelQuickslots, 1))
assert(#map.panelQuickslots == #original - 1)
assert(findSlot(map.panelQuickslots, 2) and findSlot(map.panelQuickslots, 3))
map:SwitchRegion(MapType.ROHAN)
assert(#map.panelQuickslots == #original and not findSlot(map.quickslots, 1))
for i, id in ipairs(original) do assert(map.panelQuickslots[i]:GetShortcut():GetData() == id) end
""")


if __name__ == "__main__":
    unittest.main()
