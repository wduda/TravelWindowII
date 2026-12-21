param(
    [string]$InputPath = (Join-Path $PSScriptRoot '../../data/milestone-research/evidence/2026-11-08-named-database-input.json'),
    [string]$MarkersPath = (Join-Path $PSScriptRoot '../../data/milestone-research/evidence/2026-11-08-milestone-catalogue.csv'),
    [string]$OutputDirectory = (Join-Path $PSScriptRoot '../../data/milestone-research/named-catalogue'),
    [double]$ResearchMaxSeparation = 0.1,
    [double]$ResearchMinRunnerUpRatio = 3.0
)

# Offline research tooling. Never loads plugin code, imports a live character,
# or fills a missing destination name from the nearest geographic label.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$inputData = Get-Content -LiteralPath $InputPath -Raw | ConvertFrom-Json -AsHashtable
$markers = @(Import-Csv -LiteralPath $MarkersPath)
if ($markers.Count -ne 351) { throw 'Expected the pinned 351-marker research snapshot' }
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null
$ledgerPath = Join-Path $OutputDirectory 'identity-ledger.json'
$ledger = [System.Collections.Specialized.OrderedDictionary]::new([StringComparer]::Ordinal)
if (!(Test-Path -LiteralPath $ledgerPath)) { throw 'Copy the existing identity ledger before rebuilding the named catalogue' }
$storedLedger = Get-Content -LiteralPath $ledgerPath -Raw | ConvertFrom-Json -AsHashtable
if (!$storedLedger.Count -or @($storedLedger.Values | Sort-Object -Unique).Count -ne $storedLedger.Count) {
    throw 'Expected a populated name ledger with unique research IDs'
}
foreach ($key in $storedLedger.Keys) { $ledger[$key] = $storedLedger[$key] }

function Get-Geography([string]$ZoneId) {
    $chain = [Collections.Generic.List[object]]::new()
    $visited = [Collections.Generic.HashSet[string]]::new()
    $currentId = $ZoneId
    while ($currentId -and $inputData.geographicEntities.Contains($currentId)) {
        if (!$visited.Add($currentId)) { throw "Cyclic geographic hierarchy at $currentId" }
        $entity = $inputData.geographicEntities[$currentId]
        $chain.Add($entity)
        $currentId = if ($entity.Contains('parentId')) { [string]$entity.parentId } else { '' }
    }
    return $chain.ToArray()
}

function Find-MarkerCandidates($Observation) {
    $latitude = [double]::Parse([string]$Observation.latitude, [cultureinfo]::InvariantCulture)
    $longitude = [double]::Parse([string]$Observation.longitude, [cultureinfo]::InvariantCulture)
    if (![double]::IsFinite($latitude) -or ![double]::IsFinite($longitude)) {
        throw 'Non-finite observation coordinate'
    }
    $candidates = foreach ($marker in $markers) {
        if ($marker.worldRegion -ne [string]$Observation.worldRegion) { continue }
        $dx = [double]::Parse($marker.longitude, [cultureinfo]::InvariantCulture) - $longitude
        $dy = [double]::Parse($marker.latitude, [cultureinfo]::InvariantCulture) - $latitude
        [pscustomobject]@{ marker = $marker; distance = [Math]::Sqrt($dx * $dx + $dy * $dy) }
    }
    return @($candidates | Sort-Object distance)
}

$observations = @($inputData.anchorObservations) + @($inputData.additionalObservations)
$groups = [System.Collections.Specialized.OrderedDictionary]::new([StringComparer]::Ordinal)
$omissionCounts = [ordered]@{ incompleteObservation = 0; missingGeography = 0; ambiguousSpatialMatch = 0 }
foreach ($observation in $observations) {
    if ([string]::IsNullOrWhiteSpace($observation.name) -or
        [string]::IsNullOrWhiteSpace($observation.worldRegion) -or
        [string]::IsNullOrWhiteSpace($observation.zoneId) -or
        [string]::IsNullOrWhiteSpace($observation.latitude) -or
        [string]::IsNullOrWhiteSpace($observation.longitude)) {
        $omissionCounts.incompleteObservation++
        continue
    }
    $name = ([string]$observation.name).Normalize([Text.NormalizationForm]::FormC)
    $key = @($name, [string]$observation.worldRegion, [string]$observation.zoneId) | ConvertTo-Json -Compress
    if (!$groups.Contains($key)) { $groups[$key] = [Collections.Generic.List[object]]::new() }
    $groups[$key].Add($observation)
}

