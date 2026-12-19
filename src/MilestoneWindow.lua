local sequence = 0
local width, height = 444, 362
local left, right = 16, width - 16
local pagesize = 6
local rowHeight = 36
local rawLocationTimeout = 2
local rowBackground = Turbine.UI.Color(1, 0.09, 0.09, 0.09)
local rowHover = Turbine.UI.Color(1, 0.16, 0.16, 0.16)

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

function MilestoneWindow:Page(name, pageHeight)
    self.request = nil
    self:SetWantsUpdates(false)
    self.Update = nil
    if self.panel then
        self.panel:SetVisible(false)
        self.panel:SetParent(nil)
    end
    pageHeight = pageHeight or height
    self:SetSize(width, pageHeight)
    local x, y = self:GetPosition()
    local maxY = math.max(0, Turbine.UI.Display.GetHeight() - pageHeight)
    if y > maxY then self:SetPosition(x, maxY) end
    self.panel = Widget(Turbine.UI.Control, self, 0, 34, width, pageHeight - 34)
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

function MilestoneWindow:CloseButton(y)
    self:Button(right - 100, y or 282, 100, LC.milestoneLater, function() self:SetVisible(false) end)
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
    if #skills == 0 then
        self:Page("empty")
        self:Text(0, 48, notice or LC.milestoneNoSkills)
        self:NamesAction()
        self:HistoryButton()
        self:CloseButton()
        return
    end
    local listTop = 60
    local listHeight = math.min(#skills * rowHeight,
        math.max(rowHeight, Turbine.UI.Display.GetHeight() - 208))
    local footer = listTop + listHeight + 4
    self:Page("skills", footer + 132)
    self:Text(0, 24, notice or (binding and LC.milestoneChoose or LC.milestoneManage))
    self:Text(24, 34, LC.milestonePickerGuide)
    local panel = self.panel
    local listWidth = right - left
    local list = Widget(Turbine.UI.ListBox, panel, left, listTop, listWidth, listHeight)
    if listHeight < #skills * rowHeight then
        listWidth = listWidth - 14
        list:SetWidth(listWidth)
        local scrollbar = Widget(Turbine.UI.Lotro.ScrollBar, panel, right - 12, listTop, 12, listHeight)
        scrollbar:SetOrientation(Turbine.UI.Orientation.Vertical)
        list:SetVerticalScrollBar(scrollbar)
    end
    self.id = nil
    local review = self:Button(left, footer, 240, LC.milestoneReviewSelected, function() self:Edit(self.id) end)
    review:SetVisible(false)
    for _, shortcut in ipairs(skills) do
        local row = Turbine.UI.Control()
        row:SetSize(listWidth, rowHeight)
        list:AddItem(row)
        self:SkillRow(row, listWidth, shortcut, panel, review)
    end
    self:NamesAction(footer + 32)
    self:HistoryButton(footer + 64)
    self:CloseButton(footer + 64)
end

