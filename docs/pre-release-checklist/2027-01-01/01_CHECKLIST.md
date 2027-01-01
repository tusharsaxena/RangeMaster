# RangeMaster: checklist, 2027-01-01

Moment check, standard v2.154.0 (`STANDARDS.md` fetched and identical to the clean sibling checkout at the remote's head,
e0d5927, whose section files were read). HEAD ab6a0f3. This replaces the day's earlier record, made at 962f1e8 before the debug,
sim and docs steps covered RangeMaster#25 (a065c4e, f43ef1d, ab6a0f3). No addon code has changed since that record.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; branch feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:39 names v1.152.0, the newest remote tag; the payload byte-identity case passed in the gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | all three places present; both quirks files stamped v2.154.0, the current version |
| releasing-§2.B4 | Four-suite battery | block | Quick gate at HEAD green (totals below). The newest 2.3.0 battery, docs/automated-tests/20270101-144458, passed all four suites at 546299d, but no longer covers the tree: `holds --step tests --version 2.3.0` prints "no longer covers the tree; changed since: tests/test_spec_reach.lua". The tests step ran a trial on ab6a0f3, green in all four suites, and recorded no bundle: it is waiting for DEBUG:missing:modules/BandSetChoice.lua:followSpec (DC-1) |
| releasing-§2.B5 | Interface numbers current | pass | RangeMaster.toc:1 reads 120107, 16001. Retail 120107 was worked out by the chain and passed as `retail=120107`; Forever 16001 is clients-§1's number; `badges_match` true |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md both present, stamped v2.154.0 |
| releasing-§2.B7 | Loads clean on each client | block | docs/smoke-tests.md:1642, REL-LOAD-1: `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`, before the 2.2.0-release date 2026-12-26. It has to be run on this build |
| releasing-§2.B8 | No smoke debt since the last release | block | 26 of 32 new checks have a blank Result (list below); seven of them are new with RangeMaster#25 |
| releasing-§2.B9 | No open critical or high bug | block | `gh issue list`, bug + severity:critical: none; bug + severity:high: #25, "Band sets do not match each Retail spec's real ability range (Devourer shows in range at 25 to 30 yards)", state:untriaged. The fix is in the branch (4cb9103), and the issue is still open |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | The helper could not tell, so the diff was read: core/Database.lua:446-469 changes only when the upgrade writes its log lines. The ladder ends at step 6 at the tag and at HEAD, and no step was added. `db.char.bandSetHeld` (RangeMaster#25) is a new key with no step: absent reads as "not chosen" |
| releasing-§2.B11 | Changed hot paths have a fresh capture | block | The `UNIT_SPELLCAST_*` and `PLAYER_REGEN_*` handlers run changed code (list below). The newest capture, docs/perf-analysis/20261210-121945 (313823e, 2026-12-10), is older. No waiver in the attempt file |
| releasing-§2.B12 | Version named everywhere | owed | after the bump; the TOC still reads 2.2.0 |
| releasing-§2.B13 | No doc drift outside the README | pass | the 11 findings of the earlier record are fixed (ab6a0f3; docs/known-limitations.md:58-70 in f43ef1d) and were read again against the code; the files changed since 962f1e8 show no new one (below). `holds --step docs` prints `holds` |
| releasing-§2.B14 | CurseForge page matches the repo | owed | after the bump (`/dev-copilot:wow-update-curseforge-project apply`); published (RangeMaster.toc:13, id 1864883), docs/curseforge.json present |
| releasing-§2.B15 | Test and sim data re-looked at | pass | docs/automated-tests/20270101-144458/ANALYSIS.md:78, *Preview and simulation data*: Current. The newer bundle docs/test-sim/2027-01-01/03_FIX_LIST.md covers RangeMaster#25: no P1, no P2, its three P3 rows done. The next battery writes the section again |
| releasing-§2.B16 | README passes the README check | pass | 224 lines, no finding (table below); since the earlier record only the Tests badge changed, 1080 to 1082, as docs/test-cases.md says |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-31 (standard v2.154.0): 0 High, 0 Medium, 3 Low |
| releasing-§2.B18 | The log can explain a bug | block | docs/debug-coverage/2027-01-01 covers the tree (`holds --step debug` prints `holds`) and has one blocking row open: DC-1, DEBUG:missing:modules/BandSetChoice.lua:followSpec, modules/BandSetChoice.lua:321. When a spec change does not move the band set, the log does not say why |
| releasing-§2.W1 | Older smoke debt | warn | 18 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | medium and low bugs: 0; enhancements: 3 (#23, #11, #9) |
| releasing-§2.W3 | Screenshots older than the look | warn | newest screenshot commit 2026-12-27; settings pages and band sets changed after it (list below). Showcase: captured at 5f91a74 (2026-12-13), 54 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false |
| releasing-§2.W5 | Seed lists against the current build | pass | `seeds.py status`: retail CURRENT 12.1.7.71586, forever CURRENT 1.60.1.71619. Four ids joined the Retail lists after that run (note below) |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 2: RM-31 and RM-31a, open in form only (below) |
| releasing-§2.W7 | Noise and small gaps in the debug output | warn | 2 open rows that do not block: DC-2 (a gap in the report, modules/Diagnostics.lua:128) and DC-3 (noise, modules/BandSetChoice.lua:330). Counts below |

Verdict: blocked by B4, B7, B8, B9, B11, B18, and by three open questions: `DEBUG:missing:modules/BandSetChoice.lua:followSpec`, `DEBUG:missing:diagnostics:bandsets:held`, `DEBUG:noise:modules/BandSetChoice.lua:followSpec`.

## B4, the commit gate at HEAD

Each through `ka0s-bounded`:

- `lua tests/run.lua`, Retail and `KA0S_KIT_CLIENT=forever`: 1082 passed, 0 failed, 1 skipped, each
- the same two with `--jobs 4` in place of `--jobs auto`, to leave the machine room: 1082 passed, 0 failed, 1 skipped, each
- `luacheck .`: 0 warnings / 0 errors in 139 files
- `python3 -m pytest -q -p no:cacheprovider tools/seeds`: 25 passed

The tests step's trial on ab6a0f3, which is not a record: lint 0/0, tests 1082 passed on each client, perf 56 of 56 budgets,
complexity 0 functions above 15. Any accepted debug row changes code, so a battery recorded before that work would be out of date
at once.

## B8, the checks new since the tag

| Check | At | State | Why |
|---|---|---|---|
| PANEL-7 | docs/smoke-tests.md:168 | blank | new since tag |
| PANEL-8 | docs/smoke-tests.md:175 | blank | new since tag |
| MODES-18 | docs/smoke-tests.md:293 | blank | new since tag |
| MODES-19 | docs/smoke-tests.md:298 | blank | new since tag |
| DIAG-8 | docs/smoke-tests.md:362 | blank | new since tag |
| DIAG-9 | docs/smoke-tests.md:371 | blank | new since tag |
| DIAG-10 | docs/smoke-tests.md:377 | blank | new since tag |
| DIAG-11 | docs/smoke-tests.md:384 | blank | new since tag |
| DIAG-12 | docs/smoke-tests.md:392 | blank | new since tag |
| DIAG-13 | docs/smoke-tests.md:398 | blank | new since tag |
| DIAG-14 | docs/smoke-tests.md:406 | blank | new since tag |
| RANGE-22 | docs/smoke-tests.md:600 | blank | new since tag |
| RANGE-23 | docs/smoke-tests.md:604 | blank | new since tag |
| RANGE-24 | docs/smoke-tests.md:607 | blank | new since tag |
| RANGE-25 | docs/smoke-tests.md:609 | blank | new since tag |
| DRAW-14 | docs/smoke-tests.md:683 | blank | new since tag |
| CONT-25 | docs/smoke-tests.md:834 | blank | new since tag |
| CONT-26 | docs/smoke-tests.md:845 | blank | new since tag |
| BANDS-46 | docs/smoke-tests.md:1155 | blank | new since tag |
| BANDS-47 | docs/smoke-tests.md:1162 | blank | new since tag |
| BANDS-48 | docs/smoke-tests.md:1166 | blank | new since tag |
| BANDS-49 | docs/smoke-tests.md:1169 | blank | new since tag |
| PRESET-8 | docs/smoke-tests.md:1241 | blank | new since tag |
| PRESET-9 | docs/smoke-tests.md:1248 | blank | new since tag |
| SOUND-3 | docs/smoke-tests.md:1469 | blank | new since tag |
| FADE-13 | docs/smoke-tests.md:1546 | blank | new since tag |
| PANEL-2 | docs/smoke-tests.md:144 | cleared 2026-12-16 | id line changed since tag |
| PERF-3 | docs/smoke-tests.md:432 | cleared 2026-12-25 | id line changed since tag |
| FADE-1 | docs/smoke-tests.md:1484 | cleared 2026-12-16 | id line changed since tag |
| FADE-5 | docs/smoke-tests.md:1508 | cleared 2026-12-16 | id line changed since tag |
| FADE-11 | docs/smoke-tests.md:1535 | cleared 2026-12-29 | new since tag |
| FADE-12 | docs/smoke-tests.md:1542 | cleared 2026-12-29 | new since tag |

## B11, the handlers and the files

Base: 2.2.0-release (the newest capture is older).

- **`UNIT_SPELLCAST_*`**: `addon:OnPlateCast` (core/RangeMaster.lua:234) calls `Plates.CastChanged`
  (modules/Anchors_Nameplate.lua:374), which places a *Cast bar while casting* display through `placeOn` and `placeOwn`. Both
  changed (a64ef9d), as did `Instance:SetAnchorHidden` (modules/Container.lua, 2fea34f), which they call.
- **`PLAYER_REGEN_*`**: `addon:OnCombatChanged` (core/RangeMaster.lua:282) runs `Container.RefreshVisibility`,
  `Visibility.Evaluate`, `CM.FlushPending` and `Frame.FlushDeferred`, all changed (2fea34f, a64ef9d).
- **The range ticker**, 20 times a second in combat, runs changed code too: `Range.Get`, `Instance:Render`, `present` and
  `onSteady` (2fea34f) and the two sound timings (c72dce1). It is a `C_Timer` ticker, which the rule does not list, so it does
  not set this row by itself. It is the addon's steady cost, so it is the part a capture should measure.

The change is small. With logging off it is one test of the debug flag at each place, a remembered hide or no-range reason, a
count and two setting reads. The new log lines are behind that flag, but the handlers themselves run in normal play, so the
debug-mode exception does not cover them. The offline suite's bytes per iteration are the same as in the morning's run in all 15
scenarios; the rule does not accept that in place of a capture.

RangeMaster#25 adds no hot-path code. The spec's spell list is chosen when the anchors are resolved (modules/Range.lua:459), not
on a tick, and the follow-the-spec test runs on the spell, spec, form and gear events (core/RangeMaster.lua:254). A form or spell
event can come in a fight, so a capture on a Druid would cover it as well.

Judged not a hot path:

- The one tick handler of the cursor follow (modules/Anchors_Cursor.lua) and modules/Ticker.lua did not change.
- modules/FramePicker.lua changed one log line in `FP.Cancel`, not its `OnUpdate`.
- Vendored files: no added or removed line sets an `OnUpdate` or registers an event. The chart, verdict, callout and waypoint
  files are not used by this addon. `OptionsDefaultLine.lua` adds a sentence to a settings row's tooltip, which is not play.
- The other changed files are settings pages, presets, the band set editor, the report, defaults and seeds.

## B13, what was read

- Every finding of the earlier record, at its line: docs/module-map.md:42, 43, 45 and 46; docs/schema.md:169-178;
  docs/ARCHITECTURE.md:151, 162-164 and 253-256; docs/data-flow.md:41-46; docs/settings-panel.md:307 and 309 (modules/Range.lua:110
  and :133); docs/validate-seeds.md:31 (tools/seeds/seeds.py:517); docs/known-limitations.md:68-71; the superseded notes of RANGE-16,
  BANDS-15 and BANDS-20 in docs/smoke-tests.md. Each now says what the code does (core/RangeMaster.lua:246-280,
  modules/BandSetChoice.lua:258-337).
- The new limitation about **Use for this character** in 2.2.0: docs/known-limitations.md:140-145.
- Counts: docs/test-cases.md, the README badge and the gate agree on 1082.
- Citations: no `file:line` in the live docs or the code points past the end of its file. Paths that are not in this repo name a
  file of LibKa0s, another addon or the collection workspace.
- No Lua outside tests/ changed since the earlier record, which found no dead export and the command table in step.

## B16, the README check

| Rule | Result |
|---|---|
| H1, badges (Midnight 12.1.7, Forever 1.60.1, Tests 1082/1082), description, clients sentence | pass |
| Usage | pass: 6 sub-sections, no lead, no table, first-run path first, skin sentence and configuration line present |
| How it works, FAQ, Troubleshooting, Reporting a bug, Issues | pass |
| Version History | pass; top row 2.2.0 = the TOC |
| Credits, no library inventory, no logo, no numbered list, no angle-bracket placeholder | pass |
| Slash parity, relative links | pass |

| # | Sub-section | Words |
|---|---|---|
| | (lead) | 0 |
| 1 | Getting started | 254 |
| 2 | Containers | 202 |
| 3 | A display's look | 134 |
| 4 | Band sets | 221 |
| 5 | Unlocked displays | 101 |
| 6 | Test mode, Sim mode and skins | 266 |
| | (configuration line, README.md:142) | 29 |
| | **Total** (cap 1500) | 1207 |

## RangeMaster#25, two things to know

- **A choice made before this version is not marked.** `bandSetHeld` is written only from now on, so a character who pressed **Use
  for this character** on a shipped, unedited set of its class in 2.2.0 is moved to its spec's own set at the next login on
  Devourer, Outlaw, Balance or Restoration (modules/BandSetChoice.lua:319). Pressing the button again holds it.
  docs/known-limitations.md and the release notes now say so.
- **W5: four Retail ids are newer than the seed run.** 56222, 259495, 193265 and 20473 are not in
  docs/seed-research/2026-12-30-retail/. tests/test_spec_reach.lua walks them on the same build's data; the next seed run checks
  their names and classes.

## B18 and W7, the debug rows

| Row | Question id | At | Kind | Blocks |
|---|---|---|---|---|
| DC-1 | DEBUG:missing:modules/BandSetChoice.lua:followSpec | modules/BandSetChoice.lua:321 | missing | yes |
| DC-2 | DEBUG:missing:diagnostics:bandsets:held | modules/Diagnostics.lua:128 | missing | no |
| DC-3 | DEBUG:noise:modules/BandSetChoice.lua:followSpec | modules/BandSetChoice.lua:330 | noise | no |

None has a ruling or a commit. The bundle's counts, the same on both clients: 171 lines in a normal session, 0 in a steady state,
78 in the report.

## B17 and W6, the audit rows

- RM-32 (Low): closed by c613024; docs/ARCHITECTURE.md:104-106 names the Simulator, Window and Skin rows, and :18-19 the tabs.
- RM-31 (Low): the rule is met at HEAD. `storeEdit` writes the line (settings/Containers_SpellChips.lua:85), from 0bff3eb.
- RM-31a (Low): also met, by `refuseChip` (settings/Containers_SpellChips.lua:97) and the refusal lines in
  settings/BandSetDialogs.lua and settings/BandSets.lua, from the same commit.

The last two stay on the W6 list because 0bff3eb is filed under the debug step's ids, DC-1 and DC-2, and a row closes only on a
commit that names its own id. No code is owed.

The audit is older than RangeMaster#25 (4cb9103), so it did not read that code. The rule reads the newest audit only.

## W1, older smoke debt

- INSTALL: INSTALL-5, INSTALL-7, INSTALL-8, INSTALL-9
- RANGE: RANGE-6
- BANDS: BANDS-26, BANDS-27, BANDS-28, BANDS-29, BANDS-30
- ANCHOR: ANCHOR-10, ANCHOR-13, ANCHOR-14, ANCHOR-15, ANCHOR-16, ANCHOR-17, ANCHOR-18, ANCHOR-19

## W2, open enhancements

- #23 Aggro range, threat, and a pull / threat / chase panel (medium)
- #11 Party, raid, arena and boss units (low)
- #9 Import and export containers and band sets as share strings (low)

## W3, what a player sees differently

- 4cb9103: the Outlaw, Caster Druid and Devourer sets in the band set picker
- b055031: the Tool window scale row on General > Window
- 03d23a2: the order of the Window tab, and the Presets tab's headings
- e893a94: the Simulator tab
- c72dce1, c4d83bd: Sound delay, Sound interval and Spacing
- dd67cf9, b4c5660: grayed rows, tooltips and the Band sets header's button words
