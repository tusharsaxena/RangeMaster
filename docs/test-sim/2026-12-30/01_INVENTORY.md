# Test and sim mode re-look, 2026-12-30: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.0), the `sim` step of the pre-release
chain, on `feat/2026-12-30-pre-release` at 332bd64. Read-only on addon code.

- **Standard:** v2.153.1 (2026-12-30), the sibling `WowAddonStandards` checkout, clean and equal to `origin/master`
  (2a41941). `preview-mode` read whole. The other neighbors were read as their diff since v2.142.0, the version the
  last re-look was checked against.
- **Vendored library:** LibKa0s v1.150.0 (root `CLAUDE.md`). `Sim.lua` minor 9, `SimTimeline.lua` 3, `SimPanel.lua`
  14, `SimPanelRender.lua` 9: `docs/api/Sim/version-9.3.14.9-docs.md` at that tag. Its one change since the last
  re-look is that the step panel takes the Tool window scale, and it says a host owes nothing in code for it.
- **Clients:** `retail+forever`.
- **Base:** `docs/test-sim/2026-12-26/`, with `2026-12-09`, `2026-12-14` and `2026-12-16` behind it. Every row of
  the four landed and nothing was deferred. Their inventories stand for whatever is not restated here. This re-look
  covers `git diff 7fd905d..HEAD`, plus one whole-addon check that no earlier bundle made: the sweep against every
  shipped band set (1.2 C).

## 1.1 What changed that the modes draw

`git diff 7fd905d..HEAD -- core modules settings defaults locales '*.toc'` is seven files. No file under `modules/`
moved, so neither the renderer, `modules/Preview.lua` nor `modules/Sim.lua` changed.

| Change | Commit | Effect on test mode, the sweep or a preview |
|---|---|---|
| The preset picker takes the skin picker down before it reads Test mode | c102b25 | `settings/Presets.lua:652-654`. The skin picker previews in Test mode; the preset picker used to take that for the player's own and leave it on at its close. Pinned by `tests/test_settings_presets.lua:431`. No smoke row: the 2.2.0 release run recorded one as owed ("a PRESET-8 candidate", `docs/automated-tests/20261226-135401/ANALYSIS.md`, Actions 2). |
| Tool window scale (General > Window) | b055031, 19cfdcf | The library scales its own windows, the sim step panel among them, 0.5 to 2 (`settings/General.lua:124-141`). No range display moves. |
| The *Color from* rows say their default | fd6e4e8 | Settings words only. |
| Seeds re-validated, no id changed | ca3c27f, f98964b | Header comment only. The sweep and the chips read the same ids. |
| Version, `general.toolScale` default | 4706b22, b055031 | Nothing drawn. |

## 1.2 The inventory of test and sim data

Found by the command's two searches over tracked files outside `libs/`, `tests/_kit/` and `docs/`. The files are
the same as on 2026-12-26.

- **A. Test mode.** `NS.SetTestMode` (`core/RangeMaster.lua`), behind `/rm test`, the Master controls row, the
  launcher entry, the skin picker's eye and the preset picker. One data set, `NS.Preview.PLACEHOLDER = { "known",
  20, 25 }` (`modules/Preview.lua:33`): fixed, session-only, fed through `NS.Range.SetSource`. No state word.
- **B. The unlock preview.** Every container with its drag strip, an absent unit on the placeholder triple
  (`modules/Container.lua:839`).
- **C. The simulator.** `modules/Sim.lua` on `LibKa0s-Sim-1.0`. One scenario, `sweep`, on both clients: 23 distance
  steps (0 to 50 yd by 5, with 7 yd added each way), `Range unknown`, `Sweep complete`. **What it is measured
  against had never been listed:** the shipped band sets (`defaults/BandSetPresets.lua`), 13 class sets on Retail,
  9 on WoW Forever, and the general ones.
- **D. One-shot previews.** The preset picker's on-screen preview, the skin picker's eye, the preview nameplate.
- **E. Sample people.** None drawn; `tests/test_sample_names.lua` and MODES-15 hold it.
- **F. Suites.** As before, plus `test_settings_presets.lua:431`. The sweep's band coverage was asserted on two sets
  only, Melee / Ranged (`test_sim_sweeps_bands`) and a hunter-shaped one (`test_sim_draws_the_dead_zone`).
- **G. Smoke rows.** MODES-1..17, PRESET-1..7, FADE-1..13, INSTALL-1..10. FADE-13 has a blank Result.
- **H. Docs.** `docs/data-flow.md` (the picker), `docs/scope.md`, `docs/slash-dispatch.md`,
  `docs/known-limitations.md` (the features with no step, and why), `docs/testing.md`, the README.

## 1.3 The sweep against every shipped band set (measured)

A probe in a scratch copy of the tree swept a container on each set of each client twice: once with every rule's
anchor reporting the reach its band names, once with no anchor, so each band read its yards. **Every band of every
set is drawn, both ways, on both clients.** With the 7 yd step taken out, the probe names the Warrior's CLOSE on
Retail, and the Warrior's and the Rogue's CLOSE and the Hunter's DEAD on WoW Forever. So the sweep is complete
today, and nothing in the suite would say so if a set were added or re-cut.

## 1.4 The client split

Both modes run the same on both clients. The class sets differ per client, and the probe ran under each client's own
list. **Currency:** the modes name no game content of their own. The chips and anchors are the seed lists, validated
today against Retail 12.1.7.71586 and WoW Forever 1.60.1.71619 (`docs/seed-research/2026-12-30-retail/`,
`docs/seed-research/2026-12-30-forever/`), the clients the TOC names (120107, 16001).

## 1.5 Secret values and combat

Unchanged. Both modes refuse in combat and end at its start. The Retail secret paths are driven with `T.secret` in
`tests/test_range.lua`. No new combat read entered a mode's path.

## 1.7 The baseline

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 127 files |
| `ka0s-bounded lua tests/run.lua` (Retail) | 1013 passed, 0 failed, 1 skipped |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | 1013 passed, 0 failed, 1 skipped |
