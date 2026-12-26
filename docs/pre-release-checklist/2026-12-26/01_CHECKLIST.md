# Range Master: pre-release checklist, 2026-12-26

Standard v2.142.0 (the title line of `standards/STANDARDS.md` fetched from raw.githubusercontent.com, master; the
sibling `WowAddonStandards` checkout is clean at 10ff37b = `git ls-remote origin master`, and its section files were
read).
Run as releasing-§4 step 7, after the bump (2bf0a34, Release 2.1.1), the merge and push to master and the CurseForge
apply, with `interface=120107` (owner-confirmed). The `bump` and `after bump` rows (B4's battery, B12, B14, B15) now
evaluate. Last release 2.1.0-release (2026-12-17), 52 commits since (40 without merges). HEAD 7fe3166 on master.

This is the day's third run; it rewrites the folder whole. The second run (at c102b25, carried by the bump commit)
was ready with B4, B12, B14 and B15 owed. Since then: 2bf0a34 (the bump: TOC, NS.version, README Version History,
the release bundle 20261226-112921 and its RESULTS.md row) and 7fe3166 (the 2.1.1 row's wording, docs/ARCHITECTURE.md
state of the tree).

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | facts `branch`: master = default, dirty [] (record left out), ahead 0, behind 0 after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:39 v1.142.0 = newest remote tag v1.142.0; byte identity proved by the commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | three places present (RangeMaster.toc:12, README badge, CLAUDE.md:6); docs/midnight-quirks.md and docs/forever-quirks.md stamped v2.142.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | check: `ka0s-bounded lua tests/run.lua` 1008/0/1 (1009), the same under `KA0S_KIT_CLIENT=forever` 1008/0/1, both with `--jobs auto` 1008/0/1, `pytest tools/seeds` 23 passed, `ka0s-bounded luacheck .` 0 warnings / 0 errors in 127 files. bump: docs/automated-tests/20261226-112921/manifest.json (committed in 2bf0a34, after the tag): lint, tests, perf (55/55 budgets), complexity all `pass`, complexity warnings 0, blindFiles 0, verdict green |
| releasing-§2.B5 | Interface numbers current | pass | RangeMaster.toc:1 `120107, 16001`, shape matches roster `retail+forever`; Retail 120107 = the owner-confirmed Live number (`interface=120107`, from the owner); Forever 16001 = clients-§1's table; badges 12.1.7 / 1.60.1 match (`badges_match` true) |
| releasing-§2.B6 | Quirks catalogs current | pass | both expected files present, both stamped v2.142.0 |
| releasing-§2.B7 | Loads clean on each client | pass | docs/smoke-tests.md:1449 REL-LOAD-1 `Result: Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`, both on/after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since last release | pass | 14 checks new since tag, `smoke.blocking` empty (PRESET-7 ruled passed by the owner, 2026-12-26) |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/RangeMaster --state open --label bug --label severity:critical` and `severity:high`: both `[]` |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `schema.changed` false: 6 steps at tag and HEAD (core/Database.lua:440), no migration file changed |
| releasing-§2.B11 | Changed hot paths have fresh capture | n/a | no hot path changed (files below); the two commits since the last run change no Lua beyond `NS.version` (core/Namespace.lua:9) |
| releasing-§2.B12 | Version named everywhere | pass | RangeMaster.toc:5 `## Version: 2.1.1`; README.md:213 top Version History row `2.1.1 | 2026-12-26`; core/Namespace.lua:9 `NS.version = "2.1.1"`; no README badge carries the version; docs/ARCHITECTURE.md:14 state of the tree 2.1.1 |
| releasing-§2.B13 | No doc drift outside README | pass | report-only over the changes since the last run (2bf0a34, 7fe3166): RESULTS.md row 20261226-112921 matches its manifest; Tests 1008 = docs/test-cases.md:1301 Total = the gate's 1008; docs/ARCHITECTURE.md:14-27 names 2.1.1 and what it carries; no comment citation added; the earlier run's pass over the whole tree stands (no finding) |
| releasing-§2.B14 | CurseForge page matches repo | pass | published (RangeMaster.toc:13 id 1864883); docs/curseforge.json present at HEAD; Ka0sAddonsCommonTasks/docs/2026-12-26-RELEASE/CF_SYNC.md: the lead's `/dev-copilot:wow-update-curseforge-project apply` after the push, save PUT answered 200 with the 2.1.1 row, the public page shows `2.1.1  2026-12-26`, name, slug and summary match, no other managed source changed since the 2026-12-24/25 sync. No browser opened in this run (the lead's browser ran the sync) |
| releasing-§2.B15 | Test and sim re-look | pass | docs/automated-tests/20261226-112921/ANALYSIS.md:61-65 records the re-look: Answer Refreshed, files reviewed, docs/test-sim/2026-12-26/ (7fd905d, 7825e6a, and c102b25 from the release gate) |
| releasing-§2.B16 | README passes wow-readme check | pass | 222 lines, no finding; the only change since the last run's full check is the 2.1.1 Version History row (README.md:213), which now matches the TOC; Usage 6 sub-sections, max 247 words, total 1152 (outline below) |
| releasing-§2.W1 | Older smoke debt | warn | 18 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs medium/low: 0; enhancements 3: #23 Aggro range, threat and a threat panel; #11 Party, raid, arena and boss units; #9 Import and export containers and band sets as share strings |
| releasing-§2.W3 | Screenshots older than the look | warn | last screenshot commit 2026-12-13; visual commits since the tag: 7cbf533f (icon art crop 0.08), 4a1c043c (element order and spell list on the pooled list) |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false |

