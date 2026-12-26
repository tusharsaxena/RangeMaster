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
| [`20261226-135401`](20261226-135401/) | `71452a3` | clean | 2.1.1 → 2.2.0 | 0/0 | 127 | 1008/1/1009 | pass (budgets 55/55) | 31188 | 4692 | 6.3 | 2.2 | 15 | 0 | **green** |
| [`20261226-112921`](20261226-112921/) | `c102b25` | clean | 2.1.0 → 2.1.1 | 0/0 | 127 | 1008/1/1009 | pass (budgets 55/55) | 31188 | 4692 | 6.3 | 2.2 | 15 | 0 | **green** |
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

**1009 cases** — 1008 passed, 0 failed, 1 skipped. The generated inventory
[`20261226-135401/test-cases.md`](20261226-135401/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Unchanged from the previous run at 1009 cases.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 127 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 7 path(s) from it — `libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `docs/automated-tests/`, `_dev/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**15 scenarios** from `tests/perf.lua`; the measurements are in
[`20261226-135401/perf.json`](20261226-135401/perf.json).

| `scenario` | `iters` | `ms/iter` | `total-ms` | `bytes/iter` |
|---|---|---|---|---|
| `combatEdge` | 1000 | 0.00198 | 1.981 | 0.0 |
| `settingsRead` | 10000 | 0.00067 | 6.701 | 0.0 |
| `range.get` | 10000 | 0.00094 | 9.402 | 0.0 |
| `range.get.hit` | 10000 | 0.00007 | 0.662 | 0.0 |
| `ticker.tick` | 1000 | 0.03246 | 32.458 | 16.8 |
| `ticker.tick.moving` | 1000 | 0.03263 | 32.627 | 16.4 |
| `render.quiet` | 1000 | 0.05730 | 57.302 | 34.4 |
| `container.render` | 1000 | 0.11185 | 111.855 | 959.8 |
| `render.plates.quiet` | 1000 | 0.15043 | 150.434 | 2.6 |
| `render.plates` | 1000 | 0.24696 | 246.963 | 1918.8 |
| `render.plates.rules.quiet` | 1000 | 0.23657 | 236.565 | 0.6 |
| `render.plates.rules` | 1000 | 0.54988 | 549.878 | 7673.0 |
| `cursor.follow` | 10000 | 0.00193 | 19.283 | 0.0 |
| `probeOverheadOff` | 1000 | 0.00213 | 2.127 | 0.0 |
| `probeOverheadOn` | 1000 | 0.00205 | 2.049 | 0.0 |

**Frame budgets: 55 of 55 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `debugConsoleFirstOpen` | open | ok | `ms=0.586/100 bytes=146065/149100 api=54/56 frames=17/18 widgets=0/0` |
| `debugConsoleReopen` | frame | ok | `ms=0.011/32 bytes=192/200 api=0/0 frames=0/0 widgets=0/0` |
| `perfPanelFirstOpen` | open | ok | `ms=0.377/100 bytes=109050/111200 api=61/63 frames=13/14 widgets=0/0` |
| `perfPanelReopen` | frame | ok | `ms=0.074/32 bytes=7104/7300 api=0/0 frames=0/0 widgets=0/0` |
| `simPanelFirstOpen` | open | ok | `ms=2.040/100 bytes=485737/494600 api=222/227 frames=56/58 widgets=0/0` |
| `simPanelReopen` | frame | ok | `ms=0.179/32 bytes=31828/32500 api=0/0 frames=0/0 widgets=0/0` |
| `skinPickerFirstOpen` | open | ok | `ms=1.731/100 bytes=418013/426400 api=58/60 frames=20/21 widgets=5/6` |
| `skinPickerReopen` | frame | ok | `ms=0.425/32 bytes=75834/77500 api=22/23 frames=0/0 widgets=5/6` |
| `presetPickerFirstOpen` | open | ok | `ms=2.772/100 bytes=686693/697900 api=242/247 frames=48/49 widgets=0/0` |
| `presetPickerReopen` | frame | ok | `ms=1.287/32 bytes=87233/90900 api=72/74 frames=0/0 widgets=0/0` |
| `presetPickSimple` | transition | ok | `ms=1.763/32 bytes=98938/104000 api=66/68 frames=0/0 widgets=0/0` |
| `presetPickText` | transition | ok | `ms=2.159/32 bytes=133078/139400 api=90/92 frames=4/5 widgets=0/0` |
| `presetPickNumbers` | transition | ok | `ms=2.365/32 bytes=108276/114200 api=86/88 frames=0/0 widgets=0/0` |
| `presetPickAdvanced` | transition | ok | `ms=1.610/32 bytes=114457/119900 api=102/105 frames=0/0 widgets=0/0` |
| `presetPickExpert` | transition | ok | `ms=2.392/32 bytes=472312/482300 api=286/288 frames=32/33 widgets=0/0` |
| `presetPickKa0s` | transition | ok | `ms=2.206/32 bytes=129933/136300 api=120/123 frames=0/0 widgets=0/0` |
| `presetPickerDismiss` | transition | ok | `ms=1.162/32 bytes=108469/114400 api=47/48 frames=0/0 widgets=5/6` |
| `aboutPageFirstOpen` | open | ok | `ms=0.715/100 bytes=332497/338800 api=3/4 frames=0/0 widgets=32/33` |
| `generalPageFirstOpen` | open | ok | `ms=0.650/100 bytes=311755/316800 api=8/9 frames=6/7 widgets=25/26` |
| `generalPageReshow` | repaint | ok | `ms=0.047/32 bytes=1824/1900 api=1/2 frames=0/0 widgets=0/0` |
| `generalTabWindow` | transition | ok | `ms=0.339/32 bytes=89514/91400 api=1/2 frames=0/0 widgets=7/8` |
| `generalTabPresets` | transition | ok | `ms=1.450/32 bytes=694732/708800 api=1/2 frames=0/0 widgets=68/70` |
| `generalTabAppearance` | transition | ok | `ms=1.243/32 bytes=512664/523100 api=1/2 frames=0/0 widgets=48/49` |
| `generalTabMastercontrols` | transition | ok | `ms=0.672/32 bytes=238571/240900 api=1/2 frames=0/0 widgets=23/24` |
| `containersPageFirstOpen` | open | ok | `ms=1.233/100 bytes=560690/567500 api=13/14 frames=7/8 widgets=51/53` |
| `containersPageReshow` | repaint | ok | `ms=0.022/32 bytes=0/200 api=1/2 frames=0/0 widgets=0/0` |
| `containersGeneralTabPosition` | transition | ok | `ms=1.281/32 bytes=250013/252400 api=5/6 frames=0/0 widgets=23/24` |
| `containersGeneralTabGeneral` | transition | ok | `ms=2.911/32 bytes=646035/656300 api=5/6 frames=0/0 widgets=49/50` |
| `containersRailDisplay` | transition | ok | `ms=3.764/32 bytes=771807/779100 api=32/33 frames=22/23 widgets=29/33` |
| `containersDisplayTabFrame` | transition | ok | `ms=1.544/32 bytes=391725/397400 api=9/10 frames=0/0 widgets=37/38` |
| `containersDisplayTabNumber` | transition | ok | `ms=1.501/32 bytes=339419/344100 api=5/6 frames=0/0 widgets=31/32` |
| `containersDisplayTabText` | transition | ok | `ms=2.361/32 bytes=611487/621600 api=5/6 frames=0/0 widgets=60/62` |
| `containersDisplayTabDot` | transition | ok | `ms=1.474/32 bytes=295483/298000 api=5/6 frames=0/0 widgets=26/27` |
| `containersDisplayTabSpellchips` | transition | ok | `ms=1.797/32 bytes=573051/584600 api=14/15 frames=0/0 widgets=21/24` |
| `containersDisplayTabLayout` | transition | ok | `ms=2.208/32 bytes=317350/323700 api=5/6 frames=0/0 widgets=29/33` |
| `containersRailGeneral` | transition | ok | `ms=2.020/32 bytes=482515/490000 api=6/7 frames=0/0 widgets=49/50` |
| `containersBannerSwitch` | transition | ok | `ms=2.661/32 bytes=490795/497600 api=6/7 frames=0/0 widgets=49/50` |
| `containersStructuralWrite` | repaint | ok | `ms=2.687/32 bytes=521733/529200 api=38/39 frames=0/0 widgets=49/50` |
| `bandSetsPageFirstOpen` | open | ok | `ms=1.217/100 bytes=327830/341700 api=17/18 frames=4/5 widgets=25/26` |
| `bandSetsPageReshow` | repaint | ok | `ms=0.037/32 bytes=0/200 api=1/2 frames=0/0 widgets=0/0` |
| `bandSetsTabBands` | transition | ok | `ms=1.632/32 bytes=382131/414000 api=15/18 frames=4/7 widgets=32/33` |
| `bandSetsTabGeneral` | transition | ok | `ms=1.799/32 bytes=266282/279800 api=11/12 frames=0/0 widgets=23/24` |
| `bandSetsSwitchSet` | transition | ok | `ms=1.610/32 bytes=266464/274100 api=12/13 frames=0/0 widgets=23/24` |
| `bandSetsSelectBand` | transition | ok | `ms=2.063/32 bytes=613587/650100 api=17/20 frames=4/7 widgets=39/40` |
| `bandSetDialogNewFirstOpen` | open | ok | `ms=1.170/100 bytes=170859/175300 api=24/25 frames=5/6 widgets=10/11` |
| `bandSetDialogNew` | frame | ok | `ms=1.168/32 bytes=129367/133800 api=15/16 frames=0/0 widgets=10/11` |
| `bandSetDialogCopy` | frame | ok | `ms=0.767/32 bytes=103041/103700 api=11/12 frames=0/0 widgets=9/10` |
| `bandSetDialogRestore` | frame | ok | `ms=0.500/32 bytes=66949/72800 api=4/5 frames=0/0 widgets=6/7` |
| `reportDiagnostics` | frame | ok | `ms=2.078/32 bytes=120317/124700 api=65/68 frames=1/2 lines=56/59 widgets=0/0` |
| `reportList` | frame | ok | `ms=1.063/32 bytes=75650/77200 api=2/3 frames=0/0 lines=130/133 widgets=0/0` |
| `reportProfile` | frame | ok | `ms=0.116/32 bytes=1832/1900 api=0/0 frames=0/0 lines=3/4 widgets=0/0` |
| `reportContainers` | frame | ok | `ms=0.144/32 bytes=4179/4300 api=0/0 frames=0/0 lines=5/6 widgets=0/0` |
| `reportBands` | frame | ok | `ms=0.099/32 bytes=2258/2900 api=0/0 frames=0/0 lines=3/4 widgets=0/0` |
| `testModeStart` | transition | ok | `ms=1.073/32 bytes=33210/34000 api=12/13 frames=0/0 widgets=0/0` |
| `simModeStart` | transition | ok | `ms=2.803/32 bytes=252267/257400 api=48/49 frames=5/6 widgets=0/0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261226-135401`](20261226-135401/) — **this run's measurement, not its diff.** Max CCN **15** across 4692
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
| 1000–1500 (on notice) | `modules/Container.lua` | 1247 | accepted — the renderer in one file, grown by RNG-2's named helpers, then 1133 → 1247 by 2.1.0 (the fade, FF-2; the preview strips through a fade-out, TS2-1 and TS2-2; the showStrips split, REL-FIX); 805 NLOC in 96 functions, avg CCN 4.5; split the layout block out before 1500. Accepted ×3 by the 2.0.0 record's count (release runs 20261210-234344, 20261211-001128, 20261217-224016): owed a fix or a tracked deviation ID (anti-pattern #53), none filed yet. Unchanged at the 2.1.1 release run (20261226-112921) and the 2.2.0 release run (20261226-135401); still owed |
| 1000–1500 (on notice) | `tests/test_modes.lua` | 1129 | accepted, newly crossed at the 2.1.0 release run: 927 → 1129 with the chip cases (TS-1, TS-2), the real-name guard (RV-RM) and the fade-out strip case (TS2-1); case count, not tangle (988 NLOC in 132 functions, avg CCN 2.0); split by mode (Test mode, the sweep, the unlock) before 1500 |
| 1000–1500 (on notice) | `tests/test_range.lua` | 1343 | accepted — case count, not tangle; unchanged at 1343 since 2.0.0. Accepted ×3 by the 2.0.0 record's count (release runs 20261210-234344, 20261211-001128, 20261217-224016): owed a fix or a tracked deviation ID (anti-pattern #53), none filed yet. Unchanged at the 2.1.1 release run (20261226-112921) and the 2.2.0 release run (20261226-135401); still owed |
| 1000–1500 (on notice) | `tests/test_settings_containers.lua` | 1407 | accepted — newly entered the band with the 2026-12-09 settings rework's cases; case count, not tangle; new Containers-page cases go to a sibling suite file before 1500; grew 1194 → 1361 by 2.1.0 with the spell chip list editor (RM-14, TS-4), so the next Containers-page cases go to a sibling file. Accepted ×3 by the 2.0.0 record's count (release runs 20261210-234344, 20261211-001128, 20261217-224016): owed a fix or a tracked deviation ID (anti-pattern #53), none filed yet. 2026-12-26 (2.1.1 release run): 1361 → 1407 with the pooled-list cases (4a1c043) and the icon crop (7cbf533), past the 1,400 line; still owed. Unchanged at the 2.2.0 release run (20261226-135401); still owed |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

