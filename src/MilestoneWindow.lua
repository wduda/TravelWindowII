local width, height = 444, 362
local left, right = 16, width - 16
local columnWidth = 195
local rightColumn = right - columnWidth
local footerTop, footerButtonWidth = 282, 100
local pagesize = 6
local quickslotSize = 36
local rowGap = 4
local rowHeight = quickslotSize + rowGap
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

local function AliasFace(parent, x, y, width)
    local face = Widget(Turbine.UI.Control, parent, x, y, width, quickslotSize)
    face:SetBackColor(rowBackground)
    face:SetMouseVisible(false)
    face:SetZOrder(10)
    return face
end

local function RowText(face, x, w, text, alignment)
    local label = Widget(Turbine.UI.Label, face, x, 0, w, quickslotSize, text)
    label:SetFont(Turbine.UI.Lotro.Font.Verdana14)
    label:SetTextAlignment(alignment)
    label:SetMultiline(true)
    label:SetMouseVisible(false)
end

local function AliasQuickslots(parent, x, y, width, alias)
    local slots = {}
    -- LOTRO's Quickslot hit area stays square even when the control is widened.
    for offset = 0, width - 1, quickslotSize do
        local slotX = x + math.min(offset, width - quickslotSize)
        local slot = Widget(Turbine.UI.Lotro.Quickslot, parent, slotX, y, quickslotSize, quickslotSize)
        slot:SetShortcut(alias)
        slot:SetUseOnRightClick(false)
        slot:SetAllowDrop(false)
        table.insert(slots, slot)
    end
    return slots
end

local function TooltipQuickslot(parent, x, y, shortcut, selectSkill)
    local icon = Widget(Turbine.UI.Lotro.Quickslot, parent, x, y, quickslotSize, quickslotSize)
    -- A missing native skill must not prevent the rest of the picker from opening.
    local function ShowIcon()
        if not pcall(icon.SetShortcut, icon, shortcut) then icon:SetVisible(false) end
    end
    ShowIcon()
    icon:SetAllowDrop(false)
    icon:SetUseOnRightClick(false)
    icon.MouseDown = function(_, args)
        if args.Button ~= Turbine.UI.MouseButton.Left then return end
        icon:SetShortcut(nil)
        if selectSkill then selectSkill() end
    end
    local function RestoreIcon()
        -- Restore after native dispatch, which can run after MouseUp.
        icon.Update = function()
            ShowIcon()
            icon:SetWantsUpdates(false)
            icon.Update = nil
        end
        icon:SetWantsUpdates(true)
    end
    icon.MouseUp = RestoreIcon
    icon.DragDrop = RestoreIcon
end

local function RowName(id)
    return MilestoneTracking.Label(id) or LC.milestoneNone
end

local function Preview(id, before, after)
    return {id = id, current = before, proposed = after}
end

local function GetLearnedShortcut(id)
    local skillId = tonumber(id)
    for _, shortcut in ipairs(TravelShortcuts) do
        if shortcut.found and MilestoneTracking.GetSlot(shortcut) and tonumber(shortcut.skill.id) == skillId then
            return shortcut
        end
    end
end

local function SkillHeading(panel, id, y)
    local textLeft = left
    local shortcut = GetLearnedShortcut(id)
    if shortcut then
        TooltipQuickslot(panel, left, y, shortcut)
        textLeft = left + quickslotSize + 8
    end
    local slot = MilestoneTracking.GetSlotById(id)
    local caption = string.format(LC.milestoneSlot, slot)
    local title = Widget(Turbine.UI.Label, panel, textLeft, y, right - textLeft, quickslotSize, caption)
    title:SetMultiline(true)
    title:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
end

-- Keep the page and its callbacks alive when the native window style changes.
MilestoneWindow = class()

function MilestoneWindow:Constructor()
    self:RefreshStyle()
end

