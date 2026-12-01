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
- **M2, RV124A-RM** (`02_CANDIDATES.md`, `03_DECISIONS.md`, `04_EXECUTION_PLAN.md` land with it):
  1. `shownwhen-all`: the Frame name row (`settings/Containers.lua`) is gated on
     `{ all = { whenMode("frame"), provider == "custom" } }`, so a screen, cursor or nameplate container
     with Custom stored no longer draws a lone Frame name box.
  2. `tooltip-showlines`: the element tick's tooltip (`settings/Containers_Display.lua`) is
     `Tip.ShowLines` in the skin's `gtip.value`, and leaving the tick is `Tip.HideFor`, which no longer
     hides another frame's tooltip. The bespoke Own / AddLine / PlaceBeside body is retired.
  Tests: `test_frame_name_row`, `test_element_tick_tip`, `test_element_tick_tip_owner`
  (`tests/test_settings_containers.lua`). Gate: luacheck 0/0 in 119 files; 890 passed, 0 failed,
  1 skipped under Retail and `KA0S_KIT_CLIENT=forever`; `pytest tools/seeds` 23 passed; largest file
  1467 lines. Smoke CONT-15, CONT-16.
- **Still to come.** PS-RM adopts the DragHandle place spec (owner ruling). `pagebanner-four-acts` is
  declined (`03_DECISIONS.md`); its comment is reworded at sync-docs.
