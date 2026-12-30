# Range Master: debug coverage, fix list, 2026-12-30

20 rows, 9 of them blocking. Every row is for both clients, though DC-6 can only happen on Retail. No row is in the newest audit (`docs/audits/2026-12-30`), and no
earlier bundle exists. "On change" goes through the console's change gate, so a repeat of the same line is not written. The
example values are illustrations.

## Blocks a release

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-1 | `DEBUG:missing:modules/Container.lua:resolveBand` | F2 | `modules/Container.lua:735`, `modules/BandSets.lua:373`, `modules/Range.lua:188`, `:200` | debug-logging-§8 |
| DC-2 | `DEBUG:missing:modules/Container.lua:present` | F4 | `modules/Container.lua:809`, `modules/Visibility.lua:98` | debug-logging-§8 |
| DC-3 | `DEBUG:missing:modules/Range.lua:rebuildNow` | F3 | `modules/Range.lua:580`, `:393`, `:607` | debug-logging-§8 |
| DC-4 | `DEBUG:missing:core/Database.lua:climbLadder` | F1 | `core/Database.lua:452`, `:457`, `modules/Presets.lua:438`, `modules/BandSetChoice.lua:304` | debug-logging-§8 |
| DC-5 | `DEBUG:missing:modules/BandSets.lua:announce` | F7 | `modules/BandSets.lua:90`, `:506`, `:538`, `:583`, `:629`, `:649`, `:669`, `:695`, `settings/BandSets.lua:128` | debug-logging-§8, §10 |
| DC-6 | `DEBUG:missing:modules/BandSetChoice.lua:EnsureAssigned` | F6 | `modules/BandSetChoice.lua:292`, `:517` | debug-logging-§8 |
| DC-7 | `DEBUG:missing:modules/Anchors_Nameplate.lua:placeOn` | F5 | `modules/Anchors_Nameplate.lua:159`, `:316` | debug-logging-§8 |
| DC-8 | `DEBUG:missing:modules/Anchors_Screen.lua:disable` | F5, F9 | `modules/Anchors_Screen.lua:158`, `settings/Containers.lua:484` | debug-logging-§10 |
| DC-9 | `DEBUG:unsafe:core/RangeMaster.lua:setMode` | F1, F5 to F8, F10 | `core/RangeMaster.lua:351`, `:482`, `core/Database.lua:452`, `modules/Anchors_Frame.lua:45`, `:53`, `:58`, `:101`, `modules/BandSetChoice.lua:259`, `:284`, `:304`, `:384`, `modules/FramePicker.lua:102`, `modules/Presets.lua:267`, `:295`, `modules/Sim.lua:228`, `settings/BandSetDialogs.lua:375`, `:417`, `:517`, `:614` | debug-logging-§4 |

