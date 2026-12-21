-- One character document. The key and wire values are independent of client language.
MilestoneStore = {}
local key = "TravelWindowII_Milestones"
local state, generation = "idle", 0
local dirty, writing = false, nil
local stopped = false

function MilestoneStore.Ready()
    return state == "ready"
end

function MilestoneStore.Status()
    if state == "ready" and dirty and not writing then return "unsaved" end
    return state
end

local function Refresh(bindingsChanged)
    if stopped then return end
    if bindingsChanged and _G.travel then
        _G.travel:ReloadLabels()
        if _G.travel.MapTab then _G.travel.MapTab:UpdateLayout() end
    end
    if _G.milestoneManager then _G.milestoneManager:StoreChanged() end
end

function MilestoneStore.Save()
    if not dirty or writing or state ~= "ready" then return end
    local data, revision = MilestoneTracking.Snapshot()
    local operation = {revision = revision}
    writing = operation
    local function Complete(success)
        if writing ~= operation then return end
        writing = nil
        if stopped then return end
        state = "ready"
        if success == true then
            local _, current = MilestoneTracking.Latest()
            dirty = current ~= revision
            if dirty then MilestoneStore.Save() end
        else
            Turbine.Shell.WriteLine(LC.milestoneUnsaved)
        end
        Refresh()
    end
    local ok = pcall(Turbine.PluginData.Save, Turbine.DataScope.Character, key, data, Complete)
    if not ok and writing == operation then
        -- An exception can follow dispatch. Keep this barrier until its callback.
        state = "writeUnknown"
        Turbine.Shell.WriteLine(LC.milestoneWriteUnknown)
    end
end

function MilestoneStore.Changed()
    dirty = true
    MilestoneStore.Save()
    Refresh(true)
end

function MilestoneStore.Load()
    if writing or dirty then return end
    generation = generation + 1
    local request = generation
    state = "loading"
    local function Complete(data)
        if generation ~= request or state ~= "loading" then return end
        if data == nil or MilestoneTracking.Restore(data) then
            state = "ready"
            MilestoneTracking.ApplyWaitingUses()
        else
            state = "invalid"
            Turbine.Shell.WriteLine(LC.milestoneInvalid)
        end
        Refresh(state == "ready")
    end
    local ok, data = pcall(Turbine.PluginData.Load, Turbine.DataScope.Character, key, Complete)
    if not ok and state == "loading" then
        state = "invalid"
        Turbine.Shell.WriteLine(LC.milestoneInvalid)
    elseif ok and data ~= nil then
        Complete(data)
    end
end

-- Only a player who explicitly confirms first-run initialization may resolve
-- an indeterminate nil return. Invalidate any late callback before editing.
function MilestoneStore.Initialize()
    if state ~= "loading" then return false end
    generation = generation + 1
    state = "ready"
    MilestoneTracking.ApplyWaitingUses()
    Refresh()
    return true
end

function MilestoneStore.Stop()
    generation = generation + 1
    MilestoneStore.Save()
    local _, latest = MilestoneTracking.Latest()
    if writing and writing.revision ~= latest then Turbine.Shell.WriteLine(LC.milestoneUnloadPending) end
    stopped = true
end
