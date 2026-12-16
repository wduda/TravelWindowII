-- Numeric identities are stable across language changes. Unmatched observed text
-- belongs only to the current session. History contains numeric transitions.
local englishChat = {
    bind = "This location is now bound to your milestone skill.",
    actor = "%s applied a benefit with ",
    recipient = " on %s.",
    destination = "Return to ",
    home = "Return Home",
    homeNumber = "Return Home %d"
}

MilestoneTracking = {}
local rows, observed, versions, history = {}, {}, {}, {}
local revision, pendingClick = 0, nil
local historyLimit = 8
local priorSessionNames = setmetatable({}, {__mode = "k"})
local waitingUses = {}

local function SkillId(value)
    if type(value) == "number" or type(value) == "string" then
        return tonumber(value)
    end
end

function MilestoneTracking.GetSlot(shortcut)
    return shortcut ~= nil and shortcut.skill ~= nil and shortcut.skill.milestoneSlot or nil
end

function MilestoneTracking.GetSlotById(skillId)
    local id = SkillId(skillId)
    if id == nil or TravelInfo.gen == nil then
        return nil
    end
    for _, skill in ipairs(TravelInfo.gen.skills) do
        if tonumber(skill.id) == id then
            return skill.milestoneSlot
        end
    end
end

function MilestoneTracking.GetLearnedShortcuts()
    local learned = {}
    for _, shortcut in ipairs(TravelShortcuts) do
        if shortcut.found and MilestoneTracking.GetSlot(shortcut) ~= nil then
            table.insert(learned, shortcut)
        end
    end
    table.sort(learned, function(a, b)
        return a.skill.milestoneSlot < b.skill.milestoneSlot
    end)
    return learned
end

local function Key(id)
    return string.format("%.0f", tonumber(id))
end

function MilestoneTracking.Version(id)
    return versions[Key(id)] or 0
end

function MilestoneTracking.DestinationId(id)
    return rows[Key(id)]
end

function MilestoneTracking.Label(id, short)
    local k = Key(id)
    if observed[k] then
        if short then return (observed[k]:gsub(" %b()$", "")) end
        return observed[k]
    end
    if rows[k] then
        return GetMilestoneCatalogueDestination(rows[k], short) or string.format(LC.milestoneUnknown, rows[k])
    end
end

function MilestoneTracking.ClearPendingClick()
    pendingClick = nil
end

-- Each edit has one revision, even when repairing two assignments.
local function Apply(changes, sessionNames, remember)
    local delta, priorNames = {}, {}
    for k, new in pairs(changes) do
        local old = rows[k] or "0"
        if new ~= old or observed[k] ~= sessionNames[k] then
            delta[k] = {before = old, after = new}
            priorNames[k] = observed[k]
        end
    end
    if not next(delta) then return false end
    revision = revision + 1
    for k, pair in pairs(delta) do
        rows[k] = pair.after ~= "0" and pair.after or nil
        observed[k] = sessionNames[k]
        versions[k] = revision
    end
    if remember then
        priorSessionNames[delta] = priorNames
        table.insert(history, 1, delta)
        history[historyLimit + 1] = nil
    end
    MilestoneStore.Changed()
    return true
end

function MilestoneTracking.Assign(skillId, destinationId, expected)
    if not MilestoneStore.Ready() or MilestoneTracking.Version(skillId) ~= expected then return false end
    if destinationId and not GetMilestoneCatalogueDestination(destinationId) then return false end
    local key = Key(skillId)
    local name = not rows[key] and observed[key] or nil
    Apply({[key] = destinationId and Key(destinationId) or "0"},
        {[key] = destinationId and name or nil}, true)
    if destinationId and name then MilestoneNames.Observe(destinationId, name, "EN") end
    return true
end

function MilestoneTracking.Latest()
    return history[1], revision
end

function MilestoneTracking.BeforeLabel(edit, key)
    local previousNames = priorSessionNames[edit]
    if previousNames and previousNames[key] then return previousNames[key] end
    local id = edit[key].before
    if id ~= "0" then return GetMilestoneCatalogueDestination(id) or string.format(LC.milestoneUnknown, id) end
end

