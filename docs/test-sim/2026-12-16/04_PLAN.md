# Test and sim mode re-look, 2026-12-16: Phase 2b plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, executing [03_FIX_LIST.md](03_FIX_LIST.md). Files 01 to 03
are frozen from this approval on; only the ledger below moves.

## Approval

**Decision: approved, all three rows.** 03_FIX_LIST.md's *Owner approval* records the owner's instruction for
this run (*"update test/sim mode data (we'll be releasing changes soon) for all addons that support it"*,
Ka0sAddonsCommonTasks, 2026-12-16) and the run lead's approval under it: TS-1 to TS-3, each on the window and
display fade (FF-2), the one feature the release adds since `2.0.0-release`. The work runs on
`feat/2026-12-16-pre-release`, the run's branch in every repo it touches. The owner reviews this bundle and
the smoke rows before merge, and can reverse any call.

The open decisions D1 to D7 were made by the run lead and are recorded at the end of 03_FIX_LIST.md. They
stand as written: all three rows; TS-1 and TS-2 at P1; the strip rides the fade-out; a local `OnHide` hook
for the stand-in; disable, delete and the stand-down still park at once; smoke IDs MODES-17 and FADE-10; no
new scenario or state word.

## Claude's calls

- **TS-1's trailing strip is per instance.** `SetPreview(nil)` names the preview it is ending (`ending`)
  only while its own restage runs. `setShown` marks an instance whose root starts fading out under it
  (`inst.trail`), and `showStrips` keeps that kind's strip on while no preview runs. Any later show of the
  root clears the mark and hides the strip at once, and a park clears it too. A module-wide "last preview"
  was rejected: a later fade-out on a visibility rule, long after the preview, would have put the strip
  back on a live display.
- **TS-1's restage order.** `redraw` hides the strips before the render starts the fade, so the mark is set
  in `setShown`, after `fd:SetShown(false)`, where the fade is known to run. Under the kit's instant fade
  (and with the fade off) no fade runs, so nothing trails and the strip goes with the root as before.
- **TS-1's case** sits in `tests/test_modes.lua` beside the placeholder case, under the `modes:` prefix the
  fix list names. The target's arrival is a fresh tick's read (`NS.Range.BeginTick`, then `inst:Update`),
  the live render path a `RANGE_UPDATED` takes.
- **TS-2 parks at once when no fade runs.** `leave` fades the stand-in out through `setShown(false)`; when
  the root is already hidden after that call (the fade off, a 0 s fade-out, the kit's instant fade, or a
  client `OnHide` that already parked it), it is parked there and then. So the existing placeholder case's
  *the nameplates stand-in goes with the mode* still holds under the kit's instant fade.
- **TS-2's hook guards itself.** The `OnHide` hook acts only while the instance is marked leaving, and
  releases through `Instance:Release`, which checks that the pool still holds that instance. A stray
  `OnHide` (the UI hidden with Alt-Z) on a stand-in that is back on screen does nothing, and the
  stand-down's park clears the mark, so `test_disabled`'s hook walk finds nothing to do.
- **TS-2's case fires `OnHide` by hand.** The kit's frames fire no script on `Hide`, so the case fires the
  client's `OnHide` at the fade-out's end, as the band set dialog's fade case already does.
- **TS-3's case** sits in `tests/test_fade.lua` beside the other container fades, on the anchors harness
  with the kit's paint recorder (frames that keep their alpha), one container on an absent target. It
  checks that the reversal starts from the alpha the fade-out had reached, which is how a bare-Show
  restart would show.
- **Commits.** One commit per fix in the order TS-1, TS-2, TS-3. This plan lands with TS-1; each commit
  updates the ledger. The housekeeping (Index ranges, Pending sign-off, `docs/test-cases.md` and the README
  badge) lands with the fix that moves it.

## Rows left for later

None. All three rows are taken.

## Ledger

Gate at the last fix, both kit profiles: luacheck 0 warnings / 0 errors in 125 files; `lua tests/run.lua`
990 passed, 0 failed, 1 skipped (Retail and `KA0S_KIT_CLIENT=forever`); `tools/seeds` 23 passed. The case
count moved 987 to 990 (`docs/test-cases.md` and the README badge regenerated with each fix). Smoke rows
owed: MODES-17 and FADE-10, every Result blank. `docs/test-sim/` was already in `docs/ARCHITECTURE.md`'s
Documentation map. The row that names this commit is recorded by `git log --grep '^TS2-3: '`.

| ID | Fix | Status | Commit |
|---|---|---|---|
| TS-1 | A preview's strip rides the display's fade-out | done: `test_preview_end_keeps_the_strip_through_the_fade_out` was red before the fix (*test: and keeps its strip while it fades*); `SetPreview` names the ending preview, `setShown` marks a root fading out under it (`inst.trail`), `showStrips` keeps that strip, a show or park clears it; `test_modes`' placeholder case reworded (strip hidden with its root); MODES-17 added; gate 988 passed, 0 failed, 1 skipped on both clients, luacheck 0/0 | da127a4 |
| TS-2 | The All nameplates stand-in fades out when a preview or the unlock ends | done: `fade: an All nameplates stand-in fades out when the preview or the unlock ends, and a restart mid-fade brings the same one back` was red before the fix (*Test mode: the stand-in is still drawn as it ends*); `restage` hands a stand-in no longer wanted to `leave` (fades it out through `setShown`, parks it from a once-hooked `OnHide`, or at once when no fade runs), `releaseStale` keeps a leaving one, a restart clears the mark and re-acquires the same instance, `present` draws nothing for a leaving one, `park` clears the mark; `test_fade`'s release case retitled *(disable, delete, stand-down)*; MODES-17 gained the stand-in step (Result still blank); gate 989 passed, 0 failed, 1 skipped on both clients, luacheck 0/0 | 3f22ba6 |
| TS-3 | Live-mode cases and FADE-10 for the preview toggles reversed mid-fade | done: `fade: Test mode, a sweep and the unlock each reverse a container's fade-out from its alpha when pressed again mid-fade` pins today's behavior, so it passed before any change, as the fix list expects; run in a scratch copy with `setShown` showing the root afresh from alpha 0 (a bare-Show restart) it went red (*Test mode: from the alpha it had reached*); no code change; FADE-10 added to the checks, the Index range and Pending sign-off; gate 990 passed, 0 failed, 1 skipped on both clients, luacheck 0/0 | this commit |
