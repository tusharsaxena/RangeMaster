# RangeMaster v0.1.0: final summary (2026-12-08)

This summary is written as if every change in `02_PROPOSED_CHANGES.md` has landed and every check in
`03_SMOKE_TESTS.md` has passed. It is the record for the PR description, not a statement that any of
this has happened yet.

## Headline

Range Master now comes back correctly after being switched off in the middle of a fight. Previously it
kept believing it was in combat until the next pull, so "in combat only" displays stayed up and "out of
combat only" ones stayed hidden. The renderer's layout code, which had grown past the release gate's
complexity limit while the caption options were added, is split into small named steps behind
characterization tests, so v0.1.0 can be tagged. Several pieces of help text, documentation and lint
configuration that had drifted from the code are corrected. The Sim panel's pin moves into the library
where it belongs.

## Counts

Critical fixed: 0, High fixed: 1, Medium fixed: 3, Low fixed: 7.

F-003 and F-009 are fixed by a LibKa0s release and a re-vendor (M4). They count as fixed only once that
re-vendor commit lands here.

## Changes by theme

### A stand-up rebuilds every combat mirror from the client

- **What changed:** standing back up (the player's switch, or the end of a perf capture's suspended arm)
  now re-reads "in combat" from the client for the visibility rules, as the range ticker already did.
- **Why it mattered:** a stand-down taken in combat and released after it left the visibility rules in
  combat until the next fight, which broke every combat visibility rule, the out-of-combat opacity and
  unlocking.
- **Findings / changes:** F-001 / L-1.
- **Files:** `modules/Visibility.lua`, `core/LifecycleSetup.lua`, `tests/test_disabled.lua`,
  `docs/test-cases.md`, `README.md`.

### The renderer is back under the release gate

- **What changed:** container layout, paint and render, the color tile painter and the range "near"
  test are each split into named steps, and the container render suite is split by topic.
- **Why it mattered:** six functions above CCN 15 blocked the release tag (automated-tests-§3), and the
  render suite was 5 lines under the 1500-line cap.
- **Findings / changes:** F-002, F-004 / L-2, L-3, L-4.
- **Files:** `modules/Container.lua`, `modules/Range.lua`, `settings/Containers_Display.lua`,
  `tests/wow_mock.lua`, `tests/test_container_render.lua`, `tests/test_container_plates.lua`,
  `tests/test_container_layout.lua`, `docs/test-cases.md`.

### Wording and evidence that match the code

- **What changed:** `/rm pick` help and the README say to point and press Enter. The migration-failure
  line says it will retry instead of promising untouched data. Two unused globals left `.luacheckrc`.
  `docs/performance.md` states the rule path's cost per client from a dated run.
- **Why it mattered:** the help told players to click, which is what the picker was changed to avoid.
  The other three were claims the code or the numbers no longer backed.
- **Findings / changes:** F-005, F-006, F-007, F-010 / L-5, L-6, L-8.
- **Files:** `settings/Slash.lua`, `locales/enUS.lua`, `README.md`, `core/Database.lua`,
  `.luacheckrc`, `docs/performance.md`.

### Small correctness tidy-ups

- **What changed:** the steady-read path uses the same placeholder guard as the render path before
  reporting a band to the band sounds, and the frame picker forgets its callbacks when the addon stands
  down.
- **Findings / changes:** F-008, F-011 / L-7, L-8.
- **Files:** `modules/Container.lua`, `modules/FramePicker.lua`, a render test file,
  `docs/test-cases.md`, `README.md`.

### Library and collection

- **What changed:** LibKa0s-Sim-1.0 accepts `panel.close = false` (Sim minor 7, SimPanel minor 12).
  RangeMaster re-vendors that tag and drops its own reach into the panel's close button and
  `UISpecialFrames`. The re-vendor also closes the collection's class-2 minor split.
- **Findings / changes:** F-003, F-009 / U-1, U-2, L-9.
- **Files:** LibKa0s `LibKa0s/Sim.lua`, `LibKa0s/SimPanelRender.lua`. Here: `libs/LibKa0s/`,
  `tests/_kit/` (copy), `CLAUDE.md`, `modules/Sim.lua`.

## API and behavior changes

- `/rm help`'s `pick` line has new wording, under a new locale key.
- The migration-failure chat line has new wording.
- Behavior: after a stand-down taken in combat, the displays follow their out-of-combat rules as soon as
  the addon stands up out of combat.
- No new or renamed verbs, settings paths, schema rows or SavedVariables keys.

## Saved-variable and migration notes

None. `NS.SCHEMA_VERSION` stays 6.

## Deprecated-API migrations

None.

## Performance impact

No performance-tagged change. Today's offline figures are recorded in `01_FINDINGS.md` as the baseline
the M3 refactor is compared against within one run.

## Test and complexity movement

- Tests: 900 → 903 passed plus the L-2/L-3 characterization cases. `docs/test-cases.md` and the README
  badge move in each commit that moves the count.
- Complexity, for the release run's regeneration to confirm: warnings 6 → 0, max CCN 37 → 15 or less.
  `docs/automated-tests/RESULTS.md` is regenerated at release, not here.

## Known follow-ups

- KickCD composes the same Sim pin by hand. It takes the same L-9 change after its own re-vendor.
- `docs/automated-tests/` has no run since `20261118-100423`, 176 commits behind. The release run
  refreshes it.

## Verification evidence

- `03_SMOKE_TESTS.md` with its sign-off table filled in.
- The commit range on `feat/2026-12-08-collection-sweep` (RV-RM-01 … RV-RM-14), plus the LibKa0s
  release tag for U-1.

## Suggested PR description

```
RangeMaster: review fixes (2026-12-08 review)

- F-001 (High): Visibility re-reads the combat state on stand-up; a stand-down
  taken in combat and released after it no longer leaves the displays in combat.
- F-002/F-004: Instance:Layout, Paint, Render, Range.Near and paintTile split
  into named steps behind characterization tests (CCN warnings 6 -> 0, the
  release gate); the container render suite split by topic.
- F-005/F-006/F-007/F-010: /rm pick help and README say "point and press Enter";
  migration-failure wording; two unused luacheck globals dropped;
  performance.md ratios per client.
- F-008/F-011: steady-path placeholder guard for band sounds; FramePicker.Stop
  clears its callbacks.
- F-003/F-009: re-vendor LibKa0s <tag> (Sim panel.close = false); Sim pin moved
  into the library.

Tests: 900 -> 903+ passing, docs/test-cases.md and badge updated per commit.
Review bundle: docs/reviews/2026-12-08/
```
