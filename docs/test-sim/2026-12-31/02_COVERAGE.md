# Test and sim mode re-look, 2026-12-31: coverage

Rows from `01_INVENTORY.md`: what changed since 2026-12-30. The matrices of the five earlier bundles stand as their
fixes left them. Each row reads the same on Retail and WoW Forever.

**T** Test mode or a preview flavor of it, **U** the unlock, **S** the sweep, **K** a headless case, **M** a smoke row.

| # | Row | T | U | S | K | M |
|---|---|---|---|---|---|---|
| K1 | The sweep at 0.2, 1 and 5 s a step, and changed while it runs | n/a (nothing moves) | n/a | S:sweep, every step | `test_sim_start_panel`: the step delay | MODES-18 |
| K2 | Band sounds in a sweep, by Sound delay, Sound interval and the pace | n/a (one band, silent) | n/a (no sound) | S:sweep, every crossing | **default timings only** (`test_sim_sweeps_bands`) | **—** (SOUND-3 walks by hand) |
| K3 | Spell chips at 0, 2 and 20 px | T | U | S:sweep | `test_chip_spacing` | DRAW-14 |
| K4 | A preview writes no band or visibility line; a mode change writes one | T | U | S:sweep | `test_debug_displays:159` | DIAG-13 |
| K5 | The report while a mode is on | T | U | S:sweep | `test_diagnostics:227` (live) | DIAG-12 |
| K6 | What the docs say a sweep lets you hear, and how fast it steps | n/a | n/a | n/a | n/a | n/a; **the README and `data-flow.md` are out of date** |

## Totals

| Best mark | Rows, Retail | Rows, WoW Forever |
|---|---|---|
| T, U or S | 5 (K1 to K5) | 5 |
| K only | 0 | 0 |
| `—` in every source | 0 | 0 |
| `n/a` for the modes | 1 (K6, docs) | 1 |

Short cells: K2's K and M, and K6.

## Event-driven features with no scenario step

None new. The five with no step, and the reason for each, are in `docs/known-limitations.md` and still hold.

## The standards check (v2.153.1)

| Rule | Status |
|---|---|
| preview-mode, *Preview / test mode* and the marker (anti-patterns #97, #118) | Compliant; no drawing code on these paths changed. |
| preview-mode, *The in-game simulator* (refusals, no send, clean stop, the step panel on every start, #126; three surfaces, #112) | Compliant. The new pace is the player's own setting; the simulation writes none. |
| preview-mode, *Sample characters* (#128) and invented game content | n/a: no person and no invented id drawn. |
| preview-mode, *Kept current at every release*, coverage | Every state is reachable in game. TS-1 adds the check for sounds at another pace. |
| the same, currency | Met by the seed validation of 2026-12-30. |
| the same, fidelity | Every step plays, and the three new settings are read by the paths the modes use. |
| testing, the case inventory and badge | Regenerated with TS-1 (1078 to 1079). |
| documentation, the Documentation map | `docs/test-sim/<date>/` is already registered. |
