# Analysis — 20270101-154915

- **Addon:** RangeMaster 2.2.0 → 2.3.0 (release run)
- **Verdict:** green
- **Commit:** fe471e4 (feat/2026-12-30-pre-release)
- **Previous run:** 20270101-144458 (the second bundle for 2.3.0)

## Headline

This is the third bundle for 2.3.0, made because the debug check's DC-1 to DC-3 (`4d65070`) changed two modules after the second. The tree was clean and the version is not bumped yet. **The release gate passed:** all four suites pass, no function is above CCN 15, and no file is blind or crashed ([`manifest.json`](manifest.json)). The headless suite passes under both client profiles. Nothing newly crossed a threshold.

| Gate | Result | Detail |
|---|---|---|
| Lint | PASS | 0 warnings / 0 errors in 139 files |
| Tests | PASS | 0 failed of 1085 (Retail) |
| Forever tests | PASS | 0 failed of 1085 |
| Perf | PASS | 15 scenarios, budgets 56/56 |
| Complexity | PASS | ran; lizard 1.24.0 |
| CCN <= 15 | PASS | 0 functions over 15, max CCN 15 |
| Sighted | PASS | blindFiles 0, crashedFiles 0 |

## Suites

| Suite | Status | Result | Artifact | Moved since 20270101-144458 |
|---|---|---|---|---|
| lint | pass (gates the run, the commit and the tag) | 0 warnings / 0 errors in 139 files | [`lint.txt`](lint.txt) | no change |
| tests | pass (gates the run, the commit and the tag) | 1084 passed, 1 skipped, 0 failed, 1085 total (Retail). Forever: 1084 passed, 1 skipped, 0 failed, 1085 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 1081 → 1085 cases |
| perf | pass (recorded; gates the tag, not the commit) | 15 scenarios, budgets 56/56 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same checks, same ceilings |
| complexity | pass (recorded; gates the tag, not the commit) | see below | [`complexity.txt`](complexity.txt) | larger, no denser |

| Metric | Value |
|---|---|
| Total NLOC | 34185 |
| Functions | 5121 |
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

- **lint:** did not move.
- **tests:** four more cases ([`test-cases.md`](test-cases.md)). Two in `test_debug_login.lua` cover `4d65070`: a band set that stays through a spec change says why, once per change, and one that moves says one line. Two in `test_spec_reach.lua` came with `f43ef1d`: a sweep on each Retail spec's own ranges, and a spec change under Test mode and a held sweep. What the client shows is for smoke row BANDS-48, which is the owner's.
- **perf, scenarios:** bytes per iteration are the same in all 15 ([`perf.txt`](perf.txt)). The timings went both ways (`render.plates.quiet` 0.137 → 0.117 ms, `render.plates.rules` 0.499 → 0.509 ms). The game client was running, so these timings may read high and small moves say nothing about the code.
- **perf, frame budgets:** 56 checks, 0 over. Apart from the milliseconds, one figure differs: `presetPickExpert` reads 473560 bytes, 320 fewer. The largest first open is `presetPickerFirstOpen` at 3.462 ms of 100, and the largest other check is `containersRailDisplay` at 3.642 ms of 32. Each check is also held to ceilings on bytes, API calls, frames and widgets, which matter more here because the mocks understate what a frame costs in the client.
- **perf, ceilings:** none was raised. `bandSetDialogNewFirstOpen` (174699 of 175300 bytes) and `bandSetDialogNew` (133207 of 133800) are still close to theirs, so one more shipped band set would reach them.
- **complexity:** 34030 → 34185 NLOC and 5095 → 5121 functions, while the average CCN (2.2) and the maximum (15) did not move.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/BandSets.lua` | 1027 | accepted, first release |
| 1000–1500 (on notice) | `modules/Container.lua` | 1267 | already tracked as RM-28 |
| 1000–1500 (on notice) | `settings/BandSets.lua` | 1002 | accepted, first release |
| 1000–1500 (on notice) | `tests/test_modes.lua` | 1230 | already tracked as RM-28 |
| 1000–1500 (on notice) | `tests/test_range.lua` | 1343 | already tracked as RM-28 |

No file in the band changed length. The full dispositions, with where each file would be split, are in [`RESULTS.md`](../RESULTS.md). The three bundles for 2.3.0 count as one release run for a disposition's shelf life (`automated-tests-§6`), so the two accepted files are at their first of three.

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. The newest bundle, `docs/test-sim/2027-01-01-2/`, was made for this release, after `4d65070`. It looked at that delta only and rests on `docs/test-sim/2027-01-01/` for the rest.
- **Files reviewed:** the delta: `modules/BandSetChoice.lua`, `modules/Diagnostics.lua` and `tests/test_debug_login.lua`. Standing from the earlier bundles: test-mode data: `core/RangeMaster.lua`, `core/SkinSetup.lua`, `defaults/BandSetPresets.lua`, `defaults/SpellSeeds.lua`, `modules/Preview.lua`, `modules/Container.lua`, `modules/Anchors_Nameplate.lua`, `modules/Elements_Number.lua`, `modules/Presets.lua`, `settings/Presets.lua`; simulator: `modules/Sim.lua`, `modules/Sounds.lua`; suites: `tests/test_modes.lua`, `tests/test_sample_names.lua`, `tests/test_skin_picker_preview.lua`, `tests/test_sim_start_panel.lua`, `tests/test_settings_presets.lua`, `tests/test_spec_reach.lua`.
- **Commits since 2.2.0-release touching them:** 22 for the standing list. One is new since the last run: `f43ef1d`, which touches only `tests/test_spec_reach.lua`.
- **Note:** nothing to fix and nothing left for later. `4d65070` adds log and report text, which no mode draws. The three P3 rows of `docs/test-sim/2027-01-01/` (two suite cases and a doc line) were closed in `f43ef1d`, and changed no sample data or scenario.

## Actions

1. `modules/Container.lua`, `tests/test_modes.lua` and `tests/test_range.lua`: split before 1500 lines (RM-28).
2. `modules/BandSets.lua` and `settings/BandSets.lua`: split if they keep growing. A fix or a tracked ID is owed if either is still accepted at its third release. The last analysis said "third release run" and counted bundles; releases are what count.

Its third action, the line in `docs/known-limitations.md`, was done in `f43ef1d`.
