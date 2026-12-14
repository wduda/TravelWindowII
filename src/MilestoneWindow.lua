-- The only location alias is on the player's explicit "Use my location" control.
local sequence = 0
local width, height = 444, 362
local left, right = 16, width - 16
local pagesize = 6

local function Widget(kind, parent, x, y, w, h, text)
    local control = kind()
    control:SetParent(parent)
    control:SetPosition(x, y)
    control:SetSize(w, h)
    if text then control:SetText(text) end
    return control
end

local function RowName(id)
    return MilestoneTracking.Label(id) or LC.milestoneNone
end

local function Slot(id)
    return string.format(LC.milestoneSlot, MilestoneTracking.GetSlotById(id))
end

local function Preview(id, before, after)
    return string.format(LC.milestoneReview, Slot(id), before, after)
end

local function Place(id)
    if not id or id == "0" then return LC.milestoneNone end
    return GetMilestoneCatalogueDestination(id) or string.format(LC.milestoneUnknown, id)
end

local function MatchesLearned(id)
    for _, sc in ipairs(MilestoneTracking.GetLearnedShortcuts()) do
        if tonumber(sc.skill.id) == tonumber(id) then return true end
    end
    return false
end

MilestoneWindow = class(Turbine.UI.Window)

function MilestoneWindow:Constructor()
    if Settings.useMinWindow == 1 then
        Turbine.UI.Window.Constructor(self)
        self:SetBackColor(Turbine.UI.Color(0.95, 0.06, 0.06, 0.06))
        local title = Widget(Turbine.UI.Label, self, left, 6, width - 32, 26, LC.milestoneTitle)
        title:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
        title.MouseDown = function(_, args)
            if args.Button == Turbine.UI.MouseButton.Left then
                self.dragX, self.dragY = self:GetMousePosition()
            end
        end
        title.MouseMove = function()
            if self.dragX then
                local x, y = Turbine.UI.Display.GetMousePosition()
                self:SetPosition(x - self.dragX, y - self.dragY)
            end
        end
        title.MouseUp = function() self.dragX = nil end
    else
        Turbine.UI.Lotro.Window.Constructor(self)
    end
    self:SetText(LC.milestoneTitle)
    self:SetSize(width, height)
    local w, h = Turbine.UI.Display.GetSize()
    local x = Settings.milestoneWindowX or -1
    local y = Settings.milestoneWindowY or -1
    self:SetPosition(math.max(0, math.min(w - width, x < 0 and w - width - 20 or x * w)),
        math.max(0, math.min(h - height, y < 0 and (h - height) / 2 or y * h)))
    self.PositionChanged = function()
        local px, py = self:GetPosition()
        Settings.milestoneWindowX, Settings.milestoneWindowY = px / w, py / h
    end
    self.VisibleChanged = function()
        if not self:IsVisible() and _G.milestoneManager == self then
            self.request = nil
            self:SetWantsUpdates(false)
            _G.milestoneManager = nil
        end
    end
    self:SetZOrder(1000)
    self:SetVisible(true)
end

function MilestoneWindow:Page(name)
    self.request = nil
    self:SetWantsUpdates(false)
    self.Update = nil
    if self.panel then
        self.panel:SetVisible(false)
        self.panel:SetParent(nil)
    end
    self.panel = Widget(Turbine.UI.Control, self, 0, 34, width, height - 34)
    self.page = name
end

function MilestoneWindow:Text(y, h, text)
    local label = Widget(Turbine.UI.Label, self.panel, left, y, right - left, h, text)
    label:SetMultiline(true)
    label:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
    return label
end

function MilestoneWindow:Button(x, y, w, text, action)
    local panel = self.panel
    local button = Widget(Turbine.UI.Lotro.Button, panel, x, y, w, 28, text)
    button.Click = function()
        if _G.milestoneManager == self and self.panel == panel then action() end
    end
    return button
end

function MilestoneWindow:CloseButton()
    self:Button(right - 100, 282, 100, LC.milestoneLater, function() self:SetVisible(false) end)
end

function MilestoneWindow:Review(text, accept, cancel, closeOnConfirm)
    self:Page("review")
    self:Text(0, 196, text)
    self:Button(left, 220, 184, LC.milestoneConfirm, function()
        if not accept() then
            self:Start(false, LC.milestoneStale)
        elseif closeOnConfirm then
            self:SetVisible(false)
        else
            self:Start(false)
        end
    end)
    self:Button(221, 220, 184, LC.milestoneCancel, cancel or function() self:Start(false) end)
    self:CloseButton()
end

