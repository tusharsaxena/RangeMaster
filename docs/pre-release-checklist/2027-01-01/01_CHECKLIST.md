# RangeMaster: checklist, 2027-01-01

Moment check, standard v2.154.0 (`STANDARDS.md` fetched and identical to the clean sibling checkout at the remote's head,
e0d5927, whose section files were read). HEAD 962f1e8. This replaces the
morning's record of the same day, made before the per-spec ranges of RangeMaster#25 (4cb9103, 546299d).

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; branch feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:39 names v1.152.0, the newest remote tag; the payload byte-identity case passed in the gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | all three places present; both quirks files stamped v2.154.0, the current version |
| releasing-§2.B4 | Four-suite battery | pass | Quick gate at HEAD green (totals below). `docs/automated-tests/20270101-144458/manifest.json`, release 2.3.0: lint, tests, perf and complexity `pass`, 0 failed, 0 complexity warnings, blindFiles 0, crashedFiles 0; its ANALYSIS.md records Forever at 0 failed. `prerelease.py holds --step tests --version 2.3.0` prints `holds` |
| releasing-§2.B5 | Interface numbers current | pass | RangeMaster.toc:1 reads 120107, 16001. Retail 120107 was worked out by the chain and passed as `retail=120107`; Forever 16001 is clients-§1's number; `badges_match` true |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md both present, stamped v2.154.0 |
| releasing-§2.B7 | Loads clean on each client | block | docs/smoke-tests.md:1636, REL-LOAD-1: `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`, before the 2.2.0-release date 2026-12-26. It has to be run on this build |
| releasing-§2.B8 | No smoke debt since the last release | block | 26 of 32 new checks have a blank Result (list below); seven of them are new with RangeMaster#25 |
| releasing-§2.B9 | No open critical or high bug | block | `gh issue list`, bug + severity:critical: none; bug + severity:high: #25, "Band sets do not match each Retail spec's real ability range (Devourer shows in range at 25 to 30 yards)", state:untriaged. The fix is in the branch (4cb9103), and the issue is still open |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | The helper could not tell, so the diff was read: core/Database.lua:446-469 changes only when the upgrade writes its log lines. The ladder ends at step 6 at the tag and at HEAD, and no step was added. `db.char.bandSetHeld` (RangeMaster#25) is a new key with no step: absent reads as "not chosen" |
| releasing-§2.B11 | Changed hot paths have a fresh capture | block | The `UNIT_SPELLCAST_*` and `PLAYER_REGEN_*` handlers run changed code (list below). The newest capture, docs/perf-analysis/20261210-121945 (313823e, 2026-12-10), is older. No waiver in the attempt file |
| releasing-§2.B12 | Version named everywhere | owed | after the bump; the TOC still reads 2.2.0 |
| releasing-§2.B13 | No doc drift outside the README | block | 11 findings since RangeMaster#25, listed below with their lines. `holds --step docs` agrees: the docs sync at 20e2f47 is older than that code |
| releasing-§2.B14 | CurseForge page matches the repo | owed | after the bump (`/dev-copilot:wow-update-curseforge-project apply`); published (RangeMaster.toc:13, id 1864883), docs/curseforge.json present |
| releasing-§2.B15 | Test and sim data re-looked at | pass | the bundle's ANALYSIS.md, *Preview and simulation data*: Current. docs/test-sim/2026-12-31-2/ has no P1 row ("Nothing to fix") but is older than RangeMaster#25; for 4cb9103 and 546299d the test step read the code and the suites itself, and `holds --step sim` still prints that the bundle is behind. It left one P3, a doc line, which is under B13 |
| releasing-§2.B16 | README passes the README check | pass | 224 lines, no finding (table below) |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-31 (standard v2.154.0): 0 High, 0 Medium, 3 Low |
| releasing-§2.B18 | The log can explain a bug | not evaluated | `holds --step debug`: "4cb91039ab changed code since docs/debug-coverage/2026-12-31-2" in six files. That check found nothing to fix, but it no longer covers the tree. The fix is `/dev-copilot:wow-debug-coverage` |
| releasing-§2.W1 | Older smoke debt | warn | 18 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | medium and low bugs: 0; enhancements: 3 (#23, #11, #9) |
| releasing-§2.W3 | Screenshots older than the look | warn | newest screenshot commit 2026-12-27; settings pages and band sets changed after it (list below). Showcase: captured at 5f91a74 (2026-12-13), 54 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false |
| releasing-§2.W5 | Seed lists against the current build | pass | `seeds.py status`: retail CURRENT 12.1.7.71586, forever CURRENT 1.60.1.71619. Four ids joined the Retail lists after that run (note below) |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 2: RM-31 and RM-31a, open in form only (below) |
| releasing-§2.W7 | Noise and small gaps in the debug output | not evaluated | it reads the same bundle as B18, which is behind the code; that bundle had no open row |

Verdict: blocked by B7, B8, B9, B11, B13, B18.

## B4, the commit gate at HEAD

Each through `ka0s-bounded`:

- `lua tests/run.lua`, Retail and `KA0S_KIT_CLIENT=forever`: 1080 passed, 0 failed, 1 skipped, each
- the same two with `--jobs 4` in place of `--jobs auto`, to leave the machine room: 1080 passed, 0 failed, 1 skipped, each
- `luacheck .`: 0 warnings / 0 errors in 139 files
- `python3 -m pytest -q -p no:cacheprovider tools/seeds`: 25 passed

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
| RANGE-22 | docs/smoke-tests.md:599 | blank | new since tag |
| RANGE-23 | docs/smoke-tests.md:603 | blank | new since tag |
| RANGE-24 | docs/smoke-tests.md:606 | blank | new since tag |
| RANGE-25 | docs/smoke-tests.md:608 | blank | new since tag |
| DRAW-14 | docs/smoke-tests.md:682 | blank | new since tag |
| CONT-25 | docs/smoke-tests.md:833 | blank | new since tag |
| CONT-26 | docs/smoke-tests.md:844 | blank | new since tag |
| BANDS-46 | docs/smoke-tests.md:1150 | blank | new since tag |
| BANDS-47 | docs/smoke-tests.md:1157 | blank | new since tag |
| BANDS-48 | docs/smoke-tests.md:1161 | blank | new since tag |
| BANDS-49 | docs/smoke-tests.md:1164 | blank | new since tag |
| PRESET-8 | docs/smoke-tests.md:1236 | blank | new since tag |
| PRESET-9 | docs/smoke-tests.md:1243 | blank | new since tag |
| SOUND-3 | docs/smoke-tests.md:1464 | blank | new since tag |
| FADE-13 | docs/smoke-tests.md:1541 | blank | new since tag |
| PANEL-2 | docs/smoke-tests.md:144 | cleared 2026-12-16 | id line changed since tag |
| PERF-3 | docs/smoke-tests.md:432 | cleared 2026-12-25 | id line changed since tag |
| FADE-1 | docs/smoke-tests.md:1479 | cleared 2026-12-16 | id line changed since tag |
| FADE-5 | docs/smoke-tests.md:1503 | cleared 2026-12-16 | id line changed since tag |
| FADE-11 | docs/smoke-tests.md:1530 | cleared 2026-12-29 | new since tag |
| FADE-12 | docs/smoke-tests.md:1537 | cleared 2026-12-29 | new since tag |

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

## B13, the findings

Read: every file changed since 20e2f47, the live docs that describe them, and every `file:line` citation in the docs and the code.

| At | What is out of step |
|---|---|
| docs/module-map.md:42 | the `NS.SpellSeeds` shape leaves out `specs`, a spec's own spell list (defaults/SpellSeeds.lua:7) |
| docs/module-map.md:43 | the `NS.BandSetPresets` members leave out `SPEC_KEYS` and `CLASS_OF` (defaults/BandSetPresets.lua:11-12) |
| docs/module-map.md:45 | the `NS.BandSetChoice` row leaves out the held mark, `db.char.bandSetHeld`, and that an assignment follows the spec |
| docs/module-map.md:46 | `Anchor` is described as one list per role; a spec's own list is now asked first (modules/Range.lua:459) |
| docs/schema.md:169-176 | the writer list for `db.char` names two keys, not `bandSetHeld`, and says `EnsureAssigned` runs on the spec events only for a character whose default waits on its spec. It now also moves an assignment there |
| docs/ARCHITECTURE.md:160-161, docs/data-flow.md:41-43 | the spell and spec events are shown as a range rebuild only. `addon:OnSpellsChanged` also runs `ensureAssigned`, which can change the band set |
| docs/settings-panel.md:307 | cites modules/Range.lua:108 for the 0.5 s wait; it is now line 110 |
| docs/settings-panel.md:309 | cites modules/Range.lua:131 for the 8 yd limit; it is now line 133 |
| docs/validate-seeds.md:31 | `ranged-reach` is said to cover `anchors.ranged`; the tool now checks a spec's list by it too (tools/seeds/seeds.py:517) |
| docs/known-limitations.md:58-70 | the features with no sweep step leave out a spec change that swaps the band set (the battery's own note, a P3) |
| docs/smoke-tests.md:563-564, 937, 942-944, 1580 | RANGE-16 and BANDS-15 still expect a Devourer on Caster 40 and the class bands on Outlaw and the caster Druids, and the amendments table sends the reader to BANDS-38, itself superseded by BANDS-47. Their results are not in question |

No finding elsewhere: docs/test-cases.md, the README badge and the gate agree on 1080; RESULTS.md's new row matches its manifest;
the command table is unchanged and agrees with the README; the other sixteen citations of docs/settings-panel.md, *Fixed by
design*, point at the right lines; no new function is without a caller.

## B16, the README check

| Rule | Result |
|---|---|
| H1, badges (Midnight 12.1.7, Forever 1.60.1, Tests 1080/1080), description, clients sentence | pass |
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
  Devourer, Outlaw, Balance or Restoration (modules/BandSetChoice.lua:319). Pressing the button again holds it. No doc says this.
- **W5: four Retail ids are newer than the seed run.** 56222, 259495, 193265 and 20473 are not in
  docs/seed-research/2026-12-30-retail/. tests/test_spec_reach.lua walks them on the same build's data; the next seed run checks
  their names and classes.

## B17 and W6, the audit rows

- RM-32 (Low): closed by c613024; docs/ARCHITECTURE.md:104-106 names the Simulator, Window and Skin rows, and :18-19 the tabs.
- RM-31 (Low): the rule is met at HEAD. `storeEdit` writes the line (settings/Containers_SpellChips.lua:85), from 0bff3eb.
- RM-31a (Low): also met, by `refuseChip` (settings/Containers_SpellChips.lua:97) and the refusal lines in
  settings/BandSetDialogs.lua and settings/BandSets.lua, from the same commit.

The last two stay on the W6 list because 0bff3eb is filed under the debug step's ids, DC-1 and DC-2, and a row closes only on a
commit that names its own id. No code is owed.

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
