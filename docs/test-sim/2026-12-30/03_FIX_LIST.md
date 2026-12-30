# Test and sim mode re-look, 2026-12-30: fix list

## Coverage now

Test mode, the unlock and the sweep draw everything they can on both clients: no P1 row and no P2 row. Of five rows,
four are drawn in game and one is settings words. Two checks were missing around what is drawn. Both are P3, and
both are taken in this run.

## The fix list

| ID | Pri | Gap | Cell | Fix kind | Files | Test, and what turns it red | Smoke | Clients |
|---|---|---|---|---|---|---|---|---|
| TS-1 | P3 | Nothing checks that the sweep draws every band of every shipped band set. It does today, because of one 7 yd step; a set added or re-cut later could hold a band it jumps, unseen. | J1 K | suite case | `tests/test_modes.lua` | `modes: test_sim_draws_every_shipped_band`: sweeps every set in `NS.BandSetPresets`, by rule and by yards, and names each band never drawn. Red with `Sim.EXTRA_YD = {}`: Warrior CLOSE on Retail; Warrior and Rogue CLOSE and Hunter DEAD on WoW Forever. | none (MODES-6, MODES-13 stand) | Both |
| TS-2 | P3 | The preset picker opened over the skin picker (c102b25, a bug players had) has a case and no smoke row; the 2.2.0 run recorded it as owed. | J2 M | smoke row, doc line | `docs/smoke-tests.md`, `docs/data-flow.md` | `test_settings_presets.lua:431` (exists) | **PRESET-8**, Result blank | Both |

## Trade-offs, and the choice made

- **A case and not a scenario for TS-1.** The player already sees every band in the sweep. What was missing is the
  alarm, and it costs one case.
- **TS-1 reads the whole preset table,** not a list of names, so a set added there is checked with no edit to the
  case. It passes on today's data, being a guard; the red run was made by taking out the 7 yd step.
- **No new state word or scenario.** No state is out of reach.

## Side findings (reported, left alone)

- **RangeMaster#25** (open): the band sets do not match each Retail spec's real reach. The modes show the same edges
  as live, because the sweep reads the reach the client reports for the anchor spells. The fault is in the sets and
  the seeds, not in the test or sim data. A set added to `NS.BandSetPresets` for it is covered by TS-1.
- **Settings review of 2026-12-30:** if the owner accepts the chip spacing, the sound timing or the simulation step
  delay (D-1, D-2, D-3), this re-look runs again over them.
- **Carried from 2026-12-16, S-2:** `modules/Anchors_Frame.lua`'s debug line says "hidden until it appears" while a
  preview shows the container. Debug console only.

## Upstream items

Carried from 2026-12-16, optional: the fader has no completion callback, so `modules/Container.lua` hooks the root's
`OnHide`. Nothing new.

## Left for later

None. No row needs a change to what the addon draws or stores, to a setting or to the library.
