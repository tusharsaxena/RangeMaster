# Range Master: debug coverage, plan, 2026-12-31

Status: building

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
