# Analysis — 20261210-121945

- **Addon:** RangeMaster 0.1.0 (record schema 2, client interface 16001 — WoW Forever)
- **Record validated:** dump `addon` = `RangeMaster`, the repository this bundle sits in; dump
  `version` = `0.1.0`, matching `RangeMaster.toc:5` (`## Version: 0.1.0`); dump `schema` = 2,
  matching the vendored `libs/LibKa0s/Perf.lua:54` (`lib.SCHEMA = 2`); dump `interface` 16001 is the
  Forever half of `RangeMaster.toc:1` (`## Interface: 120105, 16001`). Both arms have frames (7138
  and 4979), so the delta was computed rather than zeroed. Every rounded figure in
  [`report.md`](report.md) reconciles with the four-decimal figure in [`dump.json`](dump.json): the
  arms (37.2280 s → 37.2s, 191.7374 → 191.7 fps, 5.2155 → 5.22, 40.7170 → 40.7, 122.2831 → 122.3,
  8.1777 → 8.18, −2.9623 → −2.96), every bucket's total and max (for example `ticker.tick` 236.1813 →
  236.18 and 0.9445 → 0.944, where the report rounds the unrounded value, which sits just under
  0.9445), and every `ms/s` (`totalMs` / 37.2280: 0.0023 → 0.002, 6.3442 → 6.344, 1.3167 → 1.317,
  0.1565 → 0.157). The 4-decimal arms give 5.2155 − 8.1777 = −2.9622 against the recorded −2.9623, a
  rounding of the unrounded figures, not a disagreement. These checks were done by the lead session
  when it split the paste, and re-checked here. Nothing failed.
- **Captured:** 2026-12-10 12:19 local (the record's `timestamp`, 1796885385, which is when the run
  finished), label `2026-12-10 12:17`
- **Who / where:** Traxex (realm blank in the record), level 48 Hunter · Desolace (no subzone) · solo
- **Delta:** −2.96 ms/frame — **backwards-signed (the suspended arm was slower): the environment
  moved, and the delta says nothing about the addon** (see The arms)
- **Previous capture:** none — this is the first

## Headline

The first in-game capture of RangeMaster, on WoW Forever, solo against Desolace mobs with one
`Target` container. The addon's bracketed Lua cost **6.35 to 7.82 ms per second of combat**, which is
0.033 to 0.041 ms of a 5.22 ms frame (0.63 to 0.78%), almost all of it the 20 Hz range ticker
(`ticker.tick`, 712 passes at 0.332 ms each). The frame-time delta is −2.96 ms/frame: the suspended
arm was the slower one, by far more than the addon's whole bucket total, so it is the environment
moving, not a speed-up. The thing to act on is inside the ticker: at least 181 ms of its 236 ms ran
outside any child bucket, and the code points at the steady-read band-rule poll, which is bracketed
only when it ends in a render.

## The arms

Both figures come from [`dump.json`](dump.json)'s `fps` block; the rounded forms are in
[`report.md`](report.md).

| Arm | Seconds | Frames | Avg fps | ms/frame |
|---|---|---|---|---|
| active (addon running) | 37.2280 | 7138 | 191.7374 | 5.2155 |
| suspended (addon inert) | 40.7170 | 4979 | 122.2831 | 8.1777 |
| **delta** (active − suspended) | −3.489 | +2159 | +69.454 | **−2.9623** |

The delta is **backwards**: the arm with the addon inert ran 2.96 ms/frame slower than the arm with
it running. That is the tell `performance-§7` names for an environment that moved between the arms,
and it is not a speed-up. Its size confirms the reading: the bucket total is 0.033 to 0.041 ms/frame
in arm A (see the next section), and the delta is about 73 to 89 times that, in the wrong direction.
Nothing the addon's Lua does can account for it. The ±0.3 ms/frame run-to-run floor
(`performance-§8`, the standards playbook `PERF_ANALYSIS.md`) was calibrated on 60–80 s arms; these
ran 37.2 s and 40.7 s, so the floor here is wider by an amount no capture has measured. That does not
change the verdict: a −2.96 the buckets cannot explain is not attributable to the addon whatever the
floor is. Arm B ran 9.4% longer than arm A (3.489 s), and the two pulls were 20 s apart; combat
gating equalizes duration, never what is on screen or how many mobs are in the fight.

## The buckets — what the addon actually cost

Every figure from [`dump.json`](dump.json)'s `buckets`; `ms/s` is `totalMs` over the **active** arm's
37.2280 s, as [`report.md`](report.md) computes it. Buckets nest — **do not sum the column**.

