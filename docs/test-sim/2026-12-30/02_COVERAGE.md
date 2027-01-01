# Test and sim mode re-look, 2026-12-30: coverage

Rows from `01_INVENTORY.md`: what changed since 2026-12-26, plus the shipped band sets. The matrices of the four
earlier bundles stand as their fixes left them. Each row reads the same on Retail and WoW Forever unless it says so.

**T** Test mode or a preview flavor of it, **U** the unlock, **S** the sweep, **K** a headless case, **M** a smoke row.

| # | Row | T | U | S | K | M |
|---|---|---|---|---|---|---|
| J1 | Every band of every shipped band set (Retail 13 class sets, WoW Forever 9, and the general ones) | one band, the one holding 20–25 | same | S:sweep, all of them | **two set shapes only** (`test_modes`: `test_sim_sweeps_bands`, `test_sim_draws_the_dead_zone`) | MODES-6, MODES-13 |
| J2 | The preset picker opened over the skin picker's preview: Test mode off at its close | T (both pickers preview in it) | U | n/a (refused during a sweep) | `test_settings_presets:431` | **—** |
| J3 | The sim step panel at a Tool window scale of 0.5 to 2 | n/a (a session's panel) | n/a | S:sweep | library; the row in `test_fade` | FADE-11 |
| J4 | The range displays unmoved by Tool window scale | T | U | S:sweep | n/a (nothing under `modules/` reads the key) | FADE-11 |
| J5 | A composed row's default sentence | n/a (settings words) | n/a | n/a | `test_fade` | FADE-12 |

## Totals

| Best mark | Rows, Retail | Rows, WoW Forever |
|---|---|---|
| T, U or S | 4 (J1 to J4) | 4 |
| K only | 0 | 0 |
| `—` in every source | 0 | 0 |
| `n/a` for the modes | 1 (J5) | 1 |

Two cells are short: J1's K and J2's M.

## Event-driven features with no scenario step

None new. The five with no step, and the reason for each, are in `docs/known-limitations.md` and still hold.

## The standards check (v2.153.1)

| Rule | Status |
|---|---|
| preview-mode, *Preview / test mode* and the marker (anti-patterns #97, #118) | Compliant; no code on these paths changed. c102b25 mends the case where Test mode outlived a picker's preview. |
| preview-mode, *The in-game simulator* (refusals, no send, no SavedVariables, clean stop, the step panel on every start, #126; three surfaces, #112) | Compliant; `modules/Sim.lua` is unchanged and the library's session files moved only for the scale. |
| preview-mode, *Sample characters* (#128) | n/a: no person drawn. |
| preview-mode, *Kept current at every release*, coverage | Complete in game. The check that keeps J1 complete is missing: TS-1. |
| the same, currency | Met by today's seed validation (`01_INVENTORY.md` 1.4). |
| the same, fidelity | Every step plays, and no field or option it uses is gone. |
| options-ui-§24, *Tool window scale* (from LibKa0s v1.148.0) | Compliant: composed by the library, and no host scaling of a tool window. |
| standalone-windows, the export dialog's mode strip | n/a: the addon exports no sample rows. |
| skinning-§12, figure boxes | n/a to the modes: a range display is not a figure with its label in a card. |
| testing, the case inventory and badge | Regenerated with TS-1 (1013 to 1014). |
| documentation, the Documentation map | `docs/test-sim/<date>/` is already registered. |
