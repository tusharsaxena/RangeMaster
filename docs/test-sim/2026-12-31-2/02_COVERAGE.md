# Test and sim mode re-look, 2026-12-31 (second run): coverage

Rows from `01_INVENTORY.md`: what changed since this morning's bundle. The matrices of the six earlier bundles stand as
their fixes left them. Each row reads the same on Retail and WoW Forever.

**T** Test mode or a preview flavor of it, **U** the unlock, **S** the sweep, **K** a headless case, **M** a smoke row.

| # | Row | T | U | S | K | M |
|---|---|---|---|---|---|---|
| L1 | The Spell chips list edited while a mode is on: the row follows the edit | T | U | S:sweep | `test_test_mode_draws_the_class_list` (the editor's write, a full list of 12, back to the seeds) | DIAG-14 (the edit and its line) |
| L2 | A band's label and spells, now typed in a plain settings box | T | U | S:sweep | `test_sim_draws_every_shipped_band` (each band drawn from its set) | MODES-6 |
| L3 | What a page or dialog refuses | n/a (nothing drawn) | n/a | n/a | `test_debug_refusals.lua` | DIAG-14 |

## Totals

| Best mark | Rows, Retail | Rows, WoW Forever |
|---|---|---|
| T, U or S | 2 (L1, L2) | 2 |
| K only | 0 | 0 |
| `—` | 0 | 0 |
| `n/a` for the modes | 1 (L3) | 1 |

## Event-driven features with no scenario step

None new. The five with no step, and the reason for each, are in `docs/known-limitations.md` and still hold.

## The standards check (v2.154.0)

| Rule | Status |
|---|---|
| preview-mode, *Preview / test mode* and the marker (anti-patterns #97, #118) | Compliant; no drawing code changed. |
| preview-mode, *The in-game simulator* (refusals, no send, clean stop, the step panel on every start, #126; three surfaces, #112) | Compliant; `modules/Sim.lua` and the library's Sim files did not change. |
| preview-mode, *Sample characters* (#128) and invented game content | n/a: no person and no invented id drawn. |
| preview-mode, *Kept current at every release*: coverage, currency, fidelity | Met. Nothing a player sees is out of the modes' reach, the seeds are current, and every step plays headless on both clients. |
| standalone-windows and options-ui-§36, the stored text box (anti-pattern #151) | Outside both modes; the audit of today covers it. |