| Row | Before | After, with an example | Fires | Test |
|---|---|---|---|---|
| DC-1 | Nothing. A target walked through four bands, a range the client did not give, and a range library that raised an error all left the log empty. `docs/debug.md` says the range engine logs nothing per tick, and gives the flood as the reason | One line when a display changes band: `[Range] 1 'Target': RANGE at 25-30 yd (set 1, 'ranged' spell 185123 in range)`, `[Range] 1 'Target': OOR at 30-35 yd (set 1, 'ranged' spell 185123 out of range)`, `[Range] 1 'Target': unknown, the range library raised an error`, `... unknown, the client gave no range`, `... no unit` | on change per display and at most once a second per display, the last band held back being written when the second is over; never for a nameplate container's plates, a preview or the unlocked placeholder | each reason played once; 100 ticks standing still write none; 100 ticks flapping between two bands within one second write one line and then the last; a secret range prints as no range; logging off builds nothing |
| DC-2 | Nothing. A display that hid for the combat rule, and one that hid for the reaction rule, wrote no line of their own | `[Visibility] 1 'Target' hidden: only in combat`, `[Visibility] 1 'Target' hidden: no unit`, `[Visibility] 1 'Target' hidden: not hostile`, `[Visibility] 1 'Target' hidden: General visibility 'inCombat'`, `[Visibility] 1 'Target' hidden: its frame or nameplate is missing`, `[Visibility] 1 'Target' shown` | on change per display; never for single plates or a preview | each reason played once and shown again; 100 ticks hidden write none |
| DC-3 | Nothing. A spell was unlearned and learned again, the range spells were chosen again, and the log stayed empty | `[Range] spells for DEMONHUNTER spec 1480: melee 162243, ranged 185123, tier15 232893, friendly none`, and `[Range] spells wait for the addon to be switched on` when it is off | only when the chosen spells differ from the last ones; the first set of the session is held until logging starts | a rebuild with the same spells writes none; a lost spell writes one; 100 rebuilds write none |
| DC-4 | The upgrade, the first displays and the character's band set are all written at login, when logging is always off, so none of those lines can be seen | The lines wait and appear when logging is turned on: `[Migrate] v3 -> v6 (3 steps)`, `[Migrate] v4 -> v5 failed: <error>`, `[Presets] seeded a new profile with simple: 4 container(s)`, `[BandSets] first load on profile Default: band set 1 assigned (HUNTER)` | once per login that did one of them; nothing on every other login | an old store upgraded with logging off, then on: one line; a current store holds none; a step that raises names its reason |
| DC-5 | Nothing. A band added, moved, relabeled, given a rule and a sound, and removed, then the whole set deleted: no line. Only the dialogs and the rows with a settings path have one | `[BandSets] set 2 'Yours': band 1 to = 6`, `[BandSets] set 2 'Yours': band 1 rule = gap`, `[BandSets] set 2 'Yours': band 3 added`, `[BandSets] set 2 'Yours': band 1 removed`, `[BandSets] duplicated 1 -> 2`, `[BandSets] deleted 2 'Yours': 1 container(s) moved to set 1`, `[BandSets] delete 1 refused: the last set` | one per edit the player makes | each writer played once and refused once: one line each; a bulk act (a restore, an undo, a preset) still writes its one line |
| DC-6 | Nothing. While the client has not said which spec the character has, no band set is assigned, and the function returns without a word | `[BandSets] no band set assigned yet: the spec is not known`, then the line that exists today once it is: `[BandSets] first load on profile Default: band set 2 assigned (<preset>)` | on change; held until logging starts when it happens at login. Retail only in practice: WoW Forever has no class that waits for a spec | a Demon Hunter with no spec answer: one line, 100 more tries write none; the spec arrives: the assigned line |
| DC-7 | Nothing. A display that belongs on a nameplate hides when the plate is missing, forbidden or refuses the anchor. The same case on a unit frame has a line | `[Anchor] container 5: no nameplate for target; hidden until one appears`, `[Anchor] container 5: on target's nameplate`, `[Anchor] container 9: the client refused a nameplate anchor (1 so far)` | on change per container; for a container that covers all plates only the first refusal, never plates coming and going | no plate, a plate, a refusal: one line each; 100 plates in and out write none |
| DC-8 | Nothing in the log. The close mark on a display's drag strip switches the display off, and only chat says so | `[Containers] 1 enabled = false (drag strip)`. The frame picker's three writes stay behind its own `frame picked` line | one per press | a press writes one line; the settings page's switch still writes its one `[Set]` line |
| DC-9 | Values are turned to text, a frame name is looked up, a key is joined and a list of displays is built before the check that logging is on | The values are passed as they are, since the console turns them to text itself and safely. The key and the two counts are made only while logging is on. The lines do not change | as today | logging off: nothing is called on a debug call's own lines (the count of `02_COVERAGE.md` goes to 0); logging on: the same words as before |

Notes on these rows:

- **DC-1.** The band is decided in one place, which already remembers which spell answered, so the line reads what is there. A
  range or answer the client keeps secret is turned into "no answer" before it gets that far, and the line says so. A change of
  range inside one band writes nothing. The sentence in `docs/debug.md` about the range engine is narrowed with the build.
