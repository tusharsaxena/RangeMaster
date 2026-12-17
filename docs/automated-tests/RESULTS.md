# Automated test results

<!-- Regenerated whole by tests/_kit/run-automated-tests.sh on every run. -->
<!-- This file is OVERWRITTEN IN PLACE — the git history of this one path is the trend line. -->
<!-- Everything here is generated EXCEPT the watch list's Disposition column. -->

One row per run. The frozen evidence for each is in the dated folder beside this file;
the analysis of a given run is its `ANALYSIS.md`.

**`lint` and `tests` gate the run and gate the commit** (`testing-§4`).
**`perf` and `complexity` never fail a run and never block a commit** — they are recorded,
read and compared, not thresholded (`performance-§9`, `performance-§10`).

**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**
(`automated-tests-§3`, *The release gate*), evaluated by `/dev-copilot:bump-version` from the
`manifest.json` the release run writes — not by this script, whose exit code is unchanged.

A `skip` is a suite that did not run at all. It is never a pass, and at the release gate it is
**NOT EVALUATED** rather than passed: install the tool and re-run. A `—` is a suite that was
not selected, which is a different fact again.

The **Tests** cell reads `passed/skipped/total`.

**Commit** is the short sha the run measured and **Tree** is whether that tree was clean at the
time. Both are read from git by the runner; neither is ever typed. A **dirty** row measured bytes
that no sha can bring back, so it is kept as an experiment honestly labeled rather than dropped —
and a release record is refused outright on a dirty tree, so no release row can be one.

A row reading `unknown` in both cells was recorded before the runner emitted them. That is what
the record holds about those runs — it is not `clean`, and it is not reconstructed from git
archaeology, for the same reason a skip is never a pass (`automated-tests-§4`).

| Run | Commit | Tree | Version | Lint w/e | Files | Tests | Perf | NLOC | Funcs | Avg NLOC | Avg CCN | Max CCN | CCN warn | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [`20261217-224016`](20261217-224016/) | `33bf921` | clean | 2.0.0 → 2.1.0 | 0/0 | 125 | 990/1/991 | pass | 30413 | 4511 | 6.4 | 2.2 | 15 | 0 | **green** |
| [`20261211-001128`](20261211-001128/) | `291a591` | clean | 0.1.0 → 2.0.0 | 0/0 | 123 | 953/1/954 | pass | 29053 | 4306 | 6.3 | 2.2 | 15 | 0 | **green** |
| [`20261210-234344`](20261210-234344/) | `94dec99` | clean | 0.1.0 → 2.0.0 | 0/0 | 123 | 953/1/954 | fail | 29050 | 4306 | 6.3 | 2.2 | 15 | 0 | **amber** |
| [`20261209-221051`](20261209-221051/) | `9c7ad5d` | clean | 0.1.0 | 0/0 | 122 | 936/1/937 | pass | 28547 | 4218 | 6.4 | 2.2 | 15 | 0 | **green** |
| [`20261209-194649`](20261209-194649/) | `82e206f` | clean | 0.1.0 | 0/0 | 122 | 934/1/935 | pass | 28472 | 4208 | 6.4 | 2.2 | 18 | 2 | **green** |
| [`20261208-110215`](20261208-110215/) | `1fc6f10` | clean | 0.1.0 | 0/0 | 120 | 905/1/906 | pass | 27697 | 4093 | 6.3 | 2.2 | 15 | 0 | **green** |
| [`20261118-100423`](20261118-100423/) | `856a672` | clean | 0.1.0 → 0.1.0 | 0/0 | 111 | 619/1/620 | pass | 16813 | 2601 | 5.9 | 2.1 | 15 | 0 | **green** |
| [`20261118-091529`](20261118-091529/) | `87a5620` | clean | 0.1.0 → 0.1.0 | 0/0 | 111 | 610/1/611 | pass | 16612 | 2568 | 5.9 | 2.1 | 15 | 0 | **green** |
| [`20261118-083858`](20261118-083858/) | `a756304` | clean | 0.1.0 → 0.1.0 | 0/0 | 111 | 602/1/603 | pass | 16345 | 2538 | 5.8 | 2.1 | 15 | 0 | **green** |
| [`20261118-034419`](20261118-034419/) | `6ed49cb` | clean | 0.1.0 → 0.1.0 | 0/0 | 61 | 354/1/355 | pass | 6632 | 1081 | 5.6 | 1.9 | 14 | 0 | **green** |

