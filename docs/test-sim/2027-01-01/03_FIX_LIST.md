# Test and sim mode re-look, 2027-01-01: fix list

No P1 and no P2 row. Three P3 rows, all taken in this run.

| ID | Pri | Gap | Cell | Fix kind | Files | Test, and what turns it red | Smoke | Clients |
|---|---|---|---|---|---|---|---|---|
| TS-1 | P3 | No case plays a sweep on a spec's own spell list, so the sweep could end a Devourer's range at 30 yd while live play ends it at 25. | N2, K | suite case | `tests/test_spec_reach.lua` | `test_sim_ends_where_the_spec_does`: a sweep as each of the 40 specs. Red with one list per class (Holy Paladin 30, not 40). | none owed (b) | Retail |
| TS-2 | P3 | No case changes the spec while Test mode or a sweep is on. | N3, K | suite case | `tests/test_spec_reach.lua` | `test_modes_follow_a_spec_change`: reads the label on the display before and after. Red with a set that stays, and red with one list per class. | none owed (b) | Retail |
| TS-3 | P3 | The features with no sweep step leave out a spec change that moves the band set. | the list under the matrix | doc line | `docs/known-limitations.md` | none: prose | none | Retail |

(b) Nothing changes in game. RANGE-22 to RANGE-25 and BANDS-47 to BANDS-49, all blank, already check the change live.

## Trade-offs

- **Cases, not a scenario.** The one sweep already plays on whatever spec the player is on. A scenario per spec would
  have to fake the spell lists of a spec the player does not have.
- **The placeholder stays at 20-25 yd.** On an unedited Outlaw set it reads OOR, because that set's RANGE ends at 20.
  That is right for the set, every other shipped look is a click away in the sweep, and moving it would change every
  display and the signed-off MODES rows.

## Side findings (reported, left alone)

- Carried from `docs/test-sim/2026-12-31-2/`: the default pace leaves no margin between a sweep's step and the sound
  interval (both 1 s), which MODES-19 counts in game; and the debug lines "hidden until it appears" and "hidden until
  one appears" are also written while a preview shows the container.
- The last bundle's other side finding, RangeMaster#25, is fixed in 4cb9103. The issue is still open.

## Upstream items

Carried from 2026-12-16, optional: the fader has no completion callback, so `modules/Container.lua` hooks the root's
`OnHide`. Nothing new.

## Left for later

None.
