# RangeMaster: checklist, 2027-01-01

Moment check, standard v2.154.0 (`STANDARDS.md` fetched and identical to the clean sibling checkout at the remote's head,
e0d5927, whose section files were read). HEAD 527b44e. This replaces the day's earlier record, made at ab6a0f3 (4402ae1). Since
then the only player files to change are modules/BandSetChoice.lua, modules/Diagnostics.lua and the README's Tests badge (4d65070,
DC-1 to DC-3). The evidence below was read again for that difference, and stands from the earlier record where nothing it rests on
changed.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; branch feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:39 names v1.152.0, the newest remote tag; the payload byte-identity case passed in the gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | all three places present; both quirks files stamped v2.154.0, the current version |
| releasing-§2.B4 | Four-suite battery | pass | Quick gate at HEAD green (totals below). Battery docs/automated-tests/20270101-154915, release 2.3.0, at fe471e4: lint, tests, perf and complexity `pass`, 0 failed, 0 complexity warnings, blindFiles 0, crashedFiles 0; its ANALYSIS.md records the Forever pass at 0 failed of 1085. `holds --step tests --version 2.3.0` prints `holds` |
| releasing-§2.B5 | Interface numbers current | pass | RangeMaster.toc:1 reads 120107, 16001. Retail 120107 was worked out by the chain and passed as `retail=120107`; Forever 16001 is clients-§1's number; `badges_match` true |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md both present, stamped v2.154.0 |
| releasing-§2.B7 | Loads clean on each client | block | docs/smoke-tests.md:1644, REL-LOAD-1: `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`, before the 2.2.0-release date 2026-12-26. It has to be run on this build |
| releasing-§2.B8 | No smoke debt since the last release | block | 26 of 32 new checks have a blank Result (list below); seven of them are new with RangeMaster#25 |
| releasing-§2.B9 | No open critical or high bug | block | `gh issue list`, bug + severity:critical: none; bug + severity:high: #25, "Band sets do not match each Retail spec's real ability range (Devourer shows in range at 25 to 30 yards)", state:untriaged. The fix is in the branch (4cb9103), and the issue is still open |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | The helper could not tell, so the diff was read: core/Database.lua:446-469 changes only when the upgrade writes its log lines. The ladder ends at step 6 at the tag and at HEAD, and no step was added. `db.char.bandSetHeld` (RangeMaster#25) is a new key with no step: absent reads as "not chosen" |
| releasing-§2.B11 | Changed hot paths have a fresh capture | block | The `UNIT_SPELLCAST_*` and `PLAYER_REGEN_*` handlers run changed code (list below). The newest capture, docs/perf-analysis/20261210-121945 (313823e, 2026-12-10), is older. No waiver in the attempt file |
| releasing-§2.B12 | Version named everywhere | owed | after the bump; the TOC still reads 2.2.0 |
| releasing-§2.B13 | No doc drift outside the README | pass | `holds --step docs` prints `holds`. The files changed since ab6a0f3 were read against the code; the two lines that had drifted (docs/debug.md, docs/module-map.md) are fixed in fe471e4. One note, below |
| releasing-§2.B14 | CurseForge page matches the repo | owed | after the bump (`/dev-copilot:wow-update-curseforge-project apply`); published (RangeMaster.toc:13, id 1864883), docs/curseforge.json present |
| releasing-§2.B15 | Test and sim data re-looked at | pass | docs/automated-tests/20270101-154915/ANALYSIS.md:78, *Preview and simulation data*: Current. docs/test-sim/2027-01-01-2/03_FIX_LIST.md reads "Nothing to fix.", so no P1 is open; `holds --step sim` prints `holds` |
| releasing-§2.B16 | README passes the README check | pass | 224 lines, no finding (table below). The counter was run again; since the earlier record only the Tests badge changed, 1082 to 1084, as docs/test-cases.md:1413 says |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-31 (standard v2.154.0): 0 High, 0 Medium, 3 Low |
| releasing-§2.B18 | The log can explain a bug | pass | docs/debug-coverage/2027-01-01 covers the tree (`holds --step debug` prints `holds`). Its one blocking row, DC-1, is closed by 4d65070 and was read at modules/BandSetChoice.lua:349 |
| releasing-§2.W1 | Older smoke debt | warn | 18 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | medium and low bugs: 0; enhancements: 3 (#23, #11, #9) |
| releasing-§2.W3 | Screenshots older than the look | warn | newest screenshot commit 2026-12-27; settings pages and band sets changed after it (list below). Showcase: captured at 5f91a74 (2026-12-13), 55 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false |
| releasing-§2.W5 | Seed lists against the current build | pass | `seeds.py status`: retail CURRENT 12.1.7.71586, forever CURRENT 1.60.1.71619. Run again today. Four ids joined the Retail lists after the newest seed bundle (note below) |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 2: RM-31 and RM-31a, open in form only (below) |
| releasing-§2.W7 | Noise and small gaps in the debug output | pass | no row open: DC-2 (modules/Diagnostics.lua:134) and DC-3 (modules/BandSetChoice.lua:359) are closed by 4d65070. Counts below |

Verdict: blocked by B7, B8, B9, B11. No question is open in the attempt file.

## B4, the commit gate at HEAD

Each through `ka0s-bounded`:

- `lua tests/run.lua`, Retail and `KA0S_KIT_CLIENT=forever`: 1084 passed, 0 failed, 1 skipped, each
- the same two with `--jobs 4` in place of `--jobs auto`, to leave the machine room: 1084 passed, 0 failed, 1 skipped, each
- `luacheck .`: 0 warnings / 0 errors in 139 files
- `python3 -m pytest -q -p no:cacheprovider tools/seeds`: 25 passed

The battery's figures: lint 0/0 in 139 files, 1084 passed, perf 15 scenarios with 56 of 56 budgets, max CCN 15 with 0 functions
over. The game client was running, so its timings may read high.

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
| BANDS-49 | docs/smoke-tests.md:1171 | blank | new since tag |
| PRESET-8 | docs/smoke-tests.md:1243 | blank | new since tag |
| PRESET-9 | docs/smoke-tests.md:1250 | blank | new since tag |
| SOUND-3 | docs/smoke-tests.md:1471 | blank | new since tag |
| FADE-13 | docs/smoke-tests.md:1548 | blank | new since tag |
| PANEL-2 | docs/smoke-tests.md:144 | cleared 2026-12-16 | id line changed since tag |
| PERF-3 | docs/smoke-tests.md:432 | cleared 2026-12-25 | id line changed since tag |
| FADE-1 | docs/smoke-tests.md:1486 | cleared 2026-12-16 | id line changed since tag |
| FADE-5 | docs/smoke-tests.md:1510 | cleared 2026-12-16 | id line changed since tag |
| FADE-11 | docs/smoke-tests.md:1537 | cleared 2026-12-29 | new since tag |
| FADE-12 | docs/smoke-tests.md:1544 | cleared 2026-12-29 | new since tag |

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

RangeMaster#25 and 4d65070 add no hot-path code. The spec's spell list is chosen when the anchors are resolved (modules/Range.lua:459), not
on a tick, and the follow-the-spec test, with its new log line, runs on the spell, spec, form and gear events (core/RangeMaster.lua:254). A form or spell
event can come in a fight, so a capture on a Druid would cover it as well.

Judged not a hot path:

- The one tick handler of the cursor follow (modules/Anchors_Cursor.lua) and modules/Ticker.lua did not change.
- modules/FramePicker.lua changed one log line in `FP.Cancel`, not its `OnUpdate`.
- Vendored files: no added or removed line sets an `OnUpdate` or registers an event. The chart, verdict, callout and waypoint
  files are not used by this addon. `OptionsDefaultLine.lua` adds a sentence to a settings row's tooltip, which is not play.
- The other changed files are settings pages, presets, the band set editor, the report, defaults and seeds.

## B13, what was read

- The whole tree was read for the docs sync ab6a0f3 and the record made on it. Here, only the files changed since: 4d65070,
  2246a67, fe471e4 and 527b44e.
- docs/debug.md: the `[BandSets]` row and the report's `band sets` row say what modules/BandSetChoice.lua:343-364 and
  modules/Diagnostics.lua:128-135 write. docs/module-map.md:45 names `FollowText`. BANDS-48 quotes the log line as the code builds it.
- Counts: docs/test-cases.md, the README badge and the gate agree on 1084.
- Citations: no live doc or comment names a line of the two changed modules.
- Dead exports: the one new function, `Choice.FollowText`, is used at modules/Diagnostics.lua:134.
- Note, not counted as drift: the function list in the header comment of modules/BandSetChoice.lua does not name `FollowText`. The
  docs step left it, as cosmetic.

## B16, the README check

| Rule | Result |
|---|---|
| H1, badges (Midnight 12.1.7, Forever 1.60.1, Tests 1084/1084), description, clients sentence | pass |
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
  Devourer, Outlaw, Balance or Restoration (`followSpec`, modules/BandSetChoice.lua:343). Pressing the button again holds it.
  docs/known-limitations.md and the release notes now say so.
- **W5: four Retail ids are newer than the seed run.** 56222, 259495, 193265 and 20473 are not in
  docs/seed-research/2026-12-30-retail/. tests/test_spec_reach.lua walks them on the same build's data; the next seed run checks
  their names and classes.

## B18 and W7, the debug rows

The owner said yes to all three on 2027-01-01, and 4d65070 builds them. Each was read at HEAD:

| Row | Question id | Read at | Kind | What the code does |
|---|---|---|---|---|
| DC-1 | DEBUG:missing:modules/BandSetChoice.lua:followSpec | modules/BandSetChoice.lua:349 | missing | writes one line with the reason (`whyStays`, :322) when a spec change leaves the set |
| DC-2 | DEBUG:missing:diagnostics:bandsets:held | modules/Diagnostics.lua:134 | missing | the report says `follows the spec=yes`, or `no` with the same reason |
| DC-3 | DEBUG:noise:modules/BandSetChoice.lua:followSpec | modules/BandSetChoice.lua:359 | noise | a set turned into the spec's own in place writes one line, not two |

The bundle's counts, taken before the three were built and expected to stay the same after: 171 lines in a normal session, 0 in a
steady state, 78 in the report. They were not measured again.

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
