# 02 - Findings (2026-12-31)

Against Ka0s WoW Addon Standard v2.153.1, following `docs/settings/2026-12-30/`. Nothing new was found.

## Coverage now

The totals are the same on Retail and WoW Forever.

| | Covered | Slash only | Fixed by design, on record | Not covered |
|---|---|---|---|---|
| Elements (34) | 25 | 0 | 9 | 0 |
| Knobs (15) | 8 | 0 | 7 | 0 |

## Missing (SC)

None. The last four gaps are closed: three by four new settings, one by the sixteen rows in the register.

## Misplaced (SL)

None. The Window tab draws in the declared order, and Presets has six sections.

## Badly worded (SR)

None. Every drawn row on Containers and Band sets says its default once, apart from the two names, the frame name and the
color swatches, which have no single value to say. Rows under an off switch gray and name the switch, swatches aside.

The text boxes' Save button and states are the library's, in its own words. They were the owner's request of 2026-12-31.

## Upstream items

Six swatches still say "Not read while Use class color is on" under LibKa0s v1.151.0
(`libs/LibKa0s/OptionsCompose.lua:122`). The owner ruled it a library report (SR-29, D-17 of the last bundle). It goes
away here with a re-vendor, and is not asked again.

## Side findings

`elements.indicator.spellID` is still stored and not written, as `docs/known-limitations.md` says.

## Taste notes

The three of 2026-12-30 stand and are not asked.

## For another part

None. All three parts ran.

## Carried forward

None. Every decision of the last bundle was ruled *yes*.
