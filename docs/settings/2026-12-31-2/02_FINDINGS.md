# 02 - Findings (2026-12-31, second)

Against Ka0s WoW Addon Standard v2.154.0, following `docs/settings/2026-12-31/`. Nothing here needs a ruling.

## Coverage now

The totals are the same on Retail and WoW Forever, and the same as in the last bundle.

| | Covered | Slash only | Fixed by design, on record | Not covered |
|---|---|---|---|---|
| Elements (34) | 25 | 0 | 9 | 0 |
| Knobs (15) | 8 | 0 | 7 | 0 |

## Missing (SC)

None. The addon has no CurseForge comment, and no open issue asks for a setting: #9, #11 and #23 are
features, and #25 is about the bands the addon ships, which the Bands editor already changes.

## Misplaced (SL)

None. No tab, section or row moved.

## Badly worded (SR)

None. The 130 rows read as they did, no label is over 40 characters, and every tooltip that ends "Press Enter to apply."
is right again now that the boxes are AceGUI's own.

## Upstream items

Six swatches still say "Not read while Use class color is on" under LibKa0s v1.152.0
(`libs/LibKa0s/OptionsCompose.lua:123`). The owner ruled it a library report (SR-29, D-17 of the 2026-12-30 bundle). It
goes away here with a re-vendor, and is not asked again.

## Side findings

- `elements.indicator.spellID` is still stored and not written, as `docs/known-limitations.md` says.
- The register's *Longest name, caption and band label* row does not name three other text boxes with a length limit:
  *Unknown label* (12 characters, `settings/BandSets.lua:115`), *Frame name* and *Spell IDs* (80 each,
  `settings/Containers.lua:334`, `settings/BandSets.lua:409`). No player would notice, so it is not asked.

## Taste notes

The three of 2026-12-30 stand and are not asked.

## For another part

None. All three parts ran.

The newest audit's RM-31 and RM-31a (edits and refusals on the settings pages with no log line) belong to the debug step,
where the owner's *yes* waits to be built. RM-32 (`docs/ARCHITECTURE.md` leaves out some of General's tabs and settings) is
the audit's own question. Neither is asked here.

## Carried forward

None. The last bundle left no decision open.
