# 04 Execution plan: LibKa0s v1.130.0 -> v1.130.1

No candidate was adopted (03), so Step 7 has nothing to implement. The run is the re-vendor commit alone:

1. **Re-vendor commit** (`SF-RV: Re-vendor LibKa0s v1.130.1 (kit 74)`): both payloads whole from the tag,
   `libs/LibKa0s/` byte-identical to before after the declaration-driven prune (no LibKa0s file changed in
   the range), `tests/_kit/` carrying revision 74 (`README.md`, `framework.lua`, `run-automated-tests.sh`);
   the `CLAUDE.md` provenance line rolled to v1.130.1 with the `LibKa0s icons:` line kept under it; the
   prose pins `DEPENDENCIES.md:38,98`, `docs/ARCHITECTURE.md:49` and `docs/testing.md:78-79`; this bundle.
   No blocker fix, no test change, no credits change, no dead stub mirror.

Gate before the commit: `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` 0/0,
`~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` and the same under `KA0S_KIT_CLIENT=forever`
green, `python3 -m pytest -q -p no:cacheprovider tools/seeds` green. The test count does not move, so
`docs/test-cases.md` and the README badge stay as they are. No Lua outside the payloads changes, so the
1500-line cap is unaffected.
