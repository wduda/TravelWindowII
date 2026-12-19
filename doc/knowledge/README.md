# Travel Window II developer knowledge base

This knowledge base records how LOTRO and its plugin environment behave, the evidence behind those observations, and the reasons for implementation decisions. Player instructions are in the [user manual](../../MANUAL.md).

The milestone implementation notes describe the code under review in [PR #332](https://github.com/wduda/TravelWindowII/pull/332).

## Start here

| Topic | What it explains |
|---|---|
| [Game behavior](game-behavior.md) | Native skill bindings, successful-use messages, tooltip loading, locations and content layers. |
| [Plugin environment](plugin-environment.md) | Lua and Turbine constraints, quickslot events, persistence, localization and verification. |
| [Views and settings](views-and-settings.md) | Shared settings, Mordor map calibration and connectors, and the basis for milestone Map View placements. |
| [Design decisions](design-decisions.md) | Stable identities, saved ordering, observed names, catalogue evidence and the two-click picker. |
| [Milestone implementation](milestones/README.md) | Current data structures, source coverage, recorded observations and pending client checks. |

## Research and maintenance

- [Milestone API and data research](milestones/research.md) records source inspection, feasibility findings and unresolved questions.
- [Catalogue format and provenance](milestones/catalogue-format.md) explains the runtime catalogue, source matching and stable IDs.
- [Research history](milestones/research-history.md) retains the dated findings and decisions.
- [Milestone maintenance tools](../../tools/milestones/README.md) document reproducible generation and offline verification.

## Recording new knowledge

Record the game build and client language when known, the action taken and the observed result. Distinguish a reported client result, source inspection, an offline test and an inference.

Keep original screenshots under the topic's evidence directory and link them beside the finding they support. Treat screenshots supplied to verify individual milestone names as temporary inputs. Credit community reports and retain their uncertainty. Update the relevant behavior or decision page when new evidence resolves an open question.