function MilestoneTracking.Undo(expected)
    if not MilestoneStore.Ready() or revision ~= expected or not history[1] then return false end
    local changes = {}
    for k, pair in pairs(history[1]) do changes[k] = pair.before end
    local previousNames = priorSessionNames[table.remove(history, 1)] or {}
    -- Even a session-only observation can leave a numeric no-op after reload.
    if not Apply(changes, previousNames, false) then
        revision = revision + 1
        MilestoneStore.Changed()
    end
    return true
end

-- The preview identifies both rows and captures the same revision as Apply.
function MilestoneTracking.Repair(from, to, move, expected)
    if not MilestoneStore.Ready() or revision ~= expected or from == to then return false end
    from, to = Key(from), Key(to)
    if not rows[from] or (observed[to] and not rows[to]) then return false end
    local restore = rows[to] or "0"
    if move then
        local latest = history[1]
        if not latest or next(latest) ~= from or next(latest, from) ~= nil then return false end
        restore = latest[from].before
    end
    Apply({[to] = rows[from], [from] = restore}, {}, true)
    return true
end

function MilestoneTracking.Snapshot()
    local bindings, edits = {}, {}
    for k, id in pairs(rows) do bindings[k] = id end
    for i, delta in ipairs(history) do edits[tostring(i)] = delta end
    return {schema = "1", bindings = bindings, history = edits}, revision
end

local function Numeric(value, zero)
    if zero and value == "0" then return true end
    return type(value) == "string" and #value <= 10 and value:match("^[1-9]%d*$") and
        tonumber(value) <= 2147483647
end

local function KnownSkill(k)
    return Numeric(k) and MilestoneTracking.GetSlotById(k) ~= nil
end

function MilestoneTracking.Restore(data)
    if type(data) ~= "table" or data.schema ~= "1" or type(data.bindings) ~= "table" or
        type(data.history) ~= "table" then return false end
    for field in pairs(data) do
        if field ~= "schema" and field ~= "bindings" and field ~= "history" then return false end
    end
    local loaded, edits, count = {}, {}, 0
    for k, id in pairs(data.bindings) do
        if not KnownSkill(k) or not Numeric(id) then return false end
        loaded[k] = id
    end
    for i, delta in pairs(data.history) do
        if not Numeric(i) or tonumber(i) > historyLimit or type(delta) ~= "table" then return false end
        local n = 0
        for k, pair in pairs(delta) do
            if not KnownSkill(k) or type(pair) ~= "table" or
                not Numeric(pair.before, true) or not Numeric(pair.after, true) then return false end
            for field in pairs(pair) do
                if field ~= "before" and field ~= "after" then return false end
            end
            n = n + 1
        end
        if n < 1 or n > 2 then return false end
        edits[tonumber(i)] = delta
        count = count + 1
    end
    local prior = {}
    for i = 1, count do
        if not edits[i] then return false end
        for k, pair in pairs(edits[i]) do
            if (prior[k] or loaded[k] or "0") ~= pair.after then return false end
            prior[k] = pair.before
        end
    end
    rows, history, observed, versions = loaded, edits, {}, {}
    revision = revision + 1
    pendingClick = nil
    return true
end

function MilestoneTracking.TrackClick(shortcut, now)
    local slot = MilestoneTracking.GetSlot(shortcut)
    pendingClick = nil
    if slot and shortcut.found then
        local id = shortcut.skill.id
        pendingClick = {id = id, version = MilestoneTracking.Version(id), time = now}
    end
end

