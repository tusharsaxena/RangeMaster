# Summary: LibKa0s v1.149.0 -> v1.150.0

- **Base:** v1.149.0, from the provenance line. Test kit 83 -> 84. The one library file that moved, `ForeverDBCreatures.lua`
  (5 -> 6), is pruned here, so the shipped library is unchanged.
- **For free:** nothing a player sees.
- **Blockers:** none.
- **Declarations:** the icons and forever lines are kept. No TOC line and no README credit changed. The prune left the same
  files as before.
- **Adopted, declined, skipped:** nothing. There was no candidate.
- **Docs:** `DEPENDENCIES.md`, `docs/ARCHITECTURE.md` and `docs/testing.md` still named v1.145.0, and two of them kit 82. They
  now name v1.150.0 and kit 84.
- **Gate:** `lua tests/run.lua`, plain and with `--jobs auto`, 1013 passed, 0 failed, 1 skipped on the Retail and the Forever
  profile. `luacheck` 0/0 in 127 files. `tools/seeds`: 23 passed.
