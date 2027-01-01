"""Shared Map View simulation for offline checks and artwork review."""

from pathlib import Path

from lotro_test_environment import create_environment, execute_source


ROOT = Path(__file__).resolve().parents[2]

MAP_FIXTURE = """
local base = Turbine.UI.Control.base
function base:GetSize() return self.width, self.height end
function base:SetHeight(height) self.height = height end
function base:GetShortcut() return self.shortcut end
function base:AttachEdges(left, top, right, bottom)
    local edge = Turbine.UI.EdgeAttachmentType
    assert(left == edge.Same and top == edge.Same and right == edge.Opposite and bottom == edge.Opposite)
end
function base:SetBackground(value) self.background = value end
Turbine.UI.FontStyle = {Outline = 1}
Turbine.UI.BlendMode = {Overlay = 1, None = 2}

TravelInfo = TravelDictionary()
TravelInfo:SetSkillLabels()
local function enable(definition)
    local shortcut = shortcutFor(definition, true)
    shortcut.IsEnabled = function(self) return not self.hidden end
    return shortcut
end
for _, dictionary in ipairs({TravelInfo.hunter, TravelInfo.warden,
    TravelInfo.mariner, TravelInfo.rep, TravelInfo.racials}) do
    for _, skill in ipairs(dictionary.skills) do enable(skill) end
end
NavPanelShortcuts = {}
milestones = {}
for _, skill in ipairs(TravelInfo.gen.skills) do
    if skill.map and skill.map[1][1] == MapType.NONE then
        local shortcut = enable(skill)
        table.insert(NavPanelShortcuts, shortcut)
        if skill.milestoneSlot then milestones[skill.milestoneSlot] = shortcut end
    end
end
TravelShortcuts = NavPanelShortcuts

function openMap(mini, savedRegion)
    local noop = function() end
    Settings.mode, Settings.mapViewRegion, Settings.mapViewScale = TabId.MAP, savedRegion or MapType.ERIADOR, 1
    Settings.hideOnTravel = 1
    options = {Panel = {ReloadLabels = noop}}
    travel = {
        MainPanel = {selectedPage = TabId.MAP}, dirty = true,
        wPadding = 0, hPadding = 0, isMinWindow = mini,
        GetWidth = function(self) return self.MapTab and self.MapTab:GetWidth() or 1024 end,
        GetOpacity = function() return 0.8 end,
        SetVisible = function(self, value) self.visible = value end,
        ListTab = {ReloadLabels = noop}, PullTab = {pulldown = {ReloadLabels = noop}},
        ReloadLabels = TravelWindow.ReloadLabels,
    }
    map = TravelMapTab(travel)
    travel.MapTab, map.tabId = map, TabId.MAP
    resizeMap(1)
    map:UpdateLayout()
end

function resizeMap(scale)
    map:SetSize(1024 * scale + map.navOffsetX + map.navOffsetW, 768 * scale + map.navPanelHeight)
end

function findSlot(slots, slotNumber)
    for _, slot in ipairs(slots) do
        if slot:GetShortcut():GetData() == milestones[slotNumber]:GetData() then return slot end
    end
end

function assign(slotNumber, destination)
    local id = milestones[slotNumber]:GetData()
    assert(MilestoneTracking.Assign(id, destination, MilestoneTracking.Version(id)))
end
"""


def map_environment(disk=None):
    lua = create_environment(ROOT, disk)
    execute_source(lua, ROOT, "src/TravelMapTab.lua")
    lua.execute(MAP_FIXTURE)
    return lua
