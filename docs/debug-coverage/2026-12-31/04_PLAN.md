# Range Master: debug coverage, plan, 2026-12-31

Status: closed (2026-12-31)

## The rulings

The owner answered both rows "yes, as recommended" on 2026-12-31. The answers are kept in
`docs/pre-release-checklist/attempt.json`, under the `debug` step, with these ids.

DC-2 also covers two refusals the list did not name, in the same functions or on the same page: a restore of a set that
already matches its preset, and the page's Defaults while a shipped preset is viewed.

## The ledger

| Row | Id | Blocks | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|---|
| DC-1 | `DEBUG:missing:settings/Containers_SpellChips.lua:writeList` | yes | yes, as recommended (2026-12-31) | `tests/test_debug_acts.lua` | DIAG-14 | `DC-1 + DC-2` |
| DC-2 | `DEBUG:missing:settings/BandSetDialogs.lua:copyBands` | no | yes, as recommended (2026-12-31) | `tests/test_debug_refusals.lua`, `tests/test_debug_acts.lua` | DIAG-14 | `DC-1 + DC-2` |

## The counts

| | Before | After |
|---|---|---|
| Lines in a normal session | 164 | 171 |
| Lines in a steady state of 100 passes | 0 | 0 |
| Lines in the report, running | 78 | 78 |
| Lines written with logging off | 0 | 0 |
| Calls made on the way to a debug call with logging off | 0 | 0 |

The same on both clients. Both columns come from the script in `docs/debug-coverage/2026-12-31-2/02_COVERAGE.md`, which uses the
settings page's own controls; the script of this bundle went past them and gives 157 for both. Of the 7 new lines, four are
edits of the spell list and three are refusals. The log can now say how a spell list came to be what it is, and why a page or a
dialog did nothing.
