# Range Master: debug coverage, plan, 2026-12-30

Status: closed (2026-12-31)

## The rulings

The owner answered all 20 rows "yes, as recommended" on 2026-12-31, and the one for LibKa0s (L-1), which was filed upstream.
The answers are kept in `docs/pre-release-checklist/attempt.json`, under the `debug` step, with these ids.

Built narrower than the list says, in four places:

- DC-1 and DC-2: a display's first state writes no line when it is simply shown, or has no unit. Otherwise a preset would
  write one line for each display it makes.
- DC-2: the shown and hidden lines are held to one a second per display, as the band lines are.
- DC-5: a color dragged through the picker writes one line, a second after the last change.
- DC-18: undoing a preset, and ending a preview, lose their second line about a restored snapshot.

## The ledger

| Row | Id | Blocks | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|---|
| DC-1 | `DEBUG:missing:modules/Container.lua:resolveBand` | yes | yes, as recommended (2026-12-31) | `tests/test_debug_displays.lua` | DIAG-8 | `DC-1 + DC-2` |
| DC-2 | `DEBUG:missing:modules/Container.lua:present` | yes | yes, as recommended (2026-12-31) | `tests/test_debug_displays.lua` | DIAG-8 | `DC-1 + DC-2` |
| DC-3 | `DEBUG:missing:modules/Range.lua:rebuildNow` | yes | yes, as recommended (2026-12-31) | `tests/test_debug_login.lua` | DIAG-9 | `DC-3 + DC-4 + DC-6` |
| DC-4 | `DEBUG:missing:core/Database.lua:climbLadder` | yes | yes, as recommended (2026-12-31) | `tests/test_debug_login.lua` | DIAG-9 | `DC-3 + DC-4 + DC-6` |
| DC-5 | `DEBUG:missing:modules/BandSets.lua:announce` | yes | yes, as recommended (2026-12-31) | `tests/test_debug_acts.lua` | DIAG-10 | `DC-5 + DC-15 + DC-18` |
| DC-6 | `DEBUG:missing:modules/BandSetChoice.lua:EnsureAssigned` | yes | yes, as recommended (2026-12-31) | `tests/test_debug_login.lua` | DIAG-9 | `DC-3 + DC-4 + DC-6` |
| DC-7 | `DEBUG:missing:modules/Anchors_Nameplate.lua:placeOn` | yes | yes, as recommended (2026-12-31) | `tests/test_debug_anchors.lua` | DIAG-11 | `DC-7 + DC-8 + DC-9 + DC-10` |
| DC-8 | `DEBUG:missing:modules/Anchors_Screen.lua:disable` | yes | yes, as recommended (2026-12-31) | `tests/test_debug_anchors.lua` | DIAG-11 | `DC-7 + DC-8 + DC-9 + DC-10` |
| DC-9 | `DEBUG:unsafe:core/RangeMaster.lua:setMode` | yes | yes, as recommended (2026-12-31) | `tests/test_debug_cost.lua` | none: nothing to see | `DC-7 + DC-8 + DC-9 + DC-10` |
| DC-10 | `DEBUG:missing:modules/ContainerManager.lua:FlushPending` | no | yes, as recommended (2026-12-31) | `tests/test_debug_anchors.lua` | DIAG-11 | `DC-7 + DC-8 + DC-9 + DC-10` |
| DC-11 | `DEBUG:missing:diagnostics:displays` | no | yes, as recommended (2026-12-31) | `tests/test_diagnostics.lua` | DIAG-12 | `DC-11 + DC-12` |
| DC-12 | `DEBUG:missing:diagnostics:bandsets` | no | yes, as recommended (2026-12-31) | `tests/test_diagnostics.lua` | DIAG-12 | `DC-11 + DC-12` |
| DC-13 | `DEBUG:missing:settings/Presets.lua:MaybeShowPresetPicker` | no | yes, as recommended (2026-12-31) | `tests/test_debug_refusals.lua` | DIAG-13 | `DC-13 + DC-14 + DC-16 + DC-17 + DC-19 + DC-20` |
| DC-14 | `DEBUG:missing:settings/Slash.lua:runNew` | no | yes, as recommended (2026-12-31) | `tests/test_debug_refusals.lua` | DIAG-13 | `DC-13 + DC-14 + DC-16 + DC-17 + DC-19 + DC-20` |
| DC-15 | `DEBUG:missing:core/RangeMaster.lua:NS.OnProfileDeleted` | no | yes, as recommended (2026-12-31) | `tests/test_debug_acts.lua` | DIAG-10 | `DC-5 + DC-15 + DC-18` |
| DC-16 | `DEBUG:missing:settings/BandSetDialogs.lua:buttons` | no | yes, as recommended (2026-12-31) | `tests/test_debug_refusals.lua` | DIAG-13 | `DC-13 + DC-14 + DC-16 + DC-17 + DC-19 + DC-20` |
| DC-17 | `DEBUG:missing:modules/Sounds.lua:play` | no | yes, as recommended (2026-12-31) | `tests/test_debug_refusals.lua` | DIAG-13 | `DC-13 + DC-14 + DC-16 + DC-17 + DC-19 + DC-20` |
| DC-18 | `DEBUG:noise:modules/ContainerManager.lua:Create` | no | yes, as recommended (2026-12-31) | `tests/test_debug_acts.lua` | DIAG-10 | `DC-5 + DC-15 + DC-18` |
| DC-19 | `DEBUG:noise:modules/Preview.lua:Preview.Refresh` | no | yes, as recommended (2026-12-31) | `tests/test_debug_refusals.lua` | DIAG-13 | `DC-13 + DC-14 + DC-16 + DC-17 + DC-19 + DC-20` |
| DC-20 | `DEBUG:missing:modules/Ticker.lua:Ticker.SetCombat` | no | yes, as recommended (2026-12-31) | none: words only | none: words only | `DC-13 + DC-14 + DC-16 + DC-17 + DC-19 + DC-20` |

## The counts

| | Before | After |
|---|---|---|
| Lines in a normal session | 160 | 157 |
| Lines in a steady state of 100 passes | 0 | 0 |
| Lines in the report, running | 63 | 78 |
| Lines written with logging off | 0 | 0 |
| Calls made on the way to a debug call with logging off | 33 | 0 |

The same on both clients. The after column comes from the script in `docs/debug-coverage/2026-12-31/02_COVERAGE.md`. It is
the script of this bundle, changed so that its clock moves (a band line waits up to a second), and with a step for a display
on the target's own nameplate. The report's own perf ceiling moved with it: 127400 to 156800 bytes, 68 to 92 API calls, 59 to
74 lines (`tests/perf.lua`).