function MilestoneWindow:SkillRow(row, rowWidth, shortcut, panel, review)
    local id = shortcut.skill.id
    local function Select()
        if self ~= _G.milestoneManager or self.panel ~= panel or not self:IsVisible() then return false end
        self.id, self.version = id, MilestoneTracking.Version(id)
        self.request, self.Update = nil, nil
        self:SetWantsUpdates(false)
        review:SetVisible(true)
        return true
    end
    local icon = Widget(Turbine.UI.Lotro.Quickslot, row, 0, 2, 32, 32)
    icon:SetShortcut(shortcut)
    icon:SetAllowDrop(false)
    icon:SetUseOnRightClick(false)
    icon.MouseDown = function(_, args)
        if args.Button == Turbine.UI.MouseButton.Left and Select() then icon:SetShortcut(nil) end
    end
    local function RestoreIcon()
        -- Restore after native dispatch, which can run after MouseUp.
        icon.Update = function()
            icon:SetShortcut(shortcut)
            icon:SetWantsUpdates(false)
            icon.Update = nil
        end
        icon:SetWantsUpdates(true)
    end
    icon.MouseUp = RestoreIcon
    icon.DragDrop = RestoreIcon

    local faceLeft, faceWidth = 40, rowWidth - 40
    local face = Widget(Turbine.UI.Control, row, faceLeft, 0, faceWidth, rowHeight)
    face:SetBackColor(rowBackground)
    face:SetMouseVisible(false)
    face:SetZOrder(10)
    local function RowText(x, w, text, alignment, multiline)
        local label = Widget(Turbine.UI.Label, face, x, 0, w, rowHeight, text)
        label:SetFont(Turbine.UI.Lotro.Font.Verdana14)
        label:SetTextAlignment(alignment)
        label:SetMultiline(multiline)
        label:SetMouseVisible(false)
    end
    local nameWidth = 160
    RowText(8, nameWidth, shortcut.skill.name, Turbine.UI.ContentAlignment.MiddleLeft, true)
    RowText(16 + nameWidth, faceWidth - nameWidth - 24, RowName(id), Turbine.UI.ContentAlignment.MiddleRight, true)

    local command = GLocale == Turbine.Language.German and "/pos" or
        GLocale == Turbine.Language.French and "/emp" or "/loc"
    local alias = Turbine.UI.Lotro.Shortcut(Turbine.UI.Lotro.ShortcutType.Alias, command)
    local function Pressed(capture, args)
        if args.Button ~= Turbine.UI.MouseButton.Left or not Select() then return end
        self.request = {id = id, raw = true, time = Turbine.Engine.GetGameTime(), capture = capture}
    end
    local function Released(capture, args)
        local request = self.request
        if args.Button ~= Turbine.UI.MouseButton.Left or not request or request.capture ~= capture then return end
        request.released = request.released or Turbine.Engine.GetGameTime()
        if request.received then return end
        self.Update = function()
            if self.request == request and Turbine.Engine.GetGameTime() - request.released >= rawLocationTimeout then
                self:Edit(id, LC.milestonePickerFallback)
            end
        end
        self:SetWantsUpdates(true)
    end
    local function Dragged(capture)
        if self.request and self.request.capture == capture then
            self.request, self.Update = nil, nil
            self:SetWantsUpdates(false)
        end
        capture:SetShortcut(alias)
    end
    -- LOTRO's Quickslot hit area stays square even when the control is widened.
    for offset = 0, faceWidth - 1, rowHeight do
        local x = faceLeft + math.min(offset, faceWidth - rowHeight)
        local capture = Widget(Turbine.UI.Lotro.Quickslot, row, x, 0, rowHeight, rowHeight)
        capture:SetShortcut(alias)
        capture:SetUseOnRightClick(false)
        capture:SetAllowDrop(false)
        capture.MouseDown = Pressed
        capture.MouseUp = Released
        capture.MouseClick = Released
        capture.DragDrop = Dragged
        capture.MouseEnter = function() face:SetBackColor(rowHover) end
        capture.MouseLeave = function() face:SetBackColor(rowBackground) end
    end
end

function MilestoneWindow:NamesAction(y)
    local status = MilestoneNames.Status()
    if status == "ready" then return end
    self:Button(left, y or 224, right - left, LC.milestoneNamesReview, function()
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

function MilestoneWindow:HistoryButton(y)
    local edit, version = MilestoneTracking.Latest()
    if edit then
        self:Button(left, y or 282, 196, LC.milestoneUndo, function()
            local lines = {}
            for k in pairs(edit) do
                table.insert(lines, Preview(k, RowName(k), MilestoneTracking.BeforeLabel(edit, k) or LC.milestoneNone))
            end
            self:Review(table.concat(lines, "\n\n"), function() return MilestoneTracking.Undo(version) end)
        end)
    end
end

function MilestoneWindow:Edit(id, notice)
    self:Page("edit")
    self.id, self.version = id, MilestoneTracking.Version(id)
    self:Text(0, 48, Slot(id) .. " · " .. RowName(id))
    self.storeStatus = MilestoneStore.Status()
    local unsaved = self.storeStatus == "unsaved"
    self:Text(48, 60, unsaved and LC.milestoneUnsaved or notice or LC.milestoneGuide)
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
    if not token or not request or request.received or request.token ~= token or not request.time then return end
    local candidate = IdentifyMilestoneLocation(raw)
    self:FinishLocation(request, candidate)
end

function MilestoneWindow:RawLocation(message)
    local request = self.request
    if not request or not request.raw or request.received then return end
    local matched, candidate = IdentifyMilestoneRawLocation(message)
    if matched then self:FinishLocation(request, candidate) end
end

function MilestoneWindow:FinishLocation(request, candidate)
    local age = Turbine.Engine.GetGameTime() - request.time
    request.received = true
    -- Release this quickslot on a later UI update, after native Alias dispatch.
    self.Update = function()
        self:SetWantsUpdates(false)
        self.Update = nil
        if self ~= _G.milestoneManager or not self:IsVisible() or self.request ~= request then return end
        if request.raw and not request.released then self.request = nil return end
        if age < 0 or age > 30 or not MatchesLearned(request.id) or
            self.version ~= MilestoneTracking.Version(request.id) then self:Start(false, LC.milestoneStale) return end
        if candidate then
            self:ConfirmDestination(candidate.id, MilestoneCatalogueCaption(candidate))
        elseif request.raw then
            self:Edit(request.id, LC.milestonePickerFallback)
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
