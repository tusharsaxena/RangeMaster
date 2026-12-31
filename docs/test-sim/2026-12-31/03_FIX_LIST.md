# Test and sim mode re-look, 2026-12-31: fix list

## Coverage now

The three settings added since yesterday that the modes touch (the sweep's pace, the band sounds' timings, the chip
spacing) already reach what Test mode, the unlock and the sweep draw and play, on both clients. No P1 and no P2 row.
Two P3 rows, both taken in this run.

## The fix list

| ID | Pri | Gap | Cell | Fix kind | Files | Test, and what turns it red | Smoke | Clients |
|---|---|---|---|---|---|---|---|---|
| TS-1 | P3 | The pace and the two sound timings are each checked alone, never together. A sweep's sounds are only heard at the defaults, and no smoke row counts them. | K2 | suite case, smoke row | `tests/test_modes.lua`, `docs/smoke-tests.md` | `modes: test_sim_paces_sounds`: five sweeps at three paces, counting the eight crossings. Red with the timings fixed in `modules/Sounds.lua` (got 4, not 8), and red with the pace fixed in `modules/Sim.lua` (got 8 at 0.2 s). | **MODES-19**, Result blank | Both |
| TS-2 | P3 | The README promises "every sound", which a quick pace or a long delay or interval no longer gives. `docs/data-flow.md` still says 1 s a step. | K6 | doc lines | `README.md`, `docs/data-flow.md`, `docs/known-limitations.md`, `docs/testing.md` | none (words) | none | Both |

## Trade-offs, and the choice made

- **The sweep keeps the live timings.** It could ignore a container's delay and interval so that every sound always
  plays, but then it would no longer show how those settings behave. The README names the slider to turn instead.
- **A case and not a second scenario.** The player can already set any pace.
- **TS-1 is a guard:** it passes on today's code. The two red runs were made in a scratch copy.

## Side findings (reported, left alone)

- **The default pace leaves no margin.** The step and the sound interval are both 1 s. On neighboring bands that each
  have a sound, a timer that fires slightly early could skip one. No shipped preset is affected, because each puts a
  sound on the out-of-range band only. Not seen in a client: MODES-19 asks for the count at the default.
- **RangeMaster#25** (open): the band sets do not match each Retail spec's real reach. The modes show the same edges
  as live.
- **Carried from 2026-12-16, S-2, now at two places:** the debug lines "hidden until it appears"
  (`modules/Anchors_Frame.lua`) and "hidden until one appears" (`modules/Anchors_Nameplate.lua`, `sayOwn`) are also
  written while a preview shows the container at its screen point. Debug console only.

## Upstream items

Carried from 2026-12-16, optional: the fader has no completion callback, so `modules/Container.lua` hooks the root's
`OnHide`. Nothing new.

## Left for later

None. No row needs a change to what the addon draws or stores, to a setting or to the library.
