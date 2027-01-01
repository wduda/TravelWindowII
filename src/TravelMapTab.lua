import "Turbine.Gameplay"
import "Turbine.UI"
import "Turbine.UI.Lotro"
import "TravelWindowII.src.extensions"
import "TravelWindowII.src.utils.BitOps"

-- Regional artwork, travel quickslots and the navigation tray.
TravelMapTab = class(Turbine.UI.Control)

local MAP_CONNECTOR_HOVER_ASSET = 0x410081a2 -- MoorMap map-connector hover art
local MAP_CONNECTOR_BLANK_ASSET = "TravelWindowII/src/resources/MapConnector_blank.tga"
local MAP_CONNECTOR_SIZE = 63
local MAP_SHORTCUT_BORDER_WIDTH = 1
local MAP_SHORTCUT_NATIVE_INSET = 3
local MAP_SHORTCUT_SIZE = 32
local MAP_FRAME_SIZE = MAP_SHORTCUT_SIZE + 2 * MAP_SHORTCUT_BORDER_WIDTH
local MAP_VISIBLE_SIZE = MAP_FRAME_SIZE - MAP_SHORTCUT_NATIVE_INSET
local MAP_SHORTCUT_LEARNED_BORDER_COLOR = Turbine.UI.Color(1, 0x60 / 255, 0xC4 / 255, 0x76 / 255)
local MAP_SHORTCUT_UNLEARNED_BORDER_COLOR = Turbine.UI.Color(1, 0xD9 / 255, 0, 0)

-- Hotspot data is intentionally incremental. Add entries as coordinates are
-- provided by the developer during in-game calibration.
local REGION_HOTSPOTS = {
    [MapType.ERIADOR] = {
        {
            toRegion = MapType.RHOVANION,
            x = 945,
            y = 300,
            w = 50,
            h = 195,
            cx = 965,
            cy = 420,
        },
        {
            toRegion = MapType.ROHAN,
            x = 860,
            y = 650,
            w = 130,
            h = 95,
            cx = 960,
            cy = 710,
        },
    },
    [MapType.RHOVANION] = {
        {
            toRegion = MapType.ERIADOR,
            x = 30,
            y = 30,
            w = 75,
            h = 445,
            cx = 65,
            cy = 340,
        },
        {
            toRegion = MapType.ROHAN,
            x = 275,
            y = 688,
            w = 235,
            h = 70,
            cx = 310,
            cy = 720,
        },
    },
    [MapType.ROHAN] = {
        {
            toRegion = MapType.ERIADOR,
            x = 30,
            y = 30,
            w = 75,
            h = 470,
            cx = 70,
            cy = 240,
        },
        {
            toRegion = MapType.RHOVANION,
            x = 425,
            y = 15,
            w = 565,
            h = 64,
            cx = 565,
            cy = 45,
        },
        {
            toRegion = MapType.GONDOR,
            x = 510,
            y = 680,
            w = 180,
            h = 70,
            cx = 630,
            cy = 705,
        },
        {
            toRegion = MapType.MORDOR,
            x = 830,
            y = 510,
            w = 160,
            h = 120,
            cx = 952,
            cy = 598,
        },
    },
    [MapType.GONDOR] = {
        {
            toRegion = MapType.ROHAN,
            x = 300,
            y = 15,
            w = 270,
            h = 110,
            cx = 460,
            cy = 80,
        },
        {
            toRegion = MapType.MORDOR,
            x = 899,
            y = 305,
            w = 95,
            h = 70,
            cx = 946,
            cy = 362,
        },
        {
            toRegion = MapType.HARADWAITH,
            x = 540,
            y = 680,
            w = 450,
            h = 70,
            cx = 790,
            cy = 710,
        },
    },
    [MapType.MORDOR] = {
        {
            toRegion = MapType.ROHAN,
            x = 38,
            y = 44,
            w = 94,
            h = 55,
            cx = 83,
            cy = 70,
        },
        {
            toRegion = MapType.RHOVANION,
            x = 317,
            y = 30,
            w = 117,
            h = 57,
            cx = 375,
            cy = 56,
        },
        {
            toRegion = MapType.GONDOR,
            x = 32,
            y = 264,
            w = 101,
            h = 51,
            cx = 81,
            cy = 287,
        },
        {
            toRegion = MapType.HARADWAITH,
            x = 90,
            y = 678,
            w = 640,
            h = 78,
            cx = 550,
            cy = 727,
        },
    },
    [MapType.HARADWAITH] = {
        {
            toRegion = MapType.GONDOR,
            x = 400,
            y = 15,
            w = 380,
            h = 75,
            cx = 595,
            cy = 55,
        },
        {
            toRegion = MapType.MORDOR,
            x = 815,
            y = 15,
            w = 175,
            h = 75,
            cx = 887,
            cy = 66,
        },
    },
}

