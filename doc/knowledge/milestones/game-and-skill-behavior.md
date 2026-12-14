# Game and skill learnings from the milestone implementation conversation

The November 21 observations below were collected against the debug trial. For the current feature and save behavior, use the [milestone reference](README.md).

Date: 2026-11-21. Consolidated developer reference for this conversation.
The [cooldown notes](cooldowns.md) cover the separate cooldown research.

Later recorded client evidence takes precedence over older research assumptions. Reported client results, source inspection, offline checks and future requirements are separate evidence classes.

Follow-up received 2026-11-22: [tooltip-loading and use-text evidence](tooltip-loading.md) records a community-reported same-skill comparison, the keyboard-only reproduction addendum and preserved induction screenshots. This supplements the November 21 evidence below; no new TWII game test was performed.

## Binding and identity

- The game owns the native binding. TWII records or repairs its own knowledge; picking, forgetting, clearing or loading plugin records does not rebind the game skill.
- `This location is now bound to your milestone skill.` reports a rebind, not acquisition of a new skill. The English body supplies neither the selected slot nor the destination. Its current raw server-category allowlist remains unconfirmed; the successful-use category below does not automatically establish the bind category.
- Reuse the established learned-skill matcher. Supported slot identity comes from canonical skill metadata, not a duplicated ID array, catalogue order, highest learned slot, tooltip text or consecutive numbering. Slots can be gapped. Eleven supported definitions are enabled; slots 12–16 remain excluded, with no new availability conclusion from this conversation.
- Normal TWII travel keeps native skill shortcuts. Remember the actual clicked skill for attribution; location capture is confined to the picker and explicit manual LOC. A single learned skill identifies the slot by exclusion, but the selected production fast path and explicit bind confirmation remain unfinished.

## Attempts, successful travel and cooldowns

- A click is an attempt. Canceled travel emits no successful-use message. A milestone on cooldown can sometimes still be clicked and tracked, but likewise emits no successful-use message.
- A subsequent successful travel attempt requires another skill click. Each new TWII milestone click replaces the prior attempt. A non-milestone TWII click clears milestone attribution, even when that other skill later emits a similar benefit message. The earlier overlapping-attempt quarantine was removed following this clarification.
- Milestones share one cooldown. Some other skills have separate cooldowns, so another available skill can succeed while milestones remain unavailable. Shared cooldown changes do not identify a particular milestone slot.
- The stakeholder's milestone cooldown is five minutes with reductions. The [passive screenshot](evidence/2026-11-21-travel-cooldown-passives.png) establishes the three named reductions and their scope; [cooldown developer notes](cooldowns.md) separate those facts from future inference/API experiments.
- Successful use may correct only the actually used skill. A mistaken previous selection in another row remains unresolved until that row's own later evidence or guarded manual repair. Never infer a swap, restore another row or treat missing success as a negative binding verdict.
- Current attribution is session-local, expires outside 0–30 seconds, consumes accepted success and rejects an intervening changed row. This debug window length has offline coverage; it is not a universal proof of attribution or native-hotbar coverage.

## Actual chat format and parser lessons

- Named successful-use events were reported only after successful travel in the game's Combat - Player channel. November 21 raw traces supplied **ChatType=34**. Code retains `Turbine.ChatType.PlayerCombat`, not a hardcoded numeric category.
- The visible body can hide native colour markup. The recorded payload includes `Kyareth applied a <rgb=#FFFF00>benefit</rgb> with Return to Hobbiton-Bywater (The Shire) on Kyareth.` Native RGB tags can be inline, not just an outer wrapper. The old expected literal prefix consequently rejected a valid use.
- Lua `%q` quotes strings but leaves angle brackets intact; Shell chat can render the tags inside a quoted diagnostic. Literal `\x3C`/`\x3E` diagnostic escapes exposed the actual payload. The copied rendered line had concealed this difference.
- The local parser strips only balanced six-hex-digit RGB spans, preserving their text, then validates the complete actor/benefit envelope, literal local actor and recipient, supported skill/destination form, controls, markup and parentheses. Arbitrary/unknown/unbalanced markup remains rejected. Kyareth is a supplied example, never a hardcoded identity. Display timestamps are not part of the API message.
- The original skill-10 failure showed a 16-second click/success interval and Ingarûma text, but no raw event was supplied for that attempt. Do not retrospectively assign the confirmed skill-11 RGB cause to it. Later skill-11 recordings independently established category delivery, the inline-formatting cause and the repaired live mapping.
- Candidate tracing is broader than acceptance: containing `Return` can trigger diagnostics, but only the trusted full-message/click chain may update a row. A pasted/re-delivered diagnostic must not recurse or authorize a binding.

On November 21 at 09:14:51, the unambiguous raw capture showed the RGB tag around `benefit` and the parser rejected the prefix. At 09:20:03, the same formatted body in category 34 passed after the fix, 12 displayed seconds after the skill-11 click. The debug table mapped skill 11 to Hobbiton-Bywater and removed the guess marker. The reported two-skill follow-up independently retained skill 3 at the Twenty-first Hall.

## Generic success and a separately named tooltip

The stakeholder supplied this actual API body in category 34 after using skill 2:

```text
Kyareth applied a <rgb=#FFFF00>benefit</rgb> with Return Home 2 on Kyareth.
```

This is successful-use evidence without destination/territory text. The [native tooltip screenshot](evidence/2026-11-21-kol-sakla-tooltip.png) separately shows **Return to Kol Sákla (Parth Rhavas, the Lothfold)** and “Second home location - Kol Sákla (Parth Rhavas, the Lothfold).” The name includes **á**. The tooltip also shows a 10-second induction and five-minute cooldown for that observed skill. This screenshot does not demonstrate a Lua API returning the dynamic tooltip text or prove every travel skill has those timings.

