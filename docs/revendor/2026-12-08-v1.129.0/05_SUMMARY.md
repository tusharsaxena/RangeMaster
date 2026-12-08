# Summary: LibKa0s v1.124.1 to v1.129.0 (RV-RangeMaster, RNG-17, RNG-3)

- **Delta.** The base is v1.124.1, which the CLAUDE.md provenance line names and the payload matched. The new tag
  is v1.129.0 (commit 1e8cca11, pushed). 46 files moved a minor or are new (`01_DELTA.md` 3c), among them six new
  files: `Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua`, `Export.lua`, `ExportWindow.lua` and
  `IconBrowserLease.lua`. The kit moves from revision 68 to 72. No `NEEDS_*` floor rose, no file was removed, no
  base correction and no span bundle were needed.
- **What arrived for free.** LKA-25's secret-first readers in `Core.positive` and `WidgetsDragHandle`'s
  `dhNumber`; the 8 px spacer under the Skin tab's skin note (OptionsAppearance 8); the kit's cheaper `M.__fire`.
- **Copied.** Both payloads came whole from `git -C ../LibKa0s archive v1.129.0`; the content diffs against the
  extract were empty before the prune. The tag's `prune-icons.lua` kept the 13 declared icons and removed the
  undeclared ones and `media/sounds/` (no sounds line). The provenance line rolls to v1.129.0; the
  `LibKa0s icons:` line under it is unchanged. The README credits (Open Iconic) are unchanged. Working-tree
  files take the CRLF `.gitattributes` declares.
- **Re-pins.** No suite pinned a moved minor or the kit revision; the loaders read `LibKa0s.xml`. The prose pins
  in `DEPENDENCIES.md`, `docs/ARCHITECTURE.md` and `docs/testing.md` move to v1.129.0 / kit 72.
- **Blockers.** None in the documents. At the gate three library-absent stubs owed a new member
  (`tests/test_surface_parity.lua`): Options `SkinNoticeArm`, Slash `PerfHeldLine`, the Skin facade's `Escape`.
  Each gained an inert mirror in the re-vendor commit `91a1a84`.
- **Adopted.** `panel.close = false`, retiring `pinPanel` (RNG-3, `66091a2`); `TextRow{gapBelow}` at the three
  #127 sites (`8818f8c`); the Slash descriptor's `isPerfHeld`, retiring the per-verb perf wrap and
  `NS.RefusalLine` (`b6b5bd8`); the Skin facade's `S.Escape` (minor 19, LIB-TC-35) for the screen strip's label
  tints in `modules/Anchors_Screen.lua` `tinted()`, added after review (`fa39c88`, its test made discriminating in
  `016714e`).
- **Declined.** Twelve, recorded in the sweep's `plan-data/declines/RangeMaster.md` (no GitHub issue, owner
  ruling): SkinNoticeArm (no `NOTICE_RETRY` here), Sim `onShown`, DebugLog `unchangedSuffix`, `PixelStop` /
  `pixelStopAt`, `place.width`, function tooltips, `Section{gapAbove}`, `CreateMediaPicker`, the IconBrowser
  request fields, the kit's `__fireHooks`, Export and Recipes.
- **Gate.** After each commit: `ka0s-bounded luacheck .` 0 warnings / 0 errors in 123 files;
  `ka0s-bounded lua tests/run.lua` green under both the Retail profile and `KA0S_KIT_CLIENT=forever` (909 passed,
  1 skipped at the re-vendor; 912 passed, 1 skipped, 913 total after the #127 cases; final 913 passed, 0 failed,
  1 skipped, 914 total under both profiles after the `S.Escape` case); `pytest tools/seeds` 23 passed. Every authored file is under the 1500-line cap (largest `tests/test_range.lua`, 1343).
- **Smoke owed (Results blank).** MODES-9 (the idle step panel pinned), PRESET-6 (no flush note), DIAG-5 (a feature
  verb under a capture). Sim moved (the preview re-look applies to this addon), so MODES-6 and MODES-8 are worth a
  re-run too.
