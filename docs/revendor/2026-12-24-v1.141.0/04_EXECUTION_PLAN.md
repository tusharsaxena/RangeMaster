# Execution plan: LibKa0s v1.140.1 -> v1.141.0

1. Copy both payloads whole from `git archive v1.141.0 LibKa0s testkit`; content diff before the prune
   empty (done).
2. Roll the provenance line to v1.141.0; keep the icons line and `LibKa0s forever: no.`.
3. Run the tag's `tools/prune-icons.lua` (icons to the declaration, no sounds, Forever files).
4. Gate (CLAUDE.md): luacheck, `lua tests/run.lua` both client profiles, both with `--jobs auto`,
   seed-tool pytest. One commit `PRR-LK: re-vendor LibKa0s v1.141.0`.

No adoption commits: nothing adopted.
