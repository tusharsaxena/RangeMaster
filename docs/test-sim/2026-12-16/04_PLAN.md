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
- **Commits.** One commit per fix in the order TS-1, TS-2, TS-3. This plan lands with TS-1; each commit
  updates the ledger. The housekeeping (Index ranges, Pending sign-off, `docs/test-cases.md` and the README
  badge) lands with the fix that moves it.

## Rows left for later

None. All three rows are taken.

## Ledger

| ID | Fix | Status | Commit |
|---|---|---|---|
| TS-1 | A preview's strip rides the display's fade-out | done: `test_preview_end_keeps_the_strip_through_the_fade_out` was red before the fix (*test: and keeps its strip while it fades*); `SetPreview` names the ending preview, `setShown` marks a root fading out under it (`inst.trail`), `showStrips` keeps that strip, a show or park clears it; `test_modes`' placeholder case reworded (strip hidden with its root); MODES-17 added; gate 988 passed, 0 failed, 1 skipped on both clients, luacheck 0/0 | this commit |
| TS-2 | The All nameplates stand-in fades out when a preview or the unlock ends | pending | |
| TS-3 | Live-mode cases and FADE-10 for the preview toggles reversed mid-fade | pending | |
