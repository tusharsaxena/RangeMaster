# 05 Summary: LibKa0s v1.130.1 -> v1.131.0

- **Tag moved** v1.130.1 -> v1.131.0 (a local tag, pushed at the run's finalize). Base v1.130.1, from the
  `CLAUDE.md` provenance line (`CLAUDE.md:39`), agreeing with the last payload commit `9376254`. Step 0's
  pre-flight reads `ok`; no base correction is owed.
- **Per-file minors:** TooltipBlock 2 -> 3, OptionsSkinPicker 12 -> 13, OptionsSkinPickerQueue 2 -> 3,
  Perf 17 -> 18. Every other file unchanged; kit revision 74 unchanged.
- **Span bundle:** none. The 3h listing finds every vendored tag recorded.
- **Delivered for free (class A):** A1, the `(no bucket fired)` line in `/rm perf` reports with an empty
  bucket table; A2, the skin picker's client-default settle on a close, a no-op here because this addon's
  `get` already answers `Skin:DefaultSkin()` for a new profile (`core/SkinSetup.lua:88,119-121`,
  `defaults/Profile.lua:35`). Pinned by the new `tests/test_skin_picker.lua` case "a new profile's picker
  closed with no choice leaves the client's default skin", green on Retail and Forever kit clients.
- **Contract blockers:** none (01 3g). One harness consequence at the gate: the minor 3 combat park left a
  `PLAYER_REGEN_ENABLED` registration in a case that closed the picker in combat and never ended combat,
  which `tests/test_disabled.lua` counted. Fixed in the host test (01, *After the copy*); no `libs/` edit.
- **Icons:** `LibKa0s icons:` line kept unchanged at `CLAUDE.md:40` (13 names, Open Iconic). The prune kept
  the same 15 files in `media/icons/` and removed all 362 under `media/sounds/`. No provenance split.
- **README:** no provenance line to remove; Credits unchanged. The Tests badge moves 943 -> 944. No dead stub
  mirror.
- **Refresh file:** none; this is a new re-vendor.
- **Adopted:** nothing. **Declined:** B1 (TooltipBlock `perfParent`, never: no TooltipBlock here), not filed
  (the run makes no GitHub writes). **Unreached:** nothing.
- **Gates** (before the re-vendor commit): `luacheck .` 0 warnings / 0 errors in 122 files;
  `lua tests/run.lua` 944 passed, 0 failed, 1 skipped (945); `KA0S_KIT_CLIENT=forever lua tests/run.lua`
  944 passed, 0 failed, 1 skipped (945).
