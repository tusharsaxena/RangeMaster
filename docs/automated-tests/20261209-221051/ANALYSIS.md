# Analysis — 20261209-221051

- **Addon:** RangeMaster 0.1.0
- **Verdict:** green
- **Commit:** 9c7ad5d (feat/2026-12-09-addon-polish)
- **Previous run:** 20261209-194649

## Headline

Green on both client profiles, and the release gate's complexity condition holds again. Lint is 0/0 over 122 files. The headless suite passes 936 of 937 cases with 1 skip on Retail (this bundle) and again under `KA0S_KIT_CLIENT=forever`. Perf ran 15 scenarios. Complexity is sighted (0 blind, 0 crashed) with 0 functions above CCN 15 and max CCN 15. The two functions the previous run warned on were split by 9c7ad5d. This run is labeled `release gate`. It is not a `--release` record (`release` is null in [`manifest.json`](manifest.json)): no version was bumped and no tag was cut.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-194649 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 122 files | [`lint.txt`](lint.txt) | unchanged (0/0, 122 files) |
| tests | pass | 936 passed, 1 skipped, 0 failed, 937 total (Retail); Forever 936 passed, 0 failed, 1 skipped, 937 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 935 → 937 cases (+2) |
| perf | pass | 15 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | scenario set unchanged (15); bytes/iter identical on every scenario |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | warnings 2 → 0, max CCN 18 → 15 |

Figures are from [`manifest.json`](manifest.json). The Forever row comes from `KA0S_KIT_CLIENT=forever tests/_kit/run-automated-tests.sh --suite tests --no-bundle`, run at the same commit right after this bundle. It writes no artifact, so its figures are the console's (`clients-§6`).

| Metric | Value |
|---|---|
| Total NLOC | 28547 |
| Functions | 4218 |
| Avg NLOC / function | 6.4 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 54.1 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 3 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The complexity run is sighted (`blindFiles` 0, `crashedFiles` 0).

**tests — 1 skip.** This is the same skip the previous runs carried, [`tests.txt`](tests.txt) line 883: the diagnostics-contract opt-out case, skipped because this addon keeps the default (`Kit.diagnostics.enablesLogging` is not false). It is pre-existing and by design, and it is counted in neither passed nor failed. At the release gate it is NOT EVALUATED.

## What moved

- **lint:** unchanged, 0/0 over 122 files.
- **tests:** 935 → 937 cases (934 → 936 passed, skips held at 1, failed held at 0). Both new cases come from 9c7ad5d. The first is `slash verbs: the stub dispatcher's refusals — disabled first, then the perf hold, live verbs never`, a characterization of the degraded build's stub `OnSlash`, written before the split. The second is `settings: test_label_tab_rows`, which carries the assertions split out of `test_label_tab`, so no assertion was added or dropped there. See [`test-cases.md`](test-cases.md).
- **perf:** the same 15 scenarios ran, and bytes/iter is identical in every one (for example `render.plates.rules` at 7673.0, `container.render` at 959.8). ms/iter rose on most scenarios (`render.plates.rules` 0.49006 → 0.56110, `render.quiet` 0.04490 → 0.05550). The host was busy: other bounded runs held every slot while this run queued. With allocation unchanged and no runtime file changed since the previous run (9c7ad5d touches the library-free stub in `settings/Slash.lua` and tests only), that reads as host timing variance, not a code change. Previous figures come from the 20261209-194649 `RESULTS.md` perf table, these from [`perf.json`](perf.json).
- **complexity:** NLOC 28472 → 28547 and functions 4208 → 4218, mostly the new characterization case. Avg CCN held at 2.2 and avg NLOC at 6.4. Avg tokens moved 54.0 → 54.1. Max CCN went 18 → 15 and warnings 2 → 0. The stub `OnSlash` moved its disabled/perf-held refusal into a local `refusal` helper, and `test_label_tab` split into two cases. Band files held at 3 (`tests/test_settings_containers.lua` 1187 → 1194). Blind and crashed files stayed at 0.

## Complexity watch list

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Container.lua` | 1132 | accepted — the renderer in one file, grown by RNG-2's named helpers; split the layout block out before 1500 |
| 1000–1500 (on notice) | `tests/test_range.lua` | 1343 | accepted — case count, not tangle |
| 1000–1500 (on notice) | `tests/test_settings_containers.lua` | 1194 | accepted — newly entered the band with the 2026-12-09 settings rework's cases; case count, not tangle; new Containers-page cases go to a sibling suite file before 1500 |

## Actions

1. Nothing in this bundle blocks the release gate (`automated-tests-§3`): all four suites pass and `suites.complexity.warnings` is 0. `/dev-copilot:bump-version` still produces its own `--release X.Y.Z` run before the tag, and that run's manifest is the one it evaluates.
2. That release run owes the `## Preview and simulation data` section (`automated-tests-§5`, preview-mode *Kept current at every release*), together with the v2.129.0 rulings that bind from the addon's first release after v2.129.0 (the test-strip marker for a non-simulator preview; no invented game-content id handed to the client). This is carried from the previous run's Actions and was not done here.