The fetched releasing-§2 lists B1 to B16 and W1 to W4, matching the command's descriptions: nothing retired or stale.

## B16, the README check (wow-readme check, Steps 0 to 2, read-only)

| Rule | Result | Findings |
|---|---|---|
| Section order, no logo | pass | |
| H1 (item 1) | pass | README.md:1 `# Range Master (Retail and Forever)` |
| Badge row and keep-in-sync (item 2, #59) | pass | 12.1.7 / 1.60.1 match the TOC; Tests 1008/1008 = docs/test-cases.md:1301 Total; standard badge bare |
| Description and clients sentence (item 3) | pass | "Supports Retail and WoW Forever." before Screenshots |
| Usage: split, budgets, no lead | pass | 6 sub-sections, max 247 words (cap 300), total 1152 (cap 1500) |
| Usage: first-run path, headings, prose | pass | Getting started first |
| Usage: skin sentence | pass | `/rm skin` |
| Usage: configuration line | pass | `/rm` (or `/rm config`) and `/rm help` (or `/rangemaster help`) |
| How it works, FAQ, Troubleshooting | pass | `## How the range reading works` |
| Reporting a bug, Issues | pass | fixed text with `/rm`; tusharsaxena/RangeMaster/issues |
| Version History | pass | top row 2.1.1 (README.md:213) = TOC |
| Credits (item 12) | pass | last; Open Iconic only, matching the `LibKa0s icons:` list (CLAUDE.md:40) |
| No library inventory, no numbered lists, no placeholders | pass | the 2.1.1 row adds none |
| README-side slash parity | pass | every player-facing NS.COMMANDS row (settings/Slash.lua:33) named; list/get/set/reset/resetall, perf and version left to help by the owner's ruling of 2026-12-26 |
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
| — | (configuration line) | 29 |
|   | **Total** (target about 1250, cap 1500) | 1152 |

## W1, older smoke debt (18 checks)

INSTALL-5, INSTALL-7, INSTALL-8, INSTALL-9 (install); RANGE-6 (range); BANDS-26 to BANDS-30 (band sets);
ANCHOR-10, ANCHOR-13 to ANCHOR-19 (anchors). These are blank, failed or have no Result line (facts.json `smoke.older_open`).

## B11, the files

The own Lua files changed since the tag: core/CoreSetup.lua (NS.SetIcon), core/DebugLogSetup.lua (debug),
core/Namespace.lua (the version), core/RangeMaster.lua (queueFirstRunPickers through Stepper.WhenIdle, once at login),
core/SkinSetup.lua, modules/Diagnostics.lua, modules/Elements_Indicator.lua and modules/Elements_Spells.lua (Style and
dress only; Indicator.Paint unchanged), settings/Presets.lua (the preset picker refused under a running sweep, its
first-run showing waiting for the sweep's stop, the skin picker hidden before it reads Test mode) and the other
settings files. The vendored DebugLogTiming OnUpdate is debug-gated (libs/LibKa0s/DebugLogTiming.lua:209); the other
vendored files with a hot marker in the file carry none in their diff. The newest capture is
docs/perf-analysis/20261210-121945 (313823e, 2026-12-10).
