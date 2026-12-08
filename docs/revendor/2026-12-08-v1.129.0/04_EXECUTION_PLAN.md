# Execution plan

One commit per adopted candidate, each with its characterization test first, then
`ka0s-bounded luacheck .` 0/0, `ka0s-bounded lua tests/run.lua` green under the Retail profile and
`KA0S_KIT_CLIENT=forever`, and `pytest tools/seeds` (the repo's CLAUDE.md gate).

| # | Files | Test written first, and the assertion that proves it | Commit |
|---|---|---|---|
| B1 | `modules/Sim.lua` (`close = false`; `PANEL_NAME`, `pinPanel` and its two calls deleted); `docs/data-flow.md`; smoke MODES-9 | `tests/test_modes.lua` pinned-panel case: after the session ends, the idle panel (`ShowPanel`) has no close mark and is never on `UISpecialFrames`, `HidePanel` still closes it. Red under the composed pin (the stop re-showed the mark). `tests/test_sim_start_panel.lua` asserts off `UISpecialFrames` on every start path. | `66091a2` |
| B2 | `settings/Presets.lua` (the card's last item line), `settings/Containers_Display.lua` (order note, no-style note); smoke PRESET-6 | three cases, `#T.flushNotes(ctx.scroll) == 0` on the Presets tab, the Layout tab and the Dot tab with Shape Bar. All three red before the change. Case count 909 -> 912: `docs/test-cases.md` and the README badge regenerated. | `8818f8c` |
| B3 | `settings/Slash.lua` (`isPerfHeld`; the wrap block deleted; the stub honors `isPerfHeld`), `core/LifecycleSetup.lua` (`NS.RefusalLine` deleted); `docs/ARCHITECTURE.md`, `docs/slash-dispatch.md`; smoke DIAG-5 | `tests/test_disabled.lua` disabled-7 perf case: `T.assertLibraryConstant(PERF_LINE, "LibKa0s-Slash-1.0", "PERF_HELD_LINE")` and the dispatcher's own `refused <verb>: perf` debug line for `unlock`, `test`, `skin`. Red under the host wrap (no Cmd line). | `b6b5bd8` |
