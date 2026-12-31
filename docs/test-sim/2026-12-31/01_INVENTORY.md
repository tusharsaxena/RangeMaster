# Test and sim mode re-look, 2026-12-31: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.1), the `sim` step of the pre-release
chain, on `feat/2026-12-30-pre-release` at 9503af2. Read-only on addon code.

- **Standard:** v2.153.1 (2026-12-30), the sibling `WowAddonStandards` checkout, clean and equal to `origin/master`
  (2a41941). That is the commit the last re-look was checked against, so no rule has moved since.
- **Vendored library:** LibKa0s v1.151.0 (root `CLAUDE.md`). `Sim.lua` minor 9, `SimTimeline.lua` 3, `SimPanel.lua`
  14, `SimPanelRender.lua` 9, the same minors as at v1.150.0: `docs/api/Sim/version-9.3.14.9-docs.md`. The
  re-vendor added the settings save box and touched nothing the modes use.
- **Clients:** `retail+forever`.
- **Base:** `docs/test-sim/2026-12-30/`, with the four bundles behind it. Every row of the five landed and nothing
  was deferred. This re-look covers `git diff e4ed8bd..HEAD` on addon code: 37 files.

## 1.1 What changed that the modes draw or play

| Change | Commit | Effect on test mode, the sweep or a preview |
|---|---|---|
| **Simulation step delay** (General > Simulator), 0.2 to 5 s, default 1 | e893a94 | The sweep's pace is the player's (`modules/Sim.lua`, `Sim.StepDelay`), read at each step. |
| **Sound delay** (0 to 2 s, default 0.2) and **Sound interval** (0 to 10 s, default 1), per container | c72dce1 | The sweep plays band sounds through the live path (`modules/Sounds.lua`), so it plays them on these timings. |
| **Spell chip spacing**, 0 to 20 px, default 2 | c4d83bd | Test mode, the unlock and the sweep draw the chips through `Spells.Style`, at the player's spacing. |
| One line per mode change; a preview writes no band or visibility line | 2fea34f, 07e325e | Debug console only. `Preview.Refresh(true)` marks a drawing the mode line has already named. |
| The report's displays section | 03067c7 | In a preview it prints the placeholder or the simulated range; its `state` section says which mode is on. |
| The sim panel's title from `BRAND_SHORT` | ed7b47e | The same words, `Range Master - SIM`. |
| Presets build with one debug line, and one preset item reworded | 74c88e9, dd67cf9 | The picker previews the same containers. |
| Rows gray under an off switch, tooltips, unsaved text, dead exports | several | Settings words, or nothing drawn. |

## 1.2 The inventory of test and sim data

The files are the same as on 2026-12-30.

- **A. Test mode.** One data set, `NS.Preview.PLACEHOLDER = { "known", 20, 25 }` (`modules/Preview.lua:33`): fixed,
  session-only. It plays no sound: its one band is the first, and the first band is silent.
- **B. The unlock preview.** The same placeholder on an absent unit.
- **C. The simulator.** One scenario, `sweep`, both clients: 23 distance steps, `Range unknown`, `Sweep complete`.
- **D. One-shot previews.** The preset picker, the skin picker's eye, the preview nameplate.
- **E. Sample people.** None drawn (`tests/test_sample_names.lua`, MODES-15).
- **F. Suites.** New since: the step delay (`test_sim_start_panel`), delay and interval on hand-fed bands
  (`test_sounds: test_delay_and_interval`), chip spacing (`test_container_render: test_chip_spacing`). The one case
  that hears a sweep's sounds, `test_sim_sweeps_bands`, runs at the default pace and timings.
- **G. Smoke rows.** New since, with blank Results: MODES-18 (the pace), SOUND-3 (the timings, walked by hand),
  DRAW-14 (the spacing), PANEL-7, DIAG-8 to DIAG-13.
- **H. Docs.** `README.md` says a sweep lets you "hear every sound"; `docs/data-flow.md:61` still gives the sweep's
  step as 1 s.

## 1.3 The sweep's sounds against its pace (measured headless)

One Melee / Ranged set, a sound on each of its five bands, the ticker read every 0.1 s: eight crossings to hear.

| Step delay | Sound delay | Sound interval | Heard |
|---|---|---|---|
| 2 | 0.2 | 1 | 8 |
| 1 (default) | 0.2 | 1 | 8 on an exact clock (`test_sim_sweeps_bands`) |
| 0.2 | 0.2 | 1 | fewer than 8 |
| 1 | 2 | 1 | fewer than 8 |
| 5 | 2 | 1 | 8 |
| 0.2 | 0 | 0 | 8 |

That is right: the sweep plays what a unit walking at that speed would. At the default, the step and the interval
are both one second, so there is no margin: a timer a few milliseconds early in the client could hold a sound back.
Nobody has counted them in game.

## 1.4 The client split

Both modes run the same on both clients, and no changed row is gated to one. **Currency:** the modes name no game
content of their own. The chips and anchors are the seed lists, validated 2026-12-30 against Retail 12.1.7.71586 and
WoW Forever 1.60.1.71619, with no id changed since.

## 1.5 Secret values and combat

Unchanged. Both modes refuse in combat and end at its start, and no new combat read entered a mode's path.

## 1.7 The baseline

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 138 files |
| `ka0s-bounded lua tests/run.lua --jobs 4` (Retail) | 1078 passed, 0 failed, 1 skipped |
| the same under `KA0S_KIT_CLIENT=forever` | 1078 passed, 0 failed, 1 skipped |