| Bucket | Calls | Total ms | ms/s | Max ms | Parent |
|---|---|---|---|---|---|
| `combatEdge` | 1 | 0.0849 | 0.0023 | 0.0849 | none declared — a root (`core/PerfSetup.lua:52`) |
| `ticker.tick` | 712 | 236.1813 | 6.3442 | 0.9445 | none declared — a root (`core/PerfSetup.lua:55`) |
| `range.get` | 2865 | 49.0193 | 1.3167 | 0.1669 | declares `within: ticker.tick` (`core/PerfSetup.lua:60`); `observedWithin: ticker.tick`, **`observedMixed: true`**, `observedSecond: false` — seen inside the tick **and at top level** |
| `container.render` | 38 | 5.8272 | 0.1565 | 0.3214 | declares `within: ticker.tick` (`core/PerfSetup.lua:66`); `observedWithin: ticker.tick`, **`observedMixed: true`**, `observedSecond: false` — seen inside the tick **and at top level** |
| `cursor.follow` | — | — | — | — | declared at `core/PerfSetup.lua:69`, **absent: never fired** |

**Total accounted cost: between 6.3465 and 7.8197 ms per second of combat.** The roots are
`combatEdge` and `ticker.tick` (236.2662 ms, 6.3465 ms/s), plus whatever share of `range.get` and
`container.render` ran at top level. `observedMixed` says some of each did; `observedSecond: false`
means the second parent seen was none, that is, top level (`libs/LibKa0s/Perf.lua:709-714`). The
record does not split the calls between the two parents, so the top-level share is anywhere from
nothing to all of it. The lower bound counts none of it; the upper bound counts all of both
(236.2662 + 49.0193 + 5.8272 = 291.1127 ms). Per frame that is 0.0331 to 0.0408 ms against a
5.2155 ms frame, 0.63% to 0.78%.

The ratios that survive a change of combat duration:

- **19.13 ticks per second** (712 / 37.2280). The ticker runs at 20 Hz in combat
  (`modules/Ticker.lua:36`, `RATE_COMBAT = 0.05`), and a `C_Timer` ticker fires on the first frame
  after its interval, so 19.1 is consistent with the ticker running at the combat rate for nearly the
  whole arm. That in turn means a watched unit (the target) was live almost all the time: the ticker
  stops when none is (`modules/Ticker.lua:129-131`).
- **0.3317 ms per tick**, worst tick **0.9445 ms**, 18% of one 5.22 ms frame.
- **0.0171 ms per `range.get`**: the LibRangeCheck `GetRange` call and, on Forever, the ladder walk
  when it answers nothing (`modules/Range.lua:197-204`). Cheap per call.
- **4.02 `range.get` calls per tick** (2865 / 712), but this includes the top-level calls, so it is
  not "reads per tick". A tick reads each watched unit once through a per-tick memo
  (`modules/Ticker.lua:73-84`, `modules/Range.lua:213-225`), and the post-run diagnostics list one
  container, on the target. If the target was the only watched unit, each tick made one read and the
  other ~2153 were top-level forced refreshes: `Ticker.Refresh` after a retarget or a nameplate
  arriving (`core/RangeMaster.lua:160-201`), or a redraw (`modules/Container.lua:1035-1039`). Fifty-odd
  forced refreshes a second, solo, seems unlikely, so the watch list may have held more than the
  target. The record cannot settle which, and the addon's diagnostics do not print the ticker's
  watch list (`modules/Diagnostics.lua:103-110` has no such section). See Action 2.
- **0.0534 renders per tick** (38 / 712), **0.1533 ms per render**. A render goes out only when the
  unit's bracket triple changes (`modules/Ticker.lua:52-65`) or a steady poll finds a band or chip
  answer moved (`modules/Container.lua:1093-1107`). About one render a second: the number element
  moved rarely, which fits a hunter fighting from range.
- **At least 181.33 ms of `ticker.tick` (0.2547 ms per tick, 77% of the tick) ran outside both
  children.** The children's in-tick share can be at most their full totals (54.8465 ms), so this is
  a lower bound. The code says where it goes. Each tick publishes the unit's triple; when it did not
  move, every `OnSteady` listener runs (`modules/Ticker.lua:61-62`), and the renderer's listener calls
  `inst:PollSpells()` on each instance on that unit (`modules/Container.lua:1098-1099`). With no spell
  chips (the post-run diagnostics show only number and text elements), that is `bandMoved`
  (`modules/Container.lua:826-833`): `BandSets.ForUnit` and a full `BandSets.Resolve`. The Forever
  `Hunter` set has a melee spell band, a dead-zone gap band, a ranged spell band and a beyond band
  (`defaults/BandSetPresets.lua:129-132`), so each resolve asks `Range.RoleInRange` for melee and
  ranged (`modules/BandSets.lua:272-291`) and the gap's `Range.Near` (`modules/Range.lua:521-526`),
  which can ask the duel interact distance. Those spell and interact checks are memoized within a tick
  and asked again on every tick. **None of this is bracketed when it does not end in a render**:
  `container.render` is noted only `if t0 and rendered` (`modules/Container.lua:1106`). It is the
  addon's main steady-state cost, and it has no bucket. See Action 1.