local REGION_ARTWORK = {
    [MapType.ERIADOR] = {image = 0x41008138, label = "eriadorMapName"},
    [MapType.RHOVANION] = {image = 0x411C2DE4, label = "rhovanionMapName"},
    [MapType.ROHAN] = {image = 0x411C2DE5, label = "rohanMapName"},
    [MapType.GONDOR] = {image = 0x41154336, label = "gondorMapName"},
    [MapType.MORDOR] = {image = 0x411A4333, label = "mordorMapName"},
    [MapType.HARADWAITH] = {image = 0x4124BCD0, label = "haradwaithMapName"},
    [MapType.CREEPS] = {image = 0x41008133},
}

function TravelMapTab:Constructor(toplevel)
    Turbine.UI.Control.Constructor(self)

    -- need top level window in order to close it
    self.parent = toplevel

    -- Map configuration
    local isMinWindow = self.parent.isMinWindow
    local buttonHeight = 25
    self.mapWidth = 1024
    self.mapHeight = 768
    -- Set to false to omit milestones from the tray while shown on this map.
    self.keepMappedMilestonesInTray = true
    self.colWidth = MAP_SHORTCUT_SIZE
    self.navPanelHeight = buttonHeight + self.colWidth + 10
    self.navOffsetX = (not isMinWindow) and 10 or 0
    self.navOffsetW = (not isMinWindow) and 20 or 0
    self.totalWidth = 0
    self.quickslots = {}
    self.panelQuickslots = {}  -- For milestone/housing skills in nav panel
    self.regionHotspots = {}
    self.regionHotspotOverlays = {}
    self.debugCoordLabel = nil

    -- Set initial region (will be loaded from settings)
    if PlayerAlignment == Turbine.Gameplay.Alignment.MonsterPlayer then
        self.currentRegion = MapType.CREEPS
        self.regions = {MapType.CREEPS}
        self.navPanelHeight = 0
    else
        self.currentRegion = Settings.mapViewRegion
        if not REGION_ARTWORK[self.currentRegion] or self.currentRegion == MapType.CREEPS then
            self.currentRegion = MapType.ERIADOR
        end
        self.regions = {
            MapType.ERIADOR,
            MapType.RHOVANION,
            MapType.ROHAN,
            MapType.GONDOR,
            MapType.MORDOR,
            MapType.HARADWAITH,
        }
    end

    -- Show the menu when right clicked
    self.MouseClick = function(_, args)
        if args.Button == Turbine.UI.MouseButton.Right then
            Menu:ShowMenu()
        end
    end

    -- Create the map display label (full size, no scrolling)
    self.mapLabel = Turbine.UI.Label()
    self.mapLabel:SetParent(self)
    self.mapLabel:SetPosition(self.navOffsetX, 0)
    self.mapLabel:SetVisible(true)
    self.mapLabel:SetMouseVisible(true)
    self.mapLabel.MouseClick = self.MouseClick
    self.mapLabel.MouseMove = function(_, args)
        self:UpdateDebugMouseCoordinates(args)
    end
    self.mapLabel.MouseLeave = function()
        self:HideDebugMouseCoordinates()
    end
    self:UpdateMapSize(self:GetInternalPixelSize(self:GetMinPixelSize()))

    if self.navPanelHeight > 0 then
        -- Create navigation panel below the map
        self.navPanel = Turbine.UI.Control()
        self.navPanel:SetParent(self)
        self.navPanel:SetBackColor(Turbine.UI.Color(1, 0, 0, 0))
        self.navPanel:SetZOrder(99)
        self.navPanel.MouseClick = self.MouseClick

        -- logic for reordering shortcuts in the navigation panel
        self.DragDrop = function(_, args)
            if BlockUIChange(self) then return end

            local shortcut = args.DragDropInfo:GetShortcut()
            if shortcut == nil then return end
            local srcSkill = GetTravelSkill(shortcut:GetData())
            if srcSkill == nil then return end
            local x, y = self.navPanel:GetMousePosition()
            if y < self.startQsY or y >= self.startQsY + self.colWidth then return end
            local column = math.floor((x - self.startQsX) / self.colWidth) + 1
            local quickslot = self.panelQuickslots[column]
            if quickslot == nil then return end
            shortcut = quickslot:GetShortcut()
            if shortcut == nil then return end
            local dstSkill = GetTravelSkill(shortcut:GetData())
            if dstSkill == nil then return end

            local srcIndex = srcSkill.shortcut.MapIndex
            local dstIndex = dstSkill.shortcut.MapIndex
            if srcIndex == nil or dstIndex == nil then return end
            if srcIndex == dstIndex then return end
            if srcIndex > dstIndex then
                while dstIndex - 1 >= 1 do
                    if NavPanelShortcuts[dstIndex - 1].found then
                        break
                    end
                    dstIndex = dstIndex - 1
                end
                while srcIndex > dstIndex do
                    SwapNavPanelSkill(srcIndex, srcIndex - 1)
                    srcIndex = srcIndex - 1
                end
            end

            if srcIndex < dstIndex then
                local maxIndex = #NavPanelShortcuts
                while dstIndex + 1 <= maxIndex do
                    if NavPanelShortcuts[dstIndex + 1].found then
                        break
                    end
                    dstIndex = dstIndex + 1
                end

                while srcIndex < dstIndex do
                    SwapNavPanelSkill(srcIndex, srcIndex + 1)
                    srcIndex = srcIndex + 1
                end
            end
            self.parent:UpdateSettings()
        end

        -- Create region buttons for direct access
        self.regionButtons = {}

        for i, region in ipairs(self.regions) do
            local button = Turbine.UI.Lotro.Button()
            button:SetParent(self.navPanel)
            button:SetHeight(buttonHeight)
            button:SetText(self:GetRegionDisplayName(region))
            button.region = region
            button.Click = function()
                self:SwitchRegion(region)
            end
            self.regionButtons[i] = button
        end
        self:UpdateNavPanelLayout(self:GetInternalPixelSize(self:GetMinPixelSize()))
    end

    self.SizeChanged = function(_, _)
        if self.tabId ~= self.parent.MainPanel.selectedPage then return end
        for i = 1, #self.quickslots do
            local qs = self.quickslots[i]
            self:UpdateMapQuickslot(qs)
        end
    end
    -- Load the initial map
    self:LoadMap()
