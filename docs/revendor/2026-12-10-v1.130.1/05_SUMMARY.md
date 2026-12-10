# 05 Summary: LibKa0s v1.130.0 -> v1.130.1

- **Tag moved** v1.130.0 -> v1.130.1. Base v1.130.0, from the `CLAUDE.md` provenance line (`CLAUDE.md:39`),
  agreeing with the last payload commit `ac6e95e`. **Per-file minors: none moved**; the kit moves from
  revision 73 to 74. Step 0's pre-flight reads `ok`; no base correction is owed.
- **Span bundle:** none. The 3h listing finds every vendored tag recorded (nine of nine).
- **Delivered for free (class A):** A1, kit revision 74's wider perf rows. This addon prints five columns
  (`tests/perf.lua:352-354`), so its automated-test runs read as before.
- **Contract blockers:** none (01 3g).
- **Icons:** `LibKa0s icons:` line kept unchanged at `CLAUDE.md:40` (13 names, all Open Iconic). The prune of
  the whole copy kept the same 15 files in `media/icons/` (the 13 icons, `CREDITS.txt` and
  `LICENSE-open-iconic.txt`) and, with no `LibKa0s sounds:` line, removed all 362 files under
  `media/sounds/`. After the prune `libs/LibKa0s/` is byte-identical to the tree it replaced. No provenance
  split was needed.
- **README:** no provenance line to remove; Credits (Open Iconic) unchanged, since the shipped sets did not
  change. No dead stub mirror (`__releaseChrome`: none).
- **Refresh file:** none; v1.130.1 is pushed and this is a new re-vendor.
- **Adopted:** nothing. **Declined:** nothing, so no issue. **Unreached:** nothing (0 candidates).
- **Gates** (before the re-vendor commit): `luacheck .` 0 warnings / 0 errors in 122 files;
  `lua tests/run.lua` 936 passed, 0 failed, 1 skipped (937); `KA0S_KIT_CLIENT=forever lua tests/run.lua`
  936 passed, 0 failed, 1 skipped (937); `pytest tools/seeds` 23 passed. Test count unchanged at 936.
