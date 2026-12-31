# Test and sim mode re-look, 2026-12-31 (second run): inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), the `sim` step of the pre-release
chain, on `feat/2026-12-30-pre-release` at a905af5. Read-only on addon code.

- **Why a second run:** commits after this morning's bundle (35fc522) touched `core/`, `modules/` and `settings/`.
- **Standard:** v2.154.0 (2026-12-31), the sibling `WowAddonStandards` checkout, clean and equal to `origin/master`
  (e0d5927). `preview-mode` has not changed since v2.153.1, the version this morning's bundle names. The new rule is
  about stored text boxes (standalone-windows, options-ui-§36, anti-pattern #151), which neither mode draws.
- **Vendored library:** LibKa0s v1.152.0 (root `CLAUDE.md`). `Sim.lua` is still minor 9 and `SimPanel.lua` 14, and no
  Sim file moved in the re-vendor: `docs/api/Sim/version-9.3.14.9-docs.md`.
- **Clients:** `retail+forever`.
- **Base:** `docs/test-sim/2026-12-31/`, with the five bundles behind it. Every row landed, nothing was deferred, and
  no answer or question of this step is open. This run covers `git diff 35fc522..a905af5`.

## 1.1 What changed that the modes draw or play

| Change | Commit | Effect on test mode, the sweep or a preview |
|---|---|---|
| The save box taken off the settings pages: `BandSets.BandKey`, the rows' `draftKey` and the profile handler's `DropSaveDrafts` are gone | b87cbcd | None. Settings text boxes only; a band's label and spells are stored and read as before. |
| LibKa0s v1.152.0: `OptionsSaveBox.lua` removed; `Options.lua`, `OptionsWidgets.lua` and `WidgetsSaveBox.lua` changed | b87cbcd | None. The strips, the step panel and the seam are untouched. |
| A log line for each edit of the Spell chips list, and for what a page or dialog refuses | 0bff3eb | Debug console only. The list is still stored by `CM.SetField`, so Test mode redraws on the edit as before. |
| Two comments on the preset picker's Test mode, brought in step with the code | 0129199 | Comments only. |

`modules/Preview.lua`, `modules/Sim.lua`, `modules/Container.lua`, `modules/Sounds.lua`, `modules/Presets.lua`,
`defaults/` and `locales/` did not change.

## 1.2 The inventory of test and sim data

Searched again by switch and builder as well as by name; the same as this morning.

- **A. Test mode.** One data set, `NS.Preview.PLACEHOLDER = { "known", 20, 25 }` (`modules/Preview.lua:33`): fixed and
  session-only, written by `NS.SetTestMode` alone.
- **B. The unlock preview.** The same placeholder on an absent unit (`modules/Container.lua:853`).
- **C. The simulator.** One scenario, `sweep`, both clients: 23 distance steps, `Range unknown`, `Sweep complete`
  (`modules/Sim.lua`).
- **D. One-shot previews.** The preset picker, the skin picker's eye, the preview nameplate.
- **E. Sample people.** None drawn, and no `Sample...` or `Mock...` person literal in the addon's code.
- **F. Suites.** `test_modes.lua` (36), `test_sim_start_panel.lua` (9), `test_skin_picker_preview.lua` (9), and the
  preview cases in the anchor, plate, preset, fade and debug suites. None of the mode cases changed. The three new
  cases since are the debug step's (`test_debug_acts.lua`, `test_debug_refusals.lua`).
- **G. Smoke rows.** MODES-1 to MODES-19. MODES-18 and MODES-19 still have blank Results, as have SOUND-3 and DRAW-14.
- **H. Docs.** `README.md`, `docs/data-flow.md`, `docs/known-limitations.md`, `docs/smoke-tests.md` and
  `docs/debug.md` match the code on both modes.

## 1.4 The client split

Unchanged: both modes run the same on both clients. **Currency:** the modes name no game content of their own. The
seeds they draw were checked again today by the `seeds` step: current for Retail 12.1.7.71586 and WoW Forever
1.60.1.71619.

## 1.5 Secret values and combat

Unchanged. Both modes refuse in combat and end at its start, and no combat read entered a mode's path.

## 1.7 The baseline

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 137 files |
| `lua tests/run.lua --jobs 4` (Retail) | 1074 passed, 0 failed, 1 skipped |
| the same under `KA0S_KIT_CLIENT=forever` | 1074 passed, 0 failed, 1 skipped |