end

-- Switch to a specific region
function TravelMapTab:SwitchRegion(newRegion)
    if self.currentRegion == newRegion then
        return  -- Already on this region
    end

    self.currentRegion = newRegion
    Settings.mapViewRegion = self.currentRegion

    self:LoadMap()
    self:UpdateLayout()
end

-- Load the map background for current region
function TravelMapTab:LoadMap()
    self.mapLabel:SetBackground(REGION_ARTWORK[self.currentRegion].image)
    self.mapLabel:SetStretchMode(1)
    self.mapLabel:AttachEdges(TravelWindowII.src.utils.GetStandardEdges())
    if self.tabId ~= nil then
        self:RebuildRegionHotspots()
    end
    self:UpdateDebugLabelVisibility()

    -- disable current region button
    if self.navPanelHeight ~= 0 then
        for _, btn in ipairs(self.regionButtons) do
            btn:SetEnabled(btn.region ~= self.currentRegion)
        end
    end
end

function TravelMapTab:GetRegionDisplayName(region)
    local key = REGION_ARTWORK[region] and REGION_ARTWORK[region].label
    if key ~= nil and LC[key] ~= nil then
        return LC[key]
    end
    return tostring(region)
end

function TravelMapTab:EnsureDebugCoordLabel()
    if self.debugCoordLabel ~= nil then
        return
    end

    local label = Turbine.UI.Label()
    label:SetParent(self.mapLabel)
    label:SetMouseVisible(false)
    label:SetPosition(8, 8)
    label:SetSize(360, 24)
    label:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
    label:SetFont(Turbine.UI.Lotro.Font.Verdana14)
    label:SetOutlineColor(Turbine.UI.Color(0, 0, 0))
    label:SetFontStyle(Turbine.UI.FontStyle.Outline)
    label:SetForeColor(Turbine.UI.Color(1, 1, 0.85, 0.25))
    label:SetBackColor(Turbine.UI.Color(0.55, 0, 0, 0))
    label:SetVisible(false)
    label:SetZOrder(210)
    self.debugCoordLabel = label
