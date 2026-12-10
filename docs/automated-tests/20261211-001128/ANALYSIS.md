# Analysis — 20261211-001128

- **Addon:** RangeMaster 0.1.0 → 2.0.0 (release run, `release` = `2.0.0` in [`manifest.json`](manifest.json))
- **Verdict:** green
- **Commit:** 291a591 (feat/2026-12-10-release-2.0.0)
- **Previous run:** 20261210-234344

## Headline

Green on both client profiles, and the 2.0.0 release gate passes: all four suites pass, 0 functions are above CCN 15, and complexity is sighted (0 blind, 0 crashed). Lint is 0/0 over 123 files. The headless suite passes 953 of 954 cases with 1 skip on Retail (this bundle) and again under `KA0S_KIT_CLIENT=forever`. Perf ran 15 scenarios and passed. The previous run, 20261210-234344, was the first 2.0.0 release attempt. It was refused because perf failed 4 assertions. 291a591 fixed that, and this run is the record the version bump rests on.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261210-234344 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 123 files | [`lint.txt`](lint.txt) | unchanged (0/0, 123 files) |
| tests | pass | 953 passed, 1 skipped, 0 failed, 954 total (Retail); Forever 953 passed, 0 failed, 1 skipped, 954 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged (954 cases) |
| perf | pass | 15 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | fail → pass; the 4 failed assertions are gone |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC 29050 → 29053; every other figure unchanged |

Figures are from [`manifest.json`](manifest.json). The Forever row comes from `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`, run at the same commit right after this bundle, as the release gate requires for a Retail and Forever addon (`clients-§6`). It writes no artifact, so its figures are the console's.

| Metric | Value |
|---|---|
| Total NLOC | 29053 |
| Functions | 4306 |
| Avg NLOC / function | 6.3 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 54.0 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 3 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The complexity run is sighted (`blindFiles` 0, `crashedFiles` 0).

**tests — 1 skip.** This is the same skip every earlier run carried, [`tests.txt`](tests.txt) line 900: the diagnostics-contract opt-out case. It is skipped because this addon keeps the default (`Kit.diagnostics.enablesLogging` is not false). It is pre-existing and by design, and it is counted in neither passed nor failed.

## What moved

- **lint:** unchanged, 0/0 over 123 files.
- **tests:** unchanged at 954 cases (953 passed, 1 skipped, 0 failed). The only change since the previous run, 291a591, touches `tests/perf.lua` and nothing the headless suite loads.
- **perf:** `fail` → `pass`. The refused run, 20261210-234344 ([its `perf.txt`](../20261210-234344/perf.txt)), failed 4 assertions: `combatEdge` allocated 159.3 bytes per edge; the ticker did not stop when the last watch went; it did not stop when the last container went; and a tick over 20 rule-band plates made 44 range calls. The cause was RM-SEED-01 (78e2cc9), which seeds a new profile with the Simple preset, so the perf harness's boot profile carried four extra watches. 291a591 clears the seed after `InitDB`, as `tests/run.lua` already did. With the seed gone, `combatEdge` reads 0.0 bytes/iter and `render.plates.rules` 7673.0 bytes/iter (9207.5 in the refused run), the same 7673.0 recorded in 20261209-221051, the last run before the seed landed. ms/iter fell on every scenario, for example `render.plates.rules` 0.95493 → 0.54042 and `ticker.tick` 0.08587 → 0.02730. Most of that fall is the four extra watches leaving the harness; no runtime file changed. Figures are from [`perf.txt`](perf.txt) and the previous bundle's `perf.txt`.
- **complexity:** NLOC 29050 → 29053, from the lines 291a591 added to `tests/perf.lua`. Functions held at 4306, avg CCN at 2.2, avg NLOC at 6.3, avg tokens at 54.0 and max CCN at 15. Warnings held at 0 and band files at 3. Blind and crashed files stayed at 0.

## Complexity watch list

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Container.lua` | 1133 | accepted — the renderer in one file, grown by RNG-2's named helpers; split the layout block out before 1500 |
| 1000–1500 (on notice) | `tests/test_range.lua` | 1343 | accepted — case count, not tangle |
| 1000–1500 (on notice) | `tests/test_settings_containers.lua` | 1194 | accepted — newly entered the band with the 2026-12-09 settings rework's cases; case count, not tangle; new Containers-page cases go to a sibling suite file before 1500 |

Nothing newly crossed since the previous run. The functions table reads None., which the release gate guarantees. All three band files carry an Accepted disposition across two release runs so far, this one and the refused 20261210-234344; the 0.1.0 release runs of 2026-11-18 had no band files. No entry has reached the three-release mark (anti-pattern #53).

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-10, by `/dev-copilot:bump-version` (the owner's answer was given with the release instruction)
- **Files reviewed:** test-mode data: `modules/Preview.lua`, `core/SkinSetup.lua`, `defaults/BandSetPresets.lua`, `defaults/SpellSeeds.lua`, `modules/Elements_Number.lua`; simulator: `modules/Sim.lua`; suites: `tests/test_modes.lua`, `tests/test_sample_names.lua`, `tests/test_skin_picker_preview.lua`, `tests/test_sim_start_panel.lua`
- **Commits since the previous release touching them:** 42. No release has been tagged yet, so the count runs from 6ed49cb, the commit that set 0.1.0. Over the same span, 122 commits touched `core/`, `modules/` or `settings/`.
- **Note:** refreshed by the 2026-12-09 test and sim mode pass ([`docs/test-sim/2026-12-09/`](../../test-sim/2026-12-09/01_INVENTORY.md)): the audit c9b2048, then the fixes TS-1 e2612ab (a sim is refused while Test mode is on, on every start route), TS-2 88c17f0 (refused in an instance or a group), TS-3 7fed678 (the Sim mode box and launcher entry follow the idle panel), TS-4 1fff2f9 (the sweep walks a 7 yd step out and back), TS-5 9e7bca3 (the sweep ends on an unknown step) and TS-6 c05701c (the scenario list says why the other event-driven features have no step), with the ledger in b6213e7. Since that pass, RM-SEED-01 (78e2cc9) seeds new profiles with Simple; that changes no placeholder data and no scenario step.

## Actions

None. The release gate passed on this bundle, and the bump to 2.0.0 (TOC, `NS.version`, README Version History) rests on it. Tagging is the owner's call.
