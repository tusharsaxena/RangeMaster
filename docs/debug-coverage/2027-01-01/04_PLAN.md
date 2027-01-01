# Range Master: debug coverage, plan, 2027-01-01

Status: done. The owner said yes to all three, 2027-01-01

The questions are in `docs/pre-release-checklist/attempt.json`, under the `debug` step, with these ids.

| Row | Id | Blocks | Recommended | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|---|---|
| DC-1 | `DEBUG:missing:modules/BandSetChoice.lua:followSpec` | yes | yes | yes | a band set that stays through a spec change says why, once per change | BANDS-48 | 4d65070 |
| DC-2 | `DEBUG:missing:diagnostics:bandsets:held` | no | yes | yes | the same case, and the band sets section of the report | BANDS-48 | 4d65070 |
| DC-3 | `DEBUG:noise:modules/BandSetChoice.lua:followSpec` | no | yes | yes | a spec change that moves the band set says one line | none | 4d65070 |
