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

### Frame budgets (performance-§13)

After the scenarios above, the runner holds every surface the addon opens to the owner's frame
budgets through the kit's `tests/_kit/perf_budget.lua`. Each check prints one `budget:` line, and the
run exits non-zero on any breach. `ms` is the largest iteration, held to the budget times the kit's
machine factor (2): a first open 50 ms, a transition or repaint 16 ms, any other frame 16 ms. The
deterministic figures are held strictly to `BUDGET_CEIL` in `tests/perf.lua`, the figures measured on
both kit profiles plus about 2%: bytes allocated, client API calls, AceGUI widgets acquired, frames
created and, for a report, the lines it wrote. The AceGUI is the kit's mock, so the widget counts are
what carries the in-client cost. A transition that queues the next frame's work (a preset pick's
container apply, a write's coalesced panel refresh) is measured with that work inside it.

| Group | Checks |
|-------|--------|
| Preset picker (`settings/Presets.lua`) | first open (with its Simple preview), re-open, a pick of each of the six presets, the dismiss after an Expert pick |
| Band set dialog (`settings/BandSetDialogs.lua`) | first open, then New, Copy bands and Restore preset, each a body built per open |
| Library windows the addon configures | debug console, perf panel, sim step panel, first-run skin picker: first open and re-open |
| Containers page | first open, re-show, every tab of the General and Display entries, the rail both ways, the banner's container switch, a structural write's refresh (five containers) |
| Band sets page | first open, re-show, both tabs, a set switch, a band select on the band rail |
| Library-drawn pages | About first open; General first open, re-show and each of its four tabs (the host-drawn Presets tab among them) |
| Report verbs | `/rm diagnostics`, `/rm list`, `/rm profile`, `/rm containers`, `/rm bands` |
| Mode starts | `/rm test on` and `/rm sim on` |

Not covered offline: the Profiles page (AceDBOptions' rows, not mocked, so the page self-skips) and
the frame picker overlay (built once; its OnUpdate walks a few parents a frame). Nothing in the addon
is stepped, so there is no stepped check. The largest figures are on the Containers page (the
Display entry's Text tab, 60 widgets; a rail or banner switch redraws the whole page, 49), which the
in-game `[TIMING]` lines settle. The Display entry's two drag lists (the element order and the spell
list) are LibKa0s-Widgets' `ReorderPool` (LibKa0s#161, 2026-12-22): the first draw builds the pool
(the Display rail's first Layout draw, 22 frames; the spell list's first draw, about 573 KB), and a
repaint makes no row, so the Layout tab's repaint fell from about 830 KB to about 317 KB.

### Measured in game: the open timers (performance-§13)

Each surface below is bracketed by the debug console's open timer (`D:OpenTimer`, LibKa0s
DebugLogTiming 1) through `NS.OpenTimer` (`core/DebugLogSetup.lua`). With `/rm debug on`, each open or
transition writes one `[TIMING]` line: the ms, the named parts, the heap move, `(first)` on the
label's first use in the session and `(over the N ms budget)` past it. A label's first draw in the
session is judged against the 50 ms open budget, every later one against the 16 ms transition budget;
a pick and a close are always transitions. The counts are kept with logging off too, and
`/rm diagnostics` prints them in its `timing` section (count, first, last and largest ms per label).
`D:WatchLongFrames(true)` names any frame past 100 ms while logging is on, with the last timed work.

| Label | Surface | Parts |
|-------|---------|-------|
| `Preset picker` | the preset picker's open (`settings/Presets.lua` `show`) | build, preview |
| `Preset pick` | a preset pick's preview (the HUD rebuild) | preview |
| `Preset picker close` | Not now, the close mark, Escape (the preview restored) | restore |
| `Band set dialog` | New, Copy bands or Restore preset (`settings/BandSetDialogs.lua` `open`) | body |
| `Containers page` | every draw: first show, rail, tab, banner switch, structural refresh | banner and rail |
| `Band sets page` | every draw: first show, set switch, band select, band edit | none |

A pick's container apply and a write's coalesced page refresh run on the next frame, which the line
does not include; the long-frame watch names that frame if it runs long.