end

function TravelMapTab:UpdateDebugLabelVisibility()
    if not TravelDebugEnabled and not self.debugCoordLabel then return end
    self:EnsureDebugCoordLabel()
    self.debugCoordLabel:SetVisible(TravelDebugEnabled == true)
    if TravelDebugEnabled ~= true then
        self.debugCoordLabel:SetText("")
    end
end

function TravelMapTab:UpdateDebugMouseCoordinates(args)
    if TravelDebugEnabled ~= true then
        return
    end

    self:EnsureDebugCoordLabel()
    local mapW = self.mapLabel:GetWidth()
    local mapH = self.mapLabel:GetHeight()
    if mapW <= 0 or mapH <= 0 then
        return
    end

    local mapX = math.floor(args.X * self.mapWidth / mapW)
    local mapY = math.floor(args.Y * self.mapHeight / mapH)
    if mapX < 0 then mapX = 0 end
    if mapY < 0 then mapY = 0 end
    if mapX > self.mapWidth then mapX = self.mapWidth end
    if mapY > self.mapHeight then mapY = self.mapHeight end
    local regionName = self:GetRegionDisplayName(self.currentRegion)
    self.debugCoordLabel:SetText(string.format(LC.mapCoordinates, regionName, mapX, mapY))
    self.debugCoordLabel:SetVisible(true)
end

function TravelMapTab:HideDebugMouseCoordinates()
    if self.debugCoordLabel ~= nil and TravelDebugEnabled == true then
        local regionName = self:GetRegionDisplayName(self.currentRegion)
        self.debugCoordLabel:SetText(string.format("[%s]", regionName))
    end
end

function TravelMapTab:ClearRegionHotspots()
    for i = 1, #self.regionHotspotOverlays do
        local overlay = self.regionHotspotOverlays[i]
        overlay:SetVisible(false)
        overlay:SetParent(nil)
    end

    for i = 1, #self.regionHotspots do
        local hotspot = self.regionHotspots[i]
        hotspot:SetVisible(false)
        hotspot:SetParent(nil)
    end

    self.regionHotspotOverlays = {}
    self.regionHotspots = {}
end

function TravelMapTab:ShowQuickslotMenu(travelShortcut)
    if travelShortcut ~= nil then
        Menu:AddRemoveQsOption(travelShortcut)
    end
    Menu:ShowMenu()
end

function TravelMapTab:ToggleHotspotOverlay(index, visible)
    local overlay = self.regionHotspotOverlays[index]
    if overlay ~= nil then
        if visible then
            overlay:SetBackground(MAP_CONNECTOR_HOVER_ASSET)
        else
            overlay:SetBackground(MAP_CONNECTOR_BLANK_ASSET)
        end
    end
end

