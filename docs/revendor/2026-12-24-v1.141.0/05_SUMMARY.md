# Summary: LibKa0s v1.140.1 -> v1.141.0

- **Tag:** v1.140.1 -> v1.141.0 (base from the CLAUDE.md provenance line; payload-matches before the
  copy). Every file in `LibKa0s.xml` at an unchanged minor; the moved files (ForeverDB 10 -> 11, new
  ForeverDBSpots 1) are Forever-only and pruned here. Kit revision 81 -> 81.
- **Span bundle:** none needed. **Base correction:** none (Step 0 `ok`).
- **Delivered for free (class A):** nothing; the shipped payload is byte-identical to v1.140.1's.
- **Contract blockers:** none.
- **Icons:** line kept (15 names); prune kept 15 icons, removed every other catalog icon (Open Iconic,
  Phosphor, Game-icons), as before. No provenance split.
- **Sounds:** no line; 362 callout sound files pruned (as before).
- **Forever:** `LibKa0s forever: no.` kept; pruned ForeverDB.lua, ForeverDBCreatures.lua,
  ForeverDBLoad.lua, ForeverDBSpots.lua (new), GatherNodes.lua, LibKa0sForever.xml, Recipes.lua,
  RecipesForever.lua. `RangeMaster.toc` carries no `LibKa0sForever.xml` line (unchanged).
- **README credits:** unchanged (Open Iconic only ships). **Dead stub mirrors:** none.
- **Adopted:** none. **Declined:** none. **Unreached:** none.
- **Gate:** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 127 files; `lua tests/run.lua` 1005
  passed, 0 failed, 1 skipped (1006); `KA0S_KIT_CLIENT=forever` the same; both with `--jobs auto`
  the same (16 shards); `pytest tools/seeds` 23 passed.
