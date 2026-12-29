# Execution plan

One commit, RV-RM.

1. The payload whole, the provenance line, the prunes by `tools/prune-icons.lua`.
2. Tests first, red without the row: `tests/test_fade.lua` (the fourth row, its default, a write through `/rm set`,
   `W.ToolScale`, an open console resized at once, and a composed row's default said once).
3. `toolScale = true` in `settings/General.lua` and `toolScale = 1` in `defaults/Profile.lua`. An added key, so no schema step.
   The page's loop only fills a missing `onChange`, so the library's stays.
4. Four byte ceilings in `tests/perf.lua`, docs, and smoke rows FADE-11 and FADE-12.