function MilestoneTracking.ParseSuccessfulUse(message, playerName)
    if type(message) ~= "string" or #message > 2048 or not playerName or playerName == "" then return end
    -- Combat chat colours individual words as well as entire lines. Remove
    -- balanced RGB spans from the inside out, preserving their visible text.
    local previous
    repeat
        previous = message
        message = string.gsub(message, "<rgb=#%x%x%x%x%x%x>([^<>]*)</rgb>", "%1")
    until message == previous
    local prefix = string.format(englishChat.actor, playerName)
    local suffix = string.format(englishChat.recipient, playerName)
    if string.sub(message, 1, #prefix) ~= prefix then
        return nil
    end
    if string.sub(message, -#suffix) ~= suffix then
        return nil
    end
    if string.find(message, "%c") then
        return nil
    end
    local body = string.sub(message, #prefix + 1, -#suffix - 1)
    if string.find(body, "[<>]") then
        return nil
    end
    for _, skill in ipairs(TravelInfo.gen.skills) do
        if skill.milestoneSlot ~= nil then
            local genericName = skill.milestoneSlot == 1 and englishChat.home or
                string.format(englishChat.homeNumber, skill.milestoneSlot)
            if body == genericName then
                return {skillId = SkillId(skill.id)}
            end
        end
    end
    local destinationPrefix = englishChat.destination
    if string.sub(body, 1, #destinationPrefix) ~= destinationPrefix then
        return nil
    end
    body = string.sub(body, #destinationPrefix + 1)
    local destination, territory = string.match(body, "^(.-) (%b())$")
    if destination == nil then
        return nil
    end
    if destination == "" or territory == "()" or
        string.find(destination, "^%s") or string.find(destination, "%s$") then
        return nil
    end
    local withoutParentheses = string.gsub(body, "%b()", "")
    if string.find(withoutParentheses, "[()]") then
        return nil
    end
    local region = string.sub(territory, 2, -2)
    if string.find(region, "^%s") or string.find(region, "%s$") then
        return nil
    end
    return {destination = destination .. " (" .. region .. ")"}
end

local function Learn(skillId, destination)
    local key = Key(skillId)
    local id = ResolveMilestoneCatalogueDestination(destination, rows[key]) or rows[key]
    local changed = Apply({[key] = id and Key(id) or "0"}, {[key] = destination}, true)
    if id then MilestoneNames.Observe(id, destination, "EN") end
    if changed then
        local label = MilestoneTracking.Label(skillId)
        local message = id and LC.milestoneLearned or LC.milestoneObservedOnly
        Turbine.Shell.WriteLine(string.format(message, MilestoneTracking.GetSlotById(skillId), label))
    end
end

function MilestoneTracking.ApplyWaitingUses()
    local pending = waitingUses
    waitingUses = {}
    for id, destination in pairs(pending) do Learn(id, destination) end
end

function MilestoneTracking.CompleteUse(message, player, now)
    local click = pendingClick
    if click and (now < click.time or now - click.time > 30) then
        click, pendingClick = nil, nil
    end
    if not click and (not MilestoneStore.Ready() or not next(rows)) then return end
    local observation = MilestoneTracking.ParseSuccessfulUse(message, player)
    if not observation then return end
    if not click then
        -- Named travel can corroborate an identified destination without identifying the skill used.
        local id = observation.destination and UniqueMilestoneCatalogueMatch(observation.destination)
        if not id then return end
        local destinationId = Key(id)
        for _, assigned in pairs(rows) do
            if assigned == destinationId then
                MilestoneNames.Observe(id, observation.destination, "EN")
                break
            end
        end
        return
    end
    if observation.skillId and observation.skillId ~= tonumber(click.id) then return end
    pendingClick = nil
    if not observation.destination or click.version ~= MilestoneTracking.Version(click.id) then return end
    if MilestoneStore.Ready() then
        Learn(click.id, observation.destination)
    elseif MilestoneStore.Status() == "loading" then
        waitingUses[click.id] = observation.destination
    end
end

local function IsMilestonePlayerChatType(chatType)
    local names = {"Say", "Tell", "Fellowship", "Kinship", "Officer", "Tribe", "Raid",
        "Regional", "LFF", "Trade", "World", "OOC", "Emote", "Roleplay", "Advice",
        "UserChat1", "UserChat2", "UserChat3", "UserChat4",
        "UserChat5", "UserChat6", "UserChat7", "UserChat8"}
    for _, name in ipairs(names) do
        if Turbine.ChatType[name] ~= nil and chatType == Turbine.ChatType[name] then
            return true
        end
    end
    return false
end

function HandleMilestoneChat(message, category)
    if message == englishChat.bind and category ~= nil and not IsMilestonePlayerChatType(category) then
        MilestoneTracking.ClearPendingClick()
        waitingUses = {}
        OpenMilestoneManager(true)
    elseif category ~= nil and category == Turbine.ChatType.PlayerCombat then
        MilestoneTracking.CompleteUse(message, Player:GetName(), Turbine.Engine.GetGameTime())
    end
end

function TrackMilestoneQuickslotClick(shortcut)
    if shortcut and not shortcut.skill then
        local skill = GetTravelSkill(shortcut:GetData())
        shortcut = skill and skill.shortcut
    end
    MilestoneTracking.TrackClick(shortcut, Turbine.Engine.GetGameTime())
end
