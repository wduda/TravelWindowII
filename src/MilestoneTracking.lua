-- Numeric identities are stable across language changes. Unmatched observed text
-- belongs only to the current session. History contains numeric transitions.
-- Match the language of the actual chat line, independently of the UI locale.
local bindMessages = {
    ["This location is now bound to your milestone skill."] = true,
    ["Dieser Ort ist jetzt an Eure Markstein-Fertigkeit gebunden."] = true,
    ["Cet endroit se trouve désormais dans votre compétence point de repère."] = true,
}
local unboundMessages = {
    ["You are not bound to any location."] = true,
    ["Ihr seid an keinen Ort gebunden."] = true,
    ["Vous n'êtes lié à aucun endroit."] = true,
}
local chatFormats = {
    {
        language = "EN",
        actor = "%s applied a benefit with ",
        recipient = " on %s.",
        destination = "Return to ",
        home = "Return Home",
        homeNumber = "Return Home %d",
    },
    {
        language = "DE",
        actor = 'Der %s wandte "Vorteil" mit "',
        recipient = '" auf den %s an.',
        destination = "Zurück nach: ",
        homeNumber = "Zum %d. Heim zurückkehren",
    },
    {
        language = "FR",
        actor = "%s a appliqué un bénéfice avec ",
        recipient = " %s.",
        destination = "Retourner à ",
        home = "Retour à la maison",
        homeNumber = "Retour à la maison %d",
    },
}

MilestoneTracking = {}
local rows, observed, versions, history = {}, {}, {}, {}
local revision, pendingClick = 0, nil
local historyLimit = 8
local interactionTimeout = 30
local priorSessionNames = setmetatable({}, {__mode = "k"})
local waitingUses, unbound = {}, {}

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

function MilestoneTracking.DestinationLabel(id, short)
    return GetMilestoneCatalogueDestination(id, short) or string.format(LC.milestoneUnknown, id)
end

function MilestoneTracking.Label(id, short)
    local k = Key(id)
    if unbound[k] then return LC.milestoneUnbound end
    if observed[k] then
        local name = observed[k].destination
        if short then return (name:gsub(" %b()$", "")) end
        return name
    end
    if rows[k] then
        return MilestoneTracking.DestinationLabel(rows[k], short)
    end
end

function MilestoneTracking.IsUnbound(id)
    return unbound[Key(id)] == true
end

function MilestoneTracking.ClearPendingClick()
    pendingClick = nil
end

-- Older saved edits can still contain two assignments. Undo restores them together.
local function Apply(changes, sessionNames, remember)
    local delta, priorNames = {}, {}
    local bindingsChanged = false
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
        if pair.before ~= pair.after then bindingsChanged = true end
        rows[k] = pair.after ~= "0" and pair.after or nil
        unbound[k] = nil
        observed[k] = sessionNames[k]
        versions[k] = revision
    end
    if remember then
        priorSessionNames[delta] = priorNames
        table.insert(history, 1, delta)
        history[historyLimit + 1] = nil
    end
    MilestoneStore.Changed(bindingsChanged)
    return true
end

-- A confirmation can add account evidence without consuming a character Undo step.
local function Record(key, destinationId, observation)
    local id = destinationId and Key(destinationId)
    local label = observation and observation.destination or (id and MilestoneTracking.DestinationLabel(id))
    local changed = rows[key] ~= id or MilestoneTracking.Label(key) ~= label
    if changed then
        Apply({[key] = id or "0"}, {[key] = observation}, true)
    end
    if id and observation then MilestoneNames.Observe(id, observation.destination, observation.language) end
    return changed
end

function MilestoneTracking.Assign(skillId, destinationId, expected)
    if not MilestoneStore.Ready() or MilestoneTracking.Version(skillId) ~= expected then return false end
    if destinationId and not GetMilestoneCatalogueDestination(destinationId) then return false end
    local key = Key(skillId)
    local observation = destinationId and not rows[key] and observed[key] or nil
    Record(key, destinationId, observation)
    return true
end

function MilestoneTracking.Latest()
    return history[1], revision
end

function MilestoneTracking.BeforeLabel(edit, key)
    local previousNames = priorSessionNames[edit]
    if previousNames and previousNames[key] then return previousNames[key].destination end
    local id = edit[key].before
    if id ~= "0" then return MilestoneTracking.DestinationLabel(id) end
end

function MilestoneTracking.Undo(expected)
    if not MilestoneStore.Ready() or revision ~= expected or not history[1] then return false end
    local changes = {}
    for k, pair in pairs(history[1]) do changes[k] = pair.before end
    local previousNames = priorSessionNames[table.remove(history, 1)] or {}
    -- Even a session-only observation can leave a numeric no-op after reload.
    if not Apply(changes, previousNames, false) then
        revision = revision + 1
        MilestoneStore.Changed(false)
    end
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
    rows, history, observed, versions, unbound = loaded, edits, {}, {}, {}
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

