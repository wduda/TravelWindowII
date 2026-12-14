# Milestone implementation and evidence

The milestone implementation associates the eleven supported skill definitions with stable catalogue destination IDs. The tracking model maintains character bindings, while the account-wide collection supplies observed display names. This reference records the underlying behavior, source evidence and client verification status.

The [game behavior](../game-behavior.md), [plugin environment](../plugin-environment.md) and [design decisions](../design-decisions.md) pages explain the mechanisms and their rationale. Player instructions are in the [user manual](../../../MANUAL.md#milestone-bindings).

## What a successful trip tells us

A successful English combat message can name the destination or say only `Return Home N`. The plugin checks the category, actor, recipient and recent TWII skill click before using the message. A named success can correct the clicked skill. A matching generic success consumes the click and preserves the existing destination. The actual destination text takes priority over a catalogue caption. An identified skill keeps its numeric destination when its successful-use text supplies a corrected name. Exact matches to another known destination can repair the clicked skill. An unidentified name remains session-local until a destination is chosen. [Game and skill observations](game-and-skill-behavior.md)

Observed names are stored separately under the Account-scope key TravelWindowII_MilestoneNames. Its version-1 document contains names[destinationId][language] entries with a latest name and a seen set of distinct names. IDs and schema versions are decimal strings. The character document TravelWindowII_Milestones keeps numeric bindings and history. The current successful-use parser supplies English observations, marked EN independently of the UI language.

The name collection preserves alternatives for later catalogue review. A collected name changes displayed text and explicit A–Z comparisons. Saved skill order stays intact. A collection entry can improve later exact-name matching across characters. Undo restores the character assignment while leaving the source observations available for review.

The identification popup uses native quickslots in milestone-slot order, including for a character with one learned milestone. The first click selects an icon and installs a location alias. The second activates that alias. Location confirmation waits until a later UI update so the alias remains alive during native dispatch. Review selected skill opens catalogue search and repair actions.

A player reported seeing both forms for the same binding depending on whether its native tooltip had been displayed. The paired screenshots preserve the visible induction labels. They do not show combat chat. The fresh-session keyboard comparison is still open. [Tooltip report and reproduction](tooltip-loading.md)

## Catalogue and language

All 351 markers retain their stable numeric IDs. The current captions comprise 38 observed or reported names, 230 wiki candidates, 70 Red Book nearest-landmark candidates and 13 geographic fallbacks. Destination 343 now has the candidate caption Kol Sákla in place of Shalar Bayan. Actual successful-use names continue to take priority. [Catalogue evidence](catalogue-format.md)

The generated `MilestoneData.lua` holds destination records and multilingual place names. Its English names remain available for matching after the display language is selected. Milestone skill definitions stay in `SkillData.lua`. UI strings use `LocaleStrings.lua` and the existing language detector, with translations in English, German, French, Spanish and Russian.

The catalogue has 351 French and 351 German destination captions. Spanish and Russian each cover 333 and use English for the remaining entries. The 16 supplemental French/German captions provide display text. English has recorded game messages for automatic detection. Players can identify a milestone manually in the other supported languages. [Captions and regeneration instructions](../../../tools/milestones/README.md)

## Red Book enrichment, December 8

The December 8 English export has 351 records. Every record matches an existing marker using the game object template, a narrow coordinate tolerance and area context for coincident phases. Existing numeric IDs and precise outdoor positions are preserved. The nearest-landmark inference remains distinct from a native destination name. High/medium candidates improve weak captions, while observed names and unambiguous wiki labels retain priority. An exact, attributable successful-use message can corroborate a unique candidate. Keep the raw export local and supply it when regenerating the checked-in catalogue. [Regeneration instructions](../../../tools/milestones/README.md#red-book-input)

The file marks five records as indoors, while the supplied description mentioned eight. Those five IDs remain available for manual identification and saved bindings. Their internal coordinates are omitted from runtime world positions and location suggestions. The 77 records on nonzero content layers remain in the catalogue with their layer numbers. Their presence can depend on the active game content. Duplicate outdoor captions include the localized coordinate-world name and position to distinguish phases.

The export reports Rhovanion for some markers that the existing coordinate-world data places in Gondor. Its region text is retained as source metadata, while existing coordinate-world IDs continue to drive position matching. RB record numbers remain in the original evidence file and are omitted from runtime data.

## Screenshot evidence

| Original capture | What it records |
|---|---|
| [Kol Sákla skill tooltip](evidence/2026-11-21-kol-sakla-tooltip.png) | The player’s native tooltip supplies the destination name and territory for skill 2. |
| [Travel recovery passives](evidence/2026-11-21-travel-cooldown-passives.png) | The descriptions show which travel families each passive affects. The proposed cooldown feature has a [separate research note](cooldowns.md). |
| [Named induction](evidence/2026-11-22-beorninghus-named-induction.png) | A clipped destination-bearing induction label from the community report. |
| [Generic induction](evidence/2026-11-22-return-home-4-generic-induction.png) | The induction bar displays `Return Home 4`. |

## Client checks

The earlier trial has reported Classic and Mini capture, manual location capture, and independent destinations for skill 11 at Hobbiton-Bywater and skill 3 at the Twenty-first Hall. The production binding tests separately cover the new modules using simulated storage and UI. [Dated client observations](game-and-skill-behavior.md#current-test-and-storage-boundary) · [Offline test instructions](../../../tools/milestones/README.md#run-the-binding-tests)

Earlier on November 25, 2026 the five production test groups passed under Lua 5.1 and all 46 plugin Lua files compiled. Rebuilding the pinned snapshot reproduced the contents of 15 outputs, including the numeric ID ledger and the two Lua tables. The generators now place their new paths in the Lua file headers.

The November 25 consolidation passed seven production test groups with all 44 plugin Lua files compiling. The tests load the actual language detector and UI resources in all five languages and check English matching after localization. All 351 IDs, English labels, geographic fields and translated place names match the earlier data. The combined generator reproduces five outputs byte-for-byte from both supported XML layouts.

The December 1 working version adds account-wide observed names and the two-click native quickslot picker. Ten offline test groups pass, with all 45 plugin Lua files compiling. Coverage includes delayed and failed account callbacks, retained alternative names, cross-character collection, language-aware display, complete eleven-icon ordering, first-click suppression and alias restoration.

The December 8 enrichment passes 16 offline tests. All 351 identities match one-to-one, 61 English captions change, and the 38 observed/reported names retain their earlier labels. Indoor positions, content layers, coincident phases and candidate matching have regression coverage.

The following checks still need the game client.

1. In Classic and Mini, bind at a known stone, identify the skill with two clicks and confirm the location. Check the destination in the list and in both pulldown travel modes.
2. Reload the plugin, check the character’s bindings and log in to another character. Switch the client language and confirm the collected real name takes precedence over the catalogue caption.
3. With an identified skill, compare an attributable named success with a generic success and exercise Undo. Check the Account-scope collection after reload and record the raw message and tooltip exposure when available.
4. Repeat with one learned milestone and with gaps in the learned slots. Try a held press, a drag or release outside the slot, switching selections, timeout, closing and reopening. Confirm that the picker neither casts the native travel skill nor applies a stale capture to a different slot.
5. Check missing and existing character files, including whether the client returns data immediately or calls back later. Verify that an unresolved read does not overwrite existing data and that changes made during a save appear after reload once acknowledged.
