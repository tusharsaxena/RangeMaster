# Test and sim mode re-look, 2026-12-30: Phase 2b plan

Executes [03_FIX_LIST.md](03_FIX_LIST.md). Files 01 to 03 are frozen; only the ledger moves.

**Approval:** the run was started with `release`, and the owner's ruling of 2026-12-28 is its approval: every P1 to
P3 row that test and sim data, scenarios, suites, smoke rows and docs can close is taken without a question.

## Claude's calls

- One commit for both rows: they are small and share this bundle.
- TS-1 sits beside `test_sim_draws_the_dead_zone` in `tests/test_modes.lua` (now 1184 lines, under the cap).
- PRESET-8 keeps its Result blank and has a *Pending sign-off* row. No signed-off row's steps changed.

## Ledger

| Row | Status | Commit |
|---|---|---|
| TS-1 | done | the `TS4-1 + TS4-2:` commit on `feat/2026-12-30-pre-release` |
| TS-2 | done | the same commit |

## Left for later

Nothing.
