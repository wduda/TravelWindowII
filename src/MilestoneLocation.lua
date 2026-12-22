local matchRadius = 0.15

local recordsById = {}
local destinationNames = {EN = {}, DE = {}, FR = {}}
local displayCounts, searchEntries

local function CatalogueName(record, language)
    local place = record.names[language]
    local territory = MilestoneData.territories[record.territoryId][language]
    if place and territory then return place .. " (" .. territory .. ")" end
end

local function HasDestinationName(record)
    return record.nameStatus == "confirmed" or not record.displayOnly
end

local function Display(record, short)
    local observed = MilestoneNames and MilestoneNames.Get(record.id, short)
    if observed then return observed end
    local label = SelectLCText(record.names)
    if short then return label end
    local territory = SelectLCText(MilestoneData.territories[record.territoryId])
    return string.format(LC.milestonePlace, label, territory)
end

for _, record in ipairs(MilestoneData.records) do
    recordsById[record.id] = record
    if HasDestinationName(record) then
        for language, index in pairs(destinationNames) do
            local full = CatalogueName(record, language)
            if full then index[full] = index[full] == nil and record.id or false end
        end
    end
end

function RefreshMilestoneCatalogueNames()
    searchEntries = nil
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
    local world = SelectLCText(MilestoneData.worlds[record.worldRegion])
    local ns = record.latitude < 0 and "S" or "N"
    local ew = record.longitude < 0 and LC.milestoneWest or LC.milestoneEast
    return string.format(LC.milestoneCoordinates, caption, world, math.abs(record.latitude), ns,
        math.abs(record.longitude), ew)
end

function GetMilestoneSearchEntries()
    if searchEntries then return searchEntries end
    searchEntries = {}
    for _, record in ipairs(MilestoneData.records) do
        local caption = MilestoneCatalogueCaption(record)
        table.insert(searchEntries, {record = record, caption = caption, text = caption:lower()})
    end
    table.sort(searchEntries, function(a, b) return a.caption < b.caption end)
    return searchEntries
end

function GetMilestoneCatalogueDestination(id, short)
    local record = recordsById[tonumber(id)]
    if record then return Display(record, short) end
    if MilestoneNames then return MilestoneNames.Get(id, short) end
end

function GetMilestoneCatalogueRecord(id)
    return recordsById[tonumber(id)]
end

function UniqueMilestoneCatalogueMatch(destination, language)
    local index = destinationNames[language or "EN"]
    return index and index[destination] or nil
end

function ResolveMilestoneCatalogueDestination(destination, currentId, language)
    language = language or "EN"
    local observed = MilestoneNames and MilestoneNames.Resolve(destination, currentId, language)
    if observed then return observed end
    -- A duplicate native label can corroborate an already identified stone.
    local record = recordsById[tonumber(currentId)]
    if record and HasDestinationName(record) and CatalogueName(record, language) == destination then
        return record.id
    end
    return UniqueMilestoneCatalogueMatch(destination, language)
end

-- Rounded client coordinates can place several stones within the same radius.
-- Only a single marker in the reported world is eligible for confirmation.
local function MatchLocation(location)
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