- **DC-4.** The console's queue for login lines exists for this. Only the summary lines go through it, never one per display.
- **DC-5.** A color or an edge is written when the control is released, so a drag of a slider is one line.
- **DC-9.** A person would not notice the cost. The rule has no smaller size.

## Does not block

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-10 | `DEBUG:missing:modules/ContainerManager.lua:FlushPending` | F5 | `modules/ContainerManager.lua:97`, `modules/Anchors_Frame.lua:107` | debug-logging-§8 |
| DC-11 | `DEBUG:missing:diagnostics:displays` | F2, F4, F5 | `modules/Diagnostics.lua:128` | debug-logging-§14 |
| DC-12 | `DEBUG:missing:diagnostics:bandsets` | F3, F6, F7 | `modules/Diagnostics.lua:128` | debug-logging-§14 |
| DC-13 | `DEBUG:missing:settings/Presets.lua:MaybeShowPresetPicker` | F8, F13 | `settings/Presets.lua:675`, `core/SkinSetup.lua:272` | debug-logging-§8 |
| DC-14 | `DEBUG:missing:settings/Slash.lua:runNew` | F14 | `settings/Slash.lua:178`, `:231`, `:255`, `:264`, `:272`, `:287`, `:331`, `settings/Presets.lua:94`, `settings/BandSetDialogs.lua:359` | debug-logging-§8 |
| DC-15 | `DEBUG:missing:core/RangeMaster.lua:NS.OnProfileDeleted` | F10 | `core/RangeMaster.lua:474` | debug-logging-§8 |
| DC-16 | `DEBUG:missing:settings/BandSetDialogs.lua:buttons` | F15 | `settings/BandSetDialogs.lua:274`, `settings/BandSets.lua:590`, `:826`, `:847` | debug-logging-§8 |
| DC-17 | `DEBUG:missing:modules/Sounds.lua:play` | F12 | `modules/Sounds.lua:74` | debug-logging-§8 |
| DC-18 | `DEBUG:noise:modules/ContainerManager.lua:Create` | F5, F8, F10 | `modules/ContainerManager.lua:287`, `:390`, `:407`, `core/RangeMaster.lua:403`, `modules/Presets.lua:267`, `:438` | debug-logging-§9, §10 |
| DC-19 | `DEBUG:noise:modules/Preview.lua:Preview.Refresh` | F9, F11 | `modules/Preview.lua:70`, `modules/Container.lua:1098` | debug-logging-§9, §10 |
| DC-20 | `DEBUG:missing:modules/Ticker.lua:Ticker.SetCombat` | F2, F5, F12 | `docs/debug.md:36`, `modules/Ticker.lua:235` | debug-logging-§8 |

