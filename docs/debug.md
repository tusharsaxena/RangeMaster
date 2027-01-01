# Debug — Ka0s Range Master

The debug surfaces beyond the library's default console: the session log and the diagnostics report.

## The debug console

`LibKa0s-DebugLog-1.0`, wired by `core/DebugLogSetup.lua`. `/rm debug` shows or hides the window and
leaves logging alone; `/rm debug on` and `/rm debug off` switch session logging through the one
`SetEnabled` seam; the Master controls **Debug console** row is the window's checkbox. Logging is
session-only (`NS.State.debug`), off at login and after every `/reload`, never saved
(debug-logging-§5), and it runs with the window closed, so a bug can be reproduced first and the log
opened after. When logging turns on, the library writes the `[Init]` line: name, version, schema
stamp and profile, plus the refused events, the stand-down holds and any missing library when there
are some.

Four kinds of line belong to the login, before logging can be on: the settings upgrade, a new
profile's first displays, the band set the character is given, and the spells asked. They wait
(`NS.DebugAtEnable`) and are written after the `[Init]` line the first time logging turns on.

What the addon logs, one gated line each:

| Tag | Written by | When |
|---|---|---|
| `[Set]` | `settings/Schema.lua` (the write seam), `core/RangeMaster.lua` | every settings write (`path = value`), and a profile copy or reset |
| `[Profile]` | `core/RangeMaster.lua` | a profile switched to, or deleted |
| `[Mode]` | `core/RangeMaster.lua` | each Test mode or Sim mode change, and each refusal; `drawing ...` only when the displays draw something the mode line did not name |
| `[Sim]` | `modules/Sim.lua` | the LibKa0s-Sim session's own lines (start, step, stop and its reason) |
| `[Combat]` | `core/RangeMaster.lua` | the combat edge |
| `[World]` | `core/RangeMaster.lua` | the world entry |
| `[Containers]` | `settings/Containers_SpellChips.lua` | an edit of the Spell chips list on the Containers page, with the class and the list it left (`1 spell chips (HUNTER) = 75, 185358`, or `= class defaults`); and a spell the page did not add, already listed or the list full. `/rm set` on the same list has its `[Set]` line instead |
| `[Containers]` | `modules/ContainerManager.lua`, `modules/Anchors_Screen.lua`, `modules/Container.lua` | a container created, moved, deleted, duplicated or copied onto by hand (a preset, its undo and Reset position say one line for all of them), an apply held for combat and its running once the fight ends, and a display switched off by its drag strip's close mark, and every display shown or put back as a fight ends or starts while unlocked |
| `[Range]` | `modules/Range.lua` | the spells each range role asks, for the class and spec: as logging turns on, and when a rebuild chose others; and a spell change that waits while the addon is switched off |
| `[Range]` | `modules/Trace.lua` | a display shows another band: the band, the bracket, the band set and what picked it (a spell in or out of range, too close, or the yards), or why it is unknown or has no unit |
| `[Visibility]` | `modules/Trace.lua` | a display is hidden, with the rule that did it, or shown again |
| `[BandSets]` | `modules/BandSetChoice.lua`, `settings/BandSetDialogs.lua` | a band set assigned to this character (its first load on a profile, or **Use for this character**), or none yet because the client has not said the spec, the one set turned into the spec's preset, an assignment moved with the spec, or why a spec change left it where it is, a container's Band set or Friendly band set picked, and each band set dialog shown, a set made, copied into or restored, or that turned down with its reason, an undo, and an error caught behind a button, menu or dialog (once per error) |
| `[BandSets]` | `settings/BandSets.lua` | what the Band sets page turns down: deleting the last set, spell IDs that are not whole numbers, Defaults while a shipped preset is viewed |
| `[BandSets]` | `modules/BandSets.lua` | each edit of a band set with no settings path: a band's edge, label, color, rule or sound (`set 2 'Yours': band 1 to = 6`), a band added or removed, a set duplicated or deleted with how many displays moved, and each of these refused. A color dragged through its picker is one line, a second after the last change |
| `[Presets]` | `modules/Presets.lua`, `settings/Presets.lua` | a preset applied, an undo (or the slot dropped by a profile change), the first-run picker held (by a fight, or while Sim mode is on), shown and marked seen |
| `[Skin]` | `core/SkinSetup.lua` | the skin picker held by a fight, shown, or queued behind another addon's |
| `[Sound]` | `modules/Sounds.lua` | a band's sound that is not installed, or that the client did not play, once per sound |
| `[Position]` | `core/RangeMaster.lua` | Reset position, with how many displays moved |
| `[Anchor]` | `modules/Anchors_Nameplate.lua` | a display on its unit's own nameplate: no plate, on it, or refused by the client, each when it changes; a container on every plate, the first refusal alone |
| `[Anchor]` | `modules/Anchors_Frame.lua`, `modules/FramePicker.lua` | a unit-frame anchor held for combat, how many ran when it ended, a frame missing (the container hidden until it appears) or found, and each frame pick started, refused, picked or canceled |
| `[Bus]` | `core/Bus.lua` | a subscription the stand-up could not restore |
| `[Events]` | `core/RangeMaster.lua` | each event the client refused, once a session |
| `[Migrate]` | `core/Database.lua` | a settings upgrade, one line for all its steps (`v3 -> v6 (3 steps)`), and a step that failed, with its error |
| `[Cmd]` | `settings/Slash.lua`, `settings/Presets.lua`, `settings/BandSetDialogs.lua`, `settings/Containers.lua` | a command this addon refused: a display, band set, unit or preset it does not know, an undo with nothing to undo, the preset picker in combat or beside Sim mode, `/rm reset` of a band set path while a shipped preset is viewed (an unknown or disabled command is the dispatcher's own line, below) |
| `[Launcher]` | `core/LauncherSetup.lua` | a launcher menu entry whose `/rm` verb has no handler |

No read of a range, no tick and no draw has a line of its own: at 20 Hz one would bury everything else,
and the perf harness (`docs/performance.md`) is how their cost is seen. The `[Range]` and
`[Visibility]` lines come once per change and at most once a second per display and kind: a change
inside that second waits, and only the last one is written when it is over. A new bracket inside one
band is no change. They are never written for the displays on single nameplates, in a preview, or for
the unlocked placeholder. A display that starts out shown, or without a unit, writes no first
`[Visibility]` line. Turning logging on, and Clear, make every display say its state again.

The library writes its own lines through the same sink: the
dispatcher's refusals (`[Cmd]`), the options combat lock (`[Cfg]`) and every stand-down and stand-up edge (`[Lifecycle]`).
The open timers' `[TIMING]` lines are the library's too (`docs/performance.md`), and a perf run's own output
goes to the console as `[Perf]` with logging off as well (`core/PerfSetup.lua`), because a run is the player's act.

## Not traced on purpose

These flows have no line, and are meant to have none (the owner, 2026-12-31;
`docs/debug-coverage/2026-12-30/03_FIX_LIST.md`, DC-20).

| Flow | Why |
|---|---|
| Each range read | Ten to twenty a second per unit. The change of band has a line, and the report counts the reads |
| The reading rate at a combat edge, and the ticker stopping with no unit | The `[Combat]` line stands right there, and the report gives the rate |
| Nameplates coming and going | Dozens in a fight. The report gives the number in use |
| A spell chip changing | Several a second while moving, and the chips are on screen |
| A sound that plays | It is heard. One that cannot play has a line |

## The diagnostics report (debug-logging-§14)

Two forms and no third: `/rm diagnostics` and `/rm debug diagnostics`; the console's orange
**Diagnostics** link runs the same report. No `diag` or `dump` alias.

- **What a run does.** It turns session logging on first when it is off (this addon does not opt
  out), then appends the report to the console, ungated, after whatever the log already holds — it
  never clears. It runs while the addon is disabled. Chat gets one line: `Diagnostic report written
  to the debug console: N lines. Use Copy to share it.`
- **What the library writes.** Both markers, carrying the brand `Ka0s Range Master`; its identity
  header (client build, locale, the debug flag, both combat reads, the running LibKa0s minors, the
  `[Init]` summary); a `pcall` per section, so a raising section costs one line; the cap and its
  `truncated` line.
- **What this addon writes** (`modules/Diagnostics.lua`), in order:

| Section | Lines |
|---|---|
| `state` | schema stamp stored and in code; profile; client key; enabled and stood down; Test mode and Sim mode |
| `lifecycle` | the latch's holds; whether a perf capture is running; whether the bus is live |
| `ticker` | whether the range ticker runs and at what interval; the watched units with their consumer counts; since login, its ticks, its forced refreshes (reads outside the cadence: an event, a retarget, a new watcher, the stand-up) and the unit reads those made. A perf capture's `range.get` calls per tick are the watched units plus these refreshes |
| `displays` | how many displays are stored, how many are on nameplates, whether they are unlocked and whether an apply is owed; then two lines for each: its unit, switch, anchor, band set and friendly band set, and what it shows now: the last range it was given, the band, shown or hidden and by which rule, a frame it waits for, or how many nameplates it is on and how many refused it |
| `band sets` | the character's class and spec, the band set it was given, the preset that came from, whether it was edited, and whether it follows the spec (`yes`, or `no` with the reason); one line for each set with its bands (yards, label, and the rule or spells that decide it); the spells each range role asks |
| `settings` | every row whose value differs from its default, as `path = value (default)`, and always `enabled`, `visibility`, `alpha`, `scale`, `locked` and `global.minimap.shown` |
| `events` | the events the addon object holds, or that it is stood down |
| `rejected` | the event names this client refused this session |
| `ui` | whether the settings panel is open; the launcher's registration and shown state; any library that did not load |
| `timing` | the open timers' kept counts this session (the library's `D.TimingSection`, performance-§13): per label (`Preset picker`, `Preset pick`, `Preset picker close`, `Band set dialog`, `Containers page`, `Band sets page`) how many, the first, the last and the largest ms, kept with logging off too; `no timed opens this session` before any |

- **What it does not read or call.** It reads state only: no event, timer, hold, stand-up or write,
  no settings panel open and no Clear. It asks the client for no range and no unit (the `ticker`
  and `displays` sections print what the ticker and the displays already hold), and reads no other addon's data.
- **Library absent.** Both forms print `/rm diagnostics is unavailable: the LibKa0s library did not
  load.` and write nothing.

To report a bug, the README's `## Reporting a bug` steps are the ones to give a player.
