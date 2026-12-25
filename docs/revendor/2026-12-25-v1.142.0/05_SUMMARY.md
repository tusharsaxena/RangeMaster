# Summary: LibKa0s v1.141.0 -> v1.142.0

- **Tag:** v1.141.0 -> v1.142.0 (base from the CLAUDE.md provenance line; payload-matches before the
  copy). Moved minors: Callout 8 -> 9, CalloutSettings 7 -> 8, WaypointArrow 5 -> 6,
  WaypointArrowSettings 3 -> 4, Toast 5 -> 6, Feed 5 -> 6, FeedModel 9 -> 10, FeedInput 3 -> 4; every
  other file unchanged. Kit revision 81 -> 81.
- **Span bundle:** none needed. **Base correction:** none (Step 0 `ok`).
- **Delivered for free (class A):** nothing visible; the four moved majors are not consumed here.
- **Contract blockers:** none.
- **Icons:** line kept (15 names); the prune kept the 15 declared icons, as before. No provenance split.
- **Sounds:** no line; 362 callout sound files pruned (as before).
- **Forever:** `LibKa0s forever: no.` kept; pruned ForeverDB.lua, ForeverDBCreatures.lua,
  ForeverDBLoad.lua, ForeverDBSpots.lua, GatherNodes.lua, LibKa0sForever.xml, Recipes.lua,
  RecipesForever.lua. `RangeMaster.toc` carries no `LibKa0sForever.xml` line (unchanged).
- **README credits:** unchanged (Open Iconic only ships). **Dead stub mirrors:** none.
- **Adopted:** none. **Declined:** none. **Deferred:** Callout, WaypointArrow, Toast and Feed with their
  v1.142.0 opacity, sound-channel and tag-size settings, to the addon's next settings coverage pass
  (no issue filed).
- **Gate:** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 127 files; `lua tests/run.lua` 1005
  passed, 0 failed, 1 skipped (1006); `KA0S_KIT_CLIENT=forever` the same; both with `--jobs auto` the
  same (16 shards); `lua tests/perf.lua` exit 0; `pytest tools/seeds` 23 passed.
