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
| [`20261209-194649`](20261209-194649/) | `82e206f` | clean | 0.1.0 | 0/0 | 122 | 934/1/935 | pass | 28472 | 4208 | 6.4 | 2.2 | 18 | 2 | **green** |
| [`20261208-110215`](20261208-110215/) | `1fc6f10` | clean | 0.1.0 | 0/0 | 120 | 905/1/906 | pass | 27697 | 4093 | 6.3 | 2.2 | 15 | 0 | **green** |
| [`20261118-100423`](20261118-100423/) | `856a672` | clean | 0.1.0 → 0.1.0 | 0/0 | 111 | 619/1/620 | pass | 16813 | 2601 | 5.9 | 2.1 | 15 | 0 | **green** |
| [`20261118-091529`](20261118-091529/) | `87a5620` | clean | 0.1.0 → 0.1.0 | 0/0 | 111 | 610/1/611 | pass | 16612 | 2568 | 5.9 | 2.1 | 15 | 0 | **green** |
| [`20261118-083858`](20261118-083858/) | `a756304` | clean | 0.1.0 → 0.1.0 | 0/0 | 111 | 602/1/603 | pass | 16345 | 2538 | 5.8 | 2.1 | 15 | 0 | **green** |
| [`20261118-034419`](20261118-034419/) | `6ed49cb` | clean | 0.1.0 → 0.1.0 | 0/0 | 61 | 354/1/355 | pass | 6632 | 1081 | 5.6 | 1.9 | 14 | 0 | **green** |

## Test suite

**935 cases** — 934 passed, 0 failed, 1 skipped. The generated inventory
[`20261209-194649/test-cases.md`](20261209-194649/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **906 → 935** since the previous run.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 122 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 7 path(s) from it — `libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `docs/automated-tests/`, `_dev/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**15 scenarios** from `tests/perf.lua`; the measurements are in
[`20261209-194649/perf.json`](20261209-194649/perf.json).

| `scenario` | `iters` | `ms/iter` | `total-ms` | `bytes/iter` |
|---|---|---|---|---|
| `combatEdge` | 1000 | 0.00165 | 1.652 | 0.2 |
| `settingsRead` | 10000 | 0.00051 | 5.107 | 0.0 |
| `range.get` | 10000 | 0.00079 | 7.903 | 0.0 |
| `range.get.hit` | 10000 | 0.00007 | 0.713 | 0.0 |
| `ticker.tick` | 1000 | 0.02907 | 29.070 | 16.9 |
| `ticker.tick.moving` | 1000 | 0.02904 | 29.037 | 16.4 |
| `render.quiet` | 1000 | 0.04490 | 44.902 | 34.4 |
| `container.render` | 1000 | 0.10380 | 103.801 | 959.8 |
| `render.plates.quiet` | 1000 | 0.10366 | 103.661 | 2.6 |
| `render.plates` | 1000 | 0.22387 | 223.869 | 1918.8 |
| `render.plates.rules.quiet` | 1000 | 0.23233 | 232.335 | 0.6 |
| `render.plates.rules` | 1000 | 0.49006 | 490.058 | 7673.0 |
| `cursor.follow` | 10000 | 0.00181 | 18.097 | 0.0 |
| `probeOverheadOff` | 1000 | 0.00154 | 1.540 | 0.0 |
| `probeOverheadOn` | 1000 | 0.00200 | 2.002 | 0.0 |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261209-194649`](20261209-194649/) — **this run's measurement, not its diff.** Max CCN **18** across 4208
functions, **2** of them warned on; 3 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|
| `(anonymous)` | 16 | `tests/test_settings_containers.lua` | **Peel next** — newly crossed: the `test_label_tab` case body (565-623), assertion-dense with `and`/`or` guards and a `type(...) == "table" and ... or` default, not tangle; split the slash round-trip into its own case before the next tag (release gate is zero above CCN 15) |
| `OnSlash` | 18 | `settings/Slash.lua` | **Peel next** — newly crossed (max CCN 15 → 18): the stub dispatcher gained the `isPerfHeld` refusal in b6b5bd8; dense guarding (`type(...) == "function" and ...`, `or {}` defaults), not tangled flow; hoist the down/held refusal into one helper before the next tag (release gate is zero above CCN 15) |

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Container.lua` | 1132 | accepted — the renderer in one file, grown by RNG-2's named helpers; split the layout block out before 1500 |
| 1000–1500 (on notice) | `tests/test_range.lua` | 1343 | accepted — case count, not tangle |
| 1000–1500 (on notice) | `tests/test_settings_containers.lua` | 1187 | accepted — newly entered the band with the 2026-12-09 settings rework's cases; case count, not tangle; new Containers-page cases go to a sibling suite file before 1500 |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

