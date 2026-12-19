# Instructions

## maintained documentation

When closing out a feature, extract the durable findings and decisions into the maintained documentation. Put player actions and expected results in `MANUAL.md`. Put source evidence, technical decisions, limitations, and pending client checks in `doc/knowledge/`. Keep these instructions for working rules that apply across tasks. Use those destinations in place of tracked planning transcripts.

Distinguish source inspection, offline tests, and reported client results. Keep relevant original screenshots beside the knowledge they support and describe whether they show a prototype or the final behavior. Keep raw research inputs in their ignored local directories.

Use `src/MilestoneData.lua` as the authoritative catalogue for milestone destination IDs and names. Use `confirmed` for names with native evidence or an unambiguous wiki match. Use `unconfirmed` for provisional names. Milestone screenshots supplied for verification are temporary inputs.

Keep learned skill IDs, TWII destination IDs and upstream marker IDs distinct. Carry forward the numeric allocation ledger and reserve retired destination IDs. Review changed source marker IDs before allocating new destinations. Use the place name directly in player-facing captions. Keep the local checklist focused on provisional captions. Record name confirmations in the catalogue and update the checklist by destination ID.

## map view changes

Keep travel skill IDs and map placements aligned between `data/skill_input.toml` and the runtime table in `src/SkillData.lua`. Use a 5 px grid for new or changed shortcut coordinates. Confirm which map copies should remain, and check spacing with both class and reputation skills visible. Keep saved `MapType` IDs stable when adding or reordering region buttons. Use the existing hotspot table for region links, and verify an exit on the saved starting map after a fresh plugin load, before clicking a region button.

For milestone Map View work, derive placement from the current character's identified destination. Treat the coordinate world, `MapType` and the artwork's pixel coordinates as separate values. Calibrate per artwork before placing shortcuts. Keep physical positions separate from visual offsets and require a verified representative point for an indoor destination.

## repository workflow

Search open and closed issues before filing an enhancement. Use the configured project SSH remote for Git operations and verify pushed refs. For a signed commit, use the project deploy key with command-scoped signing settings. GitHub CLI access and the repository deploy key are separate. Report the exact CLI error if it blocks requested issue or release work.

Keep documentation-only integrations separate from milestone implementation edits in the game checkout. Verify the commit paths and the resulting branch ancestry before reporting the merge.

## skills

use the skills found in the `.skills` directory

use the `lotro-plugins-development-skill` only for main plugin implementation work
(Lua source, XML UI/layout, plugin runtime behavior)

for repository infrastructure tasks (for example GitHub Actions, CI/CD, docs, release automation, tooling), do not use that skill unless explicitly requested

default rule: if a task does not modify plugin Lua/XML behavior, do not apply `lotro-plugins-development-skill`

## code style

when writing code, do not use ; to end lines as a convention

## changelog data style

when adding lines to changelog and changelogdata, the strings should have a prefix of either major: for major features, feat: for enhancements and minor features, fix: for changes which address behavior that was not as intended
they need to be sorted with major coming first, feat second, fix last

## release metadata workflow

for release metadata tasks, always update and stage (without committing unless explicitly requested) these files:

- `CHANGELOG.md`
- `src/ChangelogData.lua`
- `TravelWindowII.plugin`
- `TravelWindowII.plugincompendium`
- `doc/lotroforums.txt`
- `doc/lotrointerface.txt`

build release notes from commits since the last release tag and keep changelog prefixes to `major:`, `feat:`, `fix:`

in `doc/lotroforums.txt` and `doc/lotrointerface.txt`, include release notes only for the latest version; link to `CHANGELOG.md` for older release history instead of repeating it

For a requested release build, verify the merged `main` commit and matching metadata before creating the tag. Push the tag, dispatch `release.yml` with that exact tag, and confirm the draft contains the expected archive and changelog. Track draft creation and publication as separate outcomes.

## LOTRO Lua limits

utility classes found in turbine folder can be used but should be considered libraries we cannot change