function TravelMapTab:CreateRegionHotspotsForCurrentMap()
    if self.currentRegion == MapType.CREEPS then
        return
    end

    local definitions = REGION_HOTSPOTS[self.currentRegion]
    if definitions == nil then
        return
    end

    for _, definition in ipairs(definitions) do
        if definition.toRegion ~= nil and definition.x ~= nil and definition.y ~= nil and
            definition.w ~= nil and definition.h ~= nil and
            definition.cx ~= nil and definition.cy ~= nil then
            local overlay = Turbine.UI.Control()
            overlay:SetParent(self.mapLabel)
            overlay:SetSize(MAP_CONNECTOR_SIZE, MAP_CONNECTOR_SIZE)
            overlay:SetPosition(
                math.floor(definition.cx - (MAP_CONNECTOR_SIZE / 2)),
                math.floor(definition.cy - (MAP_CONNECTOR_SIZE / 2))
            )
            overlay:SetOpacity(1)
            overlay:SetBackground(MAP_CONNECTOR_BLANK_ASSET)
            overlay:SetBackColor(Turbine.UI.Color(0, 0, 0, 0))
            overlay:SetBackColorBlendMode(Turbine.UI.BlendMode.None)
            overlay:SetBlendMode(Turbine.UI.BlendMode.Overlay)
            overlay:SetMouseVisible(false)
            overlay:SetZOrder(97)
            overlay:SetVisible(true)
            table.insert(self.regionHotspotOverlays, overlay)

            local index = #self.regionHotspotOverlays
            local hotspot = Turbine.UI.Label()
            hotspot:SetParent(self.mapLabel)
            hotspot:SetPosition(definition.x, definition.y)
            hotspot:SetSize(definition.w, definition.h)
            hotspot:SetText("")
            hotspot:SetMouseVisible(true)
            hotspot:SetZOrder(90)
            hotspot:SetVisible(true)
            hotspot.MouseEnter = function()
                self:ToggleHotspotOverlay(index, true)
            end
            hotspot.MouseLeave = function()
                self:ToggleHotspotOverlay(index, false)
            end
            hotspot.MouseClick = function(_, args)
                if args.Button == Turbine.UI.MouseButton.Right then
                    Menu:ShowMenu()
                    return
                end

                if args.Button == Turbine.UI.MouseButton.Left then
                    self:SwitchRegion(definition.toRegion)
                end
            end
            table.insert(self.regionHotspots, hotspot)
        end
    end
end

function TravelMapTab:RebuildRegionHotspots()
    self:ClearRegionHotspots()
    self:CreateRegionHotspotsForCurrentMap()
end

function TravelMapTab:GetMapShortcutBorderColor(isLearned)
    if isLearned then
        return MAP_SHORTCUT_LEARNED_BORDER_COLOR
    end
    return MAP_SHORTCUT_UNLEARNED_BORDER_COLOR
end

function TravelMapTab:ShouldShowMapShortcutBorder(isLearned)
    if isLearned then
        return Settings.showLearnedMapBorders == 1
    end
    return Settings.showUnlearnedMapBorders == 1
end

function TravelMapTab:UpdateMapQuickslot(qs)
    local scale = self:GetMapScale()
    local scaledFrameSize = math.floor(MAP_VISIBLE_SIZE * scale)
    -- Only artwork coordinates scale. The Classic margin stays fixed.
    local x = self.navOffsetX + math.floor(qs.posX * scale)
    local y = math.floor(qs.posY * scale)

    qs.border:SetPosition(x, y)
    qs.border:SetStretchMode(nil)
    qs.border:SetSize(MAP_FRAME_SIZE, MAP_FRAME_SIZE)
    qs.border:SetStretchMode(1)
    qs.border:SetSize(scaledFrameSize, scaledFrameSize)
    qs.border:SetOpacity(self.parent:GetOpacity())
end

function TravelMapTab:GetInternalPixelSize(width, height)
    width = width - self.parent.wPadding
    height = height - self.parent.hPadding
    return width, height
end

function TravelMapTab:UpdateMapSize(width, height)
    local mapW = width - self.navOffsetX - self.navOffsetW
    local mapH = height - self.navPanelHeight
    self.mapLabel:SetStretchMode(nil)
    self.mapLabel:SetSize(self.mapWidth, self.mapHeight)
    self.mapLabel:SetStretchMode(1)
    self.mapLabel:AttachEdges(TravelWindowII.src.utils.GetStandardEdges())
    self.mapLabel:SetSize(mapW, mapH)

    -- The constructor runs before the tab is mounted. Refresh the hotspot hitboxes
    -- after the mounted map's stretch mode and size have been set.
    if self.tabId ~= nil then
        self:RebuildRegionHotspots()
    end
end

