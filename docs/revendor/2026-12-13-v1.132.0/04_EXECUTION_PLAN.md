# 04 Execution plan: LibKa0s v1.131.1 -> v1.132.0

One commit, because the re-vendor must be atomic and the two host changes are small:

1. **The re-vendor:** both payloads whole from the tag (`libs/LibKa0s/`, `tests/_kit/`), then the tag's
   `tools/prune-icons.lua` (icons kept at the 13 declared; `media/sounds/` removed, 362 files, as at every
   re-vendor); the `CLAUDE.md` provenance line rolled to v1.132.0 with the `LibKa0s icons:` line kept under
   it; the prose pins in `DEPENDENCIES.md`, `docs/ARCHITECTURE.md` and `docs/testing.md`.
2. **B1, the real-name guard:** `tests/test_modes.lua` `test_no_real_name`, asserting first that the guard is
   live (`UnitName("player")` answers `T.REAL_NAME.name`), then Test mode on, unlock, relock, off, and a whole
   sim sweep, all inside `T.assertNoRealName(M, fn)`. Smoke row MODES-15.
3. **LibKa0s#135 RangeMaster S-1:** characterization test first (`tests/test_skin_picker.lua`, the General
   page's Defaults keeps `skin.pickerSeen` while a skin row resets; red at `e80c447`), then
   `["skin.pickerSeen"] = true` in `settings/Schema.lua`'s `resetExempt`, and the `docs/schema.md` row.
   Smoke row PANEL-5.
4. The README Tests badge and `docs/test-cases.md` regenerated (953 -> 955); these bundles.

Gate before the commit: `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` 0/0;
`~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` and the same under `KA0S_KIT_CLIENT=forever`
green; `python3 -m pytest -q -p no:cacheprovider tools/seeds`; the 1500-line cap.
