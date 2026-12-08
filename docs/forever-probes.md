# Forever probes — Ka0s Range Master

The WoW Forever client behaviors this addon's code assumes or guards against that the owner has not
yet measured in game (documentation-§3, Tier 2; forever-quirks-§1). Each was carried in
`docs/forever-quirks.md` → *RangeMaster-specific quirks* as *not measured here*, read from the
reference addons or the design's research rather than from a client run. Each probe says what to
do, what to read and **what the code assumes today**, so a different answer is a finding and not a
surprise.

Run them on the WoW Forever client (build 1.60.1 or later) and record the answer on the probe's
`Result:` line with the date and the client build. These are the owner's to run; an agent never fills
a result. An answered entry stays on this sheet as its record, and a result that contradicts the
default becomes a finding in `docs/forever-quirks.md` → *RangeMaster-specific quirks*, with its build.

There is no probe verb: each probe is a `/run` or `/dump` line typed in chat, read in the chat frame.
Stand by a hostile training dummy (or a low-level hostile mob) and target it unless a probe says
otherwise.

## Range engine

**P1. Which item yards answer (forever-quirks, *WoW Forever's item checks are reliable only at 20, 30
and 35 yards*).** At about 3 yd and then about 8 yd from the dummy run
`/dump C_Item.IsItemInRange(8149, "target")` (Voodoo Charm, LibRangeCheck-3.0's 5 yd item); at about
8 yd and then about 13 yd run `/dump C_Item.IsItemInRange(9606, "target")` (Treant Muisek Vessel, its
10 yd item); and as the control, at about 18 yd and then about 23 yd run
`/dump C_Item.IsItemInRange(10645, "target")` (Gnomish Death Ray, one of the addon's 20 yd rungs).
Read: the six answers, in that order. Each item is right when it answers `true` at the near spot and
`false` at the far one; `nil` or the same answer at both spots means the client does not honor that
yard. **Assumes:** only the 20, 30 and 35 yd items answer correctly, so the Forever ladder's item rungs
stay at those three yards (`core/Compat.lua`, `FOREVER_ITEMS`) and no 5, 10 or 15 yd item is added.
Result:

**P2. Which events a talent point fires (forever-quirks, *Which event a talent point fires*; the steps
are smoke RANGE-9).** Before spending a talent point (a Hawk Eye point on a hunter serves), run
`/run local f=CreateFrame("Frame") for _,e in ipairs({"CHARACTER_POINTS_CHANGED","PLAYER_TALENT_UPDATE","TRAIT_CONFIG_UPDATED","SPELLS_CHANGED"}) do pcall(f.RegisterEvent,f,e) end f:SetScript("OnEvent",function(_,e,a) print(e,a) end)`,
then spend the point. Read: every event name it prints, in order, with its argument. RANGE-9 passed
(at least one printed, 2026-11-24) without writing the names down, so which events fire is still
open. **Assumes:** any of the four may be the one; the addon rebuilds on all four wherever the client
has them (`ifValid`, `core/RangeMaster.lua`'s `LIFECYCLE_EVENTS`) and never filters
`CHARACTER_POINTS_CHANGED` on its points argument. Result:

## Anchors

**P3. Whether `NAME_PLATE_UNIT_ADDED` fires before the plate is populated (forever-quirks,
*`NAME_PLATE_UNIT_ADDED` can fire before the plate is populated*).** With enemy nameplates on, run
`/run local f=CreateFrame("Frame") f:RegisterEvent("NAME_PLATE_UNIT_ADDED") f:SetScript("OnEvent",function(_,_,u) local p=C_NamePlate.GetNamePlateForUnit(u) print(u, p and p:IsShown(), p and p:GetWidth(), p and p.UnitFrame and p.UnitFrame.unit) end)`,
then walk toward a group of mobs until a few plates appear. Read: one printed line per plate. A plate
is populated when it prints `true`, a width above 0 and its own token; a `nil` plate, a width of 0 or
a missing or different unit token is the early event the guard exists for. **Assumes:** the event can
come early, so every added token is checked again one frame later (`modules/Anchors_Nameplate.lua`,
the re-check timer), on both clients so no client branch sits outside the Compat layer. Result:
