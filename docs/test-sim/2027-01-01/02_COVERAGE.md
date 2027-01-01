# Test and sim mode re-look, 2027-01-01: coverage

Rows from `01_INVENTORY.md`: what changed since the last bundle. The matrices of the seven earlier bundles stand as their
fixes left them. All rows are Retail; on WoW Forever they are `n/a`, because it has no specs.

**T** Test mode or a preview flavor of it, **U** the unlock, **S** the sweep, **K** a headless case, **M** a smoke row.
The **K** column is before this run's fixes; `03_FIX_LIST.md` closes the two gaps in it.

| # | Row | T | U | S | K | M |
|---|---|---|---|---|---|---|
| N1 | Every band of the Outlaw, Caster Druid and Devourer sets | T (one band) | U (one band) | S:sweep | `test_sim_draws_every_shipped_band` | BANDS-49 |
| N2 | Where a spec's range ends, by its own spells | n/a (a) | n/a (a) | S:sweep | live reading only (`test_spec_reach.lua`): **no case for the sweep, TS-1** | RANGE-22 to RANGE-25 (live) |
| N3 | The band set moving on a spec change | T | U | S (a real change under a running sweep) | live only (`test_bandset_choice.lua`): **no case under a mode, TS-2** | BANDS-47 (live) |

(a) Both draw the fixed 20-25 yd placeholder by the set's yards and give a rule no answer, by design.

## Totals

| Best mark | Rows, Retail | Rows, WoW Forever |
|---|---|---|
| T, U or S | 3 | 0 |
| K only | 0 | 0 |
| `—` | 0 | 0 |
| `n/a` | 0 | 3 |

## Event-driven features with no scenario step

One is new: a spec change that moves the band set. A step cannot play it: the spec is the character's own, and the
assignment is saved data, which a simulation must not write. `docs/known-limitations.md` did not say so (TS-3).

## The standards check (v2.154.0)

| Rule | Status |
|---|---|
| preview-mode, *Preview / test mode* and the marker (anti-patterns #97, #118) | Compliant; no drawing code changed. |
| preview-mode, *The in-game simulator* (refusals, no send, no SavedVariables from a simulated event, clean stop, the step panel on every start, #126; three surfaces, #112) | Compliant; `modules/Sim.lua` and the library's Sim files did not change. |
| preview-mode, *Sample characters* (#128) and invented game content | n/a: no person and no invented id drawn. |
| preview-mode, *Kept current at every release*: coverage, currency, fidelity | Coverage owed the reason in TS-3. Currency and fidelity met. |
