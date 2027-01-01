# RangeMaster: checklist, 2026-12-31

Moment check, standard v2.153.1 (`STANDARDS.md` fetched and identical to the clean sibling checkout at the remote's head,
2a41941, whose section files were read). HEAD e4fff3e.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty with the record left out; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; branch feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:39 names v1.150.0, the newest remote tag; the payload byte-identity case passed in the gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | all three places present; both quirks files stamped v2.153.1, the current version |
| releasing-§2.B4 | Four-suite battery | block | Quick gate at HEAD green (totals below). No release battery for 2.3.0: `prerelease.py holds --step tests --version 2.3.0` prints "there is no release battery for 2.3.0 under docs/automated-tests/". It waits for the ten open questions that block the release (below) |
| releasing-§2.B5 | Interface numbers current | pass | RangeMaster.toc:1 reads 120107, 16001. Retail 120107 was worked out by the chain and passed as `retail=120107`; Forever 16001 is clients-§1's number; `badges_match` true |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md both present, stamped v2.153.1 |
| releasing-§2.B7 | Loads clean on each client | block | docs/smoke-tests.md:1475, REL-LOAD-1: both clients passed on 2026-12-25, before the 2.2.0-release date 2026-12-26. It has to be run on this build |
| releasing-§2.B8 | No smoke debt since the last release | block | 2 of 4 new checks are blank: PRESET-8 (docs/smoke-tests.md:1103), FADE-13 (docs/smoke-tests.md:1396) |
| releasing-§2.B9 | No open critical or high bug | block | `gh issue list`, bug + severity:critical: none; bug + severity:high: #25, "Band sets do not match each Retail spec's real ability range (Devourer shows in range at 25 to 30 yards)" |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | `schema.changed` false: 6 steps at the tag and at HEAD (core/Database.lua:440), no migration file changed |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | no changed file touches an OnUpdate, a combat event handler or an in-play tooltip fill (list below) |
| releasing-§2.B12 | Version named everywhere | owed | after the bump; the TOC still reads 2.2.0 |
| releasing-§2.B13 | No doc drift outside the README | block | 11 findings, none ruled on: the 5 DOCS and 5 DEAD questions, and docs/ARCHITECTURE.md:184 (RM-29). The docs step read the whole tree at 01f7344 and `holds --step docs` prints `holds`; since then only README.md and attempt.json changed. Each finding re-read at HEAD |
| releasing-§2.B14 | CurseForge page matches the repo | owed | after the bump (`/dev-copilot:wow-update-curseforge-project apply`); published (RangeMaster.toc, id 1864883), docs/curseforge.json present |
| releasing-§2.B15 | Test and sim data re-looked at | block | the re-look ran (docs/test-sim/2026-12-30/, no P1 row), but the 2.3.0 battery bundle whose ANALYSIS.md must record it does not exist yet (B4) |
| releasing-§2.B16 | README passes the README check | block | 2 findings, both open questions: Tool window scale unnamed (README.md:136), the Devourer exception (README.md:168). Every other rule passes (table below) |
| releasing-§2.B17 | No open MUST deviation at Medium or above | block | docs/audits/2026-12-30 (standard v2.153.1): RM-26, Medium, open; core/SkinSetup.lua:348-350 still calls `O.SkinNotice(nil, noticeStore, true)` while stood down. No waiver, no claiming commit |
| releasing-§2.B18 | The log can explain a bug | block | docs/debug-coverage/2026-12-30: DC-1 to DC-9 open (list below); `holds --step debug` prints `holds`, no line of them built or ruled |
| releasing-§2.W1 | Older smoke debt | warn | 18 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | medium and low bugs: 0; enhancements: 3 (#23, #11, #9) |
| releasing-§2.W3 | Screenshots older than the look | warn | newest screenshot commit 2026-12-27; b055031 (2026-12-28) adds the Tool window scale row to General > Window, and it and fd6e4e8 add the default to settings tooltips. Showcase: captured at 5f91a74 (2026-12-13), 27 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false |
| releasing-§2.W5 | Seed lists against the current build | pass | `seeds.py status`: retail CURRENT 12.1.7.71586, forever CURRENT 1.60.1.71619 |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 5: RM-03 (launcher entry untested while disabled), RM-27 (Fixed by design section), RM-28 (watch-list files with no tracked ID), RM-29 (Taint Notes), RM-30 (window titles untested) |
| releasing-§2.W7 | Noise and small gaps in the debug output | warn | 11: 9 gaps (DC-10 to DC-17, DC-20) and 2 noise rows (DC-18, DC-19), list below; 160 lines in a normal session, 0 in a steady state |

Verdict: blocked by B4, B7, B8, B9, B13, B15, B16, B17, B18; and by 55 open questions that change files or block the release (10 block it).

## B4, the commit gate at HEAD

Each through `ka0s-bounded`:

- `lua tests/run.lua`, Retail and `KA0S_KIT_CLIENT=forever`: 1014 passed, 0 failed, 1 skipped, each
- the same two with `--jobs auto`: 1014 passed, 0 failed, 1 skipped, each
- `luacheck .`: 0 warnings / 0 errors in 127 files
- `python3 -m pytest -q -p no:cacheprovider tools/seeds`: 23 passed

The battery waits for: `RM-26`, `DEBUG:missing:modules/Container.lua:resolveBand`, `DEBUG:missing:modules/Container.lua:present`, `DEBUG:missing:modules/Range.lua:rebuildNow`, `DEBUG:missing:core/Database.lua:climbLadder`, `DEBUG:missing:modules/BandSets.lua:announce`, `DEBUG:missing:modules/BandSetChoice.lua:EnsureAssigned`, `DEBUG:missing:modules/Anchors_Nameplate.lua:placeOn`, `DEBUG:missing:modules/Anchors_Screen.lua:disable`, `DEBUG:unsafe:core/RangeMaster.lua:setMode`.

## B8, the checks new since the tag

| Check | At | State | Why |
|---|---|---|---|
| PRESET-8 | docs/smoke-tests.md:1103 | blank | new since tag |
| FADE-13 | docs/smoke-tests.md:1396 | blank | new since tag |
| FADE-11 | docs/smoke-tests.md:1385 | cleared 2026-12-29 | new since tag |
| FADE-12 | docs/smoke-tests.md:1392 | cleared 2026-12-29 | new since tag |

## B11, the files

Base: 2.2.0-release (the newest capture, docs/perf-analysis/20261210-121945, is older).

- Own files: defaults/Profile.lua (one default), defaults/SpellSeeds.lua (comment), settings/Containers.lua and
  settings/General.lua (settings rows). No handler.
- Vendored files: no added or removed line sets an OnUpdate or registers an event. libs/LibKa0s/OptionsSkinPicker.lua has
  OnUpdate handlers, in parts the diff does not touch.
- Tooltip code: libs/LibKa0s/TooltipBlockRoles.lua and the chart files changed, and no file of this addon uses either.
  libs/LibKa0s/OptionsDefaultLine.lua adds the default sentence when a settings row is hovered. That is a settings page and not
  play, so it is judged not a hot path.

## B13, the findings

| Finding | At |
|---|---|
| `DOCS:tests/test_debuglog.lua:core/DebugLogSetup.lua` | tests/test_debuglog.lua:265 |
| `DOCS:tests/test_surface_parity.lua:core/DebugLogSetup.lua` | tests/test_surface_parity.lua:73 |
| `DOCS:tests/test_envsetup.lua:tests/_kit/mock_base.lua` | tests/test_envsetup.lua:19 |
| `DOCS:tests/test_coresetup.lua:libs/LibKa0s/PerfPanel.lua` | tests/test_coresetup.lua:60 |
| `DOCS:settings/Presets.lua:turns test mode off` | settings/Presets.lua:171 |
| `DEAD:modules/Anchors_Nameplate.lua:NS.Plates.ForEachHostile` | modules/Anchors_Nameplate.lua:220 |
| `DEAD:modules/BandSets.lua:NS.BandSets.Normalize` | modules/BandSets.lua:528 |
| `DEAD:settings/Presets.lua:NS.PresetPickerHolding` | settings/Presets.lua:777 |
| `DEAD:settings/Containers.lua:NS.__containerRail` | settings/Containers.lua:162 |
| `DEAD:core/LifecycleSetup.lua:NS.IsDisabled` | core/LifecycleSetup.lua:138 |
| RM-29: Taint Notes names one hook of three | docs/ARCHITECTURE.md:184 |

## B16, the README check

| Rule | Result |
|---|---|
| H1, badges, the clients sentence, description (two paragraphs) | pass; Tests 1014/1014 = docs/test-cases.md:1307 |
| Usage | pass: 6 sub-sections, no lead, no table, first-run path first, skin sentence and configuration line present |
| How it works, FAQ, Troubleshooting, Reporting a bug, Issues | pass |
| Version History | pass; top row 2.2.0 = the TOC |
| Credits, no library inventory, no logo, no numbered list, no angle-bracket placeholder | pass |
| Slash parity, relative links | pass |
| A new player-facing setting is never named | finding, README.md:136 (`README:Tool window scale`) |
| The Devourer exception is not told | finding, README.md:168 (`README:Devourer band set`) |

| # | Sub-section | Words |
|---|---|---|
| | (lead) | 0 |
| 1 | Getting started | 254 |
| 2 | Containers | 197 |
| 3 | A display's look | 134 |
| 4 | Band sets | 215 |
| 5 | Unlocked displays | 101 |
| 6 | Test mode, Sim mode and skins | 229 |
| | (configuration line, README.md:139) | 29 |
| | **Total** (cap 1500) | 1159 |

221 lines.

## B18 and W7, the open debug rows

| Id | At | Blocks |
|---|---|---|
| `DEBUG:missing:modules/Container.lua:resolveBand` | modules/Container.lua:735 | yes |
| `DEBUG:missing:modules/Container.lua:present` | modules/Container.lua:809 | yes |
| `DEBUG:missing:modules/Range.lua:rebuildNow` | modules/Range.lua:580 | yes |
| `DEBUG:missing:core/Database.lua:climbLadder` | core/Database.lua:452 | yes |
| `DEBUG:missing:modules/BandSets.lua:announce` | modules/BandSets.lua:90 | yes |
| `DEBUG:missing:modules/BandSetChoice.lua:EnsureAssigned` | modules/BandSetChoice.lua:292 | yes |
| `DEBUG:missing:modules/Anchors_Nameplate.lua:placeOn` | modules/Anchors_Nameplate.lua:159 | yes |
| `DEBUG:missing:modules/Anchors_Screen.lua:disable` | modules/Anchors_Screen.lua:158 | yes |
| `DEBUG:unsafe:core/RangeMaster.lua:setMode` | core/RangeMaster.lua:351 | yes |
| `DEBUG:missing:modules/ContainerManager.lua:FlushPending` | modules/ContainerManager.lua:97 | no |
| `DEBUG:missing:diagnostics:displays` | modules/Diagnostics.lua:128 | no |
| `DEBUG:missing:diagnostics:bandsets` | modules/Diagnostics.lua:128 | no |
| `DEBUG:missing:settings/Presets.lua:MaybeShowPresetPicker` | settings/Presets.lua:675 | no |
| `DEBUG:missing:settings/Slash.lua:runNew` | settings/Slash.lua:178 | no |
| `DEBUG:missing:core/RangeMaster.lua:NS.OnProfileDeleted` | core/RangeMaster.lua:474 | no |
| `DEBUG:missing:settings/BandSetDialogs.lua:buttons` | settings/BandSetDialogs.lua:274 | no |
| `DEBUG:missing:modules/Sounds.lua:play` | modules/Sounds.lua:74 | no |
| `DEBUG:noise:modules/ContainerManager.lua:Create` | modules/ContainerManager.lua:287 | no |
| `DEBUG:noise:modules/Preview.lua:Preview.Refresh` | modules/Preview.lua:70 | no |
| `DEBUG:missing:modules/Ticker.lua:Ticker.SetCombat` | docs/debug.md:36 | no |

## W1, older smoke debt

- INSTALL: INSTALL-5, INSTALL-7, INSTALL-8, INSTALL-9
- RANGE: RANGE-6
- BANDS: BANDS-26, BANDS-27, BANDS-28, BANDS-29, BANDS-30
- ANCHOR: ANCHOR-10, ANCHOR-13, ANCHOR-14, ANCHOR-15, ANCHOR-16, ANCHOR-17, ANCHOR-18, ANCHOR-19

INSTALL-7, INSTALL-8 and INSTALL-9 have a blank Result line, while the sign-off table of docs/smoke-tests.md records them as
passed on 2026-12-10. The Result line is what counts.

## W2, open enhancements

- #23 Aggro range, threat, and a pull / threat / chase panel (medium)
- #11 Party, raid, arena and boss units (low)
- #9 Import and export containers and band sets as share strings (low)
