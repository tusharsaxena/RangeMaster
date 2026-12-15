# 02 Candidates: LibKa0s v1.134.0 -> v1.135.0

Sources: the v1.135.0 `CHANGELOG.md` block, `docs/releasing.md` step 8 at the tag, and the run's grip
brief (Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/plan-data/grip-brief.md`).

## A. Delivered on the copy

- **A1, the Lock frame sentence (OptionsComposeMaster 4):** the General page's *Lock frame* tooltip
  reads "Stop the frame being dragged or resized."
- **A2, Core 22 / Widgets 33 / WidgetsHeader 7:** nothing visible. The library windows' grips (debug
  console, perf panel, copy window, sim step panel) pass no `isLocked` because they have no lock.

## B. Host change required

- **B1, `MakeResizable`'s `isLocked` and `SyncResizeGrips`:** pass the lock, sync on every lock change,
  delete hand-rolled grip lock plumbing. The brief lists this addon under "all others: no grip of their
  own, re-vendor only", and the code agrees (01_DELTA 3e). Nothing to adopt.

## C. Whole-module adoption

None: no major is new.
