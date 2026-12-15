# Developer knowledge: travel cooldown discovery

Date: 2026-11-21. Status: proposed future feature, unimplemented.
Milestone context: [conversation learnings](game-and-skill-behavior.md).

## What the stakeholder supplied

The [passive-skill screenshot](evidence/2026-11-21-travel-cooldown-passives.png) shows:

| Passive | Milestone recovery reduction | Return To recovery reduction |
|---|---:|---:|
| Expedient Traveller | 25 minutes | 25 minutes |
| Hurried Traveller | 30 minutes | No Return To reduction stated |
| Returning Traveller | No milestone reduction stated | 30 minutes |

The stakeholder has the reductions and waits five minutes between milestone uses. All milestone skills share one cooldown. Some other skills have separate cooldowns. A cooldown-blocked milestone can still accept a click, but supplies no successful-use message. Cancellation also emits no successful-use message; another successful attempt requires another skill click.

The stakeholder reports no programmatic way to enumerate these passive skills. This is distinct from the unverified possibility of reading an active travel skill's resulting cooldown/reset time. No successful passive-enumeration method was established here.

## Inference is a constraint on possibilities

For eligible skills with the standard 60-minute base, under the screenshot's three-passive model:

```text
Milestone minutes = 60 - 30 * Hurried - 25 * Expedient
Return To minutes = 60 - 30 * Returning - 25 * Expedient
```

Each variable is 0 or 1. This yields possible cooldowns 60, 35, 30 and 5 minutes for each family. These formulas must not be applied to every travel skill before checking base durations, exceptions and groups.

| Reliable observation within one cooldown group | What can be concluded under that model |
|---|---|
| Two completed milestone uses at least 5 but less than 30 minutes apart | Milestone cooldown is 5 minutes: Hurried and Expedient are present. Returning remains unknown. |
| Milestone reuse from 30 to less than 35 minutes | Hurried is present. Expedient remains unknown; both 30- and 5-minute cooldowns fit. |
| Milestone reuse from 35 to less than 60 minutes | At least one relevant reduction is present; which one remains unresolved. |
| Milestone reuse after 60 minutes or more | No passive absence/presence can be concluded from that gap alone. |
| Eligible same-return-group reuse from 5 to less than 30 minutes | Returning and Expedient are present, provided this group has the standard base and reductions. |
| Two independent return skills used close together | No duration/reduction inference from their separation. |
| A gap shorter than the model permits, or contradictory observations | Review timing/group/model validity; do not invent a new passive state or downgrade existing knowledge silently. |

These are mathematical consequences of the stated model, not additional client acceptance. Exact boundaries need timestamp/induction/loading tolerance. A use gap bounds cooldown from above; it is not a measured cooldown. Maintain possible combinations and mark a passive present only when the retained evidence requires it. Long waits do not prove absence. A precise verified native cooldown duration could resolve combinations much faster.

## First experiment: active cooldown API

The [primary API dump](https://www.lotrointerface.com/forums/showthread.php?t=3886) lists `ActiveSkill:GetCooldown()`, `GetBaseCooldown()` and `GetResetTime()`. Inspected installed SequenceBars/Thurallor source calls `GetResetTime()` when checking skill readiness. These are source observations, not verification of current reduced travel cooldowns. The [existing milestone research](research.md) already identifies cooldown/reset access as supporting evidence rather than destination/slot proof.

Probe a known learned milestone and eligible return skill through `GetTrainedSkills()` before and after use, comparing native cooldown with readings. Check modifier application, shared milestone updates, cancellation, cooldown-blocked clicks, induction, post-loading delivery, readiness and reload. Do not assume an event or method is accurate because it exists. If reset time works reliably, countdowns should use that native information; inferred passive knowledge becomes a separate explanatory/persistence concern.

## Integration and lifecycle constraints

- Extend the existing shared observation path in a later scoped implementation. In the November 21 trial, named and generic success were distinguished from click attempts and gated by `TravelDebugEnabled`; return-skill tracking for this feature does not yet exist.
- Keep actual skill identity separate from display names and destinations. A generic `Return Home N` success can establish an attributable use without establishing a destination. A racial Return Home or unrelated benefit must not become a milestone use.
- Keep existing milestone replacement/clearing rules: a new TWII milestone click replaces attribution, and a non-milestone click clears it. Add a separate cooldown observation without weakening destination tracking or installing another chat listener.
- Define which return skills share cooldowns. A single `R` countdown is underspecified until then. Last-used return skill plus tooltip identity is a candidate; earliest-ready, latest-ready and an aggregate have different meanings.
- Establish cooldown start relative to cast/induction and success delivery. The benefit message arrives after travel; its receive time need not equal the cooldown start. Do not restart timers for canceled/cooldown-blocked attempts.
- Store character knowledge separately from global display options and the disposable numeric milestone checkpoint. Choose a versioned production store/save policy later. Do not add fields or autosaves to `TravelWindowII_MilestoneDebug`.
- Confirm whether clocks/cooldowns advance across logout and how reset-time values behave after reload. A raw `GetGameTime()` value is session correlation data, not automatically a durable deadline.
- Define coverage for native hotbars, other plugins and offline gaps. First-version TWII-only coverage is a proposal. Unknown state must not appear as an exact countdown or a verified ready state.
- Labels over the main toggle button must preserve click/menu/drag behavior and work at every size, opacity and visibility setting. Styling and ready/unknown states are still to be selected.

No API probe, return-group classification, passive inference, persistent cooldown state or main-button overlay was implemented. The feature is retained for later and does not block the current milestone acceptance tests.
