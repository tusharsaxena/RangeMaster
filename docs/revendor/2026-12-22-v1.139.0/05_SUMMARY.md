# 05 Summary: LibKa0s v1.138.0 -> v1.139.0

- **Tag moved** v1.138.0 -> v1.139.0 (local tag, commit d4f23162). Base v1.138.0 from `CLAUDE.md:39`,
  agreeing with the last payload commit (`44b179a`). Step 0 reads `ok`. No span bundle (3h: nothing
  unrecorded). No base correction.
- **Per-file minors:** 01_DELTA 3c (8 rows; one file new: `ExportChat.lua`); kit revision 81 unchanged.
- **Blockers:** none needing a decision. **Gate fix in the re-vendor commit:**
  `settings/OptionsSetup.lua`'s degraded Helpers gain `KeepOwn` (answers false) and `KeepDefer` (its
  `part` runs the fill), as the live ones do with no body recorded; `tests/test_surface_parity.lua`'s
  Options case was red without them. No re-pins (no suite pins a moved minor).
- **Delivered:** A1-A3 (02_CANDIDATES.md). **Adopted:** nothing. **Deferred, out of scope:** B1, B2,
  C1, C2. **Declined:** none filed (no GitHub writes).
- **Declarations:** `LibKa0s icons:` unchanged (15 names); no `LibKa0s sounds:` line; `LibKa0s forever:
  no.` kept, and the prune removed the seven forever files again (`prune-icons: forever no; kept 0,
  removed 7`). No credits change, no provenance split, no README provenance line, no dead stub mirror.
- **Gates** (before the commit): `luacheck .` 0 warnings / 0 errors in 127 files; `lua tests/run.lua`
  1005 passed, 0 failed, 1 skipped (1006); the same under `KA0S_KIT_CLIENT=forever` 1005/0/1; both with
  `--jobs auto` (16 shards) 1005/0/1; `lua tests/perf.lua` exit 0 on both profiles; `pytest tools/seeds`
  23 passed. The suite total matches `docs/test-cases.md` (1005); no test added.