function TravelMapTab:UpdateNavPanelLayout(width, height)
    if self.navPanelHeight == 0 then
        return
    end

    local navPanelH = height - self.navPanelHeight
    local panelWidth = width - self.navOffsetX - self.navOffsetW
    self.navPanel:SetPosition(self.navOffsetX, navPanelH)
    self.navPanel:SetSize(panelWidth, self.navPanelHeight)

    local buttonCount = #self.regionButtons
    local spacing = 5
    local totalSpacing = spacing * (buttonCount - 1)
    local rowWidth = math.min(panelWidth, self.mapWidth)
    local buttonWidth = math.max(1, math.floor((rowWidth - totalSpacing) / buttonCount))
    local totalWidth = buttonWidth * buttonCount + totalSpacing
    local startX = math.floor((panelWidth - totalWidth) / 2)
    for i, btn in ipairs(self.regionButtons) do
        local posX = startX + (i - 1) * (buttonWidth + spacing)
        btn:SetWidth(buttonWidth)
        btn:SetPosition(posX, 7)
    end

    self.startQsX = (panelWidth - self.totalWidth) / 2
    for i = 1, #self.panelQuickslots do
        local qs = self.panelQuickslots[i]
        local posX = self.startQsX + ((i - 1) * self.colWidth)
        qs:SetPosition(posX, self.startQsY)
        qs:SetStretchMode(1)
        qs:AttachEdges(TravelWindowII.src.utils.GetStandardEdges())
        qs:SetSize(self.colWidth, self.colWidth)
    end
end

-- Add shortcuts to the map
function TravelMapTab:UpdateLayout()
    if self.tabId ~= self.parent.MainPanel.selectedPage then
        return
    end

    -- Clear existing shortcuts
    self:ClearItems()

    -- Add shortcuts based on current region
    if self.currentRegion == MapType.CREEPS then
        self:AddCreepShortcuts()
    else
        local classSkills = TravelInfo:GetClassSkills()
        if classSkills then self:AddLocations(classSkills.skills) end
        self:AddLocations(TravelInfo.rep.skills)
        local racial = TravelInfo.racial
        if racial and racial.shortcut and racial.shortcut.found then
            self:AddSkillLocations(racial)
        end
    end

    if self.navPanel then
        -- A newly mounted tab may already have the requested size.
        if #self.regionHotspots == 0 then self:RebuildRegionHotspots() end
        local traySkills = {}
        for _, shortcut in ipairs(NavPanelShortcuts) do
            if shortcut.found and shortcut:IsEnabled() then
                local onMap = self:TryAddMilestoneLocation(shortcut)
                if self.keepMappedMilestonesInTray or not onMap then
                    table.insert(traySkills, shortcut.skill)
                end
            end
        end
        self:UpdatePanelQuickslots(traySkills)
    end

    self.parent.dirty = false
end

-- Clear all quickslots
function TravelMapTab:ClearItems()
    for _, slot in ipairs(self.quickslots) do
        slot:SetVisible(false)
        slot:SetParent(nil)
        slot.border:SetVisible(false)
        slot.border:SetParent(nil)
    end
    self.quickslots = {}
end

-- Add creep shortcuts
function TravelMapTab:AddCreepShortcuts()
    local sType = Turbine.UI.Lotro.ShortcutType.Skill
    local creep = TravelInfo.creep
    for i = 1, #creep.skills do
        local map = creep.skills[i].map
        local id = creep.skills[i].id
        if map and #map > 0 then
            self:AddSingleShortcut(map[1], Turbine.UI.Lotro.Shortcut(sType, id), creep.skills[i].shortcut)
        end
    end
end

function TravelMapTab:AddLocations(skills)
    for _, skill in ipairs(skills) do
        self:AddSkillLocations(skill)
    end
end

function TravelMapTab:AddSkillLocations(skill)
    if not skill.map or not skill.shortcut or not skill.shortcut:IsEnabled() then return end
    for _, location in ipairs(skill.map) do
        if location[1] == self.currentRegion and #location == 3 then
            local native = Turbine.UI.Lotro.Shortcut(Turbine.UI.Lotro.ShortcutType.Skill, skill.id)
            self:AddSingleShortcut(location, native, skill.shortcut)
        end
    end
end