The stakeholder initially attributed the discrepancy to unfinished map/milestone implementation in the newest expansion. The recordings establish this concrete chat/tooltip difference; they do not independently establish the full game-side cause or map accuracy. The later [November 22 community report](tooltip-loading.md) offers a different explanation: Cube obtained generic and named forms for the same skill 4/Beorninghús binding before and after displaying its native tooltip. Quickslot placement alone reportedly does not load destination data. The addendum proposes keyboard-only activation without tooltip hover and reports induction/combat label agreement. Local reproduction, cache lifetime and the original Kol Sákla cause remain unconfirmed; both successful-use forms must remain supported.

The local diagnostic now accepts only an exact supported generic English form matched to the actual pending skill ID, with the same category/actor/recipient/age/row guards. It consumes the click and reports:

```text
Milestone use debug: Milestone 2: success observed; destination unavailable. Existing binding unchanged.
```

It changes no destination, ID, evidence or model revision and does not confirm a guess. Duplicate generic delivery or a later named message cannot reuse that consumed click. The exact-message regression failed before the fix and passes offline; **the new diagnostic still needs a client replay**. It adds no automatic tooltip reading or location request.

## Coordinates and geographic labels

- Manual LOC at the reported stone supplied `Mordor (Outer): Kol Sákla: 51.9S, 59.1W`. The debug text resolver selected world 6 and one nearby marker: destination **343**, Shalar Bayan / Parth Rhavas, the Lothfold, at `-51.87612, -59.07469`, distance 0.0348.
- Marker 343's Shalar Bayan label is explicitly `geoAreaFallback`. Area, dungeon, territory and LOC context are not automatically exact milestone names. The later tooltip provides separate native-name evidence for Kol Sákla; no catalogue rename, numeric-ID reassignment or marker-to-skill binding was implemented.
- Manual LOC is comparison-only and has no selected skill. Do not attach its result to skill 2 merely because a travel event appears nearby in the diagnostic log.
- Hobbiton-Bywater remains destination **194**. Mini picker capture reported `31.4S, 71.1W`, world 1, one nearby marker and distance 0.0025. The guessed English skill text and later native successful-use text agreed for that reported case.
- Diagnostic distances/radii remain uncalibrated for production. Rounded coordinate/world/context matching and a nearest geographic label do not supply proof of exact identity. Preserve the destination-ID ledger and existing fallback exclusions.

## Picker and window interaction findings

- The user confirmed picker capture in both Mini and Classic. At rest icons retain native skill tooltips. The first click selects and installs an Alias; the second click on the same icon performs tokenized location capture. A double-click is two rapid clicks and works accordingly.
- Right-click behavior, drag behavior, single-click selection, switching selection to another skill and restoration of native skill quickslots/tooltips were reported correct. The full held-press, release-outside, close/reopen, debug-off/unload and native event-order matrix remains incomplete.
- The picker closes on a later update after usable capture, preserving Alias/control lifetime during native dispatch. This implementation mechanism has offline checks; do not enlarge reported client acceptance beyond the supplied tests.
- Milestone diagnostics and checkpoint acknowledgements now use the existing scrollable LOC/debug output, newest first, retaining up to 100 session entries across window closure. Background diagnostics do not open the window; explicit acknowledged checkpoint clear discards old output. Full native rendering/scrolling acceptance remains pending.
- Unload destroys plugin UI. Redundant explicit unload closes/pending-click cleanup were removed; store shutdown remains necessary to invalidate asynchronous work. Turbine libraries remain unchanged.

## Current test and storage boundary

| Compact test | Reported client result |
|---|---|
| 1 — picker capture | Passed in Mini and Classic; Mini explicitly exercised skill 11 at Hobbiton-Bywater. |
| 2 — picker edge behavior | Partial pass for the interactions listed above. |
| 3 — independent destinations | Passed for skill 11 at Hobbiton-Bywater and skill 3 at the Twenty-first Hall in Moria. No exact native territory suffix or numeric destination ID was supplied for skill 3. |
| 4 — manual LOC | Passed as comparison-only. |
| 5 — reload/character/settings isolation | Pending. The stakeholder plans to test and must wait five minutes between milestone uses. |
| 6 — cleanup/no autosave | Pending. |

Debug checkpoints are explicit Character-scope `load|save|clear|status` commands using only numeric identities/evidence/version metadata, encoded invariantly. They are separate from global options. Load replaces session rows; clear destroys the session set and checkpoint. Initialize a fresh disposable store **clear → acknowledgement → load before collecting records**. Preserve an existing set with an acknowledged save before reload. If save is unavailable, do not clear or load over unsaved observations. Debug-on, ordinary travel, options and unload do not autosave this experiment. A delayed callback does not prove a write was canceled or completed.

The previously executed combined offline suite passed with **44 Lua files** compiling, covering parser/attribution, two-row model, output and asynchronous checkpoint cases. It used stubbed storage; real PluginData disk/callback/character/settings behavior remains pending. This documentation harvest did not rerun the harness or perform a game test.

## Implementation lessons and remaining scope

Canonical skill input/generated definitions now carry `milestoneSlot`, removing the second ID list and fixed-count assumption. The headless tracking model separates observations from UI/store coordination. Current localization consumes/removes EN tables, so generic English parsing uses its explicit grammar and supported slot metadata rather than another retained name registry. See the [skill regeneration notes](../../../tools/milestones/skill-metadata.md) for preserving slot numbers.

The later [production implementation](README.md) added confirmation, numeric character bindings, history and account-wide name observations. The November diagnostic prototype results apply to the trial described above. Companion character import and the [cooldown overlay](cooldowns.md) remain research topics.
