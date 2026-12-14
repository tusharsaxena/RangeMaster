# 05 Summary: LibKa0s v1.131.1 -> v1.132.0

- **Tag moved** v1.131.1 -> v1.132.0 (local tag 438b3a2b, commit 0c70eaf4; pushed at the run's finalize).
  Base v1.131.1 from `CLAUDE.md:39`, agreeing with the last payload commit `ff97580`. Step 0 reads `ok`.
- **Per-file minors:** SkinEUI 4 -> 5, WidgetsHeader 4 -> 5, WidgetsFramePick new at 1, OptionsTabs 18 -> 19,
  OptionsComposeMaster 2 -> 3, Perf 18 -> 19, Sim 8 -> 9; kit revision 74 -> 75. Every other file unchanged.
- **Span bundle:** `docs/revendor/2026-12-13-v1.131.1-v1.131.1/`, one tag (v1.131.1, carried by the
  2026-12-12 hotfix sweep, nothing adopted).
- **Delivered for free:** the perf capture's `client:` line and Forever's whole-character `who:` line; the
  kit's real-name check.
- **Contract blockers:** none. **Re-pins:** none needed (no suite pins a moved minor or the kit revision,
  loads library files by name, stubs the Widgets or Sim tables, or counts perf context lines).
- **Icons:** `LibKa0s icons:` kept at `CLAUDE.md:40` (13 names, Open Iconic). The prune kept the declared
  icons and removed the 362 files under `media/sounds/` (no sounds line). No provenance split. README
  credits unchanged; no dead stub mirror.
- **Adopted:** B1 as a guard only. Nothing in Test mode, an unlock or Sim mode draws the player's name or
  realm, so there is no `SampleYou` / `SampleYouAs` call to add; `tests/test_modes.lua` `test_no_real_name`
  wraps all three in `T.assertNoRealName`.
- **LibKa0s#135:** RangeMaster S-1 fixed (`skin.pickerSeen` in `resetExempt`, `settings/Schema.lua`, with a
  test that was red before the fix). The issue's other RangeMaster rows are reviewed-not-needed.
- **Declined (not filed, the run makes no GitHub writes):** B2 `W.FramePick` (not now: the library confirms
  with a click, this addon deliberately with Enter); B3 the minimize mark for the band set dialogs, B4 muted
  tabs, B5 SkinEUI keys (never: nothing to apply them to).
- **Smoke rows:** PANEL-5, MODES-15 (Result empty, owed).
- **Gates** (before the commit): `luacheck .` 0 warnings / 0 errors in 123 files; `lua tests/run.lua` 955
  passed, 0 failed, 1 skipped (956); `KA0S_KIT_CLIENT=forever lua tests/run.lua` 955 passed, 0 failed, 1
  skipped (956); `pytest tools/seeds` 23 passed.