$records = [Collections.Generic.List[object]]::new()
foreach ($key in $groups.Keys) {
    $members = $groups[$key]
    $first = $members[0]
    $geography = @(Get-Geography $first.zoneId)
    if ($geography.Count -eq 0) { $omissionCounts.missingGeography++; continue }
    $matches = [Collections.Generic.List[object]]::new()
    $acceptable = $true
    foreach ($observation in $members) {
        $candidates = @(Find-MarkerCandidates $observation)
        if ($candidates.Count -lt 2) { $acceptable = $false; break }
        $nearest = $candidates[0]
        $runnerUp = $candidates[1]
        $ratio = $runnerUp.distance / [Math]::Max($nearest.distance, 0.000000001)
        if ($nearest.distance -gt $ResearchMaxSeparation -or
            $ratio -lt $ResearchMinRunnerUpRatio -or
            $nearest.marker.zoneId -ne [string]$observation.zoneId) {
            $acceptable = $false
            break
        }
        $matches.Add([pscustomobject]@{ best = $nearest; runnerUp = $runnerUp; ratio = $ratio })
    }
    if (!$acceptable -or @($matches | ForEach-Object { $_.best.marker.markerId } | Select-Object -Unique).Count -ne 1) {
        $omissionCounts.ambiguousSpatialMatch++
        continue
    }
    if (!$ledger.Contains($key)) { $ledger[$key] = 'milestone-' + [guid]::NewGuid().ToString() }
    $marker = $matches[0].best.marker
    $worldEntity = @($inputData.geographicEntities.Values | Where-Object {
        $_.kind -eq 'region' -and $_.Contains('code') -and $_.code -eq [string]$first.worldRegion
    })
    if ($worldEntity.Count -ne 1) { throw 'World region code must resolve uniquely' }
    $positionObservations = foreach ($observation in $members) {
        $position = [ordered]@{
            kind = if ($observation.evidenceKind -eq 'exportedCharacterAnchor') { 'importedAnchor' } else { 'namedLandmark' }
            latitude = [double]::Parse($observation.latitude, [cultureinfo]::InvariantCulture)
            longitude = [double]::Parse($observation.longitude, [cultureinfo]::InvariantCulture)
            sourceLatitude = $observation.latitude
            sourceLongitude = $observation.longitude
            evidenceKind = $observation.evidenceKind
        }
        foreach ($attribute in @('sourceKey', 'travelType', 'skillId', 'referenceSkillName', 'landmarkMarkerId', 'landmarkDid', 'nameEvidence', 'sourceFile', 'reportedTerritory')) {
            if ($observation.Contains($attribute)) { $position[$attribute] = $observation[$attribute] }
        }
        $position
    }
    $record = [ordered]@{
        id = $ledger[$key]
        name = $first.name
        nameLanguage = 'en'
        nameStatus = if ($first.evidenceKind -eq 'exportedCharacterAnchor') { 'observedInCharacterSnapshot' }
            elseif ($first.evidenceKind -eq 'nativeTooltip') { 'observedInNativeTooltip' }
            elseif ($first.evidenceKind -eq 'reportedNameConfirmation') { 'reportedNameConfirmation' }
            else { 'reportedSuccessfulUse' }
        companionDisplayLabel = 'Return to ' + $first.name
        worldRegion = [ordered]@{ code = [string]$first.worldRegion; geographicEntityId = $worldEntity[0].id; name = $worldEntity[0].name }
        zone = $geography[0]
        geographicHierarchy = $geography
        marker = [ordered]@{
            sourceId = [string]$marker.markerId
            templateDid = [string]$marker.objectDid
            category = 55
            latitude = [double]::Parse($marker.latitude, [cultureinfo]::InvariantCulture)
            longitude = [double]::Parse($marker.longitude, [cultureinfo]::InvariantCulture)
            sourceLatitude = $marker.latitude
            sourceLongitude = $marker.longitude
            zoneId = [string]$marker.zoneId
            sourceFile = $marker.sourceFile
            sourceRevision = $inputData.mapRevision
        }
        markerAssociation = [ordered]@{
            status = 'spatialCandidateNotExplicitUpstreamLink'
            allObservationsMatchWorldAndZone = $true
            maximumSeparation = ($matches | ForEach-Object { $_.best.distance } | Measure-Object -Maximum).Maximum
            minimumRunnerUpSeparation = ($matches | ForEach-Object { $_.runnerUp.distance } | Measure-Object -Minimum).Minimum
            minimumRunnerUpRatio = ($matches | ForEach-Object { $_.ratio } | Measure-Object -Minimum).Minimum
        }
        positionObservations = @($positionObservations)
    }
    $relatedLandmarks = @($inputData.landmarkNameMatches | Where-Object { $_.name -ceq $first.name })
    if ($relatedLandmarks.Count) { $record['relatedLandmarkNameCandidates'] = $relatedLandmarks }
    $records.Add($record)
}