local function MiniWindow()
    local window = Turbine.UI.Window()
    window:SetBackColor(Turbine.UI.Color(0.95, 0.06, 0.06, 0.06))
    local title = Widget(Turbine.UI.Label, window, 0, 0, width, 20, LC.milestoneTitle)
    title:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleCenter)
    title:SetFont(Turbine.UI.Lotro.Font.TrajanPro15)
    window.closeButton = TravelWindowII.src.utils.CreateMiniCloseButton(window, title)

    local dragX, dragY
    title.MouseDown = function(_, args)
        if args.Button == Turbine.UI.MouseButton.Left then
            dragX, dragY = window:GetMousePosition()
        end
    end
    title.MouseMove = function()
        if dragX then
            local x, y = Turbine.UI.Display.GetMousePosition()
            window:SetPosition(x - dragX, y - dragY)
        end
    end
    title.MouseUp = function() dragX = nil end
    return window
end

function MilestoneWindow:RefreshStyle()
    local previous = self.window
    local w, h = Turbine.UI.Display.GetSize()
    local x, y = Settings.milestoneWindowX or -1, Settings.milestoneWindowY or -1
    local pageHeight = height
    if previous then
        x, y = previous:GetPosition()
        pageHeight = previous:GetHeight()
    else
        x = x < 0 and w - width - 20 or x * w
        y = y < 0 and (h - height) / 2 or y * h
    end

    local window = Settings.useMinWindow == 1 and MiniWindow() or Turbine.UI.Lotro.Window()
    self.window = window
    window:SetText(LC.milestoneTitle)
    window:SetSize(width, pageHeight)
    window:SetPosition(math.max(0, math.min(w - width, x)), math.max(0, math.min(h - pageHeight, y)))
    window.PositionChanged = function()
        local px, py = window:GetPosition()
        Settings.milestoneWindowX, Settings.milestoneWindowY = px / w, py / h
    end
    window.VisibleChanged = function()
        if not window:IsVisible() and _G.milestoneManager == self then
            self:ClearRequest()
            _G.milestoneManager = nil
        end
    end
    if previous then
        previous.VisibleChanged = nil
        previous.PositionChanged = nil
        self.panel:SetParent(window)
        previous:Close()
    end
    window:SetZOrder(1000)
    window:SetVisible(true)
end

function MilestoneWindow:ClearRequest()
    self.request = nil
    if self.panel then
        self.panel:SetWantsUpdates(false)
        self.panel.Update = nil
    end
end

function MilestoneWindow:Page(name, pageHeight)
    self:ClearRequest()
    if self.panel then
        self.panel:SetVisible(false)
        self.panel:SetParent(nil)
    end
    pageHeight = pageHeight or height
    self.window:SetSize(width, pageHeight)
    local x, y = self.window:GetPosition()
    local maxY = math.max(0, Turbine.UI.Display.GetHeight() - pageHeight)
    if y > maxY then self.window:SetPosition(x, maxY) end
    self.panel = Widget(Turbine.UI.Control, self.window, 0, 34, width, pageHeight - 34)
    self.page = name
end

function MilestoneWindow:Text(y, h, text)
    local label = Widget(Turbine.UI.Label, self.panel, left, y, right - left, h, text)
    label:SetMultiline(true)
    label:SetTextAlignment(Turbine.UI.ContentAlignment.MiddleLeft)
    return label
end

function MilestoneWindow:IsActive(panel)
    return _G.milestoneManager == self and self.panel == panel and self.window:IsVisible()
end

function MilestoneWindow:Button(x, y, w, text, action)
    local panel = self.panel
    local button = Widget(Turbine.UI.Lotro.Button, panel, x, y, w, 28, text)
    if not action then
        button:SetEnabled(false)
        return button
    end
    button.Click = function()
        if self:IsActive(panel) then action() end
    end
    return button
end

function MilestoneWindow:CloseButton(y)
    self:Button(right - footerButtonWidth, y or footerTop, footerButtonWidth, LC.milestoneLater, function() self.window:SetVisible(false) end)
end

