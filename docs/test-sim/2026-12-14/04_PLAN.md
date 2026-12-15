# Test and sim mode re-look, 2026-12-14: Phase 2b plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, executing [03_FIX_LIST.md](03_FIX_LIST.md). Files 01 to 03
are frozen from this approval on; only the ledger below moves.

## Approval

**Decision: approved, all four rows.** 03_FIX_LIST.md's *Owner approval* records the owner's instruction for
this run (*"add test mode/sim mode data for all the new features you added"*, Ka0sAddonsCommonTasks,
2026-12-14) and the run lead's approval under it: TS-1 to TS-4, each on a 2026-12-13 batch feature (RM-10,
the ElvUI and Shadowed Unit Frames providers; RM-14, the per-class spell chip list). The work runs on
`feat/2026-12-14-test-sim`, the run's branch in every repo it touches. The owner reviews this bundle and the
smoke rows before merge, and can reverse any call.

The open decisions D1 to D7 were made by the run lead and are recorded at the end of 03_FIX_LIST.md. They
stand as written: all four rows; no `IsSpellUsable` in a preview; the predicate is `NS.Range.ChipAsks`; the
player's own list, no state word; smoke IDs MODES-16, CONT-21 and ANCHOR-19; TS-4's wording as D6; no new
scenario or state word.

## Claude's calls

- **TS-1's predicate is uncached.** `NS.Range.ChipAsks(id)` asks `NS.Compat.GetSpellInfo` and
  `NS.Compat.IsSpellKnown` on each call and does not read `chipRead`'s `known` cache, so a preview never
  depends on when the last rebuild ran. A preview asks it once per chip per tick, at most twelve chips a
  container, only while Test mode or a sweep runs.
- **TS-1's case pins the look, not only the answer.** Besides the three `InSpellRange` answers, it reads
  each drawn chip's edge color against the skin's `sem.good` and `sem.unknown`, so a renderer that dropped
  the answer would also go red.
- **TS-1's churn.** `test_modes`' *Test mode keeps the ticker reading the placeholder* and
  `test_sim_shows_unknown` read a chip answer with ID 1, which no client names. Both move to a seeded known
  spell, so the first still proves a chip reads in range and the second proves the unknown step, not
  `ChipAsks`, voids it.
- **TS-3's case lives in `tests/test_anchors_frame.lua`**, beside the live provider cases, under the
  `frames:` prefix the fix list names.
- **Commits.** One commit per fix in the order TS-1, TS-2, TS-3, TS-4. This plan lands with TS-1; each
  commit updates the ledger. The housekeeping (Index ranges, Pending sign-off, `docs/test-cases.md` and the
  README badge) lands with the fix that moves it.

## Rows left for later

None. All four rows are taken.

## Ledger

Gate at the last fix, both kit profiles: luacheck 0 warnings / 0 errors in 124 files; `lua tests/run.lua`
972 passed, 0 failed, 1 skipped (Retail and `KA0S_KIT_CLIENT=forever`); `tools/seeds` 23 passed. The
case count moved 968 to 972 (`docs/test-cases.md` and the README badge regenerated with each fix). Smoke
rows owed: MODES-16, CONT-21 and ANCHOR-19, every Result blank. The row that names this commit is
recorded by `git log --grep '^TS-4: '`.

| ID | Fix | Status | Commit |
|---|---|---|---|
| TS-1 | Test mode and the sweep ask `NS.Range.ChipAsks` before a chip answers | done: `test_preview_chip_matches_live` was red before the fix (Test mode answered `true,true,true`); `NS.Range.ChipAsks` added and read by both fake sources; two `test_modes` cases moved from ID 1 to a seeded known spell; MODES-16 added; gate 969 passed, 0 failed, 1 skipped on both clients, luacheck 0/0 | 48a5e31 |
| TS-2 | A case pins the chip row Test mode draws for the class's stored list | done: `test_test_mode_draws_the_class_list` pins today's behavior, so it passed before any change, as the fix list expects; run in a scratch copy with the chip Style reading the seeds over a stored list it went red (`expected 12, got 3`); no code change; CONT-21 added; gate 970 passed, 0 failed, 1 skipped on both clients, luacheck 0/0 | 3e5c040 |
| TS-3 | A case pins a preview on ElvUI and Shadowed Unit Frames containers | done: `frames: test_preview_on_elvui_and_suf` pins today's behavior, so it passed before any change; run in a scratch copy with `present()` hiding an anchor-hidden container in a preview it went red (*the SUF container still shows in Test mode*); no code change; ANCHOR-19 added to the checks, the results table and Pending sign-off; gate 971 passed, 0 failed, 1 skipped on both clients, luacheck 0/0 | 186ccf8 |
| TS-4 | The Spell chips tab names `/rm sim` | done: `settings: test_spell_chips_tab_names_the_sweep` was red before the fix (*a drawn label names /rm sim*); one note above the Spell list through a new `L` key in `locales/enUS.lua`'s key order, drawn whether or not the class is known; `docs/settings-panel.md` names it, CONT-21 gained its closing step (Result still blank); gate 972 passed, 0 failed, 1 skipped on both clients, luacheck 0/0 | this commit |