$sortedRecords = @($records | Sort-Object { $_.name })
$uniqueIds = @($sortedRecords | ForEach-Object { $_.id } | Select-Object -Unique)
$uniqueMarkerIds = @($sortedRecords | ForEach-Object { $_.marker.sourceId } | Select-Object -Unique)
if ($uniqueIds.Count -ne $sortedRecords.Count -or $uniqueMarkerIds.Count -ne $sortedRecords.Count) {
    throw 'Duplicate research identities or competing names for a marker require manual review'
}
$database = [ordered]@{
    schemaVersion = 1
    researchDate = $inputData.researchDate
    purpose = 'Named milestone research database; not an approved plugin runtime catalogue'
    sourceRevisions = [ordered]@{ lotroData = $inputData.dataRevision; lotroMapsDb = $inputData.mapRevision }
    identityPolicy = 'Locally allocated research IDs persisted in identity-ledger.json. Upstream marker IDs and exact-name landmark candidates are separate identities.'
    matchingPolicy = [ordered]@{ status = 'Research screening only; not a calibrated production tolerance'; maximumSeparation = $ResearchMaxSeparation; minimumRunnerUpRatio = $ResearchMinRunnerUpRatio; requireSameWorldAndZone = $true }
    summary = [ordered]@{
        sourceMarkerCount = $markers.Count
        sourceCharacterFiles = $inputData.sourceFiles.Count
        importedNamedObservations = $inputData.anchorObservations.Count
        additionalNamedObservations = $inputData.additionalObservations.Count
        includedDestinations = $sortedRecords.Count
        omittedMarkerCount = $markers.Count - $uniqueMarkerIds.Count
        observationOmissions = $omissionCounts
    }
    records = $sortedRecords
}
$ledger | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $ledgerPath -Encoding utf8
$database | ConvertTo-Json -Depth 20 | Set-Content -LiteralPath (Join-Path $OutputDirectory 'named-milestones.json') -Encoding utf8
$csvRows = foreach ($record in $sortedRecords) {
    $territory = @($record.geographicHierarchy | Where-Object { $_.kind -eq 'territory' })
    [pscustomobject]@{
        id = $record.id; name = $record.name; nameStatus = $record.nameStatus
        worldRegionCode = $record.worldRegion.code; worldRegionName = $record.worldRegion.name
        zoneId = $record.zone.id; zoneName = $record.zone.name
        territoryId = if ($territory.Count) { $territory[0].id } else { '' }
        territoryName = if ($territory.Count) { $territory[0].name } else { '' }
        markerId = $record.marker.sourceId; objectDid = $record.marker.templateDid
        markerLatitude = $record.marker.latitude; markerLongitude = $record.marker.longitude
        observedLatitude = $record.positionObservations[0].latitude
        observedLongitude = $record.positionObservations[0].longitude
        observedPositionKind = $record.positionObservations[0].kind
        maximumSeparation = $record.markerAssociation.maximumSeparation
        markerAssociation = $record.markerAssociation.status
        observationCount = $record.positionObservations.Count
    }
}
$csvRows | Export-Csv -LiteralPath (Join-Path $OutputDirectory 'named-milestones.csv') -NoTypeInformation -Encoding utf8
$database.summary | ConvertTo-Json -Depth 4