-- The body, border and tray must attribute clicks to the same learned skill.
function TravelMapTab:CreateQuickslot(shortcut, travelShortcut)
    local qs = Turbine.UI.Lotro.Quickslot()
    -- A client can lack skills from a newer catalogue.
    if not pcall(Turbine.UI.Lotro.Quickslot.SetShortcut, qs, shortcut) then return nil end
    qs:SetOpacity(self.parent:GetOpacity())
    qs:SetMouseVisible(true)
    qs:SetUseOnRightClick(false)
    qs:SetAllowDrop(false)
    qs:SetZOrder(98)
    qs.MouseClick = function(_, args)
        if args.Button == Turbine.UI.MouseButton.Right then
            self:ShowQuickslotMenu(travelShortcut)
        elseif args.Button == Turbine.UI.MouseButton.Left then
            TrackMilestoneQuickslotClick(travelShortcut)
            if Settings.hideOnTravel == 1 then self.parent:SetVisible(false) end
        end
    end
    return qs
end

function TravelMapTab:AddSingleShortcut(location, shortcut, travelShortcut)
    local qs = self:CreateQuickslot(shortcut, travelShortcut)
    if not qs then return false end

    local isLearned = travelShortcut.found == true
    local border = Turbine.UI.Control()
    border:SetParent(self)
    border:SetZOrder(98)
    border:SetBackColor(Turbine.UI.Color(0, 0, 0 , 0))
    qs.posX = location[2]
    qs.posY = location[3]
    qs.border = border
    qs:SetParent(border)
    -- Align the native icon with the frame origin.
    qs:SetPosition(-MAP_SHORTCUT_NATIVE_INSET, -MAP_SHORTCUT_NATIVE_INSET)

    if self:ShouldShowMapShortcutBorder(isLearned) then
        local borderColor = self:GetMapShortcutBorderColor(isLearned)
        -- Align the outline with the native icon inside the full quickslot.
        local outlineSize = MAP_FRAME_SIZE - 2 * MAP_SHORTCUT_BORDER_WIDTH
        local edges = {
            {x = 0, y = 0, width = outlineSize, height = MAP_SHORTCUT_BORDER_WIDTH},
            {x = 0, y = outlineSize - MAP_SHORTCUT_BORDER_WIDTH, width = outlineSize, height = MAP_SHORTCUT_BORDER_WIDTH},
            {x = 0, y = 0, width = MAP_SHORTCUT_BORDER_WIDTH, height = outlineSize},
            {x = outlineSize - MAP_SHORTCUT_BORDER_WIDTH, y = 0, width = MAP_SHORTCUT_BORDER_WIDTH, height = outlineSize},
        }
        for _, edge in ipairs(edges) do
            local control = Turbine.UI.Control()
            control:SetParent(border)
            control:SetPosition(edge.x, edge.y)
            control:SetSize(edge.width, edge.height)
            control:SetBackColor(borderColor)
            control:SetMouseVisible(false)
            control:SetZOrder(99)
        end
    end

    -- Stretch the complete frame after its native-size quickslot and border edges are in place.
    border:AttachEdges(TravelWindowII.src.utils.GetStandardEdges())
    self:UpdateMapQuickslot(qs)
    border:SetVisible(true)
    qs:SetVisible(true)

    border.MouseClick = qs.MouseClick
    table.insert(self.quickslots, qs)
    return true
end

local function IntersectsSquare(x, y, size, left, top, width, height)
    return x < left + width and x + size > left and y < top + height and y + size > top
end

function TravelMapTab:IsMilestonePlacementFree(x, y)
    -- Reserve the whole frame and the native quickslot's leading inset.
    local inset = MAP_SHORTCUT_NATIVE_INSET
    local size = MAP_FRAME_SIZE + inset
    x, y = x - inset, y - inset
    if x < 0 or y < 0 or x + size > self.mapWidth or y + size > self.mapHeight then
        return false
    end
    for _, qs in ipairs(self.quickslots) do
        if IntersectsSquare(x, y, size, qs.posX - inset, qs.posY - inset, size, size) then
            return false
        end
    end
    for _, hotspot in ipairs(REGION_HOTSPOTS[self.currentRegion] or {}) do
        if IntersectsSquare(x, y, size, hotspot.x, hotspot.y, hotspot.w, hotspot.h) then
            return false
        end
    end
    return true
end

