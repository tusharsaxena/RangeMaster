# Execution plan: LibKa0s v1.141.0 -> v1.142.0

1. Copy both payloads whole from `git archive v1.142.0 LibKa0s testkit`; content and byte diffs before
   the prune empty (done).
2. Roll the provenance line to v1.142.0; keep the icons line and `LibKa0s forever: no.`.
3. Run the tag's `tools/prune-icons.lua` (icons to the declaration, no sounds, Forever files).
4. Gate (CLAUDE.md): luacheck, `lua tests/run.lua` on both client profiles, `tests/perf.lua` if present.
   One commit `PRR2-LK: re-vendor LibKa0s v1.142.0`.

No adoption commits: nothing adopted.