function MilestoneWindow:Review(content, accept, closeOnConfirm)
    local titleHeight, lineHeight = quickslotSize, 32
    local headerGap = 20
    local sectionHeight = titleHeight + headerGap + 2 * lineHeight + 4
    local minContentHeight = 208
    local contentHeight = minContentHeight
    if type(content) == "table" then
        contentHeight = math.max(minContentHeight, #content * sectionHeight)
    end
    self:Page("review", height + contentHeight - minContentHeight)
    if type(content) == "string" then
        self:Text(0, 196, content)
    else
        local labelWidth, columnGap = 104, 8
        local valueLeft = left + labelWidth + columnGap
        local y = math.floor((contentHeight - #content * sectionHeight) / 2)
        for _, comparison in ipairs(content) do
            SkillHeading(self.panel, comparison.id, y)
            local rows = {{LC.milestoneReviewCurrent, comparison.current}}
            if comparison.proposed then
                rows[2] = {LC.milestoneReviewRecord, comparison.proposed}
            end
            for i, row in ipairs(rows) do
                local rowTop = y + titleHeight + headerGap + (i - 1) * lineHeight
                local label = Widget(Turbine.UI.Label, self.panel, left, rowTop, labelWidth, lineHeight, row[1])
                local value = Widget(Turbine.UI.Label, self.panel, valueLeft, rowTop, right - valueLeft, lineHeight, row[2])
                label:SetTextAlignment(Turbine.UI.ContentAlignment.TopLeft)
                value:SetTextAlignment(Turbine.UI.ContentAlignment.TopLeft)
                value:SetMultiline(true)
            end
            y = y + sectionHeight
        end
    end
    local buttonTop = contentHeight + 12
    local function Confirm()
        if not accept() then
            self:ShowPicker(LC.milestoneStale)
        elseif closeOnConfirm then
            self.window:SetVisible(false)
        else
            self:ShowPicker()
        end
    end
    self:Button(left, buttonTop, columnWidth, LC.milestoneConfirm, accept and Confirm)
    local footer = footerTop + contentHeight - minContentHeight
    self:CloseButton(footer)
    return buttonTop, footer
end

function MilestoneWindow:ReviewAction(content, accept)
    local top = self:Review(content, accept)
    self:Button(rightColumn, top, columnWidth, LC.milestoneBack, function() self:ShowPicker() end)
end

function MilestoneWindow:StoreChanged()
    local picking = self.page == "skills" or self.page == "single"
    if self.page == "storage" or (picking and not self.request) then
        self:ShowPicker()
    end
end

function MilestoneWindow:ShowPicker(notice)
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
                self:ReviewAction(LC.milestoneInitConfirm, MilestoneStore.Initialize)
            end)
        elseif status == "invalid" then
            self:Button(left, 176, 160, LC.milestoneRetry, function() MilestoneStore.Load() self:ShowPicker() end)
        end
        self:CloseButton()
        return
    end
    local skills = MilestoneTracking.GetLearnedShortcuts()
    self.singleSkill = #skills == 1
    if self.singleSkill then
        self.id = skills[1].skill.id
        self.version = MilestoneTracking.Version(self.id)
        self:ReviewBinding(nil, notice)
        return
    end
    if #skills == 0 then
        self:Page("empty")
        self:Text(0, 48, notice or LC.milestoneNoSkills)
        self:NamesAction()
        self:StoreButtons(footerTop)
        self:CloseButton()
        return
    end
    local listTop = 60
    local listHeight = math.min(#skills * rowHeight,
        math.max(rowHeight, Turbine.UI.Display.GetHeight() - 208))
    local footer = listTop + listHeight + 4
    self:Page("skills", footer + 132)
    self:Text(0, 24, notice or (self.fromBind and LC.milestoneChoose or LC.milestoneManage))
    self:Text(24, 34, LC.milestonePickerGuide)
    local listWidth = right - left
    local list = Widget(Turbine.UI.ListBox, self.panel, left, listTop, listWidth, listHeight)
    if listHeight < #skills * rowHeight then
        listWidth = listWidth - 14
        list:SetWidth(listWidth)
        local scrollbar = Widget(Turbine.UI.Lotro.ScrollBar, self.panel, right - 12, listTop, 12, listHeight)
        scrollbar:SetOrientation(Turbine.UI.Orientation.Vertical)
        list:SetVerticalScrollBar(scrollbar)
    end
    self.id = nil
    local review = self:Button(left, footer, 240, LC.milestoneReviewSelected, function() self:ReviewBinding() end)
    review:SetVisible(false)
    for _, shortcut in ipairs(skills) do
        local row = Turbine.UI.Control()
        row:SetSize(listWidth, rowHeight)
        list:AddItem(row)
        self:SkillRow(row, listWidth, shortcut, review)
    end
    self:NamesAction(footer + 32)
    self:StoreButtons(footer + 64)
    self:CloseButton(footer + 64)
end

function MilestoneWindow:SkillRow(row, rowWidth, shortcut, review)
    local panel = self.panel
    local id = shortcut.skill.id
    local function Select()
        self.id, self.version = id, MilestoneTracking.Version(id)
        review:SetVisible(true)
    end
    TooltipQuickslot(row, 0, 0, shortcut, function()
        if not self:IsActive(panel) then return end
        self:ClearRequest()
        Select()
    end)

    local faceLeft = quickslotSize + rowGap
    local faceWidth = rowWidth - faceLeft
    local face = self:LocationRow(row, faceLeft, 0, faceWidth, Select)
    local nameWidth = 160
    RowText(face, 8, nameWidth, shortcut.skill.name, Turbine.UI.ContentAlignment.MiddleLeft)
    RowText(face, 16 + nameWidth, faceWidth - nameWidth - 24, RowName(id), Turbine.UI.ContentAlignment.MiddleRight)
end

-- Keep the Alias tiles under the same mouse-transparent face in both layouts.
function MilestoneWindow:LocationRow(parent, x, y, w, selectSkill)
    local panel = self.panel
    local face = AliasFace(parent, x, y, w)
    local command = GLocale == Turbine.Language.German and "/pos" or
        GLocale == Turbine.Language.French and "/emp" or "/loc"
    local alias = Turbine.UI.Lotro.Shortcut(Turbine.UI.Lotro.ShortcutType.Alias, command)
    local function Pressed(capture, args)
        if args.Button ~= Turbine.UI.MouseButton.Left or not self:IsActive(panel) then return end
        self:ClearRequest()
        if selectSkill then selectSkill() end
        self.request = {id = self.id, time = Turbine.Engine.GetGameTime(), capture = capture}
    end
    local function Released(capture, args)
        local request = self.request
        if args.Button ~= Turbine.UI.MouseButton.Left or not request or request.capture ~= capture then return end
        request.released = request.released or Turbine.Engine.GetGameTime()
        if request.received then return end
        panel.Update = function()
            if self.request == request and Turbine.Engine.GetGameTime() - request.released >= rawLocationTimeout then
                self:FinishLocation(request)
            end
        end
        panel:SetWantsUpdates(true)
    end
    local function Dragged(capture)
        if self.request and self.request.capture == capture then
            self:ClearRequest()
        end
        capture:SetShortcut(alias)
    end
    for _, capture in ipairs(AliasQuickslots(parent, x, y, w, alias)) do
        capture.MouseDown = Pressed
        capture.MouseUp = Released
        capture.MouseClick = Released
        capture.DragDrop = Dragged
        capture.MouseEnter = function() face:SetBackColor(rowHover) end
        capture.MouseLeave = function() face:SetBackColor(rowBackground) end
    end
    return face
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
                self:ReviewAction(LC.milestoneNamesInitConfirm, MilestoneNames.Initialize)
            end)
        end
        self:Button(right - 100, 224, 100, LC.milestoneRetry, function()
            if status == "unsaved" then MilestoneNames.Save() else MilestoneNames.Load() end
            self:ShowPicker()
        end)
        self:CloseButton()
    end)
