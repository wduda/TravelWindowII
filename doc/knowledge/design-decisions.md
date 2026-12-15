# Implementation decisions

These decisions describe the current working feature. The [milestone reference](milestones/README.md) links its source evidence and client verification status.

## Preserve identities across names, languages and sorting

SkillData.lua owns the real milestone skill IDs and slot metadata. MilestoneData.lua owns destination records, geography, evidence and multilingual place labels. Keeping these responsibilities distinct allows the game skill to be rebound while a destination retains its identity. [Skill-generation contract](../../tools/milestones/skill-metadata.md)

Destination IDs come from the local append-only `numeric-id-ledger.json`. A place can be renamed, translated or relabelled without changing a saved character binding. Row positions, source object templates and Red Book record numbers are unsuitable substitutes. The Red Book snapshot contains 351 markers but only 14 distinct object-template IDs. [Maintenance guide](../../tools/milestones/README.md#rebuild-the-runtime-catalogue) · [Catalogue format](milestones/catalogue-format.md)

The existing settings format saves the ordered sequence of skill IDs. A–Z buttons apply a one-time sort using the effective milestone names. Label refreshes preserve the current sequence so successful-use corrections and language changes keep the order the player saved. [Ordering implementation](../../src/TravelShortcut.lua)

## Prefer real game names and retain the evidence

Successful-use text supplies the game's destination name. The account-wide collection retains the latest display name and distinct earlier observations for catalogue review. Character saves contain numeric bindings and reversible edits. This lets several characters reuse collected names while maintaining their own skill assignments. Undo restores a character binding and retains the collected name evidence. See `src/MilestoneTracking.lua` and `src/MilestoneNames.lua` in the [milestone implementation PR](https://github.com/wduda/TravelWindowII/pull/332/files).

An identified stone keeps its numeric ID when a new successful-use name corrects the catalogue caption. An exact match to another known destination can repair the clicked skill. An unknown name stays session-local until a destination is explicitly identified. This avoids assigning a durable destination ID from a name alone when its identity is unresolved.

## Correlate success with the used skill

A new tracked milestone click replaces earlier click attribution. A non-milestone click clears it. Complete message, category, actor, recipient, time and revision checks constrain successful-use reconciliation. Generic success consumes the matching attempt while preserving its destination and name. Shared cooldowns supply no slot identity for this purpose. [Game behavior](game-behavior.md)

## Let the player recognize and confirm the stone

The binding popup uses native quickslots in milestone-slot order because the game's dynamic tooltips let the player recognize the affected skill. Numbered text buttons alone were confusing. Two presses provide stable Alias activation for location capture, and explicit confirmation lets the player review a provisional nearby match. Capture describes the player's position at that moment, which is why the manual asks them to stay beside the bound stone. [Player flow](../../MANUAL.md#identify-a-newly-bound-milestone)

Rounded coordinates can include several stones. Automatic location suggestions require a unique outdoor candidate in the reported coordinate world. Catalogue search supports manual identification, including indoor stones. Source content-layer metadata is retained because a conditional stone can be absent in another phase. See `src/MilestoneLocation.lua` in the [milestone implementation PR](https://github.com/wduda/TravelWindowII/pull/332/files).

## Generate the catalogue reproducibly

MilestoneData.lua consolidates destinations and translated place names into one generated file. Shared territory and world tables avoid repeating their translations in every destination. English labels remain available alongside the active display language. UI copy belongs in LocaleStrings.lua and uses the existing locale checks. [Maintenance guide](../../tools/milestones/README.md)

Observed names and unambiguous wiki labels retain priority over inferred Red Book landmark captions. High/medium landmark candidates improve weaker captions, while their evidence status remains explicit. A complete one-to-one source association protects existing IDs. Indoors flags suppress internal coordinates from runtime world positions. [Catalogue provenance](milestones/README.md#catalogue-and-language)

## Current scope

The selected feature covers identification, character bindings, observed-name collection, repair and text presentation. Milestone map placements and the proposed cooldown overlay remain deferred topics. Client acceptance is still required for the current native picker, presentation and real file callbacks. [Client checks](milestones/README.md#client-checks) · [Cooldown research](milestones/cooldowns.md)
