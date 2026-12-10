# 04 Execution plan: LibKa0s v1.130.1 -> v1.131.0

No candidate was adopted (03), so Step 7 has nothing to implement. The run is the re-vendor commit alone:

1. **Re-vendor commit** (`PF-RV-RM: re-vendor LibKa0s v1.131.0`): both payloads whole from the tag, then the
   declaration-driven prune; `libs/LibKa0s/` changes in exactly the four files 01 3c names
   (`OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`, `Perf.lua`, `TooltipBlock.lua`); `tests/_kit/`
   unchanged (revision 74); the `CLAUDE.md` provenance line rolled to v1.131.0 with the `LibKa0s icons:` line
   kept under it; the prose pins `DEPENDENCIES.md:38,98`, `docs/ARCHITECTURE.md:49` and `docs/testing.md:79`;
   one host test in `tests/test_skin_picker.lua` that drives the real picker on a new profile, closes it with
   the close control, and asserts the client's default skin is stored and worn (A2, the run's confirmation of
   PF-LK-04 for this addon); the end-of-combat step added to `tests/test_skin_picker_preview.lua`'s combat
   close case (01, *After the copy*); the test count 943 -> 944 in `README.md`'s badge and
   `docs/test-cases.md`; this bundle. No `libs/` edit, no credits change, no dead stub mirror.

Gate before the commit: `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` 0/0,
`~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` and the same under `KA0S_KIT_CLIENT=forever`
green, and the 1500-line cap.