end

function MilestoneWindow:StoreButtons(y)
    if MilestoneStore.Status() == "unsaved" then
        self:Button(left, y, footerButtonWidth, LC.milestoneRetry, function()
            MilestoneStore.Save()
            self:ShowPicker()
        end)
    end
    local edit, version = MilestoneTracking.Latest()
    if edit then
        local center = (left + right - footerButtonWidth) / 2
        self:Button(center, y, footerButtonWidth, LC.milestoneUndo, function()
            local comparisons = {}
            for k in pairs(edit) do
                table.insert(comparisons, Preview(k, RowName(k), MilestoneTracking.BeforeLabel(edit, k) or LC.milestoneNone))
            end
            self:ReviewAction(comparisons, function() return MilestoneTracking.Undo(version) end)
        end)
    end
end

function MilestoneWindow:ReviewBinding(candidate, hint)
    local id, version = self.id, self.version
    local current = MilestoneTracking.Label(id)
    local function Assign(destination)
        return GetLearnedShortcut(id) and MilestoneTracking.Assign(id, destination, version)
    end
    local function Back()
        self:ReviewBinding(candidate, hint)
    end
    local function Forget()
        local preview = Preview(id, current, LC.milestoneNone)
        local top = self:Review({preview}, function() return Assign(nil) end, self.fromBind)
        self:Button(rightColumn, top, columnWidth, LC.milestoneBack, Back)
    end

    local preview = Preview(id, current or LC.milestoneNone, candidate and MilestoneCatalogueCaption(candidate))
    local function ConfirmDestination()
        return Assign(candidate.id)
    end
    local top, footer = self:Review({preview}, candidate and ConfirmDestination, self.fromBind)
    if self.singleSkill and not candidate then
        self.page = "single"
        local face = self:LocationRow(self.panel, left, top - 84, right - left)
        RowText(face, 0, right - left, LC.milestoneUseLocation, Turbine.UI.ContentAlignment.MiddleCenter)
        if hint then self:Text(top - 44, 42, hint) end
        self:NamesAction(4)
        self:StoreButtons(math.floor((top + footer) / 2))
    elseif not candidate then
        self:Text(top - 72, 60, hint or LC.milestoneSearchHint)
    end
    self:Button(rightColumn, top, columnWidth, LC.milestoneSearch, function() self:Search(Back) end)
    self:Button(left, footer, columnWidth, LC.milestoneForget, current and not MilestoneTracking.IsUnbound(id) and Forget)
