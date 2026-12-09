# Analysis — 20261209-194649

- **Addon:** RangeMaster 0.1.0
- **Verdict:** green
- **Commit:** 82e206f (feat/2026-12-09-addon-polish)
- **Previous run:** 20261208-110215

## Headline

Green on both client profiles. Lint is 0/0 over 122 files, and the headless suite passes 934 of 935 cases with 1 skip on Retail (this bundle) and again under `KA0S_KIT_CLIENT=forever`. Perf ran 15 scenarios and complexity was sighted (0 blind, 0 crashed). Since the previous run, 50 commits back at `1fc6f10`, two functions have crossed CCN 15 (`OnSlash` at 18 in `settings/Slash.lua`, a test body at 16 in `tests/test_settings_containers.lua`). Neither blocks a commit. Both block the next tag, so both are dispositioned **Peel next**.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261208-110215 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 122 files | [`lint.txt`](lint.txt) | files 120 → 122; still 0/0 |
| tests | pass | 934 passed, 1 skipped, 0 failed, 935 total (Retail). Forever profile, no bundle: 934 passed, 1 skipped, 0 failed, 935 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 906 → 935 (+29); skip count unchanged at 1 |
| perf | pass | 15 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | scenario set unchanged (15); bytes/iter identical on every scenario |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | warnings 0 → 2, max CCN 15 → 18 |

Figures are from [`manifest.json`](manifest.json). The Forever row comes from `KA0S_KIT_CLIENT=forever tests/_kit/run-automated-tests.sh --suite tests --no-bundle`, run at the same commit right after this bundle. It writes no artifact, so its figures are the console's (`clients-§6`).

| Metric | Value |
|---|---|
| Total NLOC | 28472 |
| Functions | 4208 |
| Avg NLOC / function | 6.4 |
| Avg CCN | 2.2 |
| Max CCN | 18 |
| Avg tokens / function | 54.0 |
| Warnings (CCN > 15) | 2 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 3 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The complexity run is sighted (`blindFiles` 0, `crashedFiles` 0). Both warnings are real measurements and both are regressions against the previous run's 0, not newly measured functions. The kit was already sighted at 20261208-110215.

**tests — 1 skip.** This is the same skip the previous runs carried, [`tests.txt`](tests.txt) line 881: the diagnostics-contract opt-out case, skipped because this addon keeps the default (`Kit.diagnostics.enablesLogging` is not false). It is pre-existing and by design, and it is counted in neither passed nor failed. At the release gate it is NOT EVALUATED.

**complexity — 2 warnings (recorded; gates the tag, not the commit).** [`complexity.txt`](complexity.txt) lines 4344–4345:
- `OnSlash@397-417@./settings/Slash.lua`, CCN 18, 19 NLOC. This is the stub dispatcher. Since the previous run it took the `isPerfHeld` refusal line (b6b5bd8, adopting LibKa0s v1.129.0's Slash descriptor). The score comes from dense guarding (`type(d.isEnabled) == "function" and ...`, `(d.aliases or {})`, `msg or ""`), not from tangled control flow.
- `(anonymous)@565-623@./tests/test_settings_containers.lua`, CCN 16, 40 NLOC. This is the `test_label_tab` case body. The `and`/`or` guards in its row loop and its `type(when.equals) == "table" and ... or` default push it over.

## What moved

- **lint:** 0/0 both runs, and the file count rose 120 → 122 as source was added. The exclusions are unchanged (7 paths, listed in `RESULTS.md` `## Lint`).
- **tests:** 906 → 935 cases (+29), from the commits since `1fc6f10` (settings rework, the LibKa0s v1.129.0 re-vendor and its adoptions, RNG-11/14/17). Failures stayed at 0 and skips at 1.
- **perf:** the same 15 scenarios ran in both runs, and bytes/iter is identical in every one (for example `render.plates.rules` at 7673.0, `container.render` at 959.8). ms/iter is lower on most scenarios (`render.plates.rules` 0.66281 → 0.49006, `render.quiet` 0.06639 → 0.04490). With allocation unchanged, that reads as host timing variance, not a code change. Previous figures come from the 20261208-110215 `RESULTS.md` perf table, these from [`perf.json`](perf.json).
- **complexity:** NLOC 27697 → 28472 and functions 4093 → 4208, so the addon grew. Avg NLOC moved 6.3 → 6.4 and avg tokens 53.8 → 54.0. Avg CCN held at 2.2, so density did not rise. Max CCN went 15 → 18 and warnings 0 → 2 (the two functions above). Band files went 4 → 3: `settings/BandSets.lua` (now 982) and `tests/test_container_render.lua` (now 878) left the band, and `tests/test_settings_containers.lua` (1187) entered it. Blind and crashed files stayed at 0.

## Complexity watch list

| Function | CCN | Location | Disposition |
|---|---|---|---|
| `(anonymous)` | 16 | `tests/test_settings_containers.lua` | **Peel next.** Newly crossed. The `test_label_tab` body is assertion-dense guarding, not tangle. Split the slash round-trip into its own case before the next tag. |
| `OnSlash` | 18 | `settings/Slash.lua` | **Peel next.** Newly crossed with b6b5bd8's `isPerfHeld` guard. This is dense guarding. Hoist the down/held refusal into one helper before the next tag. |

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Container.lua` | 1132 | accepted (carried forward). The renderer in one file; split the layout block out before 1500. |
| 1000–1500 (on notice) | `tests/test_range.lua` | 1343 | accepted (carried forward). Case count, not tangle. |
| 1000–1500 (on notice) | `tests/test_settings_containers.lua` | 1187 | accepted. Newly entered the band with the settings rework's cases. This is case count, not tangle; new Containers-page cases go to a sibling suite file before 1500. |

No **Accepted** entry has reached its shelf life. The two carried entries were first accepted at 20261208-110215, a non-release run, and none of 0.1.0's release runs listed a band file. Neither entry has been carried across any release run yet.

## Actions

1. `settings/Slash.lua` `OnSlash` (CCN 18): bring it to 15 or below before the next version bump, for example by hoisting the `down`/`held` refusal into one local helper. `/dev-copilot:bump-version` will refuse the tag otherwise (`automated-tests-§3`). This is new here; it has no deviation ID or review finding.
2. `tests/test_settings_containers.lua` `test_label_tab` (CCN 16): split the `/rm set`/`reset` round-trip out into its own case before the next version bump, for the same release-gate reason. This is new here.
3. This is not a release run (`release` is null in [`manifest.json`](manifest.json)), so the bundle carries no `## Preview and simulation data` section (`automated-tests-§5` makes it release-only). The preview-mode *Kept current at every release* re-look is owed at the next release run, together with the v2.129.0 rulings that bind from the addon's first release after v2.129.0 (the test-strip marker for a non-simulator preview; no invented game-content id handed to the client).
