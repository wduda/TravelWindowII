# Milestone implementation and evidence

The milestone implementation associates the eleven supported skill definitions with stable catalogue destination IDs. The tracking model maintains character bindings, while the account-wide collection supplies observed display names. This reference records the underlying behavior, source evidence and client verification status.

The [game behavior](../game-behavior.md), [plugin environment](../plugin-environment.md) and [design decisions](../design-decisions.md) pages explain the mechanisms and their rationale. Player instructions are in the [user manual](../../../MANUAL.md#milestone-bindings).

## What a successful trip tells us

An English, German or French travel message can name a destination or give only the skill name, such as `Return Home 4` or `Zum 4. Heim zurückkehren`. The plugin checks the category, actor and recipient. A named success tied to a recent TWII click can correct that skill's assignment. A matching generic success consumes the click and preserves the existing destination. Without a tracked click, an exact, unique catalogue match can confirm the name of an already assigned destination. That confirmation updates the account name collection and refreshes the label while leaving the assignment intact. An unidentified name from a tracked click remains session-local until a destination is chosen. [Game and skill observations](game-and-skill-behavior.md)

The General option `milestoneSilentMode` defaults to 0 and uses the existing character settings and global defaults. In [HandleMilestoneChat](../../../src/MilestoneTracking.lua), a recognized bind still clears the pending click and queued uses. Setting the option to 1 skips only the automatic call to `OpenMilestoneManager(true)`. Named travel, generic success handling and manual review continue to work. A bind alone cannot identify the skill or replace its previous destination.

Observed names are stored separately under the Account-scope key TravelWindowII_MilestoneNames. Its version-1 document contains names[destinationId][language] entries with a latest name and a seen set of distinct names. IDs and schema versions are decimal strings. The character document TravelWindowII_Milestones keeps numeric bindings and history. The successful-use parser tags each observation with the language of the actual message. Catalogue lookups and collected names use that language even after a delayed load or later manual identification.

### Unbound skills

The player supplied the English error `You are not bound to any location.` for a skill before its first binding. The [map test](../../../tools/milestones/test_map_placement.py) replays this message and checks that the skill stays in the tray, that the error consumes the click, and that a later error cannot erase a known destination.

In all three languages the error has no actor or skill number. The parser accepts it on Error, Standard or PlayerCombat only after a recent TWII click with an unchanged skill version. An unidentified skill receives a session-only label. This creates no destination, account observation or Undo step. A bind message clears these temporary labels because it does not identify a slot. Missing replies expire without recording anything. The live error channels still need confirmation.

### French chat evidence

The player supplied the bind confirmation `Cet endroit se trouve désormais dans votre compétence point de repère.` The offline replay uses Standard and checks Silent Mode, player chat rejection, the multi-skill picker and the single-skill `/emp` action. Confirm the channel in the client.

The player supplied `Grotli a appliqué un bénéfice avec Retour à la maison Grotli.` for milestone 1 and `Kyariel a appliqué un bénéfice avec Retour à la maison 2 Kyariel.` for milestone 2. The recipient follows the skill name directly. The [offline replay](../../../tools/milestones/test_bindings.py) treats both as generic successes in PlayerCombat. It consumes only a matching click and leaves the saved destination and account names unchanged. The live category still needs confirmation.

The native French tooltip shows `Retourner à Celondim (Ered Luin)` and repeats `Celondim (Ered Luin)` as the current residence. This matches the confirmed [catalogue entry](../../../src/MilestoneData.lua) for TWII ID 141. The supplied success line `Basthelion a appliqué un bénéfice avec Retourner à Siège de la guilde des maîtres d'équipage (Umbar) Basthelion.` confirms the prefix and recipient placement. Offline replay resolves the French name to Swain's Guild-hall (TWII ID 337) and saves the observed name under FR.

The French client also reported `Vous n'êtes lié à aucun endroit.` before first binding. Offline replay checks the temporary **Non lié** label and preservation of an existing assignment.

### German chat evidence

The player supplied the German bind confirmation `Dieser Ort ist jetzt an Eure Markstein-Fertigkeit gebunden.` and the named success `Der Hios wandte "Vorteil" mit "Zurück nach: Celondim (Ered Luin)" auf den Hios an.`. Generic successes had the same surrounding text with `Zum 1. Heim zurückkehren` and `Zum 4. Heim zurückkehren`. The [Lua tests](../../../tools/milestones/test_bindings.py) replay these lines and check Celondim (TWII ID 141), actor and recipient, generic click consumption and separate German name storage. Confirm the live chat categories and any other article forms in the client. Only the supplied `Der … auf den …` form has evidence so far.

The player also reported `Ihr seid an keinen Ort gebunden.` before a purchased skill's first binding. Offline replay checks the temporary **Ungebunden** label and its removal after binding.

The name collection preserves alternatives for later catalogue review. A collected name changes displayed text and explicit A–Z comparisons. Saved skill order stays intact. A collection entry can improve later exact-name matching across characters. Undo restores the character assignment while leaving the source observations available for review.

With one learned milestone, both a new bind and `/trav milestones` open the comparison for its actual skill ID. **Use my location** runs the same native command as the multi-skill picker. The icon remains available for tooltip inspection. A unique match replaces the location row with the proposed destination. A timeout or unusable reply leaves the row available for another attempt.

With several learned milestones, the picker lists them in milestone-slot order. Clicking the text beside a native skill icon requests the player's location once. After native dispatch, a unique outdoor match opens the comparison with a proposed destination. A reply with no usable match or a two-second timeout opens the same comparison with guidance and Confirm disabled. Selecting the icon and choosing **Review selected skill** skips capture.

**Search catalogue** and **Forget binding** use the selected skill and its original binding version. Back restores the previous proposal without another location command. Forget requires a current record or observed label and a separate confirmation showing **Unidentified**. Undo and retrying an unsaved character write are available on the initial single-skill comparison or in the multi-skill picker. Older version-1 histories can contain two skills in one edit. Loading, previewing and undoing that edit still handles both skills together.

`OpenMilestoneManager` sets `fromBind` once per opening. Redrawing the picker preserves that flag through first-use storage initialization, retries and stale selections. The [single-skill test](../../../tools/milestones/test_bindings.py) reproduced a bind popup that stayed open after first-use setup in Classic and Mini. It now checks that confirmation closes the popup and that manual corrections after reload return to the single-skill comparison for Undo.

All milestone pages share a single window. When General options change the style, `OptionsPanel:SetMinimalUI` calls `MilestoneWindow:RefreshStyle` only for an open manager. It moves the active panel to a new native window before closing the old one. The panel owns the pending location update, so switching styles preserves the request, search text and confirmation callbacks. Closing the active window cancels the request. Mini uses the [same red square](../../../src/utils/UI.lua) as the main window. Classic uses its native close button. [Window implementation](../../../src/MilestoneWindow.lua)

A player reported seeing both forms for the same binding depending on whether its native tooltip had been displayed. The paired screenshots preserve the visible induction labels. They do not show combat chat. The fresh-session keyboard comparison is still open. [Tooltip report and reproduction](tooltip-loading.md)

## Catalogue and language

`src/MilestoneData.lua` is the authoritative catalogue for destination IDs, names, and name evidence status. [Catalogue evidence](catalogue-format.md)

The generated `MilestoneData.lua` holds destination records and multilingual place names. Its English, German and French names remain available for matching after the display language is selected. Milestone skill definitions stay in `SkillData.lua`. UI strings use `LocaleStrings.lua` and the existing language detector, with translations in English, German, French, Spanish and Russian.

The catalogue has 351 French and 351 German destination captions. Spanish and Russian each cover 333 and use English for the remaining entries. The 16 supplemental French/German captions provide display text. English, German and French have recorded game messages for automatic detection. Players can identify a milestone manually in the other supported languages. [Captions and regeneration instructions](../../../tools/milestones/README.md)

## Red Book enrichment, December 8

The December 8 English export has 351 records. Every record matches an existing marker using the game object template, a narrow coordinate tolerance and area context for coincident phases. Existing numeric IDs and precise outdoor positions are preserved. Its nearest-landmark captions are provisional. An exact, attributable successful-use message can corroborate a unique candidate. Catalogue rebuilds carry forward those captions and their evidence status, so the raw export is optional. [Regeneration instructions](../../../tools/milestones/README.md#red-book-input)

The file marks five records as indoors, while the supplied description mentioned eight. Those five IDs remain available for manual identification and saved bindings. Internal coordinates are omitted from runtime world positions and location suggestions. The Red Book audit records 77 nonzero-layer rows, whose presence can depend on active content. Duplicate outdoor captions include the localized coordinate-world name and position to distinguish phases.

The export reports Rhovanion for some markers that the existing coordinate-world data places in Gondor. Its region text is retained as source metadata, while existing coordinate-world IDs continue to drive position matching. RB record numbers remain in the original evidence file and are omitted from runtime data.

## Red Book exports, December 21

The English, German and French combined exports each contain 351 milestones and 129 Hunter camp sites. Offline comparison with the earlier milestone-only exports found identical shared fields for all 351 stones in each language. The numerical `regionNo` agrees with every catalogue coordinate world. It separates ten pairs with the same template and position in worlds 3 and 4, including Dol Amroth (122 and 213). The exporter sorts rows differently by language. Match using the inventory and numeric allocation ledger. [Importer](../../../tools/milestones/redbook.py) · [Map comparison](../views-and-settings.md#red-book-map-geometry)

The unmodified combined Milestones and Maps exports in all three languages are retained locally under ignored `inbox/redbook-2026-12-21/`. Keep the 129 camp sites for a separate Hunter feature. The milestone importer excludes them before matching and allocates no TWII milestone IDs to them.

Red Book describes Place as the nearest named landmark. Of 282 exact English Place matches, 279 also agree with both localized captions. For Gondamon (8), Walstow (105) and Faldham (302), German and French return the generic map-note strings `Kartennotiz-Fenster` and `Note de carte CP` at different distances from the English results. Preserve the reviewed names and evidence statuses. The generator strips the trailing `[fp]` grammar tag from translated territories, correcting the French and Spanish captions for The Wastes (78, 147, 210).

The full exports include block, cell and local X/Y/Z. The five indoor records have nonzero cells and all 346 outdoor records have zero cells. All 351 instance values are zero. The exported blocks match the reported indoor samples for Gath Forthnír (92) and Thorin's Hall (177). Their horizontal differences are about 0.012 and 0.013 coordinate units and their absolute Z differences are 0.07 and 0.05 respectively. These are offline comparisons with two player samples. Further client checks need to establish how to distinguish floors and instances. The catalogue keeps indoor destinations available for manual search.

## Screenshot evidence

| Original capture | What it records |
|---|---|
| [Kol Sákla skill tooltip](evidence/2026-11-21-kol-sakla-tooltip.png) | The player’s native tooltip supplies the destination name and territory for skill 2. |
| [Travel recovery passives](evidence/2026-11-21-travel-cooldown-passives.png) | The descriptions show which travel families each passive affects. The proposed cooldown feature has a [separate research note](cooldowns.md). |
| [Named induction](evidence/2026-11-22-beorninghus-named-induction.png) | A clipped destination-bearing induction label from the community report. |
| [Generic induction](evidence/2026-11-22-return-home-4-generic-induction.png) | The induction bar displays `Return Home 4`. |

## Client checks

The player confirmed in game that the single-skill comparison works with the **Use my location** row. The report did not specify the window style or cover every recovery path.

**December 15, 2026, same-character reload passed.** The player reported using three identification methods across all 11 milestone slots on one character. After reloading the plugin, all 11 slot-to-destination assignments and displayed labels were still present.

**December 15, 2026, named travel confirmed Kol Sákla.** After a successful trip, the player reported the TWII message `Milestone 2 now leads to Kol Sákla (Parth Rhavas, the Lothfold).` The earlier location capture and native tooltip identify catalogue destination 343. The confirmed name keeps its destination ID and coordinates. [Earlier location and tooltip evidence](game-and-skill-behavior.md)

**December 15, 2026, two indoor names confirmed.** The player reported `Kyareth applied a benefit with Return to Annâk-khurfu (Elderslade) on Kyareth.` TWII updated Milestone 4 to that name. This confirmed catalogue destination 62. The player also confirmed destination 230 as Hall of Vérnozal (Gundabad).

The player reported full `/loc` output in the indoor areas they tested and usable `;loc` output in newer Mordor zones where `/loc` did not work. The current picker uses only the slash command. Choose a catalogue entry when that command fails or the stone is indoors. Paired command samples at those sites are still needed to check the output fields and determine whether an indoor area name uniquely identifies the stone.

Source inspection found that MoorMap retains the indoor indicator and vertical offset `oz`, and can distinguish overlapping floors at Annâk-khurfu. Offline replay of the Gath Forthnír sample reproduced its normalized coordinates. TWII recognizes `cInside` and leaves identification to catalogue search. A future indoor match would need verified indoor candidates and enough context to reject ambiguous floors. A close interior coordinate does not establish a safe point on a world overview. [Coordinate research](research.md#5-coordinates-and-map-presentation)

**December 16, 2026, named travel confirmed Maergrind.** The player assigned destination 309 and reported `Kyareth applied a benefit with Return to Maergrind, The Noble Gate (Gundabad) on Kyareth.` The label stayed provisional during the client test. The offline harness reproduced that outcome when the success arrived without a tracked TWII click. The catalogue now uses the confirmed name, and the same chat message can confirm an assigned catalogue destination without a click.

**December 16, 2026, named travel confirmed Festival Grounds.** For destination 32, the player reported `Kyareth applied a benefit with Return to Festival Grounds (Bree-land) on Kyareth.` TWII displayed `Milestone 2 now leads to Festival Grounds (Bree-land).`

**December 16, 2026, named travel confirmed Gath Forthnír.** For destination 92, the player reported `Kyareth applied a benefit with Return to Gath Forthnír (Angmar) on Kyareth.` TWII displayed `Milestone 2 now leads to Gath Forthnír (Angmar).` The accompanying `/loc` output includes `r1 lx2008 ly1768 cInside ox92.83 oy-1.41 oz-47.71 h116.7`. The existing normalization yields 52.39295N, 54.46415E, about 0.012 coordinate units from the source marker. The full raw sample is in the local named-catalogue evidence.

**December 16, 2026, the native tooltip confirmed Thorin's Hall - The Great Hall (Ered Luin).** The `/loc` sample for destination 177 includes `r1 lx1944 ly2000 cInside ox-4.43 oy44.76 oz-198.28`. Normalization yields 75.82380N, 47.57785E, about 0.013 coordinate units from the indoor marker. The full raw sample is in the local named-catalogue evidence.

**December 16, 2026, destination 153 is blocked for name verification.** The player and a LOTRO forum post report that the Frostbluff milestone is unusable. The catalogue uses **Winter-home** as a provisional label. **Winter-home (Frostbluff)** is a possible native name awaiting a tooltip or named travel result. [Frostbluff forum report](https://forums.lotro.com/index.php?threads/sugar-plum-house-decorations.29012/post-270068)

**December 16, 2026, the native tooltip confirmed Dhol Têg (Heledhris, Rift of Shornshards).** For destination 19, the `/loc` output includes `r6 lx455 ly741 ox157.07 oy107.53 oz565.79`. Normalization yields 50.26235S, 101.21465W, about 0.021 coordinate units from the source marker. The full raw sample is in the local named-catalogue evidence.

**December 16, 2026, the native tooltip confirmed Dorngol (Heledhris, Rift of Shornshards).** For destination 83, the `/loc` output includes `r6 lx572 ly709 ox95.44 oy109.77 oz418.24`. Normalization yields 53.45115S, 89.52280W, about 0.011 coordinate units from the source marker. The full raw sample is in the local named-catalogue evidence.

**December 16, 2026, the native tooltip confirmed Kûs Chela (Nan Ogol, the Fell-vale).** The player reported a successful location capture for destination 310. The `/loc` output includes `r6 lx723 ly875 ox70.10 oy76.52 oz579.74`. Normalization yields 36.81740S, 74.44950W, about 0.035 coordinate units from the source marker. The full raw sample is in the local named-catalogue evidence.

Later native tooltip checks include Estolad Mernael (Mirkwood), Middlemead (Eastfold), Underharrow (Eastfold) and Hanamíku (The Hatokáli Fells). The catalogue carries the confirmations. At handoff its 61 provisional captions are the full local checklist. Seven are blocked: Frostbluff 153, inaccessible Hithaeglir 82/109/255/294, and off-map coordinates for 115/171. The 54 open entries are grouped by region in `inbox/milestone-name-checklist.md`.

Source inspection of the supplied account save found eleven English destination names, all matching the catalogue at the time. This corroborates account-scope storage for that file. Same-character binding persistence was checked separately by reloading the plugin.

The earlier trial has reported Classic and Mini capture, manual location capture, and independent destinations for skill 11 at Hobbiton-Bywater and skill 3 at the Twenty-first Hall. The production binding tests separately cover the new modules using simulated storage and UI. [Dated client observations](game-and-skill-behavior.md#november-prototype-tests-and-storage) · [Offline test instructions](../../../tools/milestones/README.md#run-the-binding-tests)

Earlier on November 25, 2026 the five production test groups passed under Lua 5.1 and all 46 plugin Lua files compiled. Rebuilding the pinned snapshot reproduced the contents of 15 outputs, including the numeric ID ledger and the two Lua tables. The generators now place their new paths in the Lua file headers.

The November 25 consolidation passed seven production test groups with all 44 plugin Lua files compiling. The tests load the actual language detector and UI resources in all five languages and check English matching after localization. All 351 IDs, English labels, geographic fields and translated place names match the earlier data. The combined generator reproduces five outputs byte-for-byte from both supported XML layouts.

The December 1 working version adds account-wide observed names and the two-click native quickslot picker. Ten offline test groups pass, with all 45 plugin Lua files compiling. Coverage includes delayed and failed account callbacks, retained alternative names, cross-character collection, language-aware display, complete eleven-icon ordering, first-click suppression and alias restoration.

The December 8 enrichment passes 16 offline tests. All 351 identities match one-to-one, 61 English captions change, and the 38 observed/reported names retain their earlier labels. Indoor positions, content layers, coincident phases and candidate matching have regression coverage.

The Lua 5.1 suite compiles the plugin and simulates the UI and character stores. Regenerating with the existing ledger and catalogue produced byte-identical Lua and ledger files using either December 21 English export or no Red Book export. The checks include picker row hit areas, comparison actions, missing or late location replies, catalogue selection, confirmed removal, Undo and catalogue identity preservation. Native rendering and mouse dispatch still need the client checks below.

The offline tests cover Silent Mode with one or several learned skills, a stale click before binding, named and generic travel, manual review, restoring prompts and a settings round trip.

The expanded Map View tests exercise catalogue placements, fresh-load exits, binding changes, tray fallback and resizing across all six Free Peoples maps. [Artwork measurements and pending client checks](../views-and-settings.md#milestone-quickslots-on-region-maps)

Use these in-game checks for regression testing and remaining client coverage.

1. With multiple learned milestones in Classic and Mini, click the row text at a known outdoor stone. Check for one location command, the correct Current and Record values and a native tooltip that matches the picker. Check that clicking the comparison icon restores it without casting. Open Search and go Back, then choose a different result. Check that the suggestion changes without another command. Verify Later and window close discard it. Confirm a change and check the list and both pulldown modes.
2. Log in to another character and confirm that the bindings are independent. Switch the client language and confirm the collected real name takes precedence over the catalogue caption.
3. With an identified skill, compare an attributable named success with a generic success and exercise Undo. Check the Account-scope collection after reload and record the raw message and tooltip exposure when available.
4. On a character with only Return Home learned, bind at a known stone. If first-use setup appears, complete it only for a new store. Check that the comparison opens directly and hovering over the skill shows its tooltip. Click **Use my location** once. Check for one location reply, a proposed destination and no visible Alias text. Confirm should close the popup. After reload, open `/trav milestones`, correct the destination via Search and verify the comparison stays open for Undo. Repeat with gaps in the learned slots. Try a held press, a drag or release outside the slot, switching selections, timeout, closing and reopening. Confirm that the picker neither casts the native travel skill nor applies a stale capture to a different slot.
5. Check missing and existing character files, including whether the client returns data immediately or calls back later. Verify that an unresolved read does not overwrite existing data and that changes made during a save appear after reload once acknowledged.
6. Check a timeout or an indoor location. Confirm should be disabled until a catalogue selection is made. Try Forget on an identified skill, go Back, then repeat and confirm. Verify the game binding is intact, Forget is disabled on the unidentified skill, and Undo restores the TWII record.
7. Switch Classic to Mini and back during catalogue search and confirmation. Check the position, typed filter, page, tooltip and buttons after each switch. Hover over the Mini red square and click it during a location request. Reopen the picker and check that no late reply changes the selection. Check the native Classic close button and the Mini square after resizing the main window.
8. Enable Milestone Silent Mode in General, reload the plugin and bind a stone. Check that the dialog stays closed and that using the skill through TWII updates its label on a named success. Open `/trav milestones` manually, turn Silent Mode off and verify the next binding opens the prompt.
