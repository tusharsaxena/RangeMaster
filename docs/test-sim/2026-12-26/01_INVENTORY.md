# Test and sim mode re-look, 2026-12-26: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.37.0), on `feat/2026-12-26-release`, ahead of the
release of every addon (the owner, 2026-12-26: "regenerate test/sim mode data for all addons in the roster").
Read-only on addon code.

- **Standard:** v2.142.0 (2026-12-26), the sibling `WowAddonStandards` checkout, clean and equal to `origin/master`
  (10ff37b). `preview-mode` read whole; `options-ui`, `launcher`, `slash-commands`, `performance` and `testing`
  consulted where a row leans on them.
- **Vendored library:** LibKa0s v1.142.0 (root `CLAUDE.md:39`). The simulator is on `LibKa0s-Sim-1.0`
  (`modules/Sim.lua`); no Sim minor moved in the vendored payload since TS2's read, so that bundle's H1-H10 check
  stands.
- **Clients:** `retail+forever`.
- **Base:** `docs/test-sim/2026-12-16/` (TS2, executed 2026-12-17, every row Done: da127a4, 3f22ba6 and the TS2-3
  commit). Its inventory, and those of `2026-12-09` and `2026-12-14`, stand for everything not restated here. This
  re-look covers `git log 2.1.0-release..HEAD` (aaa4328..) on `core/`, `modules/`, `settings/` and `ui/`.

## 1.1 What changed that the modes draw

| Change | Commit | Effect on test mode, the sweep or a preview |
|---|---|---|
| **IDLE, the first-run pickers off the login and regen frames** | e5766ad (review 91d1142) | The first-run preset picker, which unlocks the containers, turns **Test mode** on and, on a profile with no containers of its own, previews Simple on the HUD (`settings/Presets.lua:277-282, 636-660`), no longer opens in `OnEnable`'s frame. It is queued with `Stepper.WhenIdle(NS.FIRST_RUN_IDLE_KEY, …)` (`core/RangeMaster.lua:51-70`, `queueFirstRunPickers` at `:59`) and opens `Stepper.IDLE_DELAY` (5 s) after `PLAYER_ENTERING_WORLD`, out of combat. The job skips only when a picker showing already happened (`PresetPickerShown` / `PresetPickerShowings`); it reads no mode. |
| MEASURE, open timers on the preset picker, the band set dialog and the settings pages | 0b5a523 | Timing marks only (`t:Mark("preview")`); nothing drawn differently. |
| IR-R, icon art cropped 0.08 through the library | 7cbf533 | The indicator's spell icon and the spell chips (`modules/Elements_Indicator.lua:68-90`, `modules/Elements_Spells.lua:58-63`) go through `NS.SetIcon`; test mode, the sweep and the preset preview draw through the same path, so they show the crop. |
| IR-R / FU, the element order and spell list on the pooled ReorderPool | 4a1c043 | Settings canvas only. |
| SD-FIN-10, PRR, re-vendors to v1.137.0 .. v1.142.0 | 593baa1, edba879, 44b179a, ... | No change to TestStrip, the fader, the step panel or `Sim.Sample` that the modes read. |

No placeholder (`20–25`, the placeholder triple), no scenario (`sweep`, `modules/Sim.lua:130-145`), no step, no
sample person and no seed id changed.

### The first-run picker against a running sweep (by reading the code)

Before e5766ad the first-run picker opened inside `OnEnable`, before the player could type anything, so it never met
a running mode. Now there is a 5 s window after world entry. If the player starts `/rm sim` in it (the sweep's
refusals do not include a pending picker, `modules/Sim.lua:172-178`), the idle job then:

1. `show(true)` -> `openUnlocked()` -> `setLock(false)` and `testMode(true)` -> `NS.SetTestMode(true, "preset
   picker")`, which `startRefusal` refuses ("Cannot start Test mode while Sim mode runs.", `core/RangeMaster.lua:329-331`)
   with a gray chat line;
2. on a profile with no containers of its own, `pick("simple")` -> `Presets.BeginPreview("simple")`
   (`modules/Presets.lua:288-297`), which has no mode guard: it snapshots the player's set and **builds Simple's
   containers into the profile while the sweep plays**;
3. the picker reads "On your screen now, in test mode" over displays that carry the sweep's cyan strip, its
   toggle reading *Test mode: off*.

The same collision was already reachable by hand through `/rm preset` (`settings/Presets.lua:704-710` refuses
combat and the stand-down only); IDLE makes it reachable with no act of the player's. The opposite case is milder:
a player who turned Test mode on in those 5 s has it turned off by the picker's close (`settle` -> `testMode(false)`,
`:287-288`).

## 1.2 Inventory of test and sim data

Unchanged since `docs/test-sim/2026-12-16/01_INVENTORY.md` 1.2, re-read against the code:

- **A. Test mode.** `NS.SetTestMode` (`core/RangeMaster.lua:358`) behind `/rm test`, the Master-controls row, the
  launcher entry and the skin picker; refused in combat, stood down and while Sim mode runs (`:322-334`); ended by
  combat and the stand-down (`NS.EndModes`). Data: the placeholder range `20–25` and the placeholder triple,
  deterministic, session-only. The preset picker turns it on as a flavor (its preview).
- **B. The unlock preview.** The drag strip and placeholder on an unlocked container (alongside the explicit test
  mode).
- **C. The simulator.** `LibKa0s-Sim-1.0`; one scenario, `sweep` ("A target walking out to 50 yd and back",
  `modules/Sim.lua:145`): distance steps out and back (`:130-132`), `Range unknown`, `Sweep complete`
  (`:133-134`). Listed on both clients. Refusals: combat, Test mode, instance, group (`:172-178`).
- **D. One-shot previews.** The preset picker's preview (test-mode flavor), the band set dialog.
- **E. Sample people.** None drawn by name (a range display names no player); `tests/` asserts no real name
  (MODES-15).
- **F. Suites.** As TS2, plus `test_settings_presets:336-361` and `test_skin_picker:127-128` (the idle queue:
  *the first-run prompts wait for idle*, run with `Stepper.RunIdle`). No case starts a sweep before the idle job runs.
- **G. Smoke rows.** MODES-1..17, FADE-1..10, PRESET-1..6, INSTALL-1..10 (INSTALL-10 is the idle wait).
- **H. Docs.** `docs/scope.md`, `docs/data-flow.md`, `docs/smoke-tests.md`, `docs/testing.md`.

## 1.4 The client split

Nothing changed per client: the idle queue, the picker and the sweep run the same on Retail and WoW Forever. No id
entered any data set (the sweep's band rules read the seeds, unchanged; validate-seeds' contract governs them).

## 1.5 Secret values and combat

Unchanged. The idle job runs out of combat only, and the picker's `pick` refuses combat (`settings/Presets.lua:322-327`).
No new combat read entered a mode's path.

## 1.7 The baseline

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 127 files |
| `ka0s-bounded lua tests/run.lua` (Retail) | 1005 passed, 0 failed, 1 skipped |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | 1005 passed, 0 failed, 1 skipped |

Green on both clients.
