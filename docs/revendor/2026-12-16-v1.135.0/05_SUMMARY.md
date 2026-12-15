# 05 Summary: LibKa0s v1.134.0 -> v1.135.0

- **Tag moved** v1.134.0 -> v1.135.0 (local tag 9a7e646f, commit ec4c6d03). Base v1.134.0 from
  `CLAUDE.md:39`, agreeing with the last payload commit. Step 0 reads `ok`.
- **Per-file minors:** Core 22, Widgets 33, WidgetsHeader 7, OptionsComposeMaster 4; kit revision 76,
  unchanged.
- **Blockers:** none. **Re-pins:** none. **Stub changes:** none (`core/CoreSetup.lua` stubs `NS`, not the
  Core table).
- **Delivered:** the *Lock frame* tooltip's new sentence (A1); nothing visible from the grip lock (A2).
- **Adopted:** nothing. **Not applicable:** the grip lock (B1); R8B-GRIP skipped, no grip of the
  addon's own.
- **Icons:** declaration unchanged; the prune kept the 15 declared icons and removed the 362 voice-pack
  files again. No credits change.
- **Standard:** v2.134.0 (local tag, commit 2d37881). The three-place reference (TOC `X-Standard`, README
  badge, CLAUDE.md "Standards compliance") carries no version and is current; both vendored quirks
  blocks restamped v2.129.0 -> v2.134.0, catalog text unchanged.
- **Gates** (before the R8B-RV1 commit): `luacheck .` 0 warnings / 0 errors in 125 files;
  `lua tests/run.lua` 987 passed, 0 failed, 1 skipped (988); the same under `KA0S_KIT_CLIENT=forever`
  987 passed, 0 failed, 1 skipped (988); `pytest tools/seeds` 23 passed.
