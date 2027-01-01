# Test and sim mode re-look, 2027-01-01: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), the `sim` step of the pre-release
chain, on `feat/2026-12-30-pre-release` at a065c4e. Read-only on addon code.

- **Why a new run:** 4cb9103 (RangeMaster#25) changed `core/`, `modules/`, `settings/`, `defaults/` and `locales/`
  after `docs/test-sim/2026-12-31-2/`.
- **Standard:** v2.154.0 (2026-12-31), the sibling `WowAddonStandards` checkout, clean and equal to `origin/master`
  (e0d5927), the same commit the last bundle read. `preview-mode` has not changed since.
- **Vendored library:** LibKa0s v1.152.0 (root `CLAUDE.md`), unchanged: `docs/api/Sim/version-9.3.14.9-docs.md`.
- **Clients:** `retail+forever`.
- **Base:** `docs/test-sim/2026-12-31-2/`, with the six bundles behind it. Nothing was deferred, and no answer or
  question of this step is open. This run covers `git diff 5594aeb..a065c4e`.

## 1.1 What changed that the modes draw or play

| Change | Commit | Effect on Test mode, the unlock or the sweep |
|---|---|---|
| Three band sets for specs: Outlaw, Caster Druid, Devourer (`defaults/BandSetPresets.lua`, `SPEC_PRESETS`) | 4cb9103 | Drawn as any set is. Retail only: WoW Forever has no specs. |
| A spec's own spell list for a role (`defaults/SpellSeeds.lua`, `specs`; `modules/Range.lua`, `resolveFor`) | 4cb9103 | The sweep asks a band's rule through `NS.Range.Anchor`, so it now ends a spec's range where that spec's list does. Test mode and the unlock give a rule no answer, so they do not change. |
| A shipped set nobody edited or chose follows a spec change (`modules/BandSetChoice.lua`, `followSpec`) | 4cb9103 | A spec change while a mode is on moves the set under it. The mode stays on. |
| The perf ceiling of `bandSetDialogCopy` | 546299d | None. |
| The debug coverage record | a065c4e | None: documents only. |

`modules/Preview.lua`, `modules/Sim.lua`, `modules/Container.lua`, `modules/Sounds.lua` and `modules/Presets.lua` did
not change.

## 1.2 The inventory of test and sim data

Searched again by switch and builder as well as by name.

- **A. Test mode.** One data set, `NS.Preview.PLACEHOLDER = { "known", 20, 25 }` (`modules/Preview.lua`): fixed and
  session-only, written by `NS.SetTestMode` alone.
- **B. The unlock preview.** The same placeholder on an absent unit.
- **C. The simulator.** One scenario, `sweep`, both clients: 23 distance steps, `Range unknown`, `Sweep complete`.
- **D. One-shot previews.** The preset picker, the skin picker's eye, the preview nameplate.
- **E. Sample people.** None drawn, and no `Sample...` or `Mock...` person literal in the addon's code.
- **F. Suites.** `test_modes.lua` (36), `test_sim_start_panel.lua` (9), `test_skin_picker_preview.lua` (9), and the
  preview cases in the anchor, plate, preset, fade and debug suites. `test_sim_draws_every_shipped_band` reads
  `NS.BandSetPresets`, so it took in the three new sets by itself; it puts its own reach in place of the spell lists.
  `test_spec_reach.lua` (5, new in 4cb9103) walks the live reading of all 40 Retail specs, and neither mode.
- **G. Smoke rows.** MODES-1 to MODES-19, where MODES-18 and MODES-19 have blank Results. RANGE-22 to RANGE-25 and
  BANDS-47 to BANDS-49 check the change live, and are blank too.
- **H. Docs.** `docs/known-limitations.md` lists the features with no sweep step, and did not name a spec change that
  moves the band set (the P3 the 20270101-144458 battery left). The rest match the code on both modes.

## 1.4 The client split

The three sets and the four specs' own lists are Retail only, as specs are. **Currency:** the modes name no game content of their own.
Four seed ids joined the Retail lists after the last seed run (56222, 259495, 193265, 20473). They are in
`tests/spec_reach.lua`, which `tools/seeds/spec_reach.py` read off build 12.1.7.71586, so the client has them.

## 1.5 Secret values and combat

Unchanged. Both modes refuse in combat and end at its start, and no combat read entered a mode's path.

## 1.7 The baseline

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 139 files |
| `lua tests/run.lua --jobs 4` (Retail) | 1080 passed, 0 failed, 1 skipped |
| the same under `KA0S_KIT_CLIENT=forever` | 1080 passed, 0 failed, 1 skipped |
