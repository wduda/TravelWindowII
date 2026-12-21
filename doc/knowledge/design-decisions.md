# Implementation decisions

These decisions describe the current working feature. The [milestone reference](milestones/README.md) links its source evidence and client verification status.

## Preserve identities across names, languages and sorting

SkillData.lua owns the real milestone skill IDs and slot metadata. MilestoneData.lua owns destination records, geography, evidence and multilingual place labels. Keeping these responsibilities distinct allows the game skill to be rebound while a destination retains its identity. [Skill-generation contract](../../tools/milestones/skill-metadata.md)

Destination IDs come from the local append-only `numeric-id-ledger.json`. A place can be renamed, translated or relabelled without changing a saved character binding. Row positions, source object templates and Red Book record numbers are unsuitable substitutes. Seven upstream marker IDs changed at identical world coordinates across two Companion snapshots, so reviewed aliases carry the existing destination forward. [Maintenance guide](../../tools/milestones/README.md#refresh-the-research-inputs) · [Catalogue format](milestones/catalogue-format.md)

The existing settings format saves the ordered sequence of skill IDs. A–Z buttons apply a one-time sort using the effective milestone names. Label refreshes preserve the current sequence so successful-use corrections and language changes keep the order the player saved. [Ordering implementation](../../src/TravelShortcut.lua)

## Prefer real game names and retain the evidence

Successful-use text supplies the game's destination name. The account-wide collection retains the latest display name and distinct earlier observations for catalogue review. Character saves contain numeric bindings and reversible edits. This lets several characters reuse collected names while maintaining their own skill assignments. Undo restores a character binding and retains the collected name evidence. See `src/MilestoneTracking.lua` and `src/MilestoneNames.lua` in the [milestone implementation PR](https://github.com/wduda/TravelWindowII/pull/332/files).

An identified stone keeps its numeric ID when a new successful-use name corrects the catalogue caption. An exact match to another known destination can repair the clicked skill. An unknown name stays session-local until a destination is explicitly identified. This avoids assigning a durable destination ID from a name alone when its identity is unresolved.

## Correlate success with the used skill

A new tracked milestone click replaces earlier click attribution. A non-milestone click clears it. Complete message, category, actor, recipient, time and revision checks constrain successful-use reconciliation. Generic success consumes the matching attempt while preserving its destination and name. Shared cooldowns supply no slot identity for this purpose. [Game behavior](game-behavior.md)

## Let the player recognize and confirm the stone

A single learned milestone opens directly in the comparison. The player clicks **Use my location** to request a suggestion. For multiple skills the popup lists native quickslots vertically so the player can recognize the affected skill by its tooltip and click the adjacent Return Home label to capture location. Explicit confirmation lets the player review the nearby match before saving it. The capture samples the player's current position, so the player stays beside the bound stone until confirmation. [Player flow](../../MANUAL.md#identify-a-newly-bound-milestone)

Rounded coordinates can include several stones. Automatic location suggestions require a unique outdoor candidate in the reported coordinate world. Catalogue search supports manual identification, including indoor stones. Content-layer evidence stays in the source audit because a conditional stone can be absent in another phase. See `src/MilestoneLocation.lua` in the [milestone implementation PR](https://github.com/wduda/TravelWindowII/pull/332/files).

## Generate the catalogue reproducibly

MilestoneData.lua consolidates destinations and translated place names into one generated file. Shared territory and world tables avoid repeating their translations in every destination. English labels remain available alongside the active display language. UI copy belongs in LocaleStrings.lua and uses the existing locale checks. [Maintenance guide](../../tools/milestones/README.md)

Confirmed names include native evidence and unambiguous wiki matches. Red Book and geographic captions remain provisional. Red Book enrichment is optional, and rebuilding preserves existing catalogue captions by TWII destination ID. Build audits retain the raw source fields. Indoor flags suppress internal coordinates from runtime world positions. [Catalogue provenance](milestones/catalogue-format.md)

## Current scope

The milestone implementation covers identification, character bindings, observed-name collection, repair and text presentation. The maintainer verified same-character reload of all eleven assignments and labels. Map View uses fixed positions from the identified destination on all six Free Peoples overviews. The navigation tray keeps every enabled, learned milestone in order, including those also shown on the map. Native client verification of that placement is pending. [Map calibration and client checks](views-and-settings.md#milestone-quickslots-on-region-maps) · [Binding client checks](milestones/README.md#client-checks) · [Cooldown research](milestones/cooldowns.md)
