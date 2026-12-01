# Summary: LibKa0s v1.113.0 to v1.124.0 (RV124-RM)

- **Copied.** Both payloads came whole from `git -C ../LibKa0s archive v1.124.0` (d77d4858). After the
  copy, the content and byte diffs against the extract were empty. `prune-icons.lua` at the tag then cut
  `media/icons/` to the unchanged 13-name declaration and `media/sounds/` to none (no sounds line). The
  kit moves from revision 60 to 68. The CLAUDE.md provenance line is rolled to v1.124.0, and
  `DEPENDENCIES.md` and `docs/ARCHITECTURE.md` follow it. The README credits are unchanged.
- **Blockers fixed in the same commit** (`01_DELTA.md`, *Blockers*):
  1. `tests/run.lua` declares the kit suite `{ name = "test_toc_paths", dir = "tests/_kit/" }`.
  2. `tests/test_surface_parity.lua` adds Options 39's `IconChooser`, `IconChooserLease`,
     `IconChooserStandDown`, `IconChooserStandUp` and `IconChooserIsStoodDown` to the Options parity
     case's ignore list, under its no-caller rule.
- **Span bundle.** `docs/revendor/2026-12-01-v1.109.0-v1.113.0/` records v1.109.0, v1.111.0, v1.112.0
  and v1.113.0, which earlier sweeps vendored without writing a bundle.
- **Gate.** `ka0s-bounded luacheck .` gave 0 warnings / 0 errors in 119 files.
  `ka0s-bounded lua tests/run.lua` gave 887 passed, 0 failed, 1 skipped (888) under both the Retail
  profile and `KA0S_KIT_CLIENT=forever`. `pytest tools/seeds` gave 23 passed. The largest file is
  1467 lines, under the 1500-line cap.
- **Not in this commit.** Milestone M2 of the run adds `02_CANDIDATES.md`, `03_DECISIONS.md` and
  `04_EXECUTION_PLAN.md` to this bundle, and this summary gets their outcome. The candidates are
  `shownWhen {all=}` for the Frame name row, the glyph tooltip on `Tip.ShowLines` / `HideFor`, the
  DragHandle place spec (PS-RM, adopted by owner ruling) and the four-act PageBanner (a comment only).
