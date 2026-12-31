# Test and sim mode re-look, 2026-12-31 (second run): fix list

Nothing to fix.

The commits since this morning's bundle changed settings text boxes, log lines and comments. None of them changed what
Test mode, the unlock or the sweep draws or plays, on either client.

## Side findings (reported, left alone)

Carried from `docs/test-sim/2026-12-31/`, unchanged:

- The default pace leaves no margin between a sweep's step and the sound interval (both 1 s). MODES-19 asks for the
  count in game.
- **RangeMaster#25** (open): the band sets do not match each Retail spec's real reach. The modes show the same edges as
  live.
- The debug lines "hidden until it appears" (`modules/Anchors_Frame.lua:61`) and "hidden until one appears"
  (`modules/Anchors_Nameplate.lua:173`) are also written while a preview shows the container at its screen point.

## Upstream items

Carried from 2026-12-16, optional: the fader has no completion callback, so `modules/Container.lua` hooks the root's
`OnHide`. Nothing new.

## Left for later

None.
