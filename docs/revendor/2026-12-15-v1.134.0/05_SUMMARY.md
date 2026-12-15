# 05 Summary: LibKa0s v1.133.0 -> v1.134.0

- **Tag moved** v1.133.0 -> v1.134.0 (local tag e977ef52, commit a7d4b3a8). Base v1.133.0 from
  `CLAUDE.md:39`, agreeing with the last payload commit. Step 0 reads `ok`.
- **Per-file minors:** WidgetsFade new at 1; WidgetsHeader 6, WidgetsCopyWindow 9, OptionsAppearance 9,
  OptionsSkinPicker 14, DebugLog 25, ExportWindow 2, PerfPanel 15, SimPanelRender 8, IconBrowser 5,
  WaypointArrow 5; kit revision 75 -> 76.
- **Blocker fixed in the commit:** the Options stub parity case named `FadeRows`; exempt until FF-2 gives
  it a caller.
- **Delivered:** the library windows fade (A1).
- **Adopted:** the fade (FF-2). **Not applicable:** the fold's marker (FF-3).
- **Gates** (before the FF-1 commit): `luacheck .` 0 warnings / 0 errors in 124 files; `lua tests/run.lua`
  972 passed, 0 failed, 1 skipped (973); the same under `KA0S_KIT_CLIENT=forever` 972 passed, 0 failed, 1
  skipped (973); `pytest tools/seeds` 23 passed.
