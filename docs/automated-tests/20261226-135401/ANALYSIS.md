# Analysis — 20261226-135401

- **Addon:** RangeMaster 2.1.1 → 2.2.0 (release run)
- **Verdict:** green
- **Commit:** 71452a3 (master)
- **Previous run:** 20261226-112921 (the 2.1.1 release run)

## Headline

This is the 2.2.0 release run. The owner ruled on 2026-12-26 that every addon ships as 2.2.0, so the release made today as 2.1.1 is re-versioned to 2.2.0 with no code change of its own. All four suites pass on a clean tree under the Retail profile, no function is above CCN 15, and there are no blind or crashed files ([`manifest.json`](manifest.json)), so all six release-gate conditions hold. The headless suite also passes under the Forever profile: 1008 passed, 1 skipped, 0 failed, 1009 total (console of `KA0S_KIT_CLIENT=forever lua tests/run.lua`, which writes no bundle). The perf suite checks frame budgets, 55 of 55 within.

Since the 2.1.1 run measured c102b25, three commits landed: the 2.1.1 bump itself, a reworded 2.1.1 row in the README, and the pre-release record after the bump and the CurseForge sync. None touches code, and every figure but the timings is identical to the previous run.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-112921 |
|---|---|---|---|---|
| lint | pass (gates the run and the commit) | 0 warnings / 0 errors in 127 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass (gates the run and the commit) | 1008 passed, 1 skipped, 0 failed, 1009 total (Retail). Forever: 1008 passed, 1 skipped, 0 failed, 1009 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged at 1009 cases |
| perf | pass (recorded; gates the tag, not the commit) | 15 scenarios, budgets 55/55 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | bytes unchanged; ms lower on a quieter machine |
| complexity | pass (recorded; gates the tag, not the commit) | see below | [`complexity.txt`](complexity.txt) | unchanged |

| Metric | Value |
|---|---|
| Total NLOC | 31188 |
| Functions | 4692 |
| Avg NLOC / function | 6.3 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 4 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite is a clean pass.

## What moved

- **lint:** still 0/0 in 127 files.
- **tests:** unchanged at 1009 cases ([`test-cases.md`](test-cases.md)); the one skip is the same case as before.
- **perf:** the same 15 scenarios ([`perf.txt`](perf.txt)) with the same bytes per iteration (`render.plates.rules` 7673.0, `container.render` 959.8). Every ms figure is lower than the 2.1.1 run's (`render.plates.rules` 0.720 → 0.550 ms, `container.render` 0.168 → 0.112 ms), which ran with the machine busy; read it as load, not as a gain. All 55 frame-budget checks are within.
- **complexity:** identical to the previous run: max CCN 15, 0 warnings, 0 blind files.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

Nothing newly crossed, and no file moved: the same 4 files sit in the band at the same line counts. `modules/Container.lua`, `tests/test_range.lua` and `tests/test_settings_containers.lua` (1407, past the 1,400 line) are still owed a fix or a tracked deviation ID; `tests/test_modes.lua` is unchanged at 1129. Their dispositions in `RESULTS.md` record the 2.2.0 run.

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-26, by the 2.2.0 re-version (the owner delegated the answer to the run lead). This carries the 2.1.1 release run's answer forward.
- **Files reviewed:** test-mode data: `core/SkinSetup.lua`, `defaults/BandSetPresets.lua`, `defaults/SpellSeeds.lua`, `modules/Elements_Number.lua`, `modules/Preview.lua`, `settings/Presets.lua`; simulator: `modules/Sim.lua`; suites: `tests/test_modes.lua`, `tests/test_sample_names.lua`, `tests/test_skin_picker_preview.lua`, `tests/test_sim_start_panel.lua`, `tests/test_settings_presets.lua`.
- **Commits since the 2.1.1 release run touching them:** 0
- **Note:** the 2.1.1 run recorded Refreshed by the test and sim re-look of 2026-12-26 (`docs/test-sim/2026-12-26/`: `7fd905d`, `7825e6a`) and the release gate's `c102b25`. No code has changed since, so that refresh still stands.

## Showcase

Showcase: captured at 5f91a74 (2026-12-13), 21 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. `modules/Container.lua`, `tests/test_range.lua` and `tests/test_settings_containers.lua`: split each, or record a tracked deviation ID for the length (anti-pattern #53).
2. c102b25 has a headless case and no smoke row: a row (a PRESET-8 candidate) is owed in `docs/smoke-tests.md` with its Result for the owner (`docs/pre-release-checklist/2026-12-26/02_OWED.md`).