| Row | Before | After, with an example | Fires | Test |
|---|---|---|---|---|
| DC-10 | `[Containers] apply deferred until combat ends (edge frame)`, and `[Anchor] container 6: anchoring held until combat ends`, with no word when the held work ran | `[Containers] held apply done: 7 container(s)`, `[Anchor] held anchors done: 1 container(s)` | once after a fight that held something | a hold and its flush write two lines; a fight that held nothing writes none |
| DC-11 | The report prints the settings of the one display that is selected. How many displays there are, and what they show, is not in it | A `displays` section, two lines per display: `1 'Target' unit=target enabled=true anchor=screen set=1 friendly=none`, `  now: known 25-30 yd, band 3 RANGE, shown=true`, with the hide reason, a missing frame, held work, and the number of plates in use. It prints what the displays already hold and asks the client for nothing | in the report only; about 9 more lines with four displays, of the 1200 allowed | four displays, one hidden, one on a missing frame, one on nameplates; stood down; it makes no range read |
| DC-12 | The report names the selected band set and nothing else: not the class, the spec, the set this character was given, nor the spells asked | A `band sets` section: `class DEMONHUNTER spec 1480; assigned set 1 'Demon Hunter' (from DEMONHUNTER, edited=false)`, one line per set with its bands (`1 'Demon Hunter': 0-5 MELEE melee, 5-15 BLADE tier15, 15-30 RANGE ranged, 30+ OOR beyond`), and `spells: melee 162243, ranged 185123, tier15 232893` | in the report only; about 5 more lines with one set | a Demon Hunter with the class set and with the spec unknown; stood down |
| DC-13 | Nothing while a first-run window waits for combat or for a simulation to end; the skin picker writes nothing when it shows either | `[Presets] first-run picker held: in combat`, `[Presets] first-run picker held: Sim mode is on`, `[Skin] picker held: in combat`, `[Skin] picker shown (first run)`, `[Skin] picker queued behind another addon's` | per event, a few on a new profile | each hold and its showing: one line each; a second try while held writes none |
| DC-14 | Chat only. `/rm new banana`, `/rm delete nothing` and `/rm preset nonsense` wrote no line; a command the addon does not know does | `[Cmd] refused new: banana`, `[Cmd] refused delete: no display 'nothing'`, `[Cmd] refused preset: nonsense`, `[Cmd] refused preset undo: nothing to undo` | one per refused command | each refusal: one line; an accepted command writes none of these |
| DC-15 | Nothing. Deleting a profile also drops every character's band set picks for it | `[Profile] deleted Alt` | one per deletion | a deletion writes one line |
| DC-16 | An error behind a band set button, menu or dialog is caught and printed in chat, and not in the log | Chat stays, and the log gains `[BandSets] button failed: <error>` | once per distinct error | a button that raises: one line, the same error again: none |
| DC-17 | Nothing when a band's sound is not installed or the client will not play it | `[Sound] 'Alarm' not found: container 1 stays silent`, `[Sound] 'Alarm' not played by the client (channel SFX)` | once per sound | a sound that is not there and one the client refuses: one line each; 100 band changes write none more |
| DC-18 | One act writes a line for each display and then its own. Applying Expert wrote 16 lines, Reset position 8, a new profile 5 | One line for the act: `[Presets] applied expert: 8 container(s) replaced by 6`, `[Position] reset 7 display position(s)`, `[Presets] seeded a new profile with simple: 4 container(s)`. A display made, moved or deleted by hand keeps its line | takes 29 of the 160 lines of the measured session | each act: one line; the same acts by hand keep theirs |
| DC-19 | Two lines for one act: `[Mode] test on (/rm test)` with `[Mode] drawing test`, and `[Set] locked = false` with `[Containers] unlocked: every container shows` | The first of each pair alone. `drawing` is written only when it is not what the mode line said, and `unlocked` only when combat caused it | takes about 20 of the 160 lines of the measured session | a mode switched on and off: two lines, not four; unlock then combat: the combat lines are still there |
| DC-20 | These flows have no line, and `docs/debug.md` gives a reason for the range engine only, without an owner's ruling | The five flows below stand in `docs/debug.md` under `## Not traced on purpose`, with their reasons and the date | never | none; words only |

### Better left untraced (DC-20)

| Flow | Why |
|---|---|
| Each range read | Ten to twenty a second per unit. The change of band has a line (DC-1), and the report counts the reads. |
| The reading rate at a combat edge, and the ticker stopping with no unit | The combat line stands right there, and the report gives the rate. |
| Nameplates coming and going | Dozens in a fight. The report gives the number in use (DC-11). |
| A spell chip changing | Several a second while moving. The chips are on screen. |
| A sound that plays | It is heard. One that cannot play has a line (DC-17). |

## What the fixes would add

In the measured session DC-1 to DC-8, DC-10 and DC-13 to DC-17 would add about 40 lines, by count of the steps that end in
nothing today. DC-18 and DC-19 take about 49 away. The steady state stays at 0. The report grows by about 14 lines.

## For LibKa0s

- **L-1** `DEBUG:unsafe:LibKa0s/Schema.lua:ResetCounted` (`libs/LibKa0s/Schema.lua:739`, debug-logging-§4): a profile reset
  compares every setting with its default to count the rows for one log line, with logging off too. It runs once per reset. Low
  severity, and it does not block this addon.

## Side findings

- `docs/debug.md` lists the `[Migrate]` lines without saying that they cannot be seen, since logging is off at login. DC-4
  makes the table true again.
