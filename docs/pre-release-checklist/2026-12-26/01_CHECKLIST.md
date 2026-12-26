# Range Master: pre-release checklist, 2026-12-26

Standard v2.142.0 (fetched from raw.githubusercontent.com, master; the sibling `WowAddonStandards` checkout is clean at
10ff37b = `git ls-remote origin master`).
Run as `/dev-copilot:bump-version` Step 0b with `interface=120107`: B4 owed to Step 2, B12 to Step 4, B15 to Step 1b,
B14 to after the bump is merged and pushed.
Last release 2.1.0-release (2026-12-17), 50 commits since (38 without merges). HEAD c102b25 on master.

This is the day's second run. The first pass at 74e16b5 (this morning) found B3 and B6, cleared by f221fc5 (and the
README's `/rm config` by 9791d93); a pass at 7ba0427 found B13 (the Documentation map did not name
`docs/pre-release-checklist/`), cleared by 663aafd. The bump's Step 2 then
found the perf budget `presetPickerDismiss` over its byte ceiling (134885 of 114400): the preset picker read Test mode
before the skin picker (which previews in Test mode) was down, so its close turned Test mode back on. c102b25 fixed it
test first (perf back to 108469 bytes), and the helper was re-run there (facts.json). This record is of the tree at
c102b25, the tree the release battery 20261226-112921 measured.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | facts `branch`: master = default, dirty [] (record left out), behind 0 after `git fetch` (ahead 2: 663aafd, c102b25, unpushed) |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:39 v1.142.0 = newest remote tag v1.142.0 |
| releasing-§2.B3 | Standard reference current | pass | three places present (RangeMaster.toc:12, README badge, CLAUDE.md:6); docs/midnight-quirks.md:5 and docs/forever-quirks.md:5 stamped v2.142.0 = current |
| releasing-§2.B4 | Four-suite battery | owed — Step 2 | bump-version's battery decides both halves; commit gate not run here |
| releasing-§2.B5 | Interface numbers current | pass | RangeMaster.toc:1 `120107, 16001`, shape matches roster `retail+forever`; Retail 120107 = the owner-confirmed Live number (`interface=120107`); Forever 16001 = clients-§1:18; badges 12.1.7 / 1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | both expected files present, both stamped v2.142.0 |
| releasing-§2.B7 | Loads clean on each client | pass | docs/smoke-tests.md:1449 REL-LOAD-1 `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`, both on/after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since last release | pass | 14 checks new since tag (PRESET-7 among them, ruled passed in 7ba0427), `smoke.blocking` empty |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/RangeMaster --state open --label bug --label severity:critical` and `severity:high`: both `[]` |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `schema.changed` false: 6 steps at tag and HEAD (core/Database.lua:440), no migration file changed |
| releasing-§2.B11 | Changed hot paths have fresh capture | n/a | no hot path changed: Indicator.Paint is unchanged (only Style and dress swap SetTexture for NS.SetIcon, modules/Elements_Indicator.lua, modules/Elements_Spells.lua); core/RangeMaster.lua adds a once-at-login idle queue; settings/Presets.lua (7fd905d, c102b25) gates the preset picker's showing on Sim mode and hides the skin picker before it reads Test mode, a settings path; the vendored DebugLogTiming OnUpdate is debug-gated (libs/LibKa0s/DebugLogTiming.lua:209) |
| releasing-§2.B12 | Version named everywhere | owed — Step 4 | TOC and README top row still 2.1.0 |
| releasing-§2.B13 | No doc drift outside README | pass | report-only at 663aafd: count claims (Tests 1007 = docs/test-cases.md:1300; 1008 after c102b25, README badge and docs/test-cases.md regenerated in that commit), the Documentation map against `git ls-files docs`, slash verbs in docs, the comment citations added since SD-FIN-10 (ace0570; settings/Presets.lua's core/RangeMaster.lua `startRefusal` :322 and docs/test-sim/2026-12-26 resolve): no finding. The 7ba0427 pass's one finding (map without `docs/pre-release-checklist/`) fixed in 663aafd |
| releasing-§2.B14 | CurseForge page matches repo | owed — after the bump | published (RangeMaster.toc:13 id 1864883); docs/curseforge.json present at HEAD; `/dev-copilot:wow-update-curseforge-project apply` once the bump is merged and pushed |
| releasing-§2.B15 | Test and sim re-look | owed — Step 1b | asked and recorded by bump-version |
| releasing-§2.B16 | README passes wow-readme check | pass | 221 lines, no finding; Usage 6 sub-sections, max 247 words, total 1152 (outline below) |
| releasing-§2.W1 | Older smoke debt | warn | 18 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs medium/low: 0; enhancements 2: #11 Party, raid, arena and boss units; #9 Import and export containers and band sets as share strings |
| releasing-§2.W3 | Screenshots older than the look | warn | last screenshot commit 2026-12-13; visual commits since: 7cbf533f (icon art crop 0.08), 4a1c043c (element order and spell list on the pooled list) |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false |

The fetched releasing-§2 lists B1 to B16 and W1 to W4, matching the command's descriptions: nothing retired or stale.

## B16, the README check (wow-readme check, Steps 0 to 2, read-only)

| Rule | Result | Findings |
|---|---|---|
| Section order, no logo | pass | |
| H1 (item 1) | pass | README.md:1 `# Range Master (Retail and Forever)` |
| Badge row and keep-in-sync (item 2, #59) | pass | 12.1.7 / 1.60.1 match the TOC; Tests 1007/1007 = docs/test-cases.md:1300 Total; standard badge bare |
| Description and clients sentence (item 3) | pass | "Supports Retail and WoW Forever." before Screenshots |
| Usage: split, budgets, no lead | pass | 6 sub-sections, max 247 words (cap 300), total 1152 (cap 1500) |
| Usage: first-run path, headings, prose | pass | Getting started first |
| Usage: skin sentence | pass | README.md:130 `/rm skin` |
| Usage: configuration line | pass | README.md:140, `/rm` (or `/rm config`) and `/rm help` (or `/rangemaster help`) |
| How it works, FAQ, Troubleshooting | pass | `## How the range reading works` (README.md:143) |
| Reporting a bug, Issues | pass | fixed text with `/rm`; tusharsaxena/RangeMaster/issues |
| Version History | pass | top row 2.1.0 = TOC |
| Credits (item 12) | pass | last (README.md:216); Open Iconic only, matching the unprefixed `LibKa0s icons:` list (CLAUDE.md:40) |
| No library inventory, no numbered lists, no placeholders | pass | the placeholder grep finds no candidate |
| README-side slash parity | pass | every player-facing NS.COMMANDS row (settings/Slash.lua:33) named, `profile` README.md:77 and `preset` README.md:73; list/get/set/reset/resetall, perf and version are left to help by the owner's ruling of 2026-12-26 |
| Links resolve | pass | |
| De-AI pass | not re-run in check | no plainly generated passage noted |

Usage outline

| # | Sub-section | Words |
|---|---|---|
| — | (lead) | 0 |
| 1 | Getting started | 247 |
| 2 | Containers | 197 |
| 3 | A display's look | 134 |
| 4 | Band sets | 215 |
| 5 | Unlocked displays | 101 |
| 6 | Test mode, Sim mode and skins | 229 |
| — | (configuration line, README.md:140) | 29 |
|   | **Total** (target about 1250, cap 1500) | 1152 |

## W1, older smoke debt (18 checks)

INSTALL-5, INSTALL-7, INSTALL-8, INSTALL-9 (install); RANGE-6 (range); BANDS-26 to BANDS-30 (band sets);
ANCHOR-10, ANCHOR-13 to ANCHOR-19 (anchors). These are blank, failed or have no Result line (facts.json `smoke.older_open`).

## B11, the files

The own Lua files changed: core/CoreSetup.lua (NS.SetIcon), core/DebugLogSetup.lua (debug), core/RangeMaster.lua
(queueFirstRunPickers through Stepper.WhenIdle, once at login), core/SkinSetup.lua, modules/Diagnostics.lua,
modules/Elements_Indicator.lua and modules/Elements_Spells.lua (Style and dress only), settings/Presets.lua (the
preset picker refused under a running sweep, its first-run showing waiting for the sweep's stop; TS3-1..2) and the
other settings files. The vendored files with a hot marker in the file carry none in their diff. The newest capture
is docs/perf-analysis/20261210-121945 (313823e, 2026-12-10).