function TravelMapTab:TryAddMilestoneLocation(shortcut)
    if MilestoneTracking.GetSlot(shortcut) == nil then return false end
    local skillId = shortcut:GetData()
    local record = GetMilestoneCatalogueRecord(MilestoneTracking.DestinationId(skillId))
    if not record or record.indoors or not record.map then return false end

    -- The destination owns the artwork positions. Keep the learned skill on the quickslot.
    for _, location in ipairs(record.map) do
        if location[1] == self.currentRegion and self:IsMilestonePlacementFree(location[2], location[3]) then
            local native = Turbine.UI.Lotro.Shortcut(Turbine.UI.Lotro.ShortcutType.Skill, skillId)
            return self:AddSingleShortcut(location, native, shortcut)
        end
    end
    return false
end

-- Rebuild the tray only when the ordered list changes or settings are dirty.
function TravelMapTab:UpdatePanelQuickslots(skills)
    local previous = self.panelSkills
    local unchanged = not self.parent.dirty and previous ~= nil and #previous == #skills
    if unchanged then
        for i, skill in ipairs(skills) do
            if previous[i] ~= skill then
                unchanged = false
                break
            end
        end
    end
    if unchanged then return end

    -- Clear existing panel quickslots
    for i = 1, #self.panelQuickslots do
        self.panelQuickslots[i]:SetVisible(false)
        self.panelQuickslots[i]:SetParent(nil)
    end
    self.panelQuickslots = {}

    for _, skill in ipairs(skills) do
        local qs = self:CreateQuickslot(skill.shortcut, skill.shortcut)
        if qs then
            qs:SetParent(self.navPanel)
            qs:SetVisible(true)
            table.insert(self.panelQuickslots, qs)
        end
    end
    -- Retry a rejected native shortcut on the next layout.
    self.panelSkills = #self.panelQuickslots == #skills and skills or nil
    self.totalWidth = #self.panelQuickslots * self.colWidth
    self.startQsY = self.navPanelHeight - self.colWidth
    self:UpdateNavPanelLayout(self:GetSize())
end

function TravelMapTab:SetSize(width, height)
    if self.tabId ~= self.parent.MainPanel.selectedPage then
        return
    end

    Turbine.UI.Control.SetSize(self, width, height)
    self:UpdateMapSize(width, height)
    self:UpdateNavPanelLayout(width, height)
    self:UpdateDebugLabelVisibility()
    Settings.mapViewScale = self:GetMapScale()
end

function TravelMapTab:GetMapScale()
    local mapWidth = self:GetWidth() - self.navOffsetW - self.navOffsetX
    return mapWidth / self.mapWidth
end

function TravelMapTab:GetScaledPixelSize(scale)
    local width = math.floor(self.mapWidth * scale) + self.parent.wPadding + self.navOffsetW + self.navOffsetX
    local height = math.floor(self.mapHeight * scale) + self.parent.hPadding + self.navPanelHeight
    return width, height
end

function TravelMapTab:GetMinPixelSize()
    return self:GetScaledPixelSize(1)
end

function TravelMapTab:GetPixelSize()
    local scale = Settings.mapViewScale or 1
    return self:GetScaledPixelSize(scale)
end

function TravelMapTab:FitToPixels(sX, sY)
    local w = sX - self.parent.wPadding - self.navOffsetW - self.navOffsetX
    local h = sY - self.parent.hPadding - self.navPanelHeight
    local scaleW = w / self.mapWidth
    local scaleH = h / self.mapHeight
    if scaleW < scaleH then
        sY = self.mapHeight * scaleW + self.parent.hPadding + self.navPanelHeight
    else
        sX = self.mapWidth * scaleH + self.parent.wPadding + self.navOffsetW + self.navOffsetX
    end
    return sX, sY
end

function TravelMapTab:SetOpacityItems(value)
    self.mapLabel:SetOpacity(value)
    -- quickslots in stretch mode do not get updated opacity from
    -- the parent; update them here
    for _, slot in ipairs(self.quickslots) do
        slot:SetOpacity(value)
        slot.border:SetOpacity(value)
    end
    -- Also update panel quickslots
    for i = 1, #self.panelQuickslots do
        self.panelQuickslots[i]:SetOpacity(value)
    end
end