### Login, world entry and regen (performance-§13, §14)

- **Login.** `OnEnable` (PLAYER_LOGIN's frame) registers the settings pages and asks for one
  container apply on the next frame. The first-run prompts (the preset picker, then the skin picker)
  wait on LibKa0s-Stepper-1.0's idle queue (`Stepper.WhenIdle`, key `RangeMaster.firstRunPickers`):
  5 s after PLAYER_ENTERING_WORLD, out of combat, once a session. Offline, on a brand-new profile,
  that took OnEnable's frame from 35 frames created and 1275 KB to 17 frames and 1063 KB
  (PL-R-RangeMaster IDLE, 2026-12-20). A profile event still asks at once: it is the player's act.
- **Regen.** A first-run prompt held through combat (the preset picker, the skin picker, the skin
  notice) shows on the frame after PLAYER_REGEN_ENABLED, never in it, through a timer handle the
  stand-down cancels.
- **The HUD's own combat edge stays in the regen frame:** the visibility rules, the ticker's rate,
  a container apply combat held and an anchor write onto a unit frame combat held. They are the
  addon's response to the edge the player is waiting on, not a build ahead of a show, and the whole
  edge measures 0.02-0.05 ms offline (`combatEdge`).
- **World entry.** `OnEnterWorld` assigns a band set choice when one is owed and retries frame
  anchors: no build.
- **Login timers that walk SavedVariables:** none. The only login-time walks are `OnInitialize`'s
  InitDB, migrations and seed (1.3-1.6 ms offline), before any timer.

### Large data (performance-§14)

None. RangeMaster loads no LoadOnDemand addon and calls no ForeverDB, ForeverDB_Full, Locales or
QuestieDB function (`tests/_kit/test_foreverdb_loads.lua` is wired in `tests/run.lua`). Its own data
files (`defaults/BandSetPresets.lua`, `SpellSeeds.lua`, `Profile.lua`; 36 KB) and `RangeMasterDB` are
small. Since LibKa0s v1.138.0 (LibKa0s#153) the library's Forever data files (`ForeverDB.lua`,
`RecipesForever.lua` and the rest of `LibKa0sForever.xml`) are opt-in, and this addon declares
`LibKa0s forever: no.`, so they are neither vendored nor parsed at load (2026-12-22). With no large load there is no load line in diagnostics.

### Report verbs

No console report passes the library's `REPORT_SYNC_LINES` (100): `/rm diagnostics` writes 57 lines
offline, so the DebugLog descriptor does not opt into `stepReports`. `/rm list` prints about 130
lines, but to chat, where the report-routing ruling of 2026-11-08 keeps `/x list`; it measures 1.3 ms
offline.

### Deferred: the conditional fixes (01_AUDIT.md §5, RangeMaster item 2)

The audit's item 2 is conditional on the in-game timers, and no in-game figure exists yet:

- **Containers page partial redraw.** Only if `[TIMING] Containers page` shows a tab, rail, banner or
  structural redraw over 16 ms: redraw only the tab body on a tab switch and keep the banner and rail,
  or adopt the library's kept tabs (`O.RenderTabbedSchema` `opts.keep`, `O.ViewSwitch`). The page's
  Display tabs hold drag lists and style tiles the clear releases, so keeping them needs its own care.
  Offline every redraw is 1.0-4.7 ms, 23-60 widgets.
- **Preset pick split.** Only if `[TIMING] Preset pick` (or the long-frame watch on the frame after
  it) shows over 16 ms: move the container sync's plate half to the next frame, or diff a preset swap
  instead of clearing and rebuilding. Offline a pick is 1.2-3.3 ms.
- **Page refresh scope.** Already met: `NS.RequestPanelRefresh` coalesces to one next-frame
  `RefreshAllPanels`, which marks hidden pages dirty and draws them on their next show (Options
  minor 42), and no host wrapper re-checks `IsShown`.

The smoke rows `PERF-1` to `PERF-5` in `docs/smoke-tests.md` collect the figures that decide these.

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
