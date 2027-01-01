# Summary: LibKa0s v1.151.0 -> v1.152.0

- **Base:** v1.151.0, from the provenance line. Options 46, OptionsWidgets 52, WidgetsSaveBox 3, OptionsSaveBox gone. Test kit 84,
  unchanged.
- **Taken out:** what `01_DELTA.md` lists under *What this addon owed*.
- **Adopted, declined, skipped:** nothing.
- **Declarations:** no TOC line and no README credit changed.
- **Gate:** `lua tests/run.lua` 1071 passed, 0 failed, 1 skipped on the Retail and the Forever profile, sharded and serial.
  `luacheck` 0/0 in 137 files. `tests/perf.lua`: 56 budget checks, 0 over. Highest complexity 15. `tools/seeds`: 23 passed.
