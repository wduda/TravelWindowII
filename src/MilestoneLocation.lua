local matchRadius = 0.15
local predictableMilestoneNames = {wikiCandidate = true, observedInCharacterSnapshot = true,
    reportedSuccessfulUse = true, reportedByCompanionAuthorFromTravelRegistry = true}

local recordsById = {}
local observedNames, displayCounts = {}, {}
local aliases = {}
for alias, code in pairs(MilestoneData.worldAliases) do aliases[alias] = code end
for code, names in pairs(MilestoneData.worlds) do aliases[SelectLCText(names):lower()] = code end

local function EnglishName(record)
    return record.names.EN .. " (" .. MilestoneData.territories[record.territoryId].EN .. ")"
end

local function CanMatchSuccessfulUse(record)
    return predictableMilestoneNames[record.nameStatus] or record.nameStatus == "redbookLandmarkCandidate"
end

local function Display(record, short)
    local observed = MilestoneNames and MilestoneNames.Get(record.id, short)
    if observed then return observed end
    local label = SelectLCText(record.names)
    if short then
        if predictableMilestoneNames[record.nameStatus] then return label end
        return string.format(LC.milestoneNearShort, label)
    end
    local territory = SelectLCText(MilestoneData.territories[record.territoryId])
    if not predictableMilestoneNames[record.nameStatus] then
        return string.format(LC.milestoneNear, label, territory)
    end
    return string.format(LC.milestonePlace, label, territory)
end

for _, record in ipairs(MilestoneData.records) do
    recordsById[record.id] = record
    if CanMatchSuccessfulUse(record) then
        local full = EnglishName(record)
        observedNames[full] = observedNames[full] == nil and record.id or false
    end
end

function RefreshMilestoneCatalogueNames()
    displayCounts = {}
    for _, record in ipairs(MilestoneData.records) do
        local caption = Display(record)
        displayCounts[caption] = (displayCounts[caption] or 0) + 1
    end
end
RefreshMilestoneCatalogueNames()

function MilestoneCatalogueCaption(record)
    local caption = Display(record)
    if record.indoors then return string.format(LC.milestoneIndoor, caption) end
    if displayCounts[caption] == 1 then return caption end
    caption = caption .. " · " .. SelectLCText(MilestoneData.worlds[record.worldRegion])
    local ns = record.latitude < 0 and "S" or "N"
    local ew = record.longitude < 0 and LC.milestoneWest or LC.milestoneEast
    return string.format(LC.milestoneCoordinates, caption, math.abs(record.latitude), ns,
        math.abs(record.longitude), ew)
end

function GetMilestoneCatalogueDestination(id, short)
    local observed = MilestoneNames and MilestoneNames.Get(id, short)
    if observed then return observed end
    local record = recordsById[tonumber(id)]
    if record then return Display(record, short) end
end

function UniqueMilestoneCatalogueMatch(destination)
    return observedNames[destination] or nil
end

-- Only the verified English combat grammar currently produces observations.
function ResolveMilestoneCatalogueDestination(destination, currentId)
    local observed = MilestoneNames and MilestoneNames.Resolve(destination, currentId)
    if observed then return observed end
    -- A duplicate native label can corroborate an already identified stone.
    local record = recordsById[tonumber(currentId)]
    if record and CanMatchSuccessfulUse(record) and
        EnglishName(record) == destination then
        return record.id
    end
    return UniqueMilestoneCatalogueMatch(destination)
end

local function NormalizeMilestoneContext(text)
    local trimmed = string.gsub(text, "^%s*(.-)%s*$", "%1")
    return string.lower((string.gsub(trimmed, "%s+", " ")))
end

function ParseMilestoneLocation(rawLocation)
    if type(rawLocation) ~= "string" then
        return nil
    end
    -- Match the coordinate suffix so colons in area names remain intact.
    local world, area, latitude, ns, longitude, ew = string.match(rawLocation,
        "^%s*(.-)%s*:%s*(.-)%s*:%s*([%d]+[.,]?%d*)%s*([NSns])%s*,%s*([%d]+[.,]?%d*)%s*([EWOewo])%s*$")
    if world == nil or world == "" or area == "" then
        return nil
    end
    latitude = EuroNormalize(latitude)
    longitude = EuroNormalize(longitude)
    if not latitude or not longitude then return nil end
    ns, ew = string.upper(ns), string.upper(ew)
    if ns == "S" then
        latitude = -latitude
    end
    if ew == "W" or (ew == "O" and GLocale == Turbine.Language.French) then
        longitude = -longitude
    elseif ew == "O" and GLocale ~= Turbine.Language.German then
        return nil
    end
    return {world = world, area = area, latitude = latitude, longitude = longitude,
        worldRegion = aliases[NormalizeMilestoneContext(world)]}
end

-- Rounded client coordinates can place several stones within the same radius.
-- Only a single marker in the reported world is eligible for confirmation.
local function MatchLocation(location)
    if not location or not location.worldRegion then return nil end
    local candidate
    for _, record in ipairs(MilestoneData.records) do
        if not record.indoors and record.worldRegion == location.worldRegion then
            local lat = record.latitude - location.latitude
            local lon = record.longitude - location.longitude
            if lat * lat + lon * lon <= matchRadius * matchRadius then
                if candidate then return nil end
                candidate = record
            end
        end
    end
    return candidate
end

function IdentifyMilestoneLocation(raw)
    return MatchLocation(ParseMilestoneLocation(raw))
end

local locationPrefixes = {English = "You are ", German = "Ihr seid ",
    French = "Vous vous trouvez ", Spanish = "Estás en ", Russian = "Ваше местонахождение"}

function IdentifyMilestoneRawLocation(message)
    local prefix
    for language, text in pairs(locationPrefixes) do
        if GLocale == Turbine.Language[language] then prefix = text break end
    end
    if not prefix or message:sub(1, #prefix) ~= prefix then return false end
    local region, lx, ly, context, ox, oy = message:match(
        " r(%d+) lx(%d+[.,]?%d*) ly(%d+[.,]?%d*)%s+(.-)ox([+-]?%d+[.,]?%d*) oy([+-]?%d+[.,]?%d*)%s+oz[+-]?%d")
    if not region then return false end
    if context ~= "" then return true end
    region = tonumber(region)
    if not MilestoneData.worlds[region] then return true end
    return true, MatchLocation({worldRegion = region,
        latitude = (math.floor(EuroNormalize(ly) / 8) * 160 + EuroNormalize(oy) - 24880) / 200,
        longitude = (math.floor(EuroNormalize(lx) / 8) * 160 + EuroNormalize(ox) - 29360) / 200})
end