**Declared buckets that never fired.** `cursor.follow` is absent: no cursor-anchored container was
shown, so the shared `OnUpdate` in `modules/Anchors_Cursor.lua:48-56` never ran. The run did not
exercise cursor anchoring.

**Paths the run did not exercise.** From the post-run diagnostics (debug logging was turned on at
12:19:46, after the run, so these describe the state after it, not a measurement during it): one
container, `Target`, column layout, number and text elements, band set `Hunter`, visibility always.
So there were no spell chips (no chip `InSpellRange` reads), no nameplates container (no per-plate
instances, so the `NAME_PLATE_*` and many `UNIT_SPELLCAST_*` registrations had nothing to move,
`core/RangeMaster.lua:193-209`), no focus, mouseover or pet container, and no party. The diagnostics
did not name sounds. What the poll costs with chips or several watched units is not measured here.

**`combatEdge` fired once.** Both edges (`PLAYER_REGEN_DISABLED` and `_ENABLED`) call
`OnCombatChanged` (`core/RangeMaster.lua:253-275`), but the window opens and closes on a poll of
`UnitAffectingCombat` (`libs/LibKa0s/PerfSampler.lua:215-238`), not on those events, so one of the
two edges fell just outside the window. The record does not say which. The one it caught cost
0.0849 ms.

## What the capture did not hold constant

From the context block and run log in [`report.md`](report.md):

- **Arm length.** A ran 37.228 s, B 40.717 s, 9.4% longer. Both are about half the 60–80 s the floor
  was calibrated on; that is the most a Forever capture can manage here.
- **The pulls.** Nothing ties the arms to the same mob or the same number of mobs. A 20 s gap
  separates them (`Experiment A ENDED` 12:18:15, `Experiment B RECORDING` 12:18:35), with the suspend
  at 12:18:30. Arm B's frame rate fell to 122 fps from 192 with the addon inert, so something on
  screen or in the fight was heavier in arm B.
- **No `/reload` and no zone change.** One `run started` banner and no world transition in the log.
  The `where:` line is taken once, at 12:17:34, so arm B's zone is inferred from the absence of a
  transition.
- **Solo, open world, both arms.** Desolace is a quiet zone, which is what `performance-§7` asks for.
- **The suspend is clean in the log.** `addon SUSPENDED — inert` before arm B armed, and `addon
  RESUMED — events and frames restored` before the save, as `performance-§6` requires. `dump.json`
  carries one aggregate `buckets` object for the run, so "arm B contributed nothing" is the design
  (brackets record only while `P.on`, `libs/LibKa0s/PerfSampler.lua:228`, and a stood-down ticker is
  stopped, `modules/Ticker.lua:208-212`), not something this record shows.
- **Debug logging was off during the run.** The run's lines are all `[Perf]`; the diagnostics the
  lead read were taken after it.

## What moved

First capture — nothing to diff against; every figure above is a baseline reading. The store held no
earlier bundle.

## Actions

1. **Bracket the steady poll.** `onSteady` (`modules/Container.lua:1093-1107`) notes
   `container.render` only when a poll rendered, so the band-rule resolve that runs on every unmoved
   read, at least 181 ms of this capture's 236 ms of ticks, is in nobody's bucket. Either note it
   every time, or declare a bucket such as `container.poll`, `within = "ticker.tick"`, in
   `core/PerfSetup.lua` and pin in the suite that it is reached, so the next capture shows where the
   tick's time goes. **New here.**
2. **Make the 4 reads per tick explainable.** Add the ticker's watched units (and ideally a count of
   forced refreshes) to `/rm diagnostics` (`modules/Diagnostics.lua:103-110`), or record `range.get`'s
   top-level calls under a bucket of their own, so a capture can tell four watched units from a stream
   of top-level refreshes. Until then the total accounted cost is a range, not a figure. **New here.**
3. **Once Action 1 measures it, look at the per-tick cost of the band resolve.** At 19 ticks a second
   on one container, 0.25 ms of unbracketed work per tick is the largest thing this addon does. If a
   bracketed capture confirms it, consider skipping the resolve for a set with no spell band, or
   reusing the role answers across ticks while the bracket has not moved. Not recommended on this
   evidence alone. **New here.**
4. **Exercise what this run did not.** A capture with a cursor-anchored container shown (so
   `cursor.follow` fires), with spell chips, and with a nameplates container in a multi-mob pull would
   cover the paths this one left at zero. **New here.**

**Baseline for Forever (one target container, number and text, Hunter set):** 6.35 to 7.82 ms/s
accounted cost, 19.13 ticks/s, 0.3317 ms per tick, 0.0171 ms per range read, 0.1533 ms per render,
0.9445 ms worst call.
