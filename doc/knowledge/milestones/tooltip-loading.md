# Tooltip loading, induction labels and successful-use text

Received: 2026-11-22. Source: stakeholder-supplied Discord transcript, two attached screenshots and a subsequent keyboard-only reproduction addendum. The transcript gives times of day but no absolute message dates or canonical Discord message links. This date records receipt, not the date of the Discord experiments. No external source lookup or independent game test was performed for this documentation update.

See the [earlier generic-use trace](game-and-skill-behavior.md#generic-success-and-a-separately-named-tooltip) and the [research history](research-history.md#generic-successful-use-text-without-a-destination).

## Evidence and attribution

| Source | Supplied observation or explanation | Evidence limit |
|---|---|---|
| Hyos, 21:47 and 08:22 transcript entries | Skill 2 bound to Kol Sakla produced `Return Home 2` in successful-use text, despite a destination-bearing native tooltip. Skill 11 at Hobbiton-Bywater produced the named form. Hyos rejected the suggestion that the used skill was unapplied and proposed checking whether the discrepancy concerned skill 2 rather than the destination. | Stakeholder observations, not a controlled comparison of the same skill/binding. The supplied transcript's place spelling is informal; retain the earlier native-tooltip spelling **Kol Sákla (Parth Rhavas, the Lothfold)** separately. |
| whiterabbit963, 01:11 | Asked whether the skill was in the unapplied state. | A diagnostic question, not evidence that an unapplied skill was used. |
| Cube, 11:42 | Reported testing a fresh session with skill 4 bound to Beorninghús. Fast activation before displaying its tooltip produced the generic form; activation after hovering long enough to display the tooltip produced the destination-bearing form. | Community runtime report supplied by the stakeholder; not independently repeated by TWII. |
| Cube's explanation | The client reportedly loads destination data on demand. Hovering until the native tooltip appears loads that data; merely putting the skill in a quickslot is insufficient. Both induction and combat text reportedly depend on this state. | Reported mechanism. Client internals, other loading triggers and cache scope/lifetime have not been established. |
| Two attached screenshots | One induction bar visibly starts `Return to Beorninghús (The Vales …)`; the other displays `Return Home 4`. | Direct visual evidence of two induction labels. The named label is clipped. Neither image shows combat chat, tooltip display, the preceding input sequence or a fresh-session boundary. |
| Later addendum, speaker not identified in the supplied text | Put the skill in a quickslot and activate only through keyboard shortcuts, avoiding tooltip hover, to reproduce without depending on click speed. The induction message reportedly consistently matches the combat message. | Community reproduction advice and consistency claim, not an independently validated universal guarantee. Keyboard input by itself does not establish whether destination data was already loaded. |

Correction received November 25: Hyos retracted the report of owning twelve milestone skills and confirmed the eleven definitions in SkillData.lua.

## Supplied successful-use examples

Hyos contrasts these rendered combat lines in the transcript:

```text
Kyareth applied a benefit with Return to Hobbiton-Bywater (The Shire) on Kyareth.
Kyareth applied a benefit with Return Home 2 on Kyareth.
```

Cube reports the following pair for the same skill/binding, before and after displaying the tooltip:

```text
Affodil applied a benefit with Return Home 4 on Affodil.
Affodil applied a benefit with Return to Beorninghús (The Vales of Anduin) on Affodil.
```

These are transcript-rendered lines, not raw API captures. They supply no new ChatType or markup evidence. The earlier November 21 Kyareth recording separately establishes category 34 and inline RGB for that recorded event; do not transfer those raw-payload facts to Cube's unrecorded API events.

## Interpretation and TWII implications

The new report supplies a same-skill/same-destination explanation for both generic and named success forms. Missing destination text must not be treated as proof of a newest-region defect, a broken particular milestone slot, an unapplied skill or missing native binding. The earlier newest-expansion explanation was a stakeholder hypothesis; the loading explanation is now a useful alternative, not a retrospectively confirmed cause of the Kol Sákla event. The transcript does not establish the cause of any separate region-6/map-name problem.

Keep both forms as expected possible successful-use input. A trusted, attributable generic success still reports destination unavailable, consumes the matching click and preserves all existing binding data, evidence and model revision. It does not confirm a guess. A destination-bearing success can update only its properly attributed used row under the existing checks. An induction label is useful for observing this experiment; it is not proof of completed travel or a new Lua event/API source.

Do not require the player to hover before ordinary travel, assume the picker has warmed every skill's destination data, or add tooltip scraping, synthetic input, location capture or catalogue changes. Native tooltip visibility still does not demonstrate that Lua `SkillInfo` exposes the dynamic destination.

The keyboard-only recipe concerns native quickslot activation. Native-hotbar travel has no automatic TWII slot attribution in the current prototype. A native generic message alone must not be attached to an old TWII click. Record native text behavior separately from any later test of a supported, freshly tracked TWII activation. No keyboard-tracking behavior was implemented here.

## Pending reproduction and unknowns

This comparison remains unverified locally.

1. Start a fresh game client with the pointer away from the native slot. Record the build, locale, skill, unchanged binding and any earlier tooltip exposure. A plugin reload alone may leave game state intact.
2. Use the native keyboard shortcut without hovering. Capture the induction label and, after success, the combat line with its category and raw markup if available.
3. Wait for the shared cooldown, display the native tooltip and activate the same skill and binding by keyboard again. Compare both labels. Repeat from another fresh client to test reproducibility.
4. Evaluate TWII reconciliation separately using a fresh click within TWII. Native keyboard activation does not establish a TWII click. A generic message consumes its matching attempt, so any later named comparison requires its own attributed activation.

Still unknown: which other actions load destination data; whether loading is per skill, binding or destination; whether it persists across travel, UI closure, rebind, relog or client restart; whether every client locale behaves alike; and whether induction/combat labels always agree. A reload or relog must not be assumed to reset the relevant cache without observation.

## Preserved screenshots

The supplied files were copied unchanged; local names describe their visible contents rather than a proven before/after sequence.

![Destination-bearing induction label, visibly clipped](evidence/2026-11-22-beorninghus-named-induction.png)

![Generic Return Home 4 induction label](evidence/2026-11-22-return-home-4-generic-induction.png)

Original attachments: `codex-clipboard-5e9c63d1-2fb9-4a32-b5fb-17702751c810.png` (named) and `codex-clipboard-a35eea67-9687-48c5-bdec-d672d79af99b.png` (generic). The supplied media.discordapp.net URLs are expiring attachment links, not canonical message permalinks. The local copies above are the retained visual evidence.

| Local copy | SHA-256, identical to supplied attachment |
|---|---|
| `2026-11-22-beorninghus-named-induction.png` | `6c7c6c0bde261752779525d3d7b32fbf961c7a49a9734d35c0229baedb4476e9` |
| `2026-11-22-return-home-4-generic-induction.png` | `f1bedc2d30a54066f0bc5a97f8cff708e65f5e8ee78208ccbbdd9d1716923b05` |