end

function MilestoneWindow:Search(back)
    self:Page("search")
    self:Text(0, 45, LC.milestoneSearchHint)
    local input = Widget(Turbine.UI.Lotro.TextBox, self.panel, left, 49, right - left, 26, "")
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
            if entry then self:ReviewBinding(entry.record) end
        end)
    end
    local info = self:Text(82, 44, LC.milestoneEmpty)
    local prev = self:Button(left, 252, 126, LC.previousPage, function() offset = math.max(1, offset - pagesize) Draw() end)
    local forward = self:Button(150, 252, 126, LC.nextPage, function()
        if offset + pagesize <= #choices then offset = offset + pagesize Draw() end
    end)
    input.TextChanged = function()
        local filter = input:GetText():lower()
        choices, offset = {}, 1
        for _, entry in ipairs(GetMilestoneSearchEntries()) do
            if entry.text:find(filter, 1, true) then table.insert(choices, entry) end
        end
        info:SetVisible(#choices == 0)
        prev:SetVisible(#choices > pagesize)
        forward:SetVisible(#choices > pagesize)
        Draw()
    end
    input.TextChanged()
    self:Button(left, footerTop, footerButtonWidth, LC.milestoneBack, back)
    self:CloseButton()
end

function MilestoneWindow:RawLocation(message)
    local request = self.request
    if not request or request.received then return end
    local matched, candidate = IdentifyMilestoneRawLocation(message)
    if not matched then return end
    request.received = true
    -- Keep the location row alive until native Alias dispatch has finished.
    self.panel.Update = function() self:FinishLocation(request, candidate) end
    self.panel:SetWantsUpdates(true)
end

function MilestoneWindow:FinishLocation(request, candidate)
    if self.request ~= request then return end
    self:ClearRequest()
    if self ~= _G.milestoneManager or not self.window:IsVisible() or not request.released then return end
    if MilestoneTracking.IsExpired(request.time, Turbine.Engine.GetGameTime()) or
        not GetLearnedShortcut(request.id) or self.version ~= MilestoneTracking.Version(request.id) then
        self:ShowPicker(LC.milestoneStale)
        return
    end
    self:ReviewBinding(candidate, LC.milestoneNoMatch)
end

function OpenMilestoneManager(fromBind)
    if _G.milestoneManager == nil then _G.milestoneManager = TravelWindowII.src.MilestoneWindow() end
    -- Setup, retries and stale selections must preserve how the picker was opened.
    _G.milestoneManager.fromBind = fromBind
    _G.milestoneManager:ShowPicker()
end
