# Analysis — 20261226-112921

- **Addon:** RangeMaster 2.1.0 → 2.1.1 (release run)
- **Verdict:** green
- **Commit:** c102b25 (master)
- **Previous run:** 20261217-224016 (the 2.1.0 release run)

## Headline

This is the 2.1.1 release run. All four suites pass on a clean tree under the Retail profile, no function is above CCN 15, and there are no blind or crashed files ([`manifest.json`](manifest.json)), so all six release-gate conditions hold. The headless suite also passes under the Forever profile: 1008 passed, 1 skipped, 0 failed, 1009 total (console of `KA0S_KIT_CLIENT=forever lua tests/run.lua`, which writes no bundle). The perf suite now checks frame budgets, 55 of 55 within.

A first `--release 2.1.1` run at 663aafd (20261226-111805, set aside unrecorded) failed perf: the `presetPickerDismiss` budget held 134885 bytes against a 114400 ceiling, where the tree before the test/sim fixes measured 108469. The cause was a real bug. The preset picker recorded whether Test mode was on before it hid the skin picker, and the skin picker previews in Test mode, so a preset picker opened over the skin picker's preview turned Test mode back on at its close and the dismiss repainted the preview. c102b25 hides the skin picker first, with a new headless case that failed before the fix; the budget is back to 108469 bytes. This run measured that tree.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261217-224016 |
|---|---|---|---|---|
| lint | pass (gates the run and the commit) | 0 warnings / 0 errors in 127 files | [`lint.txt`](lint.txt) | 125 → 127 files |
| tests | pass (gates the run and the commit) | 1008 passed, 1 skipped, 0 failed, 1009 total (Retail). Forever: 1008 passed, 1 skipped, 0 failed, 1009 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 991 → 1009 cases |
| perf | pass (recorded; gates the tag, not the commit) | 15 scenarios, budgets 55/55 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | frame budgets new (none at the previous run); scenario bytes unchanged, ms higher under machine load |
| complexity | pass (recorded; gates the tag, not the commit) | see below | [`complexity.txt`](complexity.txt) | NLOC 30413 → 31188, functions 4511 → 4692; avg CCN 2.2 → 2.2, max 15 → 15 |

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

- **lint:** still 0/0; two more files in scope (125 → 127).
- **tests:** 991 → 1009 cases ([`test-cases.md`](test-cases.md)): the first-run pickers on the idle queue (e5766ad), the open timers (0b5a523), the pooled drag lists (4a1c043), the icon crop (7cbf533), the preset picker under Sim mode and over Test mode (TS3-1, TS3-2) and over the skin picker's preview (c102b25).
- **perf:** the same 15 scenarios ([`perf.txt`](perf.txt)). Bytes per iteration are unchanged in every scenario (`render.plates.rules` 7673.0, `container.render` 959.8); ms per iteration is 20 to 70 percent higher across the board, with the machine's eight slots busy with other batteries, so read it as load, not as a regression. New this run: 55 frame-budget checks (performance-§13) over the preset picker, the band set dialog, the debug console, perf panel, skin picker and the settings pages; all within.
- **complexity:** max CCN stays 15 and the warnings stay 0.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

Nothing newly crossed. `tests/test_settings_containers.lua` grew 1361 → 1407 with the pooled-list cases, past the 1,400 line. `modules/Container.lua`, `tests/test_range.lua` and `tests/test_settings_containers.lua` have now been accepted across four release runs and are owed a fix or a tracked deviation ID; `tests/test_modes.lua` is unchanged at 1129.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` (the owner delegated the answer to the run lead)
- **Files reviewed:** test-mode data: `core/SkinSetup.lua`, `defaults/BandSetPresets.lua`, `defaults/SpellSeeds.lua`, `modules/Elements_Number.lua`, `modules/Preview.lua`, `settings/Presets.lua`; simulator: `modules/Sim.lua`; suites: `tests/test_modes.lua`, `tests/test_sample_names.lua`, `tests/test_skin_picker_preview.lua`, `tests/test_sim_start_panel.lua`, `tests/test_settings_presets.lua`. The run lead added `settings/Presets.lua` and its suite, which the name heuristic missed: the preset picker previews on the real screen in Test mode.
- **Commits since the previous release touching them:** 1 by the heuristic's list (against 11 that touched `core/`, `modules/` or `settings/`; `<since>` is the `2.1.0-release` tag); 5 with the preset picker added (7fd905d, c102b25, e5766ad, 0b5a523, 91d1142)
- **Note:** Refreshed by the test and sim re-look of 2026-12-26 (`docs/test-sim/2026-12-26/`): `7fd905d` (TS3-1 + TS3-2 + TS3-3: `/rm preset` refused while Sim mode runs, a first-run showing held until the sweep stops, Test mode kept as found) and `7825e6a` (PRESET-7 in the Pending sign-off table). The release gate added `c102b25`, the same Test-mode rule for a picker opened over the skin picker's preview.

## Showcase

Showcase: captured at 5f91a74 (2026-12-13), 21 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. `modules/Container.lua`, `tests/test_range.lua` and `tests/test_settings_containers.lua`: split each, or record a tracked deviation ID for the length (anti-pattern #53).
2. c102b25 has a headless case and no smoke row: a row (a PRESET-8 candidate) is owed in `docs/smoke-tests.md` with its Result for the owner (`docs/pre-release-checklist/2026-12-26/02_OWED.md`).
