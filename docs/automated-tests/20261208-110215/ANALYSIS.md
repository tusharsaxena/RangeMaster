# Analysis — 20261208-110215

- **Addon:** RangeMaster 0.1.0
- **Verdict:** green
- **Commit:** 1fc6f10 (feat/2026-12-08-collection-sweep)
- **Previous run:** 20261118-100423

## Headline

All four suites pass on a clean tree (`manifest.json`, `"dirty": false`), recorded for RNG-2 of the
2026-12-08 collection sweep so `RESULTS.md` describes the tree again: the previous row was 183
commits behind HEAD. No function is above CCN 15 and no file is blind or crashed, so this tree meets
the release gate's complexity half (`automated-tests-§3`). It is **not** a release record
(`"release": null`): the 0.1.0 release run belongs to `/dev-copilot:bump-version` at the tag. Four
files now sit in the 1000–1500 band, each with a disposition.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261118-100423 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 120 files | [`lint.txt`](lint.txt) | 111 → 120 files |
| tests | pass | 905 passed, 1 skipped, 0 failed, 906 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 620 → 906 total; skips 1 → 1 |
| perf | pass | 15 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 13 → 15 scenarios |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | Max CCN 15 → 15; warnings 0 → 0; band files 0 → 4 |

| Metric | Value |
|---|---|
| Total NLOC | 27697 |
| Functions | 4093 |
| Avg NLOC / function | 6.3 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 53.8 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 4 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The complexity run is sighted (`blindFiles` and `crashedFiles` both present and 0). Between the two
rows the tree carried six functions above CCN 15, the 2026-12-08 audit and review found them
(RM-18, F-002), and RNG-2 split each into named helpers behind characterization tests:
`Instance:Layout`, `Instance:Paint` and `Instance:Render` (`modules/Container.lua`), `Range.Near`
(`modules/Range.lua`), `paintTile` (`settings/Containers_Display.lua`) and the mock builder in
`tests/wow_mock.lua`. None of them is in this run's warned list.

The tests suite ran under the kit's default Retail profile. The one skip is the kit's
`test_diagnostics_contract` opt-out case (`tests.txt`), which does not apply: this addon keeps the
default and its report turns logging on. The Clients value is Retail · Forever, so the suite was also
run with `KA0S_KIT_CLIENT=forever tests/_kit/run-automated-tests.sh --suite tests --no-bundle` at the
same commit: 905 passed, 0 failed, 1 skipped, 906 total. That run writes no bundle, so the figure is
recorded here only.

## What moved

- **lint:** still 0/0; 111 → 120 files over the 183 commits since the previous run.
- **tests:** 620 → 906 cases, 619 → 905 passing; failures 0 → 0, skips 1 → 1. The 183 commits
  between the rows carry most of it; this sweep's own share is the combat-edge hold cases (RNG-1),
  the layout snapshot suite `tests/test_container_layout.lua` and the `Range.Near` branch case
  (RNG-2), and the disabled walk's one-way hooks case (RNG-4).
- **perf:** 13 → 15 scenarios: `render.plates.rules.quiet` and `render.plates.rules` are new.
  Allocation fell in the two render scenarios that carried it (`container.render` 3357.4 → 959.8
  bytes/iter, `render.plates` 6714.0 → 1918.8) and `render.plates.quiet` 7.4 → 2.6; `render.quiet`
  36.8 → 34.4; `combatEdge` 0.0 → 0.2; the ticker scenarios unchanged (16.9, 16.4). Timings are not
  compared across runs: `perf.txt` says they orient within a run, and this one queued behind other
  bounded runs on a busy machine.
- **complexity:** NLOC 16813 → 27697 and functions 2601 → 4093; Avg NLOC 5.9 → 6.3, Avg CCN 2.1 →
  2.2, Avg tokens 46.8 → 53.8. Max CCN and warnings unchanged at 15 and 0. Band files 0 → 4 (the
  watch list below).

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Container.lua` | 1130 | accepted — the renderer in one file, grown by RNG-2's named helpers; split the layout block out before 1500 |
| 1000–1500 (on notice) | `settings/BandSets.lua` | 1000 | accepted — at the band's floor, the Band sets page in one file |
| 1000–1500 (on notice) | `tests/test_container_render.lua` | 1495 | peel next — five lines under the cap; new layout cases go to `tests/test_container_layout.lua` |
| 1000–1500 (on notice) | `tests/test_range.lua` | 1343 | accepted — case count, not tangle |

## Actions

1. `tests/test_container_render.lua` is five lines under the 1500-line cap: its next new case goes
   to a split file. New here.
2. The 0.1.0 release run is owed at the tag (`/dev-copilot:bump-version`), after the collection
   sweep's re-vendor (M6) changes the tree again. Owned by RNG-2.