## Test suite

**991 cases** — 990 passed, 0 failed, 1 skipped. The generated inventory
[`20261217-224016/test-cases.md`](20261217-224016/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **954 → 991** since the previous run.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 125 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 7 path(s) from it — `libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `docs/automated-tests/`, `_dev/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**15 scenarios** from `tests/perf.lua`; the measurements are in
[`20261217-224016/perf.json`](20261217-224016/perf.json).

| `scenario` | `iters` | `ms/iter` | `total-ms` | `bytes/iter` |
|---|---|---|---|---|
| `combatEdge` | 1000 | 0.00185 | 1.855 | 0.0 |
| `settingsRead` | 10000 | 0.00058 | 5.838 | 0.0 |
| `range.get` | 10000 | 0.00071 | 7.120 | 0.0 |
| `range.get.hit` | 10000 | 0.00012 | 1.178 | 0.0 |
| `ticker.tick` | 1000 | 0.02863 | 28.627 | 16.8 |
| `ticker.tick.moving` | 1000 | 0.03533 | 35.330 | 16.4 |
| `render.quiet` | 1000 | 0.06092 | 60.919 | 34.4 |
| `container.render` | 1000 | 0.13619 | 136.185 | 959.8 |
| `render.plates.quiet` | 1000 | 0.12295 | 122.954 | 2.6 |
| `render.plates` | 1000 | 0.23409 | 234.091 | 1918.8 |
| `render.plates.rules.quiet` | 1000 | 0.24092 | 240.922 | 0.6 |
| `render.plates.rules` | 1000 | 0.54075 | 540.748 | 7673.0 |
| `cursor.follow` | 10000 | 0.00225 | 22.475 | 0.0 |
| `probeOverheadOff` | 1000 | 0.00236 | 2.358 | 0.0 |
| `probeOverheadOn` | 1000 | 0.00179 | 1.787 | 0.0 |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261217-224016`](20261217-224016/) — **this run's measurement, not its diff.** Max CCN **15** across 4511
functions, **0** of them warned on; 4 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Container.lua` | 1247 | accepted — the renderer in one file, grown by RNG-2's named helpers, then 1133 → 1247 by 2.1.0 (the fade, FF-2; the preview strips through a fade-out, TS2-1 and TS2-2; the showStrips split, REL-FIX); 805 NLOC in 96 functions, avg CCN 4.5; split the layout block out before 1500. Accepted ×3 by the 2.0.0 record's count (release runs 20261210-234344, 20261211-001128, 20261217-224016): owed a fix or a tracked deviation ID (anti-pattern #53), none filed yet |
| 1000–1500 (on notice) | `tests/test_modes.lua` | 1129 | accepted, newly crossed at the 2.1.0 release run: 927 → 1129 with the chip cases (TS-1, TS-2), the real-name guard (RV-RM) and the fade-out strip case (TS2-1); case count, not tangle (988 NLOC in 132 functions, avg CCN 2.0); split by mode (Test mode, the sweep, the unlock) before 1500 |
| 1000–1500 (on notice) | `tests/test_range.lua` | 1343 | accepted — case count, not tangle; unchanged at 1343 since 2.0.0. Accepted ×3 by the 2.0.0 record's count (release runs 20261210-234344, 20261211-001128, 20261217-224016): owed a fix or a tracked deviation ID (anti-pattern #53), none filed yet |
| 1000–1500 (on notice) | `tests/test_settings_containers.lua` | 1361 | accepted — newly entered the band with the 2026-12-09 settings rework's cases; case count, not tangle; new Containers-page cases go to a sibling suite file before 1500; grew 1194 → 1361 by 2.1.0 with the spell chip list editor (RM-14, TS-4), so the next Containers-page cases go to a sibling file. Accepted ×3 by the 2.0.0 record's count (release runs 20261210-234344, 20261211-001128, 20261217-224016): owed a fix or a tracked deviation ID (anti-pattern #53), none filed yet |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

