# 05 Summary: LibKa0s v1.132.0 -> v1.133.0

- **Tag moved** v1.132.0 -> v1.133.0 (local tag 3607ab4c, commit 07813e50). Base v1.132.0 from
  `CLAUDE.md:39`, agreeing with the last payload commit `50414ad`. Step 0 reads `ok`.
- **Per-file minors:** DebugLogWindow 5 -> 6; kit revision 75 unchanged. Every other file unchanged.
- **Blocker fixed in the commit:** the console's minimize mark draws `minimise` / `expand` from this
  addon's pruned copy, so the `LibKa0s icons:` line declares both (15 names, Open Iconic), the draw-set
  test follows and the prose gate waives the catalog spelling in the two files that name it.
- **Re-pins:** none (no suite pins the console's minor, offsets, order or width, or the kit revision).
- **Adopted:** nothing. Carve-out recorded in `docs/settings-panel.md` (D7 popups and dialogs, title-less
  HUDs; the console carries the mark, D9).
- **Smoke rows:** DIAG-7 (Result empty, owed on both clients).
- **Gates** (before the commit): `luacheck .` 0 warnings / 0 errors in 124 files; `lua tests/run.lua` 968
  passed, 0 failed, 1 skipped (969); the same under `KA0S_KIT_CLIENT=forever` 968 passed, 0 failed, 1
  skipped (969); `pytest tools/seeds` 23 passed.
