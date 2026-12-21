-- Account-wide observations supplement the generated catalogue.
MilestoneNames = {}
local key = "TravelWindowII_MilestoneNames"
local records, pending = {}, {}
local state, generation, revision = "idle", 0, 0
local dirty, writing, stopped = false, nil, false
local languages = {EN = true, DE = true, FR = true, ES = true, RU = true}

local function ValidName(text)
    return type(text) == "string" and #text > 0 and #text <= 2048 and not text:find("[%c<>]")
end

local function Add(target, id, text, language)
    target[id] = target[id] or {}
    local entry = target[id][language]
    if entry and entry.latest == text and entry.seen[text] then return false end
    entry = entry or {seen = {}}
    entry.latest, entry.seen[text] = text, true
    target[id][language] = entry
    return true
end

local function Refresh()
    RefreshMilestoneCatalogueNames()
    if _G.travel then _G.travel:ReloadLabels() end
    if _G.milestoneManager then _G.milestoneManager:StoreChanged() end
end

function MilestoneNames.Status()
    if state == "ready" and dirty and not writing then return "unsaved" end
    return state
end

function MilestoneNames.Get(id, short)
    id = tostring(id)
    if not pending[id] and not records[id] then return nil end
    local names = {}
    for language in pairs(languages) do
        local entry = pending[id] and pending[id][language] or records[id] and records[id][language]
        if entry then names[language] = entry.latest end
    end
    local text = SelectLCText(names)
    if type(text) ~= "string" then text = names.EN end
    if text and short then return (text:gsub(" %b()$", "")) end
    return text
end

function MilestoneNames.Resolve(text, currentId)
    for _, source in ipairs({records, pending}) do
        local names = source[currentId]
        if names and names.EN and names.EN.seen[text] then return tonumber(currentId) end
    end
    local match
    for _, source in ipairs({records, pending}) do
        for id, names in pairs(source) do
            if names.EN and names.EN.seen[text] then
                if match and match ~= id then return nil end
                match = id
            end
        end
    end
    return match and tonumber(match)
end

function MilestoneNames.Save()
    if stopped or state ~= "ready" or not dirty or writing then return end
    local operation = {revision = revision}
    writing = operation
    local function Complete(success)
        if writing ~= operation then return end
        local previousStatus = MilestoneNames.Status()
        writing = nil
        if stopped then return end
        state = "ready"
        if success == true then
            dirty = revision ~= operation.revision
            if dirty then MilestoneNames.Save() end
        else
            Turbine.Shell.WriteLine(LC.milestoneNamesUnsaved)
        end
        if _G.milestoneManager and previousStatus ~= MilestoneNames.Status() then
            _G.milestoneManager:StoreChanged()
        end
    end
    local data = {schema = "1", names = TableCopy(records)}
    local ok = pcall(Turbine.PluginData.Save, Turbine.DataScope.Account, key, data, Complete)
    if not ok and writing == operation then
        state = "writeUnknown"
        Turbine.Shell.WriteLine(LC.milestoneNamesUnsaved)
    end
end

function MilestoneNames.Observe(id, text, language)
    if stopped or not id or not languages[language] or not ValidName(text) then return end
    id = tonumber(id)
    if not id or id < 1 or id > 2147483647 or id % 1 ~= 0 then return end
    id = string.format("%.0f", id)
    local loaded = state == "ready" or state == "writeUnknown"
    local target = loaded and records or pending
    if not Add(target, id, text, language) then
        MilestoneNames.Save()
        return
    end
    revision = revision + 1
    if loaded then
        dirty = true
        MilestoneNames.Save()
    else
        Turbine.Shell.WriteLine(LC.milestoneNamesPending)
    end
    Refresh()
end

local function Validate(data)
    if type(data) ~= "table" or data.schema ~= "1" or type(data.names) ~= "table" then return false end
    for field in pairs(data) do
        if field ~= "schema" and field ~= "names" then return false end
    end
    for id, names in pairs(data.names) do
        if type(id) ~= "string" or not id:match("^[1-9]%d*$") or #id > 10 or
            tonumber(id) > 2147483647 or type(names) ~= "table" then return false end
        for language, entry in pairs(names) do
            if not languages[language] or type(entry) ~= "table" or not ValidName(entry.latest) or
                type(entry.seen) ~= "table" or entry.seen[entry.latest] ~= true then return false end
            for field in pairs(entry) do
                if field ~= "latest" and field ~= "seen" then return false end
            end
            for text, value in pairs(entry.seen) do
                if not ValidName(text) or value ~= true then return false end
            end
        end
    end
    return true
end

local function Accept(data)
    local loaded = data and TableCopy(data.names) or {}
    local changed = false
    for id, names in pairs(pending) do
        for language, entry in pairs(names) do
            for text in pairs(entry.seen) do
                loaded[id] = loaded[id] or {}
                loaded[id][language] = loaded[id][language] or {seen = {}}
                if not loaded[id][language].seen[text] then changed = true end
                loaded[id][language].seen[text] = true
            end
            if loaded[id][language].latest ~= entry.latest then changed = true end
            loaded[id][language].latest = entry.latest
        end
    end
    records, pending = loaded, {}
    state, dirty = "ready", changed
    revision = revision + 1
    MilestoneNames.Save()
    Refresh()
end

function MilestoneNames.Load()
    if stopped or dirty or writing then return end
    generation = generation + 1
    local request = generation
    state = "loading"
    local function Complete(data)
        if stopped or request ~= generation or state ~= "loading" then return end
        if data == nil or Validate(data) then
            Accept(data)
        else
            state = "invalid"
            Turbine.Shell.WriteLine(LC.milestoneNamesInvalid)
        end
    end
    local ok, data = pcall(Turbine.PluginData.Load, Turbine.DataScope.Account, key, Complete)
    if not ok and state == "loading" then
        state = "invalid"
        Turbine.Shell.WriteLine(LC.milestoneNamesInvalid)
    elseif ok and data ~= nil then
        Complete(data)
    end
end

function MilestoneNames.Initialize()
    if state ~= "loading" then return false end
    generation = generation + 1
    Accept(nil)
    return true
end

function MilestoneNames.Stop()
    MilestoneNames.Save()
    if next(pending) or (dirty and (not writing or writing.revision ~= revision)) then
        Turbine.Shell.WriteLine(LC.milestoneNamesUnsaved)
    end
    generation, stopped = generation + 1, true
end