function MilestoneWindow:StoreChanged()
    if self.page == "storage" or (self.page == "skills" and not self.request) then
        self:Start(self.binding)
    elseif self.page == "edit" and self.storeStatus ~= MilestoneStore.Status() then
        self:Edit(self.id)
    end
end

function MilestoneWindow:Start(binding, notice)
    self.binding = binding
    if not TravelInfo.gen then
        self:Page("empty")
        self:Text(0, 48, LC.milestoneNoSkills)
        self:CloseButton()
        return
    end
    if not MilestoneStore.Ready() then
        self:Page("storage")
        local status = MilestoneStore.Status()
        self:Text(8, 100, status == "invalid" and LC.milestoneInvalid or LC.milestoneLoading)
        if status == "loading" then
            self:Button(left, 176, 210, LC.milestoneInitialize, function()
                self:Review(LC.milestoneInitConfirm, MilestoneStore.Initialize)
            end)
        elseif status == "invalid" then
            self:Button(left, 176, 160, LC.milestoneRetry, function() MilestoneStore.Load() self:Start(binding) end)
        end
        self:CloseButton()
        return
    end
    local skills = MilestoneTracking.GetLearnedShortcuts()
    self:Page("skills")
    self:Text(0, 36, notice or (#skills == 0 and LC.milestoneNoSkills or binding and LC.milestoneChoose or LC.milestoneManage))
    self.instruction = self:Text(36, 52, LC.milestonePickerGuide)
    self.quickslots = {}
    self.selectionText = self:Text(132, 48, "")
    self.reviewSelection = self:Button(left, 184, 240, LC.milestoneReviewSelected, function() self:Edit(self.id) end)
    self.reviewSelection:SetVisible(false)
    for i, shortcut in ipairs(skills) do
        local x = left + (i - 1) * 36
        local quickslot = Widget(Turbine.UI.Lotro.Quickslot, self.panel, x, 92, 32, 32)
        quickslot:SetShortcut(shortcut)
        quickslot:SetUseOnRightClick(false)
        quickslot:SetAllowDrop(false)
        quickslot:SetZOrder(100)
        quickslot.MouseDown = function(_, args)
            if args.Button == Turbine.UI.MouseButton.Left then self:PickerPress(quickslot, shortcut) end
        end
        local function Released(_, args)
            if args and args.Button ~= Turbine.UI.MouseButton.Left then return end
            if self.request and self.request.quickslot == quickslot then
                self.request.released = Turbine.Engine.GetGameTime()
                self:SetWantsUpdates(true)
            end
        end
        quickslot.MouseUp = Released
        quickslot.MouseClick = Released
        quickslot.DragDrop = function()
            if self.request and self.request.quickslot == quickslot then
                self.request.cancelled = true
                Released()
            else
                quickslot:SetShortcut(shortcut)
            end
        end
        local number = Widget(Turbine.UI.Label, self.panel, x + 12, 110, 20, 16, tostring(shortcut.skill.milestoneSlot))
        number:SetFont(Turbine.UI.Lotro.Font.Verdana14)
        number:SetForeColor(Turbine.UI.Color(1, 1, 0.85, 0.25))
        number:SetBackColor(Turbine.UI.Color(0.8, 0, 0, 0))
        number:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
        number:SetMouseVisible(false)
        number:SetZOrder(101)
        table.insert(self.quickslots, quickslot)
    end
    self:NamesAction()
    self:HistoryButton()
    self:CloseButton()
end

function MilestoneWindow:PickerPress(quickslot, shortcut)
    if self ~= _G.milestoneManager or self.page ~= "skills" or not self:IsVisible() then return end
    local request = self.request
    if request and request.quickslot == quickslot then
        request.time, request.released, request.cancelled = Turbine.Engine.GetGameTime(), nil, nil
        request.selected = request.time
        return
    end
    if request then request.quickslot:SetShortcut(request.shortcut) end
    self.id, self.version = shortcut.skill.id, MilestoneTracking.Version(shortcut.skill.id)
    sequence = sequence + 1
    request = {token = tostring(sequence), id = self.id, quickslot = quickslot,
        shortcut = shortcut, selected = Turbine.Engine.GetGameTime()}
    self.request = request
    local locationToken = GLocale == Turbine.Language.German and ";pos" or ";loc"
    quickslot:SetShortcut(Turbine.UI.Lotro.Shortcut(Turbine.UI.Lotro.ShortcutType.Alias,
        "/trav milestone-location " .. request.token .. " " .. locationToken))
    self.selectionText:SetText(string.format(LC.milestonePickerSelected, Slot(self.id), RowName(self.id)))
    self.reviewSelection:SetVisible(true)
    self.Update = function()
        if self.request ~= request then return end
        local now = Turbine.Engine.GetGameTime()
        if now < request.selected or now - request.selected > 30 then request.cancelled = true end
        if request.cancelled and request.released and now - request.released >= 0.5 then
            quickslot:SetShortcut(shortcut)
            self.request = nil
            self:SetWantsUpdates(false)
            self.selectionText:SetText("")
            self.reviewSelection:SetVisible(false)
        end
    end
    self:SetWantsUpdates(true)
end

function MilestoneWindow:NamesAction()
    local status = MilestoneNames.Status()
    if status == "ready" then return end
    self:Button(left, 224, right - left, LC.milestoneNamesReview, function()
        self:Page("names")
        local text = status == "invalid" and LC.milestoneNamesInvalid or
            status == "loading" and LC.milestoneNamesPending or LC.milestoneNamesUnsaved
        self:Text(0, 160, text)
        if status == "loading" then
            self:Button(left, 184, 260, LC.milestoneNamesInitialize, function()
                self:Review(LC.milestoneNamesInitConfirm, MilestoneNames.Initialize)
            end)
        end
        self:Button(right - 100, 224, 100, LC.milestoneRetry, function()
            if status == "unsaved" then MilestoneNames.Save() else MilestoneNames.Load() end
            self:Start(self.binding)
        end)
        self:CloseButton()
    end)
end

function MilestoneWindow:HistoryButton()
    local edit, version = MilestoneTracking.Latest()
    if edit then
        self:Button(left, 282, 196, LC.milestoneUndo, function()
            local lines = {}
            for k in pairs(edit) do
                table.insert(lines, Preview(k, RowName(k), MilestoneTracking.BeforeLabel(edit, k) or LC.milestoneNone))
            end
            self:Review(table.concat(lines, "\n\n"), function() return MilestoneTracking.Undo(version) end)
        end)
    end
end

function MilestoneWindow:Edit(id)
    self:Page("edit")
    self.id, self.version = id, MilestoneTracking.Version(id)
    self:Text(0, 48, Slot(id) .. " · " .. RowName(id))
    self.storeStatus = MilestoneStore.Status()
    local unsaved = self.storeStatus == "unsaved"
    self:Text(48, 60, unsaved and LC.milestoneUnsaved or LC.milestoneGuide)
    if unsaved then
        self:Button(286, 88, 132, LC.milestoneRetry, function()
            MilestoneStore.Save()
            self:Edit(id)
        end)
    end
    sequence = sequence + 1
    local token = tostring(sequence)
    local request = {token = token, id = id}
    self.request = request
    local overlay = Widget(Turbine.UI.Lotro.Button, self.panel, left, 122, 195, 30, LC.milestoneCapture)
    overlay:SetMouseVisible(false)
    local capture = Widget(Turbine.UI.Lotro.Quickslot, self.panel, left, 122, 195, 30)
    local locationToken = GLocale == Turbine.Language.German and ";pos" or ";loc"
    capture:SetShortcut(Turbine.UI.Lotro.Shortcut(Turbine.UI.Lotro.ShortcutType.Alias,
        "/trav milestone-location " .. token .. " " .. locationToken))
    capture:SetOpacity(0)
    capture:SetUseOnRightClick(false)
    capture:SetAllowDrop(false)
    capture:SetZOrder(100)
    capture.MouseDown = function(_, args)
        if args.Button == Turbine.UI.MouseButton.Left and self.request == request then
            request.time = Turbine.Engine.GetGameTime()
        end
    end
    self:Button(221, 122, 194, LC.milestoneSearch, function() self:Search("") end)
    if MilestoneTracking.Label(id) then
        self:Button(left, 164, 195, LC.milestoneForget, function() self:ConfirmDestination(nil) end)
        local latest = MilestoneTracking.Latest()
        local k = tostring(tonumber(id))
        if MilestoneTracking.DestinationId(id) and #MilestoneTracking.GetLearnedShortcuts() > 1 then
            self:Button(221, 164, 194, LC.milestoneSwap, function() self:ChooseOther(false) end)
            if latest and next(latest) == k and not next(latest, k) then
                self:Button(221, 199, 194, LC.milestoneRepair, function() self:ChooseOther(true) end)
            end
        end
    end
    if #MilestoneTracking.GetLearnedShortcuts() > 1 then
        self:Button(left, 238, 156, LC.milestoneBack, function() self:Start(false) end)
    end
    self:HistoryButton()
    self:CloseButton()
end

function MilestoneWindow:ConfirmDestination(destination, caption)
    local id, version = self.id, self.version
    self:Review(Preview(id, RowName(id), caption or Place(destination)), function()
        return MatchesLearned(id) and MilestoneTracking.Assign(id, destination, version)
    end, function() self:Edit(id) end, self.binding)
end

function MilestoneWindow:ChooseOther(move)
    local from = self.id
    local latest, version = MilestoneTracking.Latest()
    self:Page("other")
    self:Text(0, 42, LC.milestoneTarget)
    local i = 0
    for _, sc in ipairs(MilestoneTracking.GetLearnedShortcuts()) do
        local to = sc.skill.id
        if to ~= from and (MilestoneTracking.DestinationId(to) or not MilestoneTracking.Label(to)) then
            self:Button(left + i % 2 * 206, 46 + math.floor(i / 2) * 32, 202, Slot(to), function()
                local restored = move and latest[tostring(tonumber(from))].before or MilestoneTracking.DestinationId(to)
                self:Review(Preview(from, RowName(from), Place(restored)) .. "\n\n" ..
                    Preview(to, RowName(to), RowName(from)), function()
                    return MatchesLearned(from) and MatchesLearned(to) and MilestoneTracking.Repair(from, to, move, version)
                end)
            end)
            i = i + 1
        end
    end
    self:CloseButton()
end

function MilestoneWindow:Search(query, notice)
    self:Page("search")
    self:Text(0, 45, notice or LC.milestoneSearchHint)
    local input = Widget(Turbine.UI.Lotro.TextBox, self.panel, left, 49, right - left, 26, query)
    input:SetMultiline(false)
    local choices, offset = {}, 1
    local buttons = {}
    local function Draw()
        for i = 1, pagesize do
            local entry = choices[offset + i - 1]
            buttons[i]:SetVisible(entry ~= nil)
            if entry then buttons[i]:SetText(entry.caption) end
        end
    end
    for i = 1, pagesize do
        buttons[i] = self:Button(left, 82 + (i - 1) * 27, right - left, "", function()
            local entry = choices[offset + i - 1]
            if entry then self:ConfirmDestination(entry.id, entry.caption) end
        end)
    end
    local info = self:Text(82, 44, LC.milestoneEmpty)
    local prev = self:Button(left, 252, 126, LC.milestonePrevious, function() offset = math.max(1, offset - pagesize) Draw() end)
    local forward = self:Button(150, 252, 126, LC.milestoneNext, function()
        if offset + pagesize <= #choices then offset = offset + pagesize Draw() end
    end)
    input.TextChanged = function()
        local filter = input:GetText():lower()
        choices, offset = {}, 1
        for _, record in ipairs(MilestoneData.records) do
            local caption = MilestoneCatalogueCaption(record)
            if caption:lower():find(filter, 1, true) then table.insert(choices, {id = record.id, caption = caption}) end
        end
        table.sort(choices, function(a, b) return a.caption < b.caption end)
        info:SetVisible(#choices == 0)
        prev:SetVisible(#choices > pagesize)
        forward:SetVisible(#choices > pagesize)
        Draw()
    end
    input.TextChanged()
    self:Button(286, 252, 130, LC.milestoneBack, function() self:Edit(self.id) end)
    self:CloseButton()
end

function MilestoneWindow:Location(arguments)
    local token, raw = arguments:match("^milestone%-location%s+(%d+)%s+(.+)$")
    local request = self.request
    if not request or request.cancelled or request.token ~= token or not request.time then return end
    local age = Turbine.Engine.GetGameTime() - request.time
    self.request = nil
    -- Release this quickslot on a later UI update, after native Alias dispatch.
    self.Update = function()
        self:SetWantsUpdates(false)
        self.Update = nil
        if self ~= _G.milestoneManager or not self:IsVisible() then return end
        if age < 0 or age > 30 or not MatchesLearned(request.id) or
            self.version ~= MilestoneTracking.Version(request.id) then self:Start(false, LC.milestoneStale) return end
        local candidate = IdentifyMilestoneLocation(raw)
        if candidate then
            self:ConfirmDestination(candidate.id, MilestoneCatalogueCaption(candidate))
        else
            self:Search("", LC.milestoneNoMatch)
        end
    end
    self:SetWantsUpdates(true)
end

function OpenMilestoneManager(binding)
    if _G.milestoneManager == nil then _G.milestoneManager = TravelWindowII.src.MilestoneWindow() end
    _G.milestoneManager:Start(binding)
end