local function SkillText(message, playerName)
    for _, format in ipairs(chatFormats) do
        local prefix = string.format(format.actor, playerName)
        if message:sub(1, #prefix) == prefix then
            local suffix = string.format(format.recipient, playerName)
            if message:sub(-#suffix) == suffix then
                return message:sub(#prefix + 1, -#suffix - 1), format
            end
        end
    end
end

-- The client can colour individual words or the entire message.
local function StripColours(message)
    if not message:find("<rgb=#", 1, true) then return message end
    local previous
    repeat
        previous = message
        message = string.gsub(message, "<rgb=#%x%x%x%x%x%x>([^<>]*)</rgb>", "%1")
    until message == previous
    return message
end

function MilestoneTracking.ParseSuccessfulUse(message, playerName)
    if type(message) ~= "string" or #message > 2048 or not playerName or playerName == "" then return end
    if message:find("[%c<>]") then return end
    local body, format = SkillText(message, playerName)
    if not body then return end
    for _, skill in ipairs(TravelInfo.gen.skills) do
        if skill.milestoneSlot ~= nil then
            local genericName = skill.milestoneSlot == 1 and format.home or
                string.format(format.homeNumber, skill.milestoneSlot)
            if body == genericName then
                return {skillId = SkillId(skill.id)}
            end
        end
    end
    local destinationPrefix = format.destination
    if not destinationPrefix or string.sub(body, 1, #destinationPrefix) ~= destinationPrefix then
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
    return {destination = body, language = format.language}
end

local function Learn(skillId, observation)
    local key = Key(skillId)
    local id = ResolveMilestoneCatalogueDestination(observation.destination, rows[key], observation.language)
    if Record(key, id or rows[key], observation) then
        local label = MilestoneTracking.Label(skillId)
        local message = rows[key] and LC.milestoneLearned or LC.milestoneObservedOnly
        Turbine.Shell.WriteLine(string.format(message, MilestoneTracking.GetSlotById(skillId), label))
    end
end

function MilestoneTracking.ApplyWaitingUses()
    local pending = waitingUses
    waitingUses = {}
    for id, observation in pairs(pending) do Learn(id, observation) end
end

function MilestoneTracking.IsExpired(started, now)
    return now < started or now - started > interactionTimeout
end

local function PendingClick(now)
    if pendingClick and MilestoneTracking.IsExpired(pendingClick.time, now) then
        pendingClick = nil
    end
    return pendingClick
end

-- A newly purchased skill can fail before its first bind. The error carries
-- no skill ID, so never overwrite a recorded destination or save it as a place.
local function MarkUnbound(now)
    local click = PendingClick(now)
    pendingClick = nil
    if not click or not MilestoneStore.Ready() or click.version ~= MilestoneTracking.Version(click.id) then return end
    local key = Key(click.id)
    if rows[key] or observed[key] or unbound[key] then return end
    unbound[key] = true
    MilestoneStore.Refresh(false)
end

function MilestoneTracking.CompleteUse(message, player, now)
    local click = PendingClick(now)
    if not click and (not MilestoneStore.Ready() or not next(rows)) then return end
    local observation = MilestoneTracking.ParseSuccessfulUse(message, player)
    if not observation then return end
    if not click then
        -- Named travel can corroborate an identified destination without identifying the skill used.
        local id = observation.destination and UniqueMilestoneCatalogueMatch(observation.destination, observation.language)
        if not id then return end
        local destinationId = Key(id)
        for _, assigned in pairs(rows) do
            if assigned == destinationId then
                MilestoneNames.Observe(id, observation.destination, observation.language)
                break
            end
        end
        return
    end
    if observation.skillId and observation.skillId ~= tonumber(click.id) then return end
    pendingClick = nil
    if click.version ~= MilestoneTracking.Version(click.id) then return end
    if not observation.destination then
        local key = Key(click.id)
        if unbound[key] then
            unbound[key] = nil
            MilestoneStore.Refresh(false)
        end
        return
    end
    if MilestoneStore.Ready() then
        Learn(click.id, observation)
    elseif MilestoneStore.Status() == "loading" then
        waitingUses[click.id] = observation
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
    if category == nil or type(message) ~= "string" or #message > 2048 then return end
    local systemMessage = category == Turbine.ChatType.Standard or category == Turbine.ChatType.Error or
        category == Turbine.ChatType.PlayerCombat
    if systemMessage then message = StripColours(message) end
    if bindMessages[message] and not IsMilestonePlayerChatType(category) then
        MilestoneTracking.ClearPendingClick()
        waitingUses = {}
        -- The bind notification does not say which skill was chosen.
        if next(unbound) then
            unbound = {}
            MilestoneStore.Refresh(false)
        end
        if Settings.milestoneSilentMode ~= 1 then OpenMilestoneManager(true) end
    elseif systemMessage and unboundMessages[message] then
        MarkUnbound(Turbine.Engine.GetGameTime())
    elseif category == Turbine.ChatType.PlayerCombat then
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
