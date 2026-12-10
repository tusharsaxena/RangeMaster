# Performance — Ka0s Range Master

How much this addon costs, how it is measured, and what the measurements can and cannot resolve
(performance). The probe, the record schema and the step panel are `LibKa0s-Perf-1.0`'s; the shared
protocol and the record contract live with the library (its `docs/record-schema.md`), and this page
points there rather than restating them.

## What is bracketed

`core/PerfSetup.lua` declares the buckets, in report order; each is reached by a real bracket of the
shape `local t0 = Perf.on and debugprofilestop() ... if t0 then Perf.Note(key, ...) end`
(performance-§2), which costs one upvalue read, one field read and one boolean test while capture is
off.

| Bucket | Bracket | Why |
|---|---|---|
| `combatEdge` | `addon:OnCombatChanged` (`core/RangeMaster.lua`) | ends the preview modes at the pull and re-arms the range ticker at the edge's rate |
| `ticker.tick` | the ticker's callback (`modules/Ticker.lua`) | a fresh memo and one read of every watched unit, 10 or 20 times a second while a watched unit exists: the addon's steady cost, bounded by units, never by containers |
| `range.get` | `NS.Range.Get` on a memo miss (`modules/Range.lua`) | LibRangeCheck's `GetRange` behind the guards, and on Forever the ladder walk |
| `container.render` | the renderer's `RANGE_UPDATED` fan-out (`modules/Container.lua`) | every instance on the unit that moved: its spell answers, then only what changed is painted |
| `container.poll` | the renderer's steady poll (`NS.Ticker.OnSteady`, `modules/Container.lua`) | on every read whose triple did not move, each instance on the unit re-asks its spell chips and its band rules (the band set's resolve), rendering only when an answer moved. Noted on every poll, rendered or not: until 2026-12-10 it was noted (as `container.render`) only when it rendered, and the Forever capture `20261210-121945` found 77% of `ticker.tick` in no bucket |
| `cursor.follow` | the cursor follow's one OnUpdate (`modules/Anchors_Cursor.lua`) | every shown cursor container placed at the cursor, once a frame; armed only while one is shown. Its own top-level pass |

`range.get` is declared `within = "ticker.tick"`: every tick runs it there. An event's forced refresh
runs it at top level, so each call passes the parent it observed to `Perf.Note` (the ticker names
`"ticker.tick"` through `NS.Range.SetPerfParent` for the length of its pass, `false` otherwise), and the
record reports the mix rather than a reader summing two totals that overlap. `container.render` is
declared the same way and records the parent it observed through `NS.Range.PerfParent()`: the ticker
sends `RANGE_UPDATED` from inside its pass, so a tick's renders nest in `ticker.tick`, and a forced
refresh's run at top level. `container.poll` is declared and observed the same way.

## Taking a capture

`/rm perf` opens the step panel, which offers only the next legal step. The suspended arm takes the
`perf` hold on the same latch `/rm disable` uses (`core/LifecycleSetup.lua`), so a capture's inert
half is exactly the disabled state, and a resume never stands up an addon the player switched off.
Captures land in `RangeMasterPerfDB`, outside AceDB, and are recorded into `docs/perf-analysis/` with
`/dev-copilot:wow-perf-analysis`.

## Offline scenarios

`lua tests/perf.lua` runs deterministic offline scenarios (allocations per pass, never wall-clock
time) outside the commit gate, recorded by the automated-test runner's `perf` suite: the combat edge,
the settings read, a range read on a memo miss (`range.get`, asserted not to allocate) and on a hit,
the ticker's tick at the design spec's load (ten containers over target, focus, pet and mouseover
plus twenty plates, 24 units: `ticker.tick` with nothing moving, asserted near-free, and
`ticker.tick.moving` with every unit moving every tick), the renderer over ten drawn containers
(`render.quiet`, a tick with nothing moving, asserted near-free, and `container.render`, every
instance changing band every tick, the worst case), a `nameplates` container over twenty hostile
plates (`render.plates.quiet`, asserted near-free, and `render.plates`, all twenty changing band),
the same twenty plates on a rule band set (the Forever hunter shape, MELEE / DEAD / AUTO / OOR, on a
hunter whose anchors are known: `render.plates.rules.quiet`, every shown instance re-resolving its
band from the anchors' answers through the Range memo, asserted near-free and to ask at most one
range call per anchor per plate per tick, and `render.plates.rules`, Auto Shot flipping with the
bracket so all twenty swap AUTO for OOR),
the cursor follow over three cursor containers (`cursor.follow`, asserted not to allocate), and the
zero-overhead scenario that proves a
dormant bracket costs nothing an armed one does not. LibRangeCheck's own `GetRange` answers a fixed
bracket there: its cost is the library's. Offline numbers are never cited as in-game evidence; in-game captures are their own
store.

## What it cannot resolve

On the host the rule path is near-free in allocation on a quiet tick (a few bytes). Its cost against
the yard path over the same twenty plates differs by client, measured within one run of
`~/.claude/dev-copilot/bin/ka0s-bounded lua tests/perf.lua` per `KA0S_KIT_CLIENT` value on
2026-12-08:

| Client | Quiet tick, time (`rules.quiet` / `quiet`) | Moving tick, allocation (`rules` / `plates`) |
|---|---|---|
| Retail | about 2.2x (0.264 / 0.119 ms) | about 4.0x (7675.6 / 1921.1 B) |
| Forever | about 1.4x (0.249 / 0.180 ms) | equal (7675.6 / 7675.3 B) |

The time is the anchors asked and the rules walked per instance. The moving-tick allocation gap is
Retail's alone: there the yard set's band swap is cheaper than the rule set's, while on Forever the two
swaps (AUTO to OOR, which paints the same either way) allocate the same. Orientation only, like every
offline number: the ratios move from run to run.

The harness measures this addon's Lua time and allocations. It cannot attribute the client's own
cost of the range checks LibRangeCheck makes, and it cannot see frame-time differences under 0.1 ms
per frame on a busy client.
