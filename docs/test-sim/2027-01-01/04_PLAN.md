# Test and sim mode re-look, 2027-01-01: Phase 2b plan

Executes [03_FIX_LIST.md](03_FIX_LIST.md). Files 01 to 03 are frozen; only the ledger moves.

**Approval:** the run was started with `release`, and the owner's ruling of 2026-12-28 is its approval: every P1 to
P3 row that test and sim data, scenarios, suites, smoke rows and docs can close is taken without a question.

## Claude's calls

- One commit for the three rows: they are small and share this bundle.
- Both cases go in `tests/test_spec_reach.lua`, which holds the specs' data and the stand-in client.
- No smoke row: no data, scenario or code changed.

## Ledger

| Row | Status | Commit |
|---|---|---|
| TS-1 | done | the `TS6-1 + TS6-2 + TS6-3:` commit on `feat/2026-12-30-pre-release` |
| TS-2 | done | the same commit |
| TS-3 | done | the same commit |

## Left for later

Nothing.
