# Analysis — 20270101-144458

- **Addon:** RangeMaster 2.2.0 → 2.3.0 (release run)
- **Verdict:** green
- **Commit:** 546299d (feat/2026-12-30-pre-release)
- **Previous run:** 20270101-022123 (the first release run for 2.3.0)

## Headline

This is the second release run for 2.3.0, made because RangeMaster#25 (per-spec spell lists and band sets, `4cb9103`, `546299d`) changed the code after the first. The tree was clean and the version is not bumped yet. **The release gate passed:** all four suites pass, no function is above CCN 15, and no file is blind or crashed ([`manifest.json`](manifest.json)). The headless suite passes under both client profiles. Nothing newly crossed a threshold.

| Gate | Result | Detail |
|---|---|---|
| Lint | PASS | 0 warnings / 0 errors in 139 files |
| Tests | PASS | 0 failed of 1081 (Retail) |
| Forever tests | PASS | 0 failed of 1081 |
| Perf | PASS | 15 scenarios, budgets 56/56 |
| Complexity | PASS | ran; lizard 1.24.0 |
| CCN <= 15 | PASS | 0 functions over 15, max CCN 15 |
| Sighted | PASS | blindFiles 0, crashedFiles 0 |

## Suites

| Suite | Status | Result | Artifact | Moved since 20270101-022123 |
|---|---|---|---|---|
| lint | pass (gates the run, the commit and the tag) | 0 warnings / 0 errors in 139 files | [`lint.txt`](lint.txt) | 137 → 139 files |
| tests | pass (gates the run, the commit and the tag) | 1080 passed, 1 skipped, 0 failed, 1081 total (Retail). Forever: 1080 passed, 1 skipped, 0 failed, 1081 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 1075 → 1081 cases |
| perf | pass (recorded; gates the tag, not the commit) | 15 scenarios, budgets 56/56 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same checks, one byte ceiling raised |
| complexity | pass (recorded; gates the tag, not the commit) | see below | [`complexity.txt`](complexity.txt) | larger, no denser |

| Metric | Value |
|---|---|
| Total NLOC | 34030 |
| Functions | 5095 |
| Avg NLOC / function | 6.3 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 53.2 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 5 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The one skipped case is the diagnostics contract's opt-out case, which does not apply because this addon keeps the default; the case above it covers the default ([`tests.txt`](tests.txt)). The Forever figures come from the console of `KA0S_KIT_CLIENT=forever lua tests/run.lua`, run straight after this bundle; that run writes no bundle.

## What moved

- **lint:** still 0/0. The two new files are `tests/test_spec_reach.lua` and its data, `tests/spec_reach.lua`.
- **tests:** six more cases ([`test-cases.md`](test-cases.md)). Five are the new `test_spec_reach.lua`, which walks all 40 Retail specs from 1 to 60 yd on a build's own data; four of its five cases return at once under Forever, which has no specs. The sixth is in `test_bandset_choice.lua`, where "a respec never moves the assignment" also became "a shipped set follows the spec, and an edited or chosen one stays". These prove the code against the build's data. What the client really reports is for smoke rows RANGE-22 to RANGE-25 and BANDS-47 to BANDS-49, which are the owner's.
- **perf, scenarios:** bytes per iteration are the same in all 15 ([`perf.txt`](perf.txt)), so the range ticker and the renderer allocate no more than before. The timings are higher (`render.plates.rules` 0.432 → 0.499 ms). The game client was open during this run, so this run cannot say whether any of that is the code.
- **perf, frame budgets:** 56 checks, 0 over, each also held to ceilings on bytes, API calls, frames and widgets. The largest first open is `presetPickerFirstOpen` at 3.147 ms of 100, and the largest other check is `containersStructuralWrite` at 3.951 ms of 32.
- **perf, ceilings:** one was raised, `bandSetDialogCopy`, 103700 → 106500 bytes (`546299d`). The dialog lists the three new shipped sets and now reads 104961. The same cause takes `bandSetDialogNewFirstOpen` to 174699 of 175300 and `bandSetDialogNew` to 133207 of 133800, so one more shipped set would reach those ceilings. No time budget moved.
- **complexity:** 33341 → 34030 NLOC and 5063 → 5095 functions, while the average CCN (2.2) and the maximum (15) did not move.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/BandSets.lua` | 1027 | accepted, first release (its second run); 1022 → 1027 |
| 1000–1500 (on notice) | `modules/Container.lua` | 1267 | already tracked as RM-28 |
| 1000–1500 (on notice) | `settings/BandSets.lua` | 1002 | accepted, first release (its second run) |
| 1000–1500 (on notice) | `tests/test_modes.lua` | 1230 | already tracked as RM-28 |
| 1000–1500 (on notice) | `tests/test_range.lua` | 1343 | already tracked as RM-28 |

The full dispositions, with where each file would be split, are in [`RESULTS.md`](../RESULTS.md).

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. The newest bundle, `docs/test-sim/2026-12-31-2/`, was made for this release but **before** `4cb9103`, so it does not cover RangeMaster#25. For `4cb9103` and `546299d` this step read the code and the suites itself, and made no new `docs/test-sim/` bundle.
- **Files reviewed:** the bundle's list: test-mode data: `core/RangeMaster.lua`, `core/SkinSetup.lua`, `defaults/BandSetPresets.lua`, `defaults/SpellSeeds.lua`, `modules/Preview.lua`, `modules/Container.lua`, `modules/Anchors_Nameplate.lua`, `modules/Elements_Number.lua`, `modules/Presets.lua`, `settings/Presets.lua`; simulator: `modules/Sim.lua`, `modules/Sounds.lua`; suites: `tests/test_modes.lua`, `tests/test_sample_names.lua`, `tests/test_skin_picker_preview.lua`, `tests/test_sim_start_panel.lua`, `tests/test_settings_presets.lua`. Read for the two commits: what they changed in the first four, `modules/Range.lua` and `modules/BandSetChoice.lua`, with `modules/Preview.lua`, `modules/Sim.lua` and the mode cases they play through.
- **Commits since 2.2.0-release touching them:** 21 (the bundle's list). One is new since the last run, `4cb9103`; `546299d` touches only `tests/perf.lua`.
- **Note:** neither commit needs a change to the sample data or the sweep.
  - **The new band sets.** `test_sim_draws_every_shipped_band` takes every set in `defaults/BandSetPresets.lua`, so it already covers Devourer, Outlaw and Caster Druid, and it passes: the sweep draws every band of each, by spell and by yards.
  - **The per-spec spell lists.** The sweep asks each band's rule through `NS.Range.Anchor`, which now answers from the spec's list, so by the code a Devourer's sweep ends its range at 25 yd, as live play does. No suite case plays a sweep on a spec's own list: `test_sim_draws_every_shipped_band` puts its own reach in.
  - **Test mode** still draws its fixed 20–25 yd placeholder by the set's yards. By the code, on an unedited Outlaw set that is OOR, because its shipped RANGE band ends at 20 yd. That is correct for the set; the sweep shows the other bands.
  - **A spec change that swaps the set** has no sweep step of its own, and needs none: the swapped set draws like any other. `docs/known-limitations.md` explains a talent, rank or form change but does not name this one. That missing doc line is a P3 and is left for later.

## Actions

1. `modules/Container.lua`, `tests/test_modes.lua` and `tests/test_range.lua`: split before 1500 lines (RM-28).
2. `modules/BandSets.lua` and `settings/BandSets.lua`: split if they keep growing. A fix or a tracked ID is owed if either is still accepted at its third release run.
3. `docs/known-limitations.md`: add a spec change that swaps the band set to the features with no sweep step. New here.
