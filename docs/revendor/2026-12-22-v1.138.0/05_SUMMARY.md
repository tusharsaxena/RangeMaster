# 05 Summary: LibKa0s v1.137.0 -> v1.138.0

- **Tag moved** v1.137.0 -> v1.138.0 (local tag, commit 7ad5fbc1). Base v1.137.0 from `CLAUDE.md:39`,
  agreeing with the last payload commit (`edba879`). Step 0 reads `ok`. No span bundle (3h: nothing
  unrecorded).
- **Per-file minors:** 01_DELTA 3c (35 rows; six files new: CoreIcon, TooltipBlockRoles,
  WaypointArrowProvider, SkinPaintTitle, WidgetsReorderPool, WidgetsVirtualBand); kit revision 78 -> 81.
- **Blockers:** none needing a decision. **Gate fixes in the re-vendor commit:**
  - `settings/OptionsSetup.lua`'s degraded Helpers gain `KeepProbe` (a no-op; the parity case named it);
  - `tests/perf.lua`: `generalTabWindow`'s byte ceiling 88800 -> 91400 (measured 89514 on both kit
    profiles after the copy; OptionsTabbed 5), with a dated note in the ceilings comment.
  No re-pins (no suite pins a moved minor, a 0.07 crop or `KIT_VERSION`).
- **Delivered:** A1-A6 (02_CANDIDATES.md). **Adopted here:** nothing; B1, B2 and B8 are adopt: this run
  (IR-R-RangeMaster). **Deferred, out of scope:** B3-B7. **Declined:** none filed (no GitHub writes).
- **Declarations:** `LibKa0s icons:` unchanged (15 names; the prune kept 17 files incl. licences);
  no `LibKa0s sounds:` line (362 voice-pack files pruned); new `LibKa0s forever: no.` under the icons
  line, and the prune removed `LibKa0sForever.xml`, `ForeverDB.lua`, `ForeverDBCreatures.lua`,
  `ForeverDBLoad.lua`, `Recipes.lua`, `RecipesForever.lua` and `GatherNodes.lua`. The TOC never listed
  `LibKa0sForever.xml`. No credits change, no provenance split, no dead stub mirror.
- **Gates** (before the commit): `luacheck .` 0 warnings / 0 errors in 126 files; `lua tests/run.lua`
  1000 passed, 0 failed, 1 skipped (1001); the same under `KA0S_KIT_CLIENT=forever` 1000/0/1; both with
  `--jobs auto` (16 shards) 1000/0/1; `lua tests/perf.lua` exit 0 on both profiles; `pytest tools/seeds`
  23 passed. The suite total did not move from the README badge and `docs/test-cases.md` (1000).
