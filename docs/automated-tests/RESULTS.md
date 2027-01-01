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
| [`20270101-154915`](20270101-154915/) | `fe471e4` | clean | 2.2.0 → 2.3.0 | 0/0 | 139 | 1084/1/1085 | pass (budgets 56/56) | 34185 | 5121 | 6.3 | 2.2 | 15 | 0 | **green** |
| [`20270101-144458`](20270101-144458/) | `546299d` | clean | 2.2.0 → 2.3.0 | 0/0 | 139 | 1080/1/1081 | pass (budgets 56/56) | 34030 | 5095 | 6.3 | 2.2 | 15 | 0 | **green** |
| [`20270101-022123`](20270101-022123/) | `20e2f47` | clean | 2.2.0 → 2.3.0 | 0/0 | 137 | 1074/1/1075 | pass (budgets 56/56) | 33341 | 5063 | 6.2 | 2.2 | 15 | 0 | **green** |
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

**1085 cases** — 1084 passed, 0 failed, 1 skipped. The generated inventory
[`20270101-154915/test-cases.md`](20270101-154915/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **1081 → 1085** since the previous run.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 139 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 7 path(s) from it — `libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `docs/automated-tests/`, `_dev/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**15 scenarios** from `tests/perf.lua`; the measurements are in
[`20270101-154915/perf.json`](20270101-154915/perf.json).

| `scenario` | `iters` | `ms/iter` | `total-ms` | `bytes/iter` |
|---|---|---|---|---|
| `combatEdge` | 1000 | 0.00172 | 1.724 | 0.0 |
| `settingsRead` | 10000 | 0.00055 | 5.509 | 0.0 |
| `range.get` | 10000 | 0.00093 | 9.280 | 0.0 |
| `range.get.hit` | 10000 | 0.00007 | 0.675 | 0.0 |
| `ticker.tick` | 1000 | 0.02580 | 25.805 | 16.8 |
| `ticker.tick.moving` | 1000 | 0.03398 | 33.976 | 16.4 |
| `render.quiet` | 1000 | 0.05008 | 50.084 | 34.4 |
| `container.render` | 1000 | 0.10447 | 104.471 | 959.8 |
| `render.plates.quiet` | 1000 | 0.11704 | 117.037 | 2.6 |
| `render.plates` | 1000 | 0.24952 | 249.517 | 1918.8 |
| `render.plates.rules.quiet` | 1000 | 0.23178 | 231.776 | 0.6 |
| `render.plates.rules` | 1000 | 0.50934 | 509.345 | 7673.0 |
| `cursor.follow` | 10000 | 0.00178 | 17.793 | 0.0 |
| `probeOverheadOff` | 1000 | 0.00175 | 1.751 | 0.0 |
| `probeOverheadOn` | 1000 | 0.00198 | 1.976 | 0.0 |

**Frame budgets: 56 of 56 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `debugConsoleFirstOpen` | open | ok | `ms=0.559/100 bytes=146393/149100 api=54/56 frames=17/18 widgets=0/0` |
| `debugConsoleReopen` | frame | ok | `ms=0.139/32 bytes=336/350 api=0/0 frames=0/0 widgets=0/0` |
| `perfPanelFirstOpen` | open | ok | `ms=0.397/100 bytes=109378/111200 api=61/63 frames=13/14 widgets=0/0` |
| `perfPanelReopen` | frame | ok | `ms=0.048/32 bytes=7248/7300 api=0/0 frames=0/0 widgets=0/0` |
| `simPanelFirstOpen` | open | ok | `ms=1.795/100 bytes=486804/494600 api=222/227 frames=56/58 widgets=0/0` |
| `simPanelReopen` | frame | ok | `ms=0.275/32 bytes=32159/32500 api=0/0 frames=0/0 widgets=0/0` |
| `skinPickerFirstOpen` | open | ok | `ms=1.179/100 bytes=418157/426400 api=58/60 frames=20/21 widgets=5/6` |
| `skinPickerReopen` | frame | ok | `ms=0.301/32 bytes=75978/77500 api=22/23 frames=0/0 widgets=5/6` |
| `presetPickerFirstOpen` | open | ok | `ms=3.462/100 bytes=687525/697900 api=242/247 frames=48/49 widgets=0/0` |
| `presetPickerReopen` | frame | ok | `ms=0.897/32 bytes=88065/90900 api=72/74 frames=0/0 widgets=0/0` |
| `presetPickSimple` | transition | ok | `ms=1.167/32 bytes=99770/107100 api=66/68 frames=0/0 widgets=0/0` |
| `presetPickText` | transition | ok | `ms=1.838/32 bytes=133910/139400 api=90/92 frames=4/5 widgets=0/0` |
| `presetPickNumbers` | transition | ok | `ms=1.575/32 bytes=109108/116600 api=86/88 frames=0/0 widgets=0/0` |
| `presetPickAdvanced` | transition | ok | `ms=1.997/32 bytes=115289/123000 api=102/105 frames=0/0 widgets=0/0` |
| `presetPickExpert` | transition | ok | `ms=2.772/32 bytes=473560/482300 api=286/288 frames=32/33 widgets=0/0` |
| `presetPickKa0s` | transition | ok | `ms=2.108/32 bytes=130941/136300 api=120/123 frames=0/0 widgets=0/0` |
| `presetPickerDismiss` | transition | ok | `ms=0.933/32 bytes=108613/114400 api=47/48 frames=0/0 widgets=5/6` |
| `aboutPageFirstOpen` | open | ok | `ms=0.531/100 bytes=332497/338800 api=3/4 frames=0/0 widgets=32/33` |
| `generalPageFirstOpen` | open | ok | `ms=0.467/100 bytes=336187/343000 api=9/9 frames=7/7 widgets=25/26` |
| `generalPageReshow` | repaint | ok | `ms=0.044/32 bytes=1824/1900 api=1/2 frames=0/0 widgets=0/0` |
| `generalTabSimulator` | transition | ok | `ms=0.314/32 bytes=56709/57900 api=1/2 frames=0/0 widgets=3/4` |
| `generalTabWindow` | transition | ok | `ms=0.434/32 bytes=104426/107300 api=1/2 frames=0/0 widgets=8/9` |
| `generalTabPresets` | transition | ok | `ms=1.096/32 bytes=697004/708800 api=1/2 frames=0/0 widgets=66/70` |
| `generalTabAppearance` | transition | ok | `ms=1.446/32 bytes=566208/577600 api=1/2 frames=0/0 widgets=48/49` |
| `generalTabMastercontrols` | transition | ok | `ms=0.658/32 bytes=265603/271000 api=1/2 frames=0/0 widgets=23/24` |
| `containersPageFirstOpen` | open | ok | `ms=1.210/100 bytes=601794/614400 api=13/14 frames=7/8 widgets=55/56` |
| `containersPageReshow` | repaint | ok | `ms=0.025/32 bytes=0/200 api=1/2 frames=0/0 widgets=0/0` |
| `containersGeneralTabPosition` | transition | ok | `ms=1.135/32 bytes=251709/252400 api=5/6 frames=0/0 widgets=23/24` |
| `containersGeneralTabGeneral` | transition | ok | `ms=1.600/32 bytes=687139/701400 api=5/6 frames=0/0 widgets=53/54` |
| `containersRailDisplay` | transition | ok | `ms=3.642/32 bytes=773567/779100 api=32/33 frames=22/23 widgets=29/33` |
| `containersDisplayTabFrame` | transition | ok | `ms=1.767/32 bytes=395837/422900 api=9/10 frames=0/0 widgets=37/38` |
| `containersDisplayTabNumber` | transition | ok | `ms=1.539/32 bytes=343483/344100 api=5/6 frames=0/0 widgets=31/32` |
| `containersDisplayTabText` | transition | ok | `ms=2.107/32 bytes=701887/716500 api=5/6 frames=0/0 widgets=60/62` |
| `containersDisplayTabDot` | transition | ok | `ms=2.804/32 bytes=625259/637800 api=5/6 frames=0/0 widgets=26/27` |
| `containersDisplayTabSpellchips` | transition | ok | `ms=1.640/32 bytes=257187/584600 api=14/15 frames=0/0 widgets=22/24` |
| `containersDisplayTabLayout` | transition | ok | `ms=2.553/32 bytes=646790/659800 api=5/6 frames=0/0 widgets=29/33` |
| `containersRailGeneral` | transition | ok | `ms=1.736/32 bytes=523619/534600 api=6/7 frames=0/0 widgets=53/54` |
| `containersBannerSwitch` | transition | ok | `ms=1.947/32 bytes=531899/543100 api=6/7 frames=0/0 widgets=53/54` |
| `containersStructuralWrite` | repaint | ok | `ms=2.888/32 bytes=562837/574700 api=38/39 frames=0/0 widgets=53/54` |
| `bandSetsPageFirstOpen` | open | ok | `ms=1.176/100 bytes=331383/341700 api=17/18 frames=4/5 widgets=25/26` |
| `bandSetsPageReshow` | repaint | ok | `ms=0.032/32 bytes=0/200 api=1/2 frames=0/0 widgets=0/0` |
| `bandSetsTabBands` | transition | ok | `ms=1.776/32 bytes=384603/414000 api=15/18 frames=4/7 widgets=32/33` |
| `bandSetsTabGeneral` | transition | ok | `ms=1.342/32 bytes=269714/279800 api=11/12 frames=0/0 widgets=23/24` |
| `bandSetsSwitchSet` | transition | ok | `ms=1.729/32 bytes=269896/274100 api=12/13 frames=0/0 widgets=23/24` |
| `bandSetsSelectBand` | transition | ok | `ms=2.302/32 bytes=452272/650100 api=17/20 frames=4/7 widgets=39/40` |
| `bandSetDialogNewFirstOpen` | open | ok | `ms=0.928/100 bytes=174699/175300 api=24/25 frames=5/6 widgets=10/11` |
| `bandSetDialogNew` | frame | ok | `ms=1.073/32 bytes=133207/133800 api=15/16 frames=0/0 widgets=10/11` |
| `bandSetDialogCopy` | frame | ok | `ms=0.570/32 bytes=104961/106500 api=11/12 frames=0/0 widgets=9/10` |
| `bandSetDialogRestore` | frame | ok | `ms=0.530/32 bytes=66981/72800 api=4/5 frames=0/0 widgets=6/7` |
| `reportDiagnostics` | frame | ok | `ms=2.854/32 bytes=152748/156800 api=90/92 frames=1/2 lines=72/74 widgets=0/0` |
| `reportList` | frame | ok | `ms=1.299/32 bytes=80175/81800 api=2/3 frames=0/0 lines=135/137 widgets=0/0` |
| `reportProfile` | frame | ok | `ms=0.071/32 bytes=1832/1900 api=0/0 frames=0/0 lines=3/4 widgets=0/0` |
| `reportContainers` | frame | ok | `ms=0.106/32 bytes=4179/4300 api=0/0 frames=0/0 lines=5/6 widgets=0/0` |
| `reportBands` | frame | ok | `ms=0.119/32 bytes=2258/2900 api=0/0 frames=0/0 lines=3/4 widgets=0/0` |
| `testModeStart` | transition | ok | `ms=1.267/32 bytes=32390/34000 api=11/13 frames=0/0 widgets=0/0` |
| `simModeStart` | transition | ok | `ms=2.410/32 bytes=252069/257400 api=47/49 frames=5/6 widgets=0/0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20270101-154915`](20270101-154915/) — **this run's measurement, not its diff.** Max CCN **15** across 5121
functions, **0** of them warned on; 5 file(s) in the 1000–1500 band and 0 over the 1500 cap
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
| 1000–1500 (on notice) | `modules/BandSets.lua` | 1027 | newly crossed at the 2.3.0 release run: 936 → 1022, mostly the edit and band log lines (DC-1, DC-2, DC-5), then 1027 with the spec presets (RangeMaster#25); accepted, first release (2.3.0, whose bundles count as one release run): one registry writer, 680 NLOC in 74 functions, avg CCN 5.9, max 15; split the resolver (`Resolve`, `ForUnit`, `Explain` and their helpers) out before 1500 |
| 1000–1500 (on notice) | `modules/Container.lua` | 1267 | the renderer in one file, grown by RNG-2's named helpers, then 1133 → 1247 by 2.1.0 (the fade, FF-2; the preview strips through a fade-out, TS2-1 and TS2-2; the showStrips split, REL-FIX), and 1247 → 1267 by 2.3.0 (log lines, DC-1, DC-2); 821 NLOC in 97 functions, avg CCN 4.5; tracked as RM-28 (`docs/audits/2026-12-30/`), owner Tushar: split the layout block out before 1500 |
| 1000–1500 (on notice) | `settings/BandSets.lua` | 1002 | newly crossed at the 2.3.0 release run: 986 → 1002 with tooltip words and refusal log lines; accepted, first release (2.3.0, whose bundles count as one release run): length, not tangle (697 NLOC in 111 functions, avg CCN 2.7); split the page header and its picker from the Bands tab before 1500 |
| 1000–1500 (on notice) | `tests/test_modes.lua` | 1230 | newly crossed at the 2.1.0 release run: 927 → 1129 with the chip cases (TS-1, TS-2), the real-name guard (RV-RM) and the fade-out strip case (TS2-1), then 1129 → 1230 by 2.3.0 with the sweep cases (TS4-1, TS5-1); case count, not tangle (1078 NLOC in 141 functions, avg CCN 2.1); tracked as RM-28 (`docs/audits/2026-12-30/`), owner Tushar: split by mode (Test mode, the sweep, the unlock) before 1500 |
| 1000–1500 (on notice) | `tests/test_range.lua` | 1343 | case count, not tangle; unchanged at 1343 since 2.0.0; tracked as RM-28 (`docs/audits/2026-12-30/`), owner Tushar: split the anchors' and rules' cases from the range engine's before 1500 |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

