# Analysis — 20270101-022123

- **Addon:** RangeMaster 2.2.0 → 2.3.0 (release run)
- **Verdict:** green
- **Commit:** 20e2f47 (feat/2026-12-30-pre-release)
- **Previous run:** 20261226-135401 (the 2.2.0 release run)

## Headline

This is the release run for 2.3.0, made before the version bump, on a clean tree. **The release gate passed:** all four suites pass, no function is above CCN 15, and no file is blind or crashed ([`manifest.json`](manifest.json)). The headless suite passes under both client profiles. Two files newly crossed 1000 lines, `modules/BandSets.lua` and `settings/BandSets.lua`; neither blocks the release.

| Gate | Result | Detail |
|---|---|---|
| Lint | PASS | 0 warnings / 0 errors in 137 files |
| Tests | PASS | 0 failed of 1075 (Retail) |
| Forever tests | PASS | 0 failed of 1075 |
| Perf | PASS | 15 scenarios, budgets 56/56 |
| Complexity | PASS | ran; lizard 1.24.0 |
| CCN <= 15 | PASS | 0 functions over 15, max CCN 15 |
| Sighted | PASS | blindFiles 0, crashedFiles 0 |

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-135401 |
|---|---|---|---|---|
| lint | pass (gates the run, the commit and the tag) | 0 warnings / 0 errors in 137 files | [`lint.txt`](lint.txt) | 127 → 137 files |
| tests | pass (gates the run, the commit and the tag) | 1074 passed, 1 skipped, 0 failed, 1075 total (Retail). Forever: 1074 passed, 1 skipped, 0 failed, 1075 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 1009 → 1075 cases |
| perf | pass (recorded; gates the tag, not the commit) | 15 scenarios, budgets 56/56 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 55 → 56 budget checks |
| complexity | pass (recorded; gates the tag, not the commit) | see below | [`complexity.txt`](complexity.txt) | larger, no denser |

| Metric | Value |
|---|---|
| Total NLOC | 33341 |
| Functions | 5063 |
| Avg NLOC / function | 6.2 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 53.1 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 5 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The one skipped case is the diagnostics contract's opt-out case, which does not apply because this addon keeps the default; the case above it covers the default ([`tests.txt`](tests.txt)). The Forever figures come from the console of `KA0S_KIT_CLIENT=forever lua tests/run.lua`, run straight after this bundle; that run writes no bundle.

## What moved

- **lint:** still 0/0, over 10 more files.
- **tests:** 66 more cases ([`test-cases.md`](test-cases.md)). 37 are in the six new debug suites and 9 in `test_settings_words.lua`. The Display half of `test_settings_containers.lua` is now its own suite, `test_settings_containers_display.lua`.
- **perf, scenarios:** bytes per iteration are the same as in the 2.2.0 run in all 15 ([`perf.txt`](perf.txt)), so the range ticker and the renderer allocate no more than before. Most timings are lower (`render.plates.rules` 0.550 → 0.432 ms); read that as machine load, not as a gain.
- **perf, frame budgets:** 56 checks, 0 over. The new one is `generalTabSimulator`. The largest first open is `presetPickerFirstOpen` at 2.696 ms of 100, and the largest other check is `presetPickExpert` at 2.563 ms of 32. Each check also holds ceilings on bytes, API calls, frames and widgets.
- **perf, ceilings:** several count ceilings were raised for this release, each with its cause in `tests/perf.lua` (`b055031`, `2c22f1a`, `a73627f`, `03067c7`): the sound sliders, the Simulator tab, Tool window scale and the longer diagnostics report. No time budget moved. The largest jumps, `containersDisplayTabDot` (295483 → 625259 bytes) and `containersDisplayTabLayout` (317350 → 646790), are put down there to one table doubling among the ten iterations.
- **complexity:** 31188 → 33341 NLOC and 4692 → 5063 functions, while the average CCN (2.2) and the maximum (15) did not move. The addon grew; it did not get denser.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/BandSets.lua` | 1022 | newly crossed; accepted, first release run |
| 1000–1500 (on notice) | `modules/Container.lua` | 1267 | already tracked as RM-28 |
| 1000–1500 (on notice) | `settings/BandSets.lua` | 1002 | newly crossed; accepted, first release run |
| 1000–1500 (on notice) | `tests/test_modes.lua` | 1230 | already tracked as RM-28 |
| 1000–1500 (on notice) | `tests/test_range.lua` | 1343 | already tracked as RM-28 |

The full dispositions, with where each file would be split, are in [`RESULTS.md`](../RESULTS.md). `tests/test_settings_containers.lua` left the band: it was split in `172c2eb`.

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. Read from `docs/test-sim/2026-12-31-2/`, made for this release; its look still held when this run started.
- **Files reviewed:** test-mode data: `core/RangeMaster.lua`, `core/SkinSetup.lua`, `defaults/BandSetPresets.lua`, `defaults/SpellSeeds.lua`, `modules/Preview.lua`, `modules/Container.lua`, `modules/Anchors_Nameplate.lua`, `modules/Elements_Number.lua`, `modules/Presets.lua`, `settings/Presets.lua`; simulator: `modules/Sim.lua`, `modules/Sounds.lua`; suites: `tests/test_modes.lua`, `tests/test_sample_names.lua`, `tests/test_skin_picker_preview.lua`, `tests/test_sim_start_panel.lua`, `tests/test_settings_presets.lua`.
- **Commits since 2.2.0-release touching them:** 20
- **Note:** the newest look found nothing to change and left nothing for later. The two looks before it in this release (`docs/test-sim/2026-12-30/`, `docs/test-sim/2026-12-31/`) added suite cases, smoke rows and doc lines (`e4ed8bd`, `35fc522`), with no change to the data or the scenario.

## Actions

1. `modules/Container.lua`, `tests/test_modes.lua` and `tests/test_range.lua`: split before 1500 lines (RM-28).
2. `modules/BandSets.lua` and `settings/BandSets.lua`: split if they keep growing. New here; a fix or a tracked ID is owed if either is still accepted at its third release run.
