# Smoke tests — Ka0s Range Master

The in-client checks the headless suite cannot make. Run them from a clean `/reload`, with debug
logging off unless a check says to turn it on. Record each check on its `Result:` line (date, client,
pass or the failure seen). IDs are `<THEME>-<n>`; a new check takes the next free number in its theme,
and a retired number is never reused. Run every theme on **both clients**, Retail and WoW Forever,
unless a check names one. The anchors are run as a matrix, one result per mode and client
([Anchors](#anchors)).

## Index

| ID range | Theme | What it covers |
|---|---|---|
| INSTALL-1..10 | Install | load, reload, the first-run prompts, an upgrade keeping stored looks, the one move onto the skin, the first-run default preset (retired), the starter seed and the picker over it, the first-run prompts waiting for idle after login |
| SLASH-1..8 | Slash | help, the schema CLI, disabled refusals, the container, band-set, pick and preset verbs |
| PANEL-1..8 | Panel | the landing page, General's five tabs, Defaults, tooltips, Defaults keeping the skin picker closed, window titles and kept tab bodies on LibKa0s v1.138.0, what each window title says, the Window tab's order |
| PROFILE-1..3 (4 retired) | Profiles | the Profiles page, `/rm profile`, a profile's own containers |
| STATE-1..3 | State | enable and disable, the latch, the launcher menu |
| MODES-1..19 | Modes | Test mode and Sim mode: start, refuse in combat, end on combat, placeholders, the sweep, the step panel on every start, the idle panel closable, a sim refused while Test mode is on, in a group and in an instance, the Sim mode box following the idle panel, the sweep's 5–8 band, the sweep ending on unknown, no real name in either mode, a chip that never lights live staying dark in both, the marker leaving with the display as it fades out, the sweep's pace, its sounds at that pace |
| COMBAT-1..2 | Combat | the settings panel under combat lockdown, a confirmation accepted after combat started |
| DIAG-1..14 | Diagnostics | the console, the report, the perf verb, the copy window's close-only title bar, a feature verb under a capture, the ticker section, the console's fold to its title bar, the lines a display writes when its band or its shown state changes, the login's lines waiting for logging, one line for each edit and bulk act, the anchors' lines, the report's displays and band sets, refusals and held windows, the spell list edited on the page and what a page turns down |
| PERF-1..7 | Frame budgets | the `[TIMING]` lines of the preset picker, a pick and its close, the band set dialog, the Containers and Band sets pages, the diagnostics timing section, the long-frame watch |
| DEGRADED-1 | Degraded | the library-absent install |
| LOC-1 | Non-English client | a deDE or frFR client |
| RANGE-1..25 | Range engine | brackets, unknown, the Forever ladder, the ticker's rate and stop, the seed spells; the anchor probes: reported ranges under talents, rank IDs, the talent event, overrides, Auto Shot unarmed; the seed-validation ladder changes; where each spec's range ends |
| DRAW-1..14 | Containers drawn | brackets drawn, unknown gray, elements and order, the skin face, disable, the Bar dot's border and gloss, Fixed colors, outline and shadow, the border and the spell chips following the skin, Class mode in test mode, High Contrast's HUD shadow, the spell icons cropped 0.08, the gap between them |
| CONT-1..23, CONT-25..26 (24 retired) | Containers page | New container (no band preview), the rail, Position, Duplicate / Delete / Copy settings from, Defaults, Color from, the Dot tab and its Style tiles, Border opacity, the caption's positions, the caption's styling, one line, the skin companion rows, the Style tiles' Scope, the frame picker's label, the Frame name row, the element tick's tooltip, the spell list: edit, per class and back to the defaults, unknown spells, its cap, edited in Test mode; both drag lists on the pooled list, the Spell list's icons cropped 0.08; the rows under an off switch, what the tooltips say |
| BANDS-1..44, BANDS-46..49 (45 retired) | Band sets page | the picker, the Bands editor (no band ribbon), shared sets, the friendly override, the unknown label; spell bands: the rule controls, the read-out, the owner's Hawk Eye case, the dead zone, the v1 -> v2 conversion, the band rail; every class's own set per client, the tier roles, an old profile kept; the band set manager: Delete in the header, Add and Remove band side by side, every class preset listed, New from a preset, modified and Restore, Copy bands from, a preset read-only, Undo; the band set per character: two characters on one profile, a character's class default and "(default)", the upgrade, a deleted set, the friendly pick; the assignment: a new profile's one set, the second character assigned and shown, swaps and a /reload, Use for this character, a deleted assigned set, the Ka0s preset, an existing profile kept, a Devourer, a profile copy and reset, Use for this character on an old profile; round 5: the picker's group rows, your class sets in class colors, the general presets' own colors, only the class's set made for you; the header's acts by their full names; a shipped set that follows the spec |
| PRESET-1..9 | Presets | the first-run picker, Apply on an empty profile, Apply over containers with Undo, what each of the six shows, the dropdown's selected row, no note flush on its control, the picker under a running sweep, over Test mode and over the skin picker; the cards' lines and Undo with no heading |
| ANCHOR-1..19 | Anchors | every mode on both clients: screen, unit frames (Blizzard, EllesmereUI, custom, missing), own nameplate, all nameplates, cursor, the picker, all nameplates except target, the drag strip's marks, the cast bar part, Frame strata and Frame level on a plate, the preview nameplate, the drag strip's right-click; the library-placed drag strip, its flip at the screen's top, the TestStrip docked beyond it; ElvUI and Shadowed Unit Frames unit frames, and Test and Sim mode on them |
| VIS-1..3 | Visibility | combat and reaction rules, out-of-combat opacity, the master rows |
| SOUND-1..3 | Sounds | the debounced band sound, none on nameplates, its delay and interval |
| FADE-1..13 | Fade | the General > Window tab; a container, the preset picker, the band set dialog and the library's windows fading in and out, reversed by a second press, at once at 0 s and with the fade off; the per-plate instances left out; combat ending a fade-out; a sweep and the unlock reversed mid-fade; Tool window scale, a composed row's default sentence and the windows the scale's tooltip names |

## Before you start

Install the addon folder as `Interface\AddOns\RangeMaster`. Use a character with at least one ranged
spell, and stand near a training dummy. Keep the chat frame visible; every line the addon prints
starts with a cyan `[RM]`. Most checks need a container: apply a preset (General → Presets, or
`/rm preset simple`) or make one with **New container** on the Containers page or `/rm new`.

## Install

- **INSTALL-1. Loads on both clients.** Log in on Retail, then on WoW Forever, with only Range Master
  enabled → it appears in the AddOns list with its crosshair icon; no Lua error. Result: PASS (owner, 2026-11-24, both clients)
- **INSTALL-2. First-run prompts, one at a time.** On a new profile, log in → the preset picker
  window shows first (**Choose a preset**: dropdown, Apply / Not now); the skin picker does not show
  beside it.
  Press **Not now** → the skin picker shows with its eye lit, and Test mode is on while it is up;
  closing it turns Test mode back off. Neither shows again on the next `/reload`. Result: PASS (owner, 2026-11-24, both clients)
- **INSTALL-3. Reload is quiet.** `/reload` → no chat line from the addon, no error. Result: PASS (owner, 2026-11-24, both clients)
- **INSTALL-4. An upgrade keeps the look.** With containers made on a build before the frame
  defaults (schema v0: no Border opacity, no dot style), and a second profile holding some too,
  install this build and log in → every stored container looks as it did: a full-opacity border, no
  background where it had none, the plain dot at the size it had (the art fills its box as the old
  dot did); Frame → Border reads Border opacity 100% and Dot →
  Style has Plain picked. Switch to the other profile → the same. A container made now takes the
  new look (25% border, background, matte). Result: PASS (owner, 2026-11-24, both clients)
- **INSTALL-5. An upgrade moves the untouched looks onto the skin, once.** On a build before LibKa0s
  v1.108.0, keep two containers: one as it was made, the other with its Number's Font flags on Thick
  outline, its caption on (Color from Fixed) with a red swatch and its Font shadow ticked. Install this
  build, log in, pick WoW Default (General → Skin) → the first container's caption takes the skin's
  label gold, its border the skin's tooltip edge, its text the skin's outline; the second keeps its
  thick outline, red caption and shadow, and its Display rows read Use the skin's color and Use the
  skin's shadow unticked. Untick Use the skin's color on the first container's caption, `/reload` →
  it stays unticked (the move ran once). A second profile moves the same way the first time it is
  loaded. Result:
- **INSTALL-6. Closing the first-run picker keeps Simple (PF-PR-RM; Ka0sAddonsCommonTasks
  `docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`).** On Retail, then on WoW Forever, make a new profile
  (or log in a fresh character) → the preset picker shows. Press its close mark (or Escape) without
  pressing Apply → the window closes, chat says `Simple preset applied: 4 range display(s)`, and
  Target, Focus, Pet and Mouseover show their dots once those units exist; the skin picker opens next.
  Repeat on another new profile pressing **Not now** → nothing is applied. **Fail:** an empty screen
  after the close mark or Escape, a preset written on a profile that already had containers, or Not
  now applying one. Result: retired, never run: superseded by INSTALL-7 and INSTALL-8 (RM-SEED-01,
  2026-12-10), where a new profile is seeded with Simple before the picker shows, so Not now keeps it
  too and the close mark no longer applies anything.
- **INSTALL-7. A new profile starts on Simple (RM-SEED-01; spec
  `docs/superpowers/specs/2026-12-10-seed-simple-design.md`; the owner, 2026-12-10).** On Retail, then
  on WoW Forever, make a new profile (Profiles → New) → Target, Focus, Pet and Mouseover each show a
  dot (in Test mode under the picker) before anything is picked, and the **Choose a preset** window
  shows once. Press **Not now** → the four stay. Make another new profile and close the window with
  its close mark, then a third with Escape → the four stay each time, and no `preset applied` line is
  printed. `/reload` on each → the picker does not show again and the four are still there. Delete all
  four on one profile, `/reload` → it stays empty. Profiles → Reset profile → the four come back and
  the picker shows again. Copy that emptied profile into a new one → the copy stays empty. **Fail:** a
  new profile with no displays, a second seed after the player emptied a profile, or a seed written
  over a copy. Result:
- **INSTALL-8. Apply over the untouched seed asks nothing (RM-SEED-01).** On a new profile, in the
  first-run window, pick **Advanced** and press **Apply** → it applies at once with no "Apply the
  Advanced preset? It replaces this profile's 4 range display(s)" confirm; **Undo last preset**
  (General → Presets) brings back the four dots. On another new profile, close the window, change one
  seeded display (for example tick Show band label on Target), then `/rm preset`, pick Advanced and
  Apply → the confirm shows, naming 4. **Fail:** a confirm over the untouched seed, or none over an
  edited one. Result:
- **INSTALL-9. The seed uses each character's band set (RM-SEED-01).** On a shared profile, make it new
  on a hunter → the four seeded displays read the Hunter band set (Containers → General, Band set
  `(default)` names it). Log a paladin onto the same profile → no second set of displays is added, and
  the same four read the Paladin set. **Fail:** a second seed, or a seeded display reading another
  class's set. Result:
- **INSTALL-10. The first-run prompts wait for idle after login (PL-R-RangeMaster; Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`; performance-§13).** On a
  character whose profile has never shown the preset picker (a fresh install: move
  `WTF\Account\<account>\SavedVariables\RangeMaster.lua` aside first), log in → the world draws and
  the seeded displays show with no picker; about 5 s after the loading screen, out of combat, the
  preset picker opens, and the skin picker after its close as INSTALL-2 says. Repeat, and pull a
  training dummy within those 5 s → nothing opens while in combat; the picker opens a moment after
  combat ends, not in the same instant. Switch profile to a new one (Profiles page) → its picker
  opens at once (the player's own act). Retail and WoW Forever. **Fail:** the picker during the
  loading screen or the first second in the world, a picker in combat, two pickers, or no picker at
  all. Result: owner reported pass (2026-12-25)

## Slash

- **SLASH-1. Help.** `/rm help` → the version line and every verb, `/rangemaster` named as an alias.
  Result: PASS (owner, 2026-11-24, both clients)
- **SLASH-2. The schema CLI.** `/rm list` → `Available settings`, `[general]`, then `path = value` rows;
  `/rm set scale 1.5` echoes `scale = 1.50x`; `/rm reset scale` returns it. Result: PASS (owner, 2026-11-24, both clients)
- **SLASH-3. Disabled refusals.** `/rm disable`, then `/rm test` → one line, `Ka0s Range Master is
  disabled — enable it with /rm enable`; `/rm list` still answers; `/rm enable` restores. Result: PASS (owner, 2026-11-24, both clients)
- **SLASH-4. Bare `/rm`.** `/rm` → the settings panel opens, enabled or disabled. Result: PASS (owner, 2026-11-24, both clients)
- **SLASH-5. Container verbs.** `/rm new focus` → a Focus container is made and selected;
  `/rm containers` lists `1. Focus (focus, screen)` with a `*` on the selected one; `/rm new boss1` →
  the usage line, nothing made; `/rm select 1` and `/rm select focus` both select it; `/rm delete 1`
  asks first (the same popup as the panel's Delete) and, on Yes, deletes it and selects its neighbor. Result: PASS (owner, 2026-11-24, both clients)
- **SLASH-6. `container.` paths.** With a container selected, `/rm set container.unit pet` → the
  Containers page (if open) shows Pet, and the container tracks the pet; `/rm get container.unit`
  reads `pet`. Delete every container, then `/rm set container.unit focus` → refused with a line
  naming `/rm new`. Result: PASS (owner, 2026-11-24, both clients)
- **SLASH-7. Band-set verbs.** `/rm bands` → the band sets, the selected one marked, then the
  selected set's ribbon; `/rm bands 2` selects the second; `/rm set bandSet.unknown.label ??` changes
  its unknown label; `/rm bands nosuchset` → `No band set 'nosuchset'`. Result: PASS (owner, 2026-11-24, both clients)
- **SLASH-8. Preset, pick and position verbs.** `/rm preset` opens the preset picker. On a profile
  with no containers, `/rm unlock` prints a line pointing at `/rm preset`.
  `/rm preset simple` on a profile with containers →
  the same confirm as the Presets tab; `/rm preset undo` puts them back; `/rm preset nope` → the usage
  line. `/rm pick` starts the frame picker for the selected container (ANCHOR-8). `/rm resetposition`
  → every free-on-screen container moves back near the center and the line says how many. Result: PASS (owner, 2026-11-24, both clients)

## Panel

- **PANEL-1. Landing page.** Settings → AddOns → Ka0s Range Master → the logo, the Notes line and the
  slash command list; reopening does not stack a second copy. The sidebar lists General, Containers,
  Band sets and Profiles under it, in that order. Result: PASS (owner, 2026-11-24, both clients)
- **PANEL-2. General's tabs.** General → **Master controls** is the first tab, **Simulator** the second,
  **Window** the third, **Presets** the fourth and **Skin** the fifth (the last); Master controls' rows read Enable Range
  Master, General visibility, Master scale, Master opacity, Lock frame, Debug console, Minimap button,
  Test mode, Sim mode, then Reset position and Reset all settings. Result: pass (owner-marked 2026-12-16)
- **PANEL-3. Defaults.** Hover the header **Defaults** → its tooltip says it restores every Master
  controls, Simulator, Window and Skin setting on this profile and keeps the minimap button, the containers, the
  band sets and the other profiles (not the Reset all settings wording). Change Master scale, set
  Fade-in duration (s) to 0.5, untick Minimap button, press **Defaults** → scale is back to 1.00x, the
  fade-in back to 0.2 and the minimap button stays hidden. Result: pass (owner-marked 2026-12-16)
- **PANEL-4. Tooltips.** Hover a row, a tab and the Defaults button near each screen edge → each
  tooltip sits beside the panel (rows) or above its control (chrome), never on the cursor. Result: PASS (owner, 2026-11-24, both clients)
- **PANEL-5. Defaults keeps the skin picker closed (LibKa0s#135, RangeMaster S-1).** On a profile whose
  first-run skin picker you have closed, open General, change **Font outline** on the Skin tab and
  press the header **Defaults** → Font outline is back to its default; `/reload` → the skin picker does
  not open. **Fail:** the Choose a skin window opening after the reload. Result: pass (owner-marked 2026-12-16)
- **PANEL-6. Window titles and kept tab bodies (IR-R-RangeMaster, LibKa0s v1.138.0: #140, #160).**
  Open the preset picker (`/rm preset`), a band set dialog (Band sets → New band set…), `/rm debug` and the sim
  step panel (`/rm sim panel`) → each title is centered while it fits and never runs under the marks at
  its right; drag a window narrower where it allows → a title that no longer fits slides left and ends
  in an ellipsis. In General, visit Master controls, Simulator, Window, Presets and Skin, then go back to each →
  each tab shows its rows at once, as you left them; change the profile (Profiles) or the skin and go
  back → the tab shows the new values. **Fail:** a title clipped under a mark or off-center while it
  fits, a tab drawn blank or stale after a profile or skin change. Result: owner reported pass (2026-12-25)

- **PANEL-7. What each window title says (RM-30; standalone-windows, *Title text*).** Open each window
  and read its title bar: the debug console (`/rm debug`) → `Range Master — Debug`; the performance
  panel (`/rm perf`) → `Range Master — Perf Run`; the sim step panel (`/rm sim panel`) →
  `Range Master - SIM`; the preset picker (`/rm preset`) → `Choose a preset`; the band set dialogs
  (Band sets) → `New band set`, `Copy bands from` and `Restore <name> preset`. **Fail:** `Ka0s` in any
  title bar (the preset picker's line under its title is not one, and does read Ka0s Range Master).
  Result: pass (the owner's word, 2027-01-01)
- **PANEL-8. General > Window, top to bottom (settings review 2026-12-30, D-5).** General → **Window** →
  the tab reads, left to right and down: **Fade windows and displays**, **Fade-in duration (s)**,
  **Fade-out duration (s)**, **Tool window scale**. `/rm list` prints the four in the same order.
  **Fail:** the scale first, or the fade switch last. Result: pass (the owner's word, 2027-01-01)

## Profiles

- **PROFILE-1. Switch.** Create a profile on the Profiles page, untick Enable Range Master there, switch
  back to Default → the addon is enabled again (the latch follows the profile). Result: PASS (owner, 2026-11-24, both clients)
- **PROFILE-2. `/rm profile`.** `/rm profile` lists profiles; `/rm profile Default` switches; an
  unknown name is refused with the list and nothing is created. Result: PASS (owner, 2026-11-24, both clients)
- **PROFILE-3. Containers are per profile.** Apply Simple on Default, create and switch to a new
  profile → no container shows and the preset welcome popup is offered; switch back → the four
  Simple containers return, and **Undo last preset** prints `No preset to undo.` (the switch dropped
  the slot). Result: PASS (owner, 2026-11-24, both clients)

## State

- **STATE-1. Disable stands down.** Turn debug logging on (`/rm debug on`), `/rm disable` → a
  `[Lifecycle] stood down` line in the console, and every container disappears; `/rm diagnostics`
  shows `stood down` in its events section. Result: PASS (owner, 2026-11-24, both clients)
- **STATE-2. Launcher left-click.** Click the minimap button → the settings open, enabled or disabled.
  Result: PASS (owner, 2026-11-24, both clients)
- **STATE-3. Launcher menu.** Right-click → the menu reads Enabled, Locked, Test mode, Sim mode and
  Open skin selector; while disabled every entry but Enabled is grayed, and Enabled turns the addon
  back on. Result: PASS (owner, 2026-11-24, both clients)

## Modes

- **MODES-1. Test mode.** With debug logging on, tick **Test mode** → a `[Mode] test on (settings)`
  line in the console and every container shows `20–25`; `/rm test` turns it off. Result: PASS (owner, 2026-11-24, both clients)
- **MODES-2. Sim mode.** `/rm sim` → Sim mode on; the launcher menu shows it checked; `/rm sim off`
  ends it. Result: PASS (owner, 2026-11-24, both clients)
- **MODES-3. Refused in combat.** Enter combat (attack a training dummy), then `/rm test` → one gray
  line `Cannot start a preview mode during combat.`; nothing turns on. Result: PASS (owner, 2026-11-24, both clients)
- **MODES-4. Combat ends both.** Start Test mode and enter combat → it turns off at the pull (its box
  unticks on an open panel) and the displays read the live range again. Leave combat, start Sim mode
  and enter combat → the sweep stops at the pull, its box unticks and the live range is back. The two
  cannot both be on (MODES-7, MODES-10), so each is checked on its own. Result: pass (owner-marked 2026-12-10)
- **MODES-5. Placeholders everywhere.** With no target, apply the Expert preset and tick **Test
  mode** → every container shows `20–25` with an amber `TEST` strip on its top edge: the four free
  on screen, the own-plate one and the all-nameplates one (no plate on screen) at their screen points,
  the in-combat ones out of combat. Untick → each goes back to what its rules say. Result: PASS (owner, 2026-11-24, both clients)
- **MODES-6. The sweep.** `/rm sim` → the `Range Master - SIM` step panel opens and every container
  walks `0–1` out to `50+` and back over about 20 s (at the default step delay), each band's color in turn, with a cyan `SIM`
  strip; the Expert preset's target plays its out-of-range chime once on the way out. At the end
  the panel closes and Sim mode unticks. `/rm sim status`, `/rm sim pause`, `/rm sim resume` and
  `/rm sim stop` answer in chat. Result: PASS (owner, 2026-11-24, both clients)
- **MODES-7. One at a time.** With Sim mode running, `/rm test` → one gray line `Cannot start Test
  mode while Sim mode runs.` Result: PASS (owner, 2026-11-24, both clients)
- **MODES-8. Every start shows the step panel (FB2-RM-01, LibKa0s v1.113.0, Sim minor 5;
  preview-mode, standard v2.120.0).** Start the sweep each of these ways, letting it end (or
  `/rm sim stop`) between them: `/rm sim`, `/rm sim on`, `/rm sim start sweep`, the Master controls
  **Sim mode** box, the launcher's right-click **Sim mode** entry, and `/rm sim panel` then the
  panel's own **Start** row → every time the `Range Master - SIM` step panel opens with the sweep
  running, and it carries no close mark (Escape leaves it up). Mid-run, `/rm sim restart` → the
  panel is still up and the sweep starts over. **Fail:** a sweep running with no step panel, or a
  close mark on it while it runs. Result: owner reported pass (2026-12-25)
- **MODES-9. The step panel is pinned only while a session runs (LibKa0s v1.130.0, Sim minor 8's
  `panel.close = "session"`; until v1.129.0 it was pinned idle too).** Let a sweep end, then
  `/rm sim panel` → the idle `Range Master - SIM` step panel opens with its close mark; Escape closes
  it, and the Master controls **Sim mode** box unticks. `/rm sim panel` again, then click the close
  mark → it closes too. `/rm sim panel`, then its own **Start** → the sweep runs and the close mark is
  gone; Escape leaves the panel up until `/rm sim stop`. **Fail:** no close mark on the idle panel,
  Escape leaving the idle panel up, or a close mark (or an Escape close) while the sweep runs. Result: pass (owner-marked 2026-12-10)
- **MODES-10. A sim is refused while Test mode is on (test-sim re-look 2026-12-09, TS-1;
  preview-mode, *The in-game simulator*).** Tick **Test mode**, then try each start in turn: `/rm sim`,
  the Master controls **Sim mode** box, the launcher's right-click **Sim mode** entry, and
  `/rm sim start sweep` → each prints one gray line `Cannot start Sim mode while Test mode is on.`,
  no step panel opens, the **Sim mode** box stays unticked, and every display keeps `20–25` with its
  amber `TEST` strip. Untick **Test mode** and `/rm sim` → the sweep starts. **Fail:** a sweep running
  over Test mode, or a refusal with no line. Result: pass (owner-marked 2026-12-10)
- **MODES-11. A sim is refused in a group and in an instance (test-sim re-look 2026-12-09, TS-2;
  preview-mode, *The in-game simulator*).** In a party (invite anyone), `/rm sim`, the **Sim mode**
  box and `/rm sim start sweep` → each prints one gray line `Cannot start Sim mode in a group.` and
  nothing starts; `/rm test` still turns Test mode on. Leave the party, step inside a dungeon entrance
  alone, and `/rm sim` → one gray line `Cannot start Sim mode in an instance.` Back in the open world,
  solo, `/rm sim` starts the sweep. **Fail:** a sweep running in a group or an instance, or Test mode
  refused there. Result: pass (owner-marked 2026-12-10)
- **MODES-12. The Sim mode box follows the idle panel (test-sim re-look 2026-12-09, TS-3;
  options-ui-§15, *Sim mode belongs here*).** Open the settings on General → Master controls, then
  `/rm sim panel` → the idle `Range Master - SIM` step panel opens, no sweep runs, and the **Sim mode**
  box ticks at once; the launcher's right-click menu shows **Sim mode** checked. Untick the box → the
  panel closes and nothing starts. Tick it with nothing shown → the sweep starts with its panel; untick
  → the sweep stops and the panel closes. **Fail:** the box unticked while the idle panel shows, or
  unticking it leaving the panel up. Result: pass (owner-marked 2026-12-10)
- **MODES-13. The sweep shows the 5–8 band (test-sim re-look 2026-12-09, TS-4).** On WoW Forever, as a
  Hunter on the Hunter preset, `/rm sim` → the step panel lists `Target at 7 yd` after 5 yd on the way
  out and again before 5 yd on the way back, and at both the target display draws DEAD in its color.
  On either client, as a Warrior on its class set, `/rm sim` → CLOSE is drawn at the 7 yd steps.
  **Fail:** the display jumping from the melee band straight to the next band past 8 yd. Result: pass (owner-marked 2026-12-10)
- **MODES-14. The sweep ends on unknown (test-sim re-look 2026-12-09, TS-5).** Apply Expert and
  `/rm sim`, letting it run → after the walk back to `0–1`, the step panel shows `Range unknown` and
  every container draws its set's gray `?` (or the unknown label and color set under **Unknown
  range** on Band sets → General), every spell chip dims to its no-answer look, and no chime plays;
  one step later the sweep ends and the live range returns. **Fail:** a band color or a lit chip on
  the unknown step, or a sound on it. Result: pass (owner-marked 2026-12-10)
- **MODES-15. No real name in Test or Sim mode (LibKa0s#138).** Apply Expert, then tick **Test mode**,
  unlock and relock, untick it, and run `/rm sim` to its end → no display, strip, tooltip, step panel
  or chat line shows your character's name or realm (the displays show ranges and band labels, the
  nameplate stand-in `Nameplate (Target)`). **Fail:** your name or realm anywhere on screen. Result: pass (owner-marked 2026-12-16)
- **MODES-16. A chip that never lights live stays dark in Test and Sim mode (test-sim re-look
  2026-12-14, TS-1).** On a Mage, a container with Show spell chips on and no target, `/rm set
  container.elements.spells.list 999999,116` (WoW Forever: `999999,133`), then add a spell of another
  class by ID on the Spell list (for example 585, Smite). Tick **Test mode** → the question-mark chip
  and the other class's chip draw the unknown color, and the known spell draws in range. Untick it and
  `/rm sim` → the known chip lights and dims with the distance, and the other two stay the unknown
  color through the whole sweep. **Fail:** the question mark or the other class's chip drawn in or
  out of range in either mode. Result: pass (owner-marked 2026-12-16)
- **MODES-17. The marker leaves with the display (test-sim re-look 2026-12-16, TS-1).** Set both fade
  durations (General → Window) to 1.0. With no target, tick **Test mode**, then untick it → each
  container fades out still wearing the amber strip, and the display and its strip go together.
  `/rm sim`, let it walk a few steps, then stop it → the same with the cyan strip. Tick **Test mode**,
  untick it and select a target while the displays fade → the target's display climbs back with no
  strip. With an **All nameplates** container enabled (TS-2), untick **Test mode**, and also `/rm
  unlock` then `/rm lock` → its stand-in fades out with the other containers instead of vanishing at
  once. Put the durations back. **Fail:** a display fading out bare, a strip left on a live display,
  or the stand-in vanishing at once or popping back. Result: pass (owner-marked 2026-12-17)
- **MODES-18. The simulation's pace (settings review 2026-12-30, D-3).** General → **Simulator**, the
  tab after Master controls → **Simulation step delay (seconds)** reads 1. `/rm sim` → a step a second.
  While it runs, set the slider to 0.2 → the sweep runs fast from the next step; to 5 → it waits five
  seconds between steps. The header **Defaults** puts it back to 1. **Fail:** a change that waits for
  the next sweep, or the row on another tab. Result: pass (the owner's word, 2027-01-01)
- **MODES-19. A sweep's sounds at its pace (test-sim re-look 2026-12-31, TS-1).** Give all five bands of a
  Melee / Ranged set a sound and put a Target container on it, with **Play band sounds** ticked, Sound
  delay 0.2 and Sound interval 1. General → **Simulator** → **Simulation step delay (seconds)** to 2,
  `/rm sim` → eight sounds, one at each band entered after the first, none on `Range unknown`. Back to
  1 → count them again and write the number down: a step and the interval are both one second here.
  At 0.2 → fewer than eight, never two within a second. At 0.2 with Sound delay and Sound interval both
  0 → eight again, fast. **Fail:** fewer than eight at a step delay of 2, a sound on `Range unknown`, or
  a count that ignores the two sound sliders. Result: pass (the owner's word, 2027-01-01)

## Combat

- **COMBAT-1. Panel lock.** Enter combat, open the settings from the AddOns sidebar → the page is
  covered with one gray notice, the window stays open, and it draws when combat ends. `/rm config` in
  combat is refused with a gray line. Result: PASS (owner, 2026-11-24, both clients)
- **COMBAT-2. A confirmation's Yes in combat (LibKa0s v1.130.0, `O.RefuseInCombat`; options-ui-§2).**
  Out of combat, open each of these and leave it up: Containers → General → **Delete container…**,
  Band sets → the header's **Delete band set…** (on a set of your own, with more than one), General → Master
  controls → **Reset all settings**, and General → Presets → **Apply Simple…** (with a container on the
  profile). Enter combat (a target dummy) and click **Yes** → nothing is deleted, reset or applied, one
  gray line `settings are locked during combat …` shows once for the whole combat (not once per Yes),
  and the popup closes. Leave combat and repeat each from its button → each Yes acts as before. Then
  `/rm delete <name>` and `/rm preset simple`, each answered **Yes** in combat → they act (the slash
  verbs keep their own rule). **Fail:** a delete, reset or apply on a Yes in combat from the settings
  page, a second gray line in one combat, or a slash verb's Yes refused. Result: pass (owner-marked 2026-12-10)

## Diagnostics

- **DIAG-1. Console.** `/rm debug` → the console window opens with Copy, Clear and close marks drawn
  (not a multiplication sign); logging stays off until `/rm debug on`. Result: PASS (owner, 2026-11-24, both clients)
- **DIAG-2. Report.** `/rm diagnostics` → one chat line naming the line count; the console holds the
  report between `Ka0s Range Master diagnostics` markers, sections state, lifecycle, settings, events,
  rejected and ui, and no `section ... failed` line. Result: PASS (owner, 2026-11-24, both clients)
- **DIAG-3. Perf.** `/rm perf` → the step panel opens, its close mark drawn; a start and a cancel leave
  no hold (`/rm diagnostics` lifecycle shows `holds: none`). Result: PASS (owner, 2026-11-24, both clients)
- **DIAG-4. The copy window is a companion: close only (FB-RM-01, LibKa0s v1.112.0; standalone-windows
  *A companion window carries no settings mark*, standard v2.119.0).** `/rm debug`, then its Copy mark
  → the copy window's title bar carries the close mark alone, no gear; the console behind it still
  carries its gear. The close mark closes the copy window and leaves the console up. **Fail:** a gear on
  the copy window, a blank mark, or a Lua error naming a file under `libs/LibKa0s/`. Result: owner reported pass (2026-12-25)
- **DIAG-5. A feature verb under a capture (LibKa0s v1.129.0, Slash minor 24's `isPerfHeld`;
  slash-commands-§7, *Which refusal, by hold*).** `/rm debug` with logging on, `/rm perf` and start a
  capture, then `/rm unlock` → one chat line, `Not available during a performance capture.`, nothing
  unlocks, and the console gains `[Cmd] refused unlock: perf`. Cancel the capture, `/rm unlock` → it
  unlocks. **Fail:** the frames unlocking under the capture, the disabled line (`... enable it with
  /rm enable`), or two chat lines. Result: owner reported pass (2026-12-25)
- **DIAG-6. The ticker section (PF-RM-02; Ka0sAddonsCommonTasks `docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`).**
  With one Target container shown and a target selected, `/rm diagnostics` → a `ticker` section after
  lifecycle: `running=true interval=0.1` (0.05 in combat), `watched units (1): target x1`, and a
  `since login:` line with ticks, forced refreshes and forced unit reads. Retarget a few times and run it
  again → the forced refreshes rose by about one per retarget, the ticks by about ten a second.
  **Fail:** no `[Ticker]` lines, a `section ticker failed` line, or a watch list missing the target.
  Result: owner reported pass (2026-12-25)
- **DIAG-7. The console folds to its title bar (RV133-RM, LibKa0s v1.133.0, DebugLogWindow minor 6,
  LK-139; standalone-windows, ruling D9 of Ka0sAddonsCommonTasks
  `docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`).** `/rm debug` → the title bar's right end reads
  Copy, Clear, a minimize mark (a `-`), the settings mark and close, left to right, every mark drawn.
  Drag the grip to make the console taller. Hover the minimize mark → *Minimize window*. Click it → the
  log, the scrollbar, the footer and the grip hide and the window shrinks to its title bar, which stays
  where it was; the mark turns to an expand mark (a `+`) reading *Expand window*. Drag the folded bar →
  it moves. Click expand → the log comes back at the height the grip set, the width unchanged. Fold it,
  close it, `/rm debug` → it reopens folded; `/reload`, `/rm debug` → it opens expanded. Fold and expand
  once in combat → both work. Retail and WoW Forever. **Fail:** a blank square for either mark, a title
  bar that jumps on the click, a size lost on expand, or a Lua error naming a file under
  `libs/LibKa0s/`. Result: pass (owner-marked 2026-12-16)
- **DIAG-8. What a display shows and why (DC-1, DC-2).** With a Target container shown, `/rm debug on`,
  `/rm debug`. Target a dummy and walk from melee out past 40 yd and back → one `[Range]` line per change
  of band, naming the band, the yards, the band set and the spell that decided it, never a stream. Stand
  still for ten seconds → no new line. `/rm unlock`, then `/rm lock` → no line
  per display for the unlock. Set the container to hide with no unit and clear the target →
  `[Visibility] ... hidden: no unit`; target again → `shown`. Set its reaction to Hostile only and target
  a friend → `hidden: not hostile`. Do it once in combat too. Retail and WoW Forever. **Fail:** a line per
  step inside one band, lines while standing still, a line for each nameplate, a Lua error, or no line
  when the band on screen changes. Result: pass (the owner's word, 2027-01-01)
- **DIAG-9. What the login did (DC-3, DC-4, DC-6).** On a character with no Range Master settings yet,
  log in, `/rm debug on`, `/rm debug` → after the `[Init]` line, once each: the profile seeded with
  Simple, the band set given to the character, and `[Range] spells for <class> spec <id>:` with the
  spell IDs of each role. `/rm debug off`, `/rm debug on` → none of them again. Change spec or a talent
  that adds or removes a range spell → one new `spells for` line, and none for a talent that touches no
  range spell. Retail and WoW Forever. **Fail:** a line missing, repeated, or above `[Init]`. Result: pass (the owner's word, 2027-01-01)
- **DIAG-10. One act, one line (DC-5, DC-15, DC-18).** Logging on, the console open. On Band sets → Bands
  move a band's edge, change its label and Defined by, add a band and remove it → one `[BandSets]` line
  each. Drag a Frame color through the picker for a few seconds → one line, a second after you stop, with
  the color as `#RRGGBB`. Duplicate the set, then delete the copy → one line each. Apply Expert and undo
  it, then `/rm resetposition` → one line per act, none per display. Create a display, drag it and delete
  it → a line each. Delete a spare profile → `[Profile] deleted <name>`. Retail and WoW Forever.
  **Fail:** an edit with no line, or a line for every display of a preset. Result: pass (the owner's word, 2027-01-01)
- **DIAG-11. Where a display sits (DC-7, DC-8, DC-10).** Logging on. Put a Target container on its
  nameplate, then target something far off with no plate → `[Anchor] ... no nameplate for target`; walk up
  until the plate shows → `on target's nameplate`. With an All nameplates container, pull a pack → no
  line per plate. Unlock and press a drag strip's close mark → `[Containers] <id> enabled = false (drag
  strip)`. With a container on the target's unit frame, change that container's settings during a fight →
  a deferred line, and one `held apply done` line when the fight ends; a fight in which nothing was
  changed adds neither. Retail and WoW Forever. **Fail:** a line per nameplate, or a held line with no
  line at the end of the fight. Result: pass (the owner's word, 2027-01-01)
- **DIAG-12. The report's displays and band sets (DC-11, DC-12).** With a target in range, `/rm diagnostics`
  → a `[Displays]` pair of lines for each display: its settings, then the range, the band and whether it
  shows, the same as on screen. Hide one by a rule and run it again → the rule is named. Under
  `[BandSets]`: your class and spec, the set you were given, a line per set with its bands, and the spells
  asked, all yours. `/rm disable`, `/rm diagnostics` → both sections still print. Retail and WoW Forever.
  **Fail:** a `section ... failed` line, or a range, band or spell that is not the one in play. Result: pass (the owner's word, 2027-01-01)
- **DIAG-13. What did not happen (DC-13, DC-14, DC-16, DC-17, DC-19).** Logging on. `/rm new banana`,
  `/rm delete nothing`, `/rm preset nonsense`, `/rm preset undo` with nothing to undo → chat answers as
  before, and one `[Cmd] refused` line each. Create a new profile during a fight → `[Presets] first-run
  picker held: in combat`, and it shows after the fight. Give a band a sound from an addon you then
  switch off, `/reload`, logging on, cross into the band twice → one `[Sound] ... not found` line.
  `/rm test on`, `/rm test off` → two `[Mode]` lines, not four. `/rm unlock` → the `[Set]` line alone;
  enter a fight → `show-all ended`. Retail and WoW Forever. **Fail:** a refusal seen in chat alone, or
  two lines for one act. Result: pass (the owner's word, 2027-01-01)
- **DIAG-14. The spell list, and what a page turns down (DC-1, DC-2 of 2026-12-31).** Logging on, the
  console open. On Containers → Display → Spell chips drag a spell, remove one, add one and press Use
  class defaults → one `[Containers] <id> spell chips (<CLASS>) =` line each, with the list as it now
  shows, the last reading `class defaults`. Add a spell that is already listed → chat answers, and one
  `refused: already listed` line. On Band sets → Bands, in a band defined by a spell, type a word in
  Spell IDs and press Enter → chat answers, and one `spell IDs refused` line. Retail and WoW Forever.
  **Fail:** an edit with no line, two lines for one edit, or a refusal seen in chat alone. Result: pass (the owner's word, 2027-01-01)

## Frame budgets

Each check reads the debug console's `[TIMING]` lines (PL-R-RangeMaster; Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`; performance-§13). Turn logging on
with `/rm debug on` after a `/reload` and keep the console open. A line reads `<label>[ (first)]: <ms>
ms (<part> <ms>, ...) heap <+MB> MB`, and ends `(over the N ms budget)` when it is over: 50 ms for a
label's first line in the session, 16 ms for every later one. Record the ms of each line in the
Result, with the client, whether it passed or not: the figures decide the deferred fixes in
`docs/performance.md` (*Deferred: the conditional fixes*).

- **PERF-1. The preset picker opens in budget.** `/rm preset` → `[TIMING] Preset picker (first):` under
  50 ms, its parts `build` and `preview`; close with **Not now** → `Preset picker close:` under 16 ms;
  `/rm preset` again → `Preset picker:` under 16 ms. **Fail:** `over the 50 ms budget` on the first
  line or `over the 16 ms budget` on a later one. Result: owner reported pass (2026-12-25)
- **PERF-2. Each preset pick in budget.** With the picker open, pick each of the six presets in turn,
  Expert and Ka0s included, with a target selected and nameplates showing → one `Preset pick:` line per
  pick, each under 16 ms, the preset's key at its end; no `long frame:` line after a pick (the next
  frame's container rebuild). **Fail:** any pick over 16 ms, or a long-frame line naming `Preset pick`.
  Result: owner reported pass (2026-12-25)
- **PERF-3. The band set dialog opens in budget.** Settings → Range Master → Band sets → **New band set…** →
  `Band set dialog (first):` under 50 ms with its `body` part; Cancel, then **Copy bands from…** and
  **Restore … preset…** → each `Band set dialog:` under 16 ms. Result: owner reported pass (2026-12-25)
- **PERF-4. The Containers page in budget.** With five containers (apply the Expert preset), `/reload`,
  `/rm debug on`, open Settings → Range Master → Containers → `Containers page (first):` under 50 ms.
  Then each of these → one `Containers page:` line under 16 ms: the rail to Display, the Text tab, the
  Layout tab, the banner's switch to another container, the rail back to General, and **New container**
  (the structural refresh on the next frame). **Fail:** any line over its budget; record which, as it
  decides the partial redraw. Result: owner reported pass (2026-12-25)
- **PERF-5. The Band sets page in budget.** Open Band sets → `Band sets page (first):` under 50 ms;
  switch the picker to another set, select a band on the band rail, change a band's range → each
  `Band sets page:` line under 16 ms. Result: owner reported pass (2026-12-25)
- **PERF-6. The diagnostics timing section.** After PERF-1 to PERF-5, `/rm debug off`, open the preset
  picker once more and close it, then `/rm diagnostics` → a `timing` section after `ui`, one
  `[TIMING]` line per label (`Band set dialog`, `Band sets page`, `Containers page`, `Preset pick`,
  `Preset picker`, `Preset picker close`) reading `<n>x, first <ms> ms, last <ms> ms, largest <ms>
  ms`, the picker's count including the open made with logging off. **Fail:** no `timing` section, or
  a `section timing failed` line. Result: owner reported pass (2026-12-25)
- **PERF-7. The long-frame watch.** With `/rm debug on`, play through PERF-1 to PERF-5 and a few pulls
  → any frame over 100 ms writes `long frame: <ms> ms (last work: <label>, ...)`; record each, with its
  last work. `/rm debug off` → the watch stops (no more lines). **Fail:** a long-frame line whose last
  work is one of this addon's labels within a few ms of the frame's end. Result: owner reported pass (2026-12-25)

## Degraded

- **DEGRADED-1. Library absent.** Rename `libs/LibKa0s` and `/reload` → one chat line saying the LibKa0s
  library is missing; `/rm help` still lists the verbs; `/rm list` names the missing library; no Lua
  error. Put the folder back afterward. Result: PASS (owner, 2026-11-24, both clients)

## Non-English client

The addon's own seams that a client language could reach, enumerated from the code:

- It reads no localized `_G` string (no chat format, `ITEM_*` or tooltip constant). The only `_G`
  reads are frame lookups by global name (`modules/FrameProviders.lua`, the Sim step panel), and a
  frame's global name is not localized.
- It matches or parses no tooltip line.
- It keys off no display string where an id exists: the client is asked through
  `LibKa0s-Compat-1.0`, spells are keyed by spell id (`defaults/SpellSeeds.lua`) and classes by class
  token. A spell's name is read only beside its id, for the Sim sweep's range, and its icon for the
  chips; neither is compared with a string.
- The one name lookup is the Expert and Ka0s presets finding the player's band set called `Healer`
  (else one made from the healer preset), which is this addon's own English string, the same on
  every client.
- It writes no header, token or key another tool parses, apart from the diagnostics report's markers,
  which carry the brand in English on every client by design.

- **LOC-1. A deDE or frFR client.** Log in on a German (deDE) or French (frFR) client, open the
  settings, run `/rm help`, `/rm list`, `/rm test`, `/rm preset simple` and `/rm diagnostics`, and
  target a dummy. Pass: every line the addon prints is the English source text (the addon ships
  English only, and `NS.L` falls back to the key), the settings rows read in English, the containers
  draw a bracket and the spell chips their icons, and the report's markers name `Ka0s Range Master`.
  Fail: a Lua error on load or on any verb; a `%s` or `%d` left unformatted in a line (a format
  string that did not match); a blank label where a row should be; a chip with no icon; or a missing
  report section. Signing off without the client: the headless suite's `tests/test_locale.lua`
  (every `L["…"]` key defined, every value its own key) and `tests/test_compat.lua` (no client
  decided from anything but LibKa0s-Compat) stand in for the string half, and INSTALL-1 on an English
  client covers the load; the client is the only witness for the spell data a localized client
  returns. Result: PASS (owner, 2026-11-24, both clients)

## Range engine

RANGE-1 to RANGE-4 are run through a target container. RANGE-5 needs only the chat frame.

- **RANGE-1. Brackets.** Target a training dummy and walk away from it → the bracket widens in steps
  (`0–5`, `5–8`, … `40+`), never a single exact yard; it never flashes out of range while you stand
  still. Result: PASS (owner, 2026-11-24, both clients)
- **RANGE-2. Unknown, not out of range.** In combat, target a friendly player and walk away → the
  bracket either follows (spell checks) or reads unknown `?`; it never reads out of range while the
  player stands next to you. Result: PASS (owner, 2026-11-24, both clients)
- **RANGE-3. Forever ladder (WoW Forever only).** On a character with no ranged spell (a fresh
  warrior), target a dummy → brackets land on 10, 20, 28, 30 and 35 yd edges only. A Tauren's
  edges are 8 and 25 yd for the two interact rungs. Result: PASS (owner, 2026-11-24, both clients)
- **RANGE-4. Ticker.** `/rm debug on`, `/rm perf`: with a container on target the `ticker.tick`
  bucket fills; clear the target → it stops filling (the ticker stopped); enter combat → it fills
  twice as fast. Result: PASS (owner, 2026-11-24, both clients)
- **RANGE-5. Seed spells resolve.** For your class, paste the `chips` and `ladder` IDs from
  `defaults/SpellSeeds.lua` (this client's block) into
  `/run for _, id in ipairs({ 133, 116 }) do print(id, C_Spell.GetSpellName(id)) end` → every ID
  prints a spell name, none prints `nil`. Result: PASS (owner, 2026-11-24, both clients)

RANGE-6 to RANGE-11 are the anchor probes of the dynamic-bands plan (2026-11-19, D7): each answers a
question the headless suite cannot, and the answer is written on the `Result:` line as printed. Target
a training dummy for each. The spell IDs are the anchors in `defaults/SpellSeeds.lua` (`anchors`).

- **RANGE-6. Reported range under Hawk Eye (WoW Forever, Hunter).** With Hawk Eye at 0/3, run
  `/dump C_Spell.GetSpellInfo(3044).maxRange, C_Spell.GetSpellInfo(75).maxRange`; spend all three
  points and run it again → write both pairs down. 35, 35 then 41, 41 means the client reports the
  talented range; 35 both times means it reports the base range only, and the Bands page read-out
  shows the base number while the band itself still follows the spell. Result: 2026-11-19, the
  owner's level-27ish hunter at Hawk Eye 3/3 printed `41` for both (0/3 not measured): WoW Forever
  reports the talented range. Pass.
- **RANGE-7. Auto Shot reaches 41 yd with Hawk Eye (WoW Forever, Hunter).** Hawk Eye 3/3, stand about
  38 yd from the dummy (the bracket reads `35–40`) and run `/dump C_Spell.IsSpellInRange(75, "target")`
  → `true`; with Hawk Eye 0/3 at the same spot → `false`. This is the answer the AUTO band rests on.
  Result: PASS (owner, 2026-11-24, both clients)
- **RANGE-8. Rank IDs (WoW Forever).** On a hunter who has learned Arcane Shot rank 2, run
  `/dump C_Spell.GetSpellInfo("Arcane Shot").spellID` (the current rank's ID), then
  `/dump C_SpellBook.IsSpellKnown(3044), C_Spell.IsSpellInRange(3044, "target")` and the same with the
  printed ID, in range of the dummy → write down all four answers. The addon asks by the current
  rank's ID (`Compat.CurrentSpellID`), so the printed ID must answer `true, true`; the rank-1 answers
  show whether the old ID still works. Result: PASS (owner, 2026-11-24, both clients)
- **RANGE-9. Which event a talent point fires (WoW Forever).** Before spending a Hawk Eye point, run
  `/run local f=CreateFrame("Frame") for _,e in ipairs({"CHARACTER_POINTS_CHANGED","PLAYER_TALENT_UPDATE","TRAIT_CONFIG_UPDATED","SPELLS_CHANGED"}) do pcall(f.RegisterEvent,f,e) end f:SetScript("OnEvent",function(_,e,a) print(e,a) end)`,
  then spend the point → write down every event name it prints, in order. The addon rebuilds on all
  four; at least one must print. Result: PASS (owner, 2026-11-24, both clients)
- **RANGE-10. Astral Influence (Retail, Balance Druid).** Without Astral Influence (197524), run
  `/dump C_Spell.GetSpellInfo(5176).maxRange`; take the talent and run it again → write down both
  (the base is 40). Then, with the talent, stand about 43 yd from the dummy and run
  `/dump C_Spell.IsSpellInRange(5176, "target")` → `true`. Result: PASS (owner, 2026-11-24, both clients)
- **RANGE-11. Overrides and an unarmed Auto Shot.** Retail: on a class whose ranged anchor has an
  override (a talent that replaces the spell), run `/dump C_Spell.GetOverrideSpell(<anchor ID>)` and
  `/dump C_SpellBook.IsSpellKnown(<that ID>)` → write down whether the override counts as known (the
  addon uses an override only when it does). WoW Forever, Hunter: unequip the ranged weapon and run
  `/dump C_Spell.IsSpellUsable(75)` → write down the answer (false means the ranged band falls back
  to Arcane Shot, which a hunter under level 6 does not have). Result: PASS (owner, 2026-11-24, both clients)
- **RANGE-12. A melee true far away (WoW Forever, Hunter).** Target a mob at 10, 25, 45 and 80 yd →
  never MELEE (the owner saw MELEE at 41-45 and 45-100 before the fix); walk into melee → MELEE. Also
  on a Warrior or Rogue: never MELEE past 8 yd. Result: PASS (owner, 2026-11-24, both clients)
- **RANGE-13. An unusable anchor passes on (WoW Forever, Warrior).** With a thrown weapon equipped,
  in combat (Charge unusable), a target at 32 yd reads OOR, and at 20 yd MID; out of combat in Battle
  Stance the same. Rogue with a bow and Throw known: 32 yd reads OOR. Result: PASS (owner, 2026-11-24, both clients)
- **RANGE-14. Talented reach on a later spell (WoW Forever).** Shadow Priest with Shadow Reach (or
  Warlock with Grim Reach): `/rm bands` read-out names Mind Blast (Corruption) at 36 yd; a target at
  33 yd reads CAST, not OOR. Result: PASS (owner, 2026-11-24, both clients)
- **RANGE-15. Retail melee spells that reach (Demon Hunter, Hunter, Shaman).** Vengeance with
  Improved Disrupt: the read-out names Fracture or Shear, and a target at 9 yd is not MELEE. Survival
  in Aspect of the Eagle: a target at 30 yd is not MELEE. Enhancement in Ascendance: a target at
  15 yd is not MELEE. Result: PASS (owner, 2026-11-24, both clients)
- **RANGE-16. Spell IDs added in the review.** `/dump C_SpellBook.IsSpellKnown(<id>)` on the class
  that should know it: Forever Paladin L6+ 679 (Holy Strike); Retail Resto Shaman 77472; Holy Priest
  14914; Devourer 473662 and 1226019; Vengeance 263642 or 203782, and 228477. A new Devourer profile
  starts on Caster 40. Result: PASS (owner, 2026-11-24, both clients). The last sentence is superseded
  by BANDS-47: a new Devourer profile starts on the Devourer set (RangeMaster#25).
- **RANGE-17. Dead targets and restricted content.** A dead hostile target and a dead friend: write
  down what the container shows (OOR would mean the anchor answered false on a corpse). In a Mythic+
  key or an encounter on Retail, the bands still change with distance. Result: PASS (owner, 2026-11-24, both clients)
- **RANGE-18. The hunter's dead zone (WoW Forever).** On a hunter (level 12+, Wing Clip learned) with
  the Hunter preset and band 1's Spell IDs empty, Settings > Band sets, band 1 (MELEE) reads "Now: Wing
  Clip (2974), melee range". Target a hostile mob and step back from melee: in melee it reads MELEE;
  at 5-8 yd it reads DEAD, in its color, and Format Range reads `5–8` (never `0–5` or `5–10`) while DEAD shows;
  walk slowly across the 8 yd edge: no spot reads `5–10 ?`;
  past 8 yd, RANGE (band 3, AUTO before 2026-11-24), and Format Range
  never writes a figure under 8 there (`8–10`, not `5–10`). Every format agrees with the band (About
  stays between 5 and 8 in the dead zone). Try it in and out of combat. Result: PASS (owner, 2026-11-25, WoW Forever)

RANGE-19 to RANGE-21 are the shipped-data changes of the first seed validation (2026-11-25,
`docs/seed-research/2026-11-25-forever/` and `2026-11-25-retail/`, *Judgment calls applied*). Each
removed a ladder seed the code could never use, so each expects **no change** a player sees; a
failure is a bracket edge that moved. Reverse one by putting its id back in `defaults/SpellSeeds.lua`.

- **RANGE-19. The Forever warrior's ladder is empty (WoW Forever, Warrior).** With Throw learned and a
  thrown weapon equipped, run `/dump C_Spell.GetSpellInfo(2764).minRange, C_Spell.GetSpellInfo(2764).maxRange`
  → `8, 30` (the min range that kept Throw from ever being a rung). Target a training dummy and walk
  away from it → the brackets land on RANGE-3's edges only (10, 20, 28, 30 and 35 yd), as before the
  change. Result: PASS (owner, 2026-11-25, WoW Forever)
- **RANGE-20. The Forever rogue's ladder is empty (WoW Forever, Rogue).** The same as RANGE-19 on a
  rogue with Throw learned and a thrown weapon equipped: `8, 30`, and RANGE-3's edges only. Result: PASS (owner, 2026-11-25, WoW Forever)
- **RANGE-21. The Retail warrior's ladder is Taunt alone (Retail, Warrior).** Run
  `/dump C_Spell.GetSpellInfo(57755).minRange, C_Spell.GetSpellInfo(57755).maxRange` → `8, 30`. Target a
  training dummy and walk away from it → the brackets step as RANGE-1 describes (LibRangeCheck answers
  on Retail; the ladder is never walked), and Heroic Throw's chip still turns in range between 8 and
  30 yd. Result: PASS (owner, 2026-11-25, Retail)

RANGE-22 to RANGE-25 and BANDS-47 to BANDS-49 are the per-spec ranges of RangeMaster#25. Each walk is in a
city or the open world, out of an instance, with a training dummy as target and the character on its
spec's shipped set.

- **RANGE-22. A Devourer is out of range past 25 yards (Retail, Demon Hunter in the Devourer spec).**
  Walk away from the dummy → CLOSE, CAST, then OOR as Consume and Reap stop reaching, at about 25 yd;
  between 25 and 30 yd the display says OOR while Throw Glaive would still reach. **Fail:** it still
  says in range where Consume does not reach. Result: pass (owner, 2027-01-01: Devourer and Vengeance Demon Hunter, Protection Paladin)
- **RANGE-23. Survival and Holy Paladin (Retail, either one you play).** Survival: RANGED until Wildfire
  Bomb stops at about 40 yd, then OOR, not at 50. Holy Paladin: RANGE until Holy Shock stops at about
  40 yd, then OOR, not at 30. Result: pass (the owner's word, 2027-01-01)
- **RANGE-24. A Death Knight with Death's Reach (Retail).** With the talent, walk away → OOR at about
  30 yd, where Death Coil or Howling Blast stops, though Death Grip still reaches 40. Result: pass (the owner's word, 2027-01-01)
- **RANGE-25. An Augmentation Evoker with Arcane Reach (Retail).** With the talent, walk away → OOR at
  about 25 yd, where Eruption stops, though Living Flame still reaches 30. Result: pass (the owner's word, 2027-01-01)

## Containers drawn

- **DRAW-1. Brackets, never a distance.** Target a dummy and walk away → the number steps through
  brackets (`0–5`, `5–20`, …) and reads `40+` past the last check; the border and the number change
  color as the band does. Result: PASS (owner, 2026-11-24, both clients)
- **DRAW-2. Unknown is gray.** Target a unit the client will not range (far out of sight, or a
  friendly player in combat with no friendly spell) → `?` in gray, never the out-of-range red. Result: PASS (owner, 2026-11-24, both clients)
- **DRAW-3. Elements and order.** Turn on text, a dot and spell chips, drag them into a new order
  (Containers → Display → Layout → Element order; or `/rm set container.elements.order spells,text`),
  switch the direction to column → every element draws, in that order, the frame closes around them.
  The list: a hamburger handle on each element turned on, a green tick or a red cross that turns it
  on (it joins the end of the drawn ones) or off (it drops below them, dimmed, no handle). Set Size
  to Fixed size with Width 200 → the container stays 200 px wide as the number changes, the elements
  centered; back to Fit its content → it closes around them again.
  Every shape (dot, ring, square, diamond, triangle, bar, icon) draws without a missing-texture
  green. Result: PASS (owner, 2026-11-24, both clients)
- **DRAW-4. Skin face.** With an element's font left on the skin's, switch the skin (General → Skin)
  → the number's face follows at once, with no reload. Result: PASS (owner, 2026-11-24, both clients)
- **DRAW-5. Disable.** `/rm disable` → every container disappears; `/rm enable` → they come back.
  Result: PASS (owner, 2026-11-24, both clients)
- **DRAW-6. The Bar dot wears the skin's border and gloss.** Show the dot with Shape **Bar** and
  target a dummy. Under Ka0s Default the bar has no border, as before. Switch the skin (General →
  Skin) to Azeroth, High Contrast, WoW Default and WoW Midnight in turn → the bar draws that skin's
  border at once, with no reload. Under Glass → a soft shine lies over the filled part only, and it
  grows and shrinks with the fill. The fill keeps the band's color under every skin (LibKa0s v1.108.0,
  SD-RV-RM). Result: PASS (owner, 2026-11-24, both clients)
- **DRAW-7. Fixed colors follow the skin.** Show the caption (Display → Text → Caption → Show caption): under
  Ka0s Default it reads the skin's gold label color, not white. Set the Number's Color from to Fixed
  color → it draws the skin's HUD text color whatever the swatch says; untick Use the skin's color →
  the swatch draws. Do the same for the Text element, the Dot, the border and the background (the
  border then takes the skin's bar edge color, the background its bar background). Switch the skin
  (General → Skin) → every part on Fixed with its companion ticked repaints at once, no reload. A part
  on Band color keeps the band's color under every skin, and one on Class color the unit's class color
  (SD-SK-RM.3, RM.4; owner U-30). Result: pass (owner-marked 2026-12-10)
- **DRAW-8. Outline and shadow follow the skin.** A new container's Number, Text and caption read
  Font flags From skin. General → Skin → Font outline **Off** → the HUD text loses its outline at once;
  **HUD text only** → it comes back. Pick a Font flags value (Thick outline) → that draws under every
  outline mode. Under a skin with a HUD shadow, a new container's text wears it; Font shadow is grayed
  while Use the skin's shadow is ticked; untick it and tick Font shadow → a black shadow one pixel down
  and right, under every skin (SD-SK-RM.1, RM.2). Result: owner reported pass (2026-12-25)
- **DRAW-9. The container border follows the skin's bar border.** A new container under Ka0s Default
  draws its Solid 1 px border as before. Switch to Azeroth, High Contrast, WoW Default and WoW Midnight
  → the border takes that skin's style and thickness (WoW Default the tooltip edge, 2 px), in the band
  color, at Border opacity; Display → Frame → Border style, thickness and Show border gray meanwhile.
  Untick Show border, still under Azeroth → the border stays (a skin's real border wins); untick Use
  the skin's border → the stored style draws again and Show border is the player's (SD-SK-RM.5).
  Result: owner reported pass (2026-12-25)
- **DRAW-10. Spell chips wear the skin's meaning colors.** Show spell chips and target a dummy: a
  chip in range draws the skin's green, out of range its red, no answer its gray. Switch the skin →
  the chips repaint in the new skin's three on the next update, with no reload (SD-SK-RM.10).
  Result: owner reported pass (2026-12-25)
- **DRAW-11. Class mode shows a class in test mode (FB-RM-01; options-ui-§17 *A preview shows a
  class*, standard v2.119.0).** A target container whose Number and Frame border read Color mode
  **Class**, the swatch set to something unlike your class (a dark blue). Clear your target and
  `/rm test` → the placeholder's number and border draw **your own** class color (a hunter's green),
  not the swatch. Still in test mode, target a player of another class → that class's color; target an
  NPC → the swatch. `/rm test` again to end it. Repeat with `/rm unlock` and no target → the unlocked
  placeholder draws your class too. **Fail:** the swatch with no target, or a color that does not
  follow the retarget. Result: owner reported pass (2026-12-25)
- **DRAW-12. High Contrast's HUD shadow is one pixel (FB-RM-01, LibKa0s v1.112.0, SkinDefsOthers
  minor 11).** A container with Use the skin's shadow ticked and Font outline on **HUD text only**.
  Switch to High Contrast → the number, text and caption wear a black shadow one pixel down and right,
  as under Azeroth, not a heavy two-pixel block. **Fail:** a doubled, two-pixel shadow under High
  Contrast. Result: owner reported pass (2026-12-25)
- **DRAW-13. Spell icons cropped (IR-R-RangeMaster; the owner's R10 of 2026-12-21, 0.08 a side).**
  A container with Show spell chips on, and a second with Show dot on and its Shape **Spell icon**,
  on a target → every chip and the dot's spell icon show no gray bevel at their edges (cropped 8% a
  side, a hair tighter than before on the dot, which drew the whole icon), the chip edges still drawn.
  Switch the dot's Shape back to Dot, then Bar → the dot draws whole, the bar a full flat strip, with
  nothing cut from either. Both clients. **Fail:** a bevel line at an icon's edge, a dot or ring with
  its rim cut off, a bar thinner than its frame. Result: owner reported pass (2026-12-25)
- **DRAW-14. The gap between spell chips (settings review 2026-12-30, D-1).** On a container with **Show
  spell chips** ticked and three spells or more → the chips stand 2 px apart, as before this build.
  Display → Spell chips → **Spacing (px)** to 0 → they touch; to 20 → they spread, and the container's
  border and background widen with them; `/rm set container.elements.spells.spacing 2` → back. **Fail:**
  a stored container looking different after the update, or chips past the border. Result: pass (the owner's word, 2027-01-01)

## Containers page

- **CONT-1. New container.** Containers → **New container** → a Target container is made, the banner
  picker shows it, and it draws on screen; the picker lists every container and switching it moves
  every tab to that container. General shows Enable this container alone on the first line, then the
  **Name and what it tracks**, **Visibility** and **Sounds** headings with their rows, then the acts,
  and no Preview section: the band preview blocks are gone from the settings (plan 2026-11-19 M8;
  `/rm bands` keeps its chat ribbon). Result: pass (owner-marked 2026-12-10)
- **CONT-2. The rail.** The rail reads General, Display, and nothing else. On General → General, the
  Sounds subsection shows Play band sounds and Sound channel, then the line *Each band's own sound is
  chosen on Band sets > Bands.* with a gap above Duplicate container. Set Unit to All nameplates → the
  Sounds heading, its rows and its line go, Visibility stays; set it back → Sounds returns. Result: pass (owner-marked 2026-12-10)
- **CONT-3. Position follows Attach to.** General → Position: each Attach to value (Free on screen,
  Unit frame, Nameplate, Cursor) shows only its own rows; Unit frame with Custom frame (by name)
  adds Frame name and **Pick on screen**. All nameplates shows no Attach to, only the nameplate rows
  and Friendly nameplates too. Result: PASS (owner, 2026-11-24, both clients)
- **CONT-4. Duplicate, Delete, Copy settings from.** **Duplicate container** makes `<name> copy`
  next to it, offset on screen; **Delete container…** asks first and deletes the one it named; Copy
  settings from copies the look and rules onto the selected container but keeps its name, its caption
  text, unit and placement. Result: PASS (owner, 2026-11-24, both clients)
- **CONT-5. Defaults.** Change a row on Display and one under General → General → Visibility, press
  **Defaults** on the Display entry → only Display's tabs reset, only for the container in the banner.
  Select the General entry and press **Defaults** → the Visibility row resets too, only for that
  container. Result: pass (owner-marked 2026-12-10)
- **CONT-6. Color from.** Set Frame's Color from to Class color and target a player of another class →
  the border takes that player's class color; a target with no class keeps the swatch. Result: PASS (owner, 2026-11-24, both clients)
- **CONT-7. The Dot tab.** Display's tabs read Layout, Frame, Number, Text, Dot, Spell chips. Dot
  shows Show dot alone, then **Shape and size** (Shape, Size (px)), then **Style**: six tiles (Plain,
  Matte, Glossy, Glowing, Neon, Gem), each the stored shape in that style tinted as the dot draws, the
  stored one edged in gold (Matte on a new container), then **Color** (Dot color, Color from, Use the
  skin's color). Click Gem → the on-screen dot turns gem and the tile is edged. Change Shape to Star →
  the tiles redraw as stars at once; to Bar or Spell icon → the Style heading and its tiles go, and
  Color follows Shape and size; back to Hexagon → Style and its tiles return. Untick Show dot → Style
  still shows for an art shape. Change Dot color (fixed) → the tiles take the new tint. Plain, Matte,
  Glossy and Gem fill the tile as the v0.1.0 dot did; Glowing and Neon draw a smaller core with the
  halo around it, nothing clipped at the tile's edge. No preview box shows on the tab. Result: pass (owner-marked 2026-12-10)
- **CONT-8. Border opacity.** On a new container, Frame → Border shows **Border opacity** at 25%, the
  border drawn faint over a background; drag it to 100% → the border is solid, in every Color from
  mode. Result: PASS (owner, 2026-11-24, both clients)
- **CONT-9. The caption's text and positions.** Display → Text: Show band label leads alone, then
  the band label's **Font** block ending with Uppercase, then **Caption**: Show caption, Caption text,
  Position, Align, Spacing (px), then the **Caption font** block; a new container has Show caption off and
  draws no caption. Tick **Show caption** → a caption reading the container's name shows above its
  elements, inside its border; rename the container on General → the caption follows. Type a Caption text and
  press Enter → the caption reads it; clear it → the name again. Position Bottom, Left, Right → the
  caption moves to that side and the container grows to hold it, the elements and the caption
  centered on each other; Align shows only for Top and Bottom, where Left / Center / Right moves the
  caption along the edge. Raise Spacing (px) → the space between the caption and the elements widens.
  `/rm unlock` with the caption on Top → the drag strip sits above the border, clear of the caption.
  Turn every element off → the caption alone, with no gap. Set Layout's Size to Fixed size → the box
  keeps its width and height, the caption inside it. Position lists Inside and Outside for each side:
  Outside top / bottom / left / right → the caption sits beyond the border, Spacing (px) off the edge, and
  the container shrinks to its elements; Align moves an outside top or bottom caption along the edge.
  `/rm unlock` with Outside top → the drag strip sits above the caption, not over it; `/rm test` while
  locked → the TEST strip sits above it too. Untick Show caption → the caption goes and the
  container shrinks back. Result: pass (owner-marked 2026-12-10)
- **CONT-10. The caption's styling.** With the caption on: change the Font block's face, size,
  outline and Font shadow → the caption takes each at once and the container resizes to the new
  width; leave the face on Skin and switch the skin → the caption's face follows. Color from Fixed
  with Use the skin's color unticked and a swatch → that color; Band → the caption takes the band's text color as the target moves
  between bands; Class with a player targeted → that player's class color, the swatch when the target
  has no class. Copy settings from a container with a styled caption → the style and position come
  over and the destination keeps its own Caption text. Result: pass (owner-marked 2026-12-10)
- **CONT-11. One line, Align, Band span.** A container with Number and Text on (any preset that
  shows both, or an existing one: the load pass turns Number and text on one line on) reads as one
  line, "28+ OOR", the label in its band color, with no gap between them; Display → Number → Reading →
  Number and text on one line off → two elements again; its tooltip ends *Needs Show number and Show
  band label (Containers > Display > Text).* Layout → Arrangement → Align Left / Center / Right with
  Layout → Size and opacity → Size → Fixed size at 200 px (Width and Height show only for Fixed size) →
  the line sits left, centered, right. Number → Reading → Format → Band span: a Forever hunter with
  Hawk Eye reads 8–41 in AUTO, 0–5 in MELEE, 41+ in OOR, instead of the 5 yd steps. Result: pass (owner-marked 2026-12-10)
- **CONT-12. The skin companion rows.** Display → Number (and Text, both its Font block and its
  Caption font block): after the color pair and Font flags, the block ends with Use the skin's color and Use the skin's shadow, both ticked; Font
  flags leads with From skin, picked; the Font picker has no companion (its Skin's font value is the
  skin's). Frame → Border ends with Use the skin's border and Use the skin's color, then Border
  opacity; Frame → Background and Dot each end their color pair with Use the skin's color. Hover each
  Use the skin's color → its tooltip says it is read while Color from is Fixed color. `/rm set
  container.elements.number.colorFromSkin false` unticks the row. Result: pass (owner-marked 2026-12-10)
- **CONT-13. The Style tiles follow the Scope.** With General → Skin → Scope → Ignore settings panel
  ticked (the default), open Display → Dot: the Style tiles draw the stock dark fill and brown edges,
  as the stock labels beside them. Untick it → the tiles take the skin's input fill and edge at once,
  the picked one edged in the accent; switch the skin → they repaint; tick it again → stock, live
  (SD-SK-RM.12). Result: owner reported pass (2026-12-25)
- **CONT-14. The frame picker's label.** Position → On the unit frame → Unit frames from Custom →
  **Pick on screen**: the hint by the pointer draws in the skin's accent color and the skin's body
  face (WoW Default's, Azeroth's Open Sans), not the client's large gold font (SD-SK-RM.9). Result: owner reported pass (2026-12-25)
- **CONT-15. Frame name only on a custom unit frame.** A target container: Position → Attach to
  On the unit frame, Unit frames from Custom frame (by name) → Frame name is drawn under On the unit
  frame. Switch Attach to On screen, then At the cursor, then On the nameplate (Custom stays stored)
  → no Frame name box is drawn under any of them, and On the unit frame shows no lone row. Back to
  On the unit frame → Frame name is drawn again with the name kept; Unit frames from Blizzard → it
  goes (RV124A-RM). Result: owner reported pass (2026-12-25)
- **CONT-16. The element tick's tooltip.** Display → Layout → Element order: hover a drawn element's
  tick → one line, "Click to turn this element off", in the skin's tooltip value color, beside the
  settings window as before; an element turned off says "Click to turn this element on". Move off
  the tick → the tooltip goes. Hover a tick, then sweep quickly onto another control that shows its
  own tooltip → that tooltip stays up (RV124A-RM). Result: owner reported pass (2026-12-25)
- **CONT-17. The spell list (RM-14, RangeMaster#14).** On both clients, a container with Show spell
  chips on: Display → Spell chips shows **Spell list** under Size (px), a note naming your class's
  default spells, one row per seed spell (handle, icon, name, gray ID, a red X), the **Add a spell**
  box and no Use class defaults. Drag the second spell above the first → the chips on screen swap at
  once and the note now says your own spells; click a row's X → that chip goes; type a spell ID (Retail
  Mage: 30451; Forever Mage: 10) and press Enter → it joins at the end and a chip appears; type the
  name of a spell you know that is not listed yet (Retail Mage: Fire Blast, or any spell your spec
  has; Forever Mage: Arcane Missiles, whose ranks share the name, so the box lists them and you pick
  one) → added the same way; type the ID of a spell still listed → one chat line, no second row.
  Result: pass (owner-marked 2026-12-16)
- **CONT-18. Per class, and back to the defaults.** With a list stored on a mage, log in a character
  of another class on the same profile → that container's chips and Spell list show that class's own
  defaults, not the mage's spells. Back on the mage → its list is still there. Press **Use class
  defaults** → the class's defaults return, chips included, and the button goes. `/rm set
  container.elements.spells.list 116,118` (Forever: 116,133) → the chips follow; `/rm set
  container.elements.spells.list default` → the defaults return; `/rm reload` keeps whichever was
  last. Result: pass (owner-marked 2026-12-16)
- **CONT-19. Unknown and unusable spells.** `/rm set container.elements.spells.list 999999,116` →
  the Spell list's first row reads *Unknown spell* with a question mark and its ID, and its chip draws
  the question mark in the unknown color on a target in range. On a character that does not know a
  listed spell (add a spell of another class by ID) → its chip stays the unknown color, never in or
  out of range, in and out of combat (on Retail in combat, no Lua error). Result: pass (owner-marked 2026-12-16)
- **CONT-20. The list's cap.** Add spells until the list holds 12 → the thirteenth is refused with
  one chat line *The list holds at most 12 spells: remove one first.* and no row is added; the chips
  row on screen draws all 12 without a frame drop you notice on a target. Result: pass (owner-marked 2026-12-16)
- **CONT-21. The Spell list in Test mode (test-sim re-look 2026-12-14, TS-2).** With no target, a
  container with Show spell chips on, and **Test mode** ticked, open Display → Spell chips. Drag a
  spell, remove one and add one → the chips on screen follow each edit at once, with the amber strip
  on the display. Add spells until the list holds 12 → one row of 12 chips at the default 20 px, each
  readable, with the strip spanning the display. Press **Use class defaults** → the class's defaults
  return on screen. Above the **Spell list** heading, a note reads *Test mode shows each chip your
  character knows as in range; /rm sim walks a target out and back, so you see each one lit, dimmed and with no
  answer.* (TS-4). **Fail:** a chip row that waits for a target, a `/reload` or a Test mode toggle to
  follow an edit, a second row, the strip narrower than the chips, or no note naming `/rm sim`. Result: pass (owner-marked 2026-12-16)
- **CONT-22. Both drag lists on the pooled list (IR-R-RangeMaster, LibKa0s#161).** Display → Layout →
  Element order: drag an element turned on below another, tick one on and cross one off → each lands
  where the list shows, the dimmed ones below with no handle, and the gap under the list as before.
  Start a drag and, holding it, switch to the Frame tab → the drag ends with no move; back on Layout
  → the list draws at once with no row missing. Switch the container in the banner and the skin
  (General → Skin) → the list repaints in place. Display → Spell chips: drag a spell, remove one and
  add one → the chips follow; select a container whose list is shorter, then longer → the rows match
  the list each time, with no stray row below. **Fail:** a row drawn twice or left over from another
  container, a handle on a dimmed element, a drag that survives a tab switch, a list overlapping the
  add box. Result: owner reported pass (2026-12-25)
- **CONT-23. The Spell list's icons cropped (IR-R-RangeMaster; the owner's R10 of 2026-12-21).**
  Display → Spell chips → each row's spell icon (and the question mark of an unknown spell) shows no
  gray bevel at its edge, cropped 8% a side as the HUD chips are. **Fail:** a bevel line at an icon's
  edge. Result: owner reported pass (2026-12-25)
- **CONT-25. Rows under an off switch (settings review 2026-12-30, D-7, D-10 to D-14).** Pick a Target
  container. For each switch below, untick it → the rows named gray at once, and wake when it is ticked
  again; color swatches and **Color from** stay live throughout. General: **Play band sounds** → Sound
  channel. Display > Frame: **Show background** → Band tint opacity (set **Color from** to Fixed color →
  that row is gone; back to Band color → it returns). Number: **Show number** → Format and the Font
  rows. Text: **Show band label** → its Font rows and Uppercase; **Show caption** → the Caption and
  Caption font rows. Dot: **Show dot** → Shape, Size and the style tiles, which take no click. Spell
  chips: **Show spell chips** → Style and Size, while the Spell list still takes a drag. **Number and
  text on one line** is gray until the number and the band label are both on. On an All nameplates
  container, General shows no **Hide with no unit**. **Fail:** a row that stays gray after its switch is
  on, or a gray swatch. Result: pass (the owner's word, 2027-01-01)
- **CONT-26. What the tooltips say (settings review 2026-12-30, D-7 to D-14).** Hover five rows on
  Containers, among them **Band set**, **Frame level (0 = automatic)**, Display > Layout > **Container
  scale**, Frame > **Border style** and Text > Caption > **Spacing (px)** → each says what it changes,
  then its default once (`Default: Default band set.`, `Default: 0.`, `Default: 1.`, `Default: Solid.`,
  `Default: 2 px.`), then any **Needs** or **Multiplied by** sentence last. Layout > Element order names
  **Band label**, as its switch does. **Fail:** a default said twice, missing, or after a Needs
  sentence. Result: pass (the owner's word, 2027-01-01)

## Band sets page

- **BANDS-1. The picker.** Band sets → the banner lists the four preset sets, the default one marked
  `(default)`; **New band set** makes and selects one; **Duplicate band set** makes `<name> copy`;
  **Delete band set…** asks first and moves its containers to the default set; deleting the last set
  prints `The last band set cannot be deleted.` Result: PASS (owner, 2026-11-24, both clients)
- **BANDS-2. The Bands editor.** Bands → a rail of the bands on the left, no ribbon above it; change
  a band's **Up to** → the next band starts there and the rail entries follow; **Add band** splits a
  band off the open-ended last one; **Remove band** removes one, and the last band left cannot be
  removed. Result: PASS (owner, 2026-11-24, both clients)
- **BANDS-3. Shared.** Put two containers on one set and change a band's Frame color → both change
  at once, without a reload. Result: PASS (owner, 2026-11-24, both clients)
- **BANDS-4. Friendly override.** On a target container set Friendly band set to Healer, target an
  enemy and then a friendly player → the bands switch to Healer's on the friendly one. Result: PASS (owner, 2026-11-24, both clients)
- **BANDS-5. Unknown label.** Set Unknown label to `--` and Unknown color to blue, target a unit the
  client will not range → `--` in blue. Result: PASS (owner, 2026-11-24, both clients)
- **BANDS-6. The rule controls.** Bands → every band shows **Defined by** first (Yards, Spell, Dead
  zone, Beyond the last spell band); pick Spell on a yard band → **Role** and **Spell IDs** appear, the
  heading gains `(Spell: Ranged)` (`(Spell: Melee)` on the first band) and the slider reads **Fallback
  (yards)**; type `abc` in Spell IDs → a chat line refuses it and the stored list is kept; clear the
  box → the class's own anchors are used again. Result: PASS (owner, 2026-11-24, both clients)
- **BANDS-7. The read-out follows the spellbook.** On a spell band the read-out reads `Now: <spell>
  (<ID>), <min>–<max> yd`; on a band whose role this character has no learned anchor for it reads
  `Not learned: using <yards> yd`. Shift a druid out of Cat Form with the page open → the melee band's
  read-out turns to `Not learned` without a reload; learn a spell or spend a talent point → it
  updates the same way. Result: PASS (owner, 2026-11-24, both clients)
- **BANDS-8. The owner's case: Hawk Eye at 35–41 yd paints AUTO (WoW Forever, Hunter).** Hawk Eye 3/3,
  a target container on the Hunter set (MELEE, DEAD, AUTO, OOR). Back away from the dummy from 30 yd
  → the display stays AUTO through the `35–40` bracket out to about 41 yd, and turns OOR only past
  that; with Hawk Eye 0/3 the same walk turns OOR at about 35 yd. The yards on the set never change.
  Result: PASS (owner, 2026-11-24, both clients)
- **BANDS-9. Melee and the dead zone (WoW Forever, Hunter).** Same container: stand at the dummy →
  MELEE; step back to about 6 yd → DEAD; past 8 yd → AUTO. Target a friendly player in combat at 6 yd
  → the display never reads DEAD on a guess (the interact check is refused there): it reads its
  fallback band or `?`. Result: PASS (owner, 2026-11-24, both clients)
- **BANDS-10. The v1 -> v2 conversion.** With a profile saved on a build before the dynamic bands
  (schema 1), log in on this build → every band set is still there with the same edges, labels,
  colors and sounds; the Hunter, Caster 40 and Melee / Ranged sets show Spell and Dead zone rules on
  their bands, a custom set's last band reads Beyond the last spell band, and a set used only as a
  Friendly band set has a `(Spell: Friendly)` band. Result: PASS (owner, 2026-11-24, both clients)
- **BANDS-11. The band rail.** Band sets → Bands on the Hunter set → a rail on the left lists
  `1 MELEE · 0–5 yd`, `2 DEAD · 5–8 yd`, ... each led by a square of its frame color, the labels inside
  the rail's border (none runs past its right edge), and beside it band 1's heading and controls
  only. Hover an entry → its tooltip is the band's full heading. Click band 3 → band 3's controls
  show, its entry white and highlighted, the others gold; change its Label → the page redraws and
  band 3 stays selected, its entry showing the new label; drag its Fallback → its entry's span and the
  next one's follow and band 3 stays selected. Change its Frame color → its chip follows. Remove band
  on band 3 → band 4 (now 3) is selected; Remove band on the last band → the one before it is
  selected. **Add band** → the new band is selected. Pick another band set in the banner → band 1 of
  that set is selected. Close and reopen the panel → the selection is kept; `/reload` → band 1. Enter
  combat with the page open → the lock covers the rail and a click on it does nothing. With a skin
  on (General > Skin) → the rail pane and entries take the skin like the Containers page's rail.
  Result: PASS (owner, 2026-11-24, both clients)

BANDS-12 to BANDS-17 are the class band sets (RangeMaster#20, Ka0sAddonsCommonTasks
`docs/2026-11-25-SEEDS_AND_FOREVERDB/`, SF-RM-02). Each class's expected bands are in `docs/schema.md`,
*The class presets*. Start each from a **new profile** (Profiles → New, then `/reload`) so the first-run
seed runs; dismiss the preset picker with **Not now** and make one target container (`/rm new target`)
showing the number and the band's label.

- **BANDS-12. The owner's case: the Forever paladin's JUDGE band (WoW Forever, Paladin, level 6 or more,
  a Seal up).** Band sets → the banner lists `Paladin (default)`, then Melee / Ranged, Caster 40, Healer,
  Hunter. Bands → `1 MELEE · 0–5`, `2 JUDGE · 5–10`, `3 RANGE · 10–30`, `4 OOR · 30+`; band 2's read-out
  is `Now: Judgement (20271), 0–10 yd`. Target a dummy: in melee → MELEE; step back to about 8 yd →
  JUDGE; past 10 yd → RANGE; past 30 yd → OOR. Drop the Seal → band 2's read-out turns to Hammer of
  Justice (853) while it is off cooldown, and the walk reads the same. Result: PASS (owner, 2026-11-25, WoW Forever)
- **BANDS-13. The Forever hunter keeps its set (WoW Forever, Hunter).** The banner lists `Hunter
  (default)` once (no second Hunter set), then Melee / Ranged, Caster 40, Healer. Its bands are still
  MELEE, DEAD, RANGE, OOR, and RANGE-18's walk still reads the same. Result: PASS (owner, 2026-11-25, WoW Forever)
- **BANDS-14. Every other WoW Forever class's own set (WoW Forever).** For each class, on a new
  profile: the banner's first set is the class's, `(default)`, with the bands below, and a walk away
  from a dummy steps through them in order (a band whose spell the character has not learned reads its
  yards, so check at a level that has it: Charge 4, Holy Strike 6, Earth Shock 4, Fire Blast 6,
  Drain Life 14).
  - Warrior: MELEE, CLOSE, CHARGE (8–25, out of combat), RANGE (a thrown weapon or bow equipped), OOR. Result: PASS (owner, 2026-11-25, WoW Forever)
  - Rogue: MELEE, CLOSE, RANGE (a thrown weapon or bow equipped), OOR. Result: PASS (owner, 2026-11-25, WoW Forever)
  - Priest: CLOSE, CAST (to 30), OOR. Result: PASS (owner, 2026-11-25, WoW Forever)
  - Shaman: MELEE, SHOCK (to 20), CAST (to 30), OOR. Result: PASS (owner, 2026-11-25, WoW Forever)
  - Mage: CLOSE, BLAST (to 20), CAST (to 30, Frostbolt), LONG (to 35, Fireball), OOR. Result: PASS (owner, 2026-11-25, WoW Forever)
  - Warlock: CLOSE, DRAIN (to 20), CAST (to 30), OOR. Result: PASS (owner, 2026-11-25, WoW Forever)
  - Druid: MELEE (in Cat or Bear Form), RANGE (to 30, caster form), OOR. Result: PASS (owner, 2026-11-25, WoW Forever)
- **BANDS-15. Every Retail class's own set (Retail).** As BANDS-14, each class on a new profile:
  - Warrior: MELEE, CLOSE, CHARGE (8–25), RANGE (to 30), OOR. Result: PASS (owner, 2026-11-25, Retail)
  - Paladin: MELEE, HAMMER (to 10, Hammer of Justice), RANGE (to 30), OOR. Result: PASS (owner, 2026-11-25, Retail)
  - Hunter: MELEE, RANGED, OOR, as before. Result: PASS (owner, 2026-11-25, Retail)
  - Rogue: MELEE, STEP (to 25, Shadowstep; an Outlaw without it reads the yards), RANGE (to 30), OOR. Result: PASS (owner, 2026-11-25, Retail).
    For an Outlaw, superseded by BANDS-49: it has a set of its own (RangeMaster#25).
  - Priest, Mage, Warlock: CLOSE, CAST (to 40), OOR, named after the class. Result: PASS (owner, 2026-11-25, Retail)
  - Death Knight: MELEE, FREEZE (to 15, Mind Freeze), RANGE (to 30), OOR. Result: PASS (owner, 2026-11-25, Retail)
  - Shaman: MELEE, SHEAR (to 30, Wind Shear), CAST (to 40), OOR. Result: PASS (owner, 2026-11-25, Retail)
  - Monk: MELEE, RANGE (to 40), OOR. Result: PASS (owner, 2026-11-25, Retail)
  - Druid: MELEE, BASH (to 13, Skull Bash in Cat or Bear Form), RANGE (to 40), OOR. Result: PASS (owner, 2026-11-25, Retail).
    For Balance and Restoration, superseded by BANDS-49: they have a set of their own (RangeMaster#25).
  - Demon Hunter: MELEE, BLADE (to 15, Felblade if talented), RANGE (to 30), OOR; a Devourer's new
    profile still starts on Caster 40, with the Demon Hunter set second in its list. Result: PASS (owner, 2026-11-25, Retail).
    For a Devourer, superseded by BANDS-47: its new profile holds the Devourer set alone (RangeMaster#25).
  - Evoker: CLOSE, CAST (to 25), OOR. Result: PASS (owner, 2026-11-25, Retail)
- **BANDS-16. The tier roles in the editor (both clients).** On any band set, pick Spell on a band →
  **Role** lists Melee, Ranged, Friendly, then `10 yd tier` to `30 yd tier`; pick `10 yd tier` on a
  paladin → the read-out names a 10 yd spell; on a class with no 10 yd list → `Not learned: using
  <yards> yd`. The heading reads `(Spell: 10 yd tier)`. Result: PASS (owner, 2026-11-25, both clients)
- **BANDS-17. An existing profile is kept (both clients).** Log in on a profile saved before this build
  → its band sets, their order, names, edges and rules are exactly as they were: no class set is added
  and none is rewritten. Applying the **Ka0s** preset there creates the class's own set and puts the
  displays on it. Result: PASS (owner, 2026-11-25, both clients)

BANDS-18 to BANDS-25 are the band set manager (RangeMaster#21, the owner's six asks of 2026-11-25 and the
two picks they accepted; `docs/superpowers/specs/2026-11-25-band-set-manager-design.md`). Run them on
both clients, on a profile with at least two band sets of your own and one container on each. Where a
check names Paladin, use your own class's set and preset.

- **BANDS-18. Delete sits beside the picker** ("There is no option to delete a band set").
  Band sets → the header reads the picker, then **New band set…**, **Duplicate band set**, **Copy bands from…** and
  **Delete band set…**, and the General tab has none of them (only Name, Match band by, the Unknown range rows and
  `Used by:`). **Delete band set…** on a set with a container → it asks, naming the set; Yes → the set is gone,
  `Deleted band set '...'.` in chat, its container now on the default set, and the picker on the set
  after it. Delete down to one set → **Delete band set…** is grayed. Result: PASS (owner, 2026-11-25); pass (owner-marked 2026-12-10)
- **BANDS-19. Add band and Remove band side by side** ("Add band and remove band should be next to
  each other"). Bands → **Add band** and **Remove band** share one row under the rail, Remove band on
  the right; neither is among the selected band's own controls. Select band 2, **Remove band** → band 2
  is gone and the band after it is selected; **Add band** → a new band is split off the last one and
  selected. Remove bands down to one → **Remove band** is grayed. Result: PASS (owner, 2026-11-25)
- **BANDS-20. Every class preset is listed** ("I want to be able to see all the class specific band
  sets"). Open the picker → three group rows in the skin's heading color, **Your band sets**,
  **Shipped presets · Classes** and **Shipped presets · General**, none of which can be chosen. Your sets come first, the default one
  `(default)`. Classes lists every class this client has (13 on Retail, 9 on WoW Forever, Hunter among
  them), each name in its class color and yours `(your class)`. General lists Melee / Ranged, Caster 40
  and Healer. Nothing in the profile changed by opening it (`/rm bands` lists only your own sets).
  Result: PASS (owner, 2026-11-25). Since RangeMaster#25, Retail's Classes list also has Outlaw, Caster
  Druid and Devourer, each under its class.
- **BANDS-21. A new set from a shipped preset** ("a way to setup a new band set using one of the
  shipped prebuilt band sets"). **New band set…** → a dialog: Name, then Start from with **A shipped preset**
  picked and its dropdown on your class, **A copy of one of my sets** and **Blank: one open-ended band**.
  Pick the Mage preset → the name follows (`Mage`, or `Mage 2` when taken); **Create** → `Made the band
  set '...'.`, the picker on the new set, its bands the Mage preset's and the line under the picker
  `From the Mage preset`. Again with **A copy of one of my sets** → a copy of that set, sounds included;
  with **Blank** → one band from 0 yd with no limit and no line under the picker. Cancel, Escape and the
  close mark each close the dialog with nothing made. Result: PASS (owner, 2026-11-25)
- **BANDS-22. Modified, then Restore** ("If i modify a class specific, can i restore it"). On your
  class's set (made from its preset) change band 2's Label and the Match band by → the line under the
  picker reads `From the Paladin preset · modified (match rule, band 2 label)` and the picker row
  `Paladin (default) · modified`; **Restore Paladin preset…** is enabled (it is grayed on a set that
  matches its preset). Click it → the dialog lists `Match rule: ... -> ...` and `Band 2 label: ... -> ...`,
  with **Keep my sounds** ticked. Put a sound on band 1 first, **Restore** → `Restored 'Paladin' to the
  Paladin preset. /rm bands undo puts it back.`, the bands back as shipped, band 1 keeping its sound, the
  line back to `From the Paladin preset` and the button grayed. The set's name and its containers did
  not change. Result: PASS (owner, 2026-11-25)
- **BANDS-23. Copy bands from another set** ("There needs to be a way to copy a bandset from
  another"). On a set of yours, **Copy bands from…** → Into names it; From lists your other sets, then
  every preset; **Bands** is ticked and grayed, **Sounds on enter** ticked, **Match rule and unknown
  label and color** clear; the summary reads `<this>'s N bands are replaced by <source>'s M. Its name
  and the containers using it stay.` and follows the From pick. **Copy** → `Copied the bands of '...'
  into '...'. /rm bands undo puts them back.`; the bands are the source's, the name and the containers
  unchanged, the match rule unchanged. A set never lists itself under From. Result: PASS (owner, 2026-11-25)
- **BANDS-24. A shipped preset is read-only** (the owner's two picks). Pick **Shipped presets ·
  Classes → Warrior** → the line under the picker reads `A shipped preset: read-only. Make it yours to
  use it on a container or to edit it.` beside **Use this preset…** and **Copy into a set of mine…**;
  both tabs show the Warrior bands with every control grayed; **Duplicate band set**, **Copy bands from…** and
  **Delete band set…** are grayed and **New band set…** is not; the header **Defaults**, `/rm set bandSet.matchBy min`
  and `/rm reset bandSet.matchBy` each print `A shipped preset is being viewed, and it is read-only: ...` and change nothing.
  **Use this preset…** → the New dialog with the Warrior preset picked and the name `Warrior` (or `Warrior 2`) prefilled. **Copy into a set
  of mine…** → Copy bands from with Warrior as the source and a dropdown of your sets under Into. No
  container's Band set dropdown lists the preset. Result: PASS (owner, 2026-11-25)
- **BANDS-25. Undo** (the spec's Undo). Modify and Restore a set as in BANDS-22, then type `/rm bands
  undo` → `Undone: 'Paladin' is back as it was.`, the label and match rule back as you had them and the
  line reading `· modified` again. Copy bands into a set as in BANDS-23, edit another set, then `/rm bands
  undo` → only the copied set goes back; the other set keeps its edit. `/rm bands undo` again → `Nothing to undo: ...`. Copy into a
  set, delete it, then `/rm bands undo` → `Nothing to undo: that band set has been deleted since.`
  Switch profile after a copy → `/rm bands undo` has nothing to undo, and an open dialog closed. Result: PASS (owner, 2026-11-25)

BANDS-26 to BANDS-30 are the band set per character (the owner's report of 2026-11-26;
`docs/superpowers/specs/2026-11-26-band-set-per-character-design.md`). Run them with two characters of
different classes, for example a paladin and a hunter, on one profile (Profiles → both on **Default**).

- **BANDS-26. Two characters keep their own pick** ("Band set selection for a single Ace3 profile
  should be tied to the character you are on"). On the paladin, Containers → a container → General →
  **Band set** → pick **Caster 40**. Log out and onto the hunter on the same profile, then open the same
  container. **Band set** reads **Default band set (Hunter)**, and the display draws the Hunter set's
  bands. Pick **Healer** there. Log back onto the paladin. **Band set** still reads **Caster 40**.
  `/rm get container.bandSet` on each character prints its own pick. Result: not run
- **BANDS-27. A character's own class set is its default.** On the hunter, set **Band set** to
  **Default band set (Hunter)** → the display uses the Hunter set. Band sets → the picker marks
  **Hunter (default)**. On the paladin it marks **Paladin (default)** on the same profile. A class whose
  set this profile lacks (a third character, for example a rogue or a mage on the paladin's profile)
  reads **Default band set (Melee / Ranged)**, never Paladin, and the Band sets picker marks
  **Melee / Ranged (default)**. A container whose own set is a generic one (Caster 40) reads **Default
  band set (Caster 40)** there. Result: not run
- **BANDS-28. The upgrade keeps your pick.** Before updating, note each container's Band set on the
  character you play most. Update, then log in on that character first → every container still reads the
  set you noted. If it was another class's set (the Paladin set on a hunter), it reads **Default band
  set (Hunter)** instead. Then log in on a second character of another class → its containers on the
  first character's class set read its own class set. Known trade-off: a generic set (Caster 40) chosen
  before the update goes to whichever character logs in first; if that is not the character that chose
  it, the chooser reads its own class set and has to pick Caster 40 again. Result: not run
- **BANDS-29. A deleted set falls back on every character.** On the paladin, pick a set of your own
  (**New band set…** → Melee / Ranged, named `Test`) as a container's Band set; do the same on the hunter. On
  the paladin, Band sets → `Test` → **Delete band set…** → Yes → the container reads **Default band set
  (Paladin)**. Before deleting, the General tab's Used by line on the paladin ends **1 other
  character(s)**: the hunter's pick, which the delete clears too. Log onto the hunter → it reads
  **Default band set (Hunter)**, with no error. Result: not run
- **BANDS-30. The Friendly band set is the character's.** Apply the **Expert** preset on the paladin →
  **Friendly band set** reads **Healer**. On the hunter, set **Friendly band set** to **Same as Band
  set** → a friendly target draws the hunter's Band set. Log onto the paladin → **Friendly band set**
  still reads **Healer**. Profiles → copy **Default** into a new profile on the hunter → its picks come
  along. Reset that profile → its displays read the defaults, with no error. Result: not run

BANDS-31 to BANDS-40 are the band set assigned to each character (the owner's round 4 of 2026-11-26;
Ka0sAddonsCommonTasks `docs/2026-11-26-OWNER_FEEDBACK_ROUND4/`, R4-RM-01 and R4-RM-02). Run them with a
paladin and a hunter, as BANDS-26, on a NEW profile made for the run unless a check says otherwise.

- **BANDS-31. A new profile holds one set** ("Only bandsets that have been assigned to a character
  should show up in 'Your band sets'"). On the paladin, Profiles → New profile `SmokeR4` → Band sets →
  the picker opens on **Paladin (default)**, and **Your band sets** lists Paladin alone. **Shipped
  presets · Classes** and **Shipped presets · General** still list every preset. Under the picker the
  last button reads **This character's band set**, disabled. Result: owner reported pass (2026-12-25)
- **BANDS-32. The hunter is assigned its own set, and the page shows it** ("the right class specific
  bandset should be assigned to that character"). Log onto the hunter, Profiles → **SmokeR4** → Band
  sets → the picker opens on **Hunter (default)**, not Paladin, and **Your band sets** lists Paladin,
  Hunter. Containers → a container → General → **Band set** reads **Default band set (Hunter)**, and
  the display draws the Hunter set's bands. `/rm get container.bandSet` reads 0 (no pick). Result: owner reported pass (2026-12-25)
- **BANDS-33. Swaps and a /reload change nothing.** On the hunter, switch Profiles to another profile
  and back to **SmokeR4**, `/reload`, log onto the paladin and back onto the hunter → each time the
  hunter opens on **Hunter (default)** and the paladin on **Paladin (default)**, and no set is added to
  **Your band sets**. On Retail, change the hunter's specialization → still Hunter. Result: owner reported pass (2026-12-25)
- **BANDS-34. A manual pick persists** (the owner: "One per character"). On the hunter, pick
  **Shipped presets · General → Caster 40** → **Use this preset…** → Create → under the picker click
  **Use for this character** → chat prints `'Caster 40' is now this character's band set on this
  profile.`, the picker marks **Caster 40 (default)**, the button turns to **This character's band
  set** (disabled), and every container with **Band set** on **Default band set (…)** now reads
  **Default band set (Caster 40)** and draws its bands. A container whose **Band set** you chose by
  hand keeps it. `/reload`, swap characters and back → still Caster 40 on the hunter; the paladin still
  reads Paladin. Result: owner reported pass (2026-12-25)
- **BANDS-35. Deleting an assigned set reassigns it, never re-creates it.** On the paladin, Band sets →
  **Caster 40** → the General tab's Used by line ends **1 other character(s)** (the hunter's
  assignment) → **Delete band set…** → Yes. Log onto the hunter → its containers read **Default band set
  (Paladin)**, the first set (the delete moved the assignment where the containers went), no error,
  and Caster 40 is not back in **Your band sets**. Pick **Hunter** → **Use for this character** → the
  hunter reads Hunter again. Still on the hunter, make **Melee / Ranged** yours (Shipped presets ·
  General → **Use this preset…** → Create), then Band sets → **Hunter** → **Delete band set…** → Yes → the
  hunter's containers read **Default band set (Melee / Ranged)**, never Paladin (a character deleting
  its own set never lands on another class's). Result: owner reported pass (2026-12-25)
- **BANDS-36. The Ka0s preset uses the character's set.** On the hunter, rename the Hunter set `My
  bands` (Band sets → General → Name), then General → Presets → **Ka0s** → Apply → the four displays and
  the target plate use `My bands`, no second Hunter set appears, and **Your band sets** gains Healer
  (the friendly set). Result: owner reported pass (2026-12-25)
- **BANDS-37. An existing profile is kept** (the owner: "New profiles only"). Log in on a profile made
  before this build (SmokeTest4) → **Your band sets** still lists every set it had (Paladin, Melee /
  Ranged, Caster 40, Healer, Hunter), in the same order, none removed. On the hunter the picker opens
  on **Hunter (default)**. A third class (a rogue or a mage) logging in there gets its own class set
  added and marked `(default)`, never Melee / Ranged. Result: owner reported pass (2026-12-25)
- **BANDS-38. A Devourer (Retail, Demon Hunter in the Devourer spec; skip without one).** Log in as the
  Devourer on a new profile → **Your band sets** lists Caster 40 alone, marked `(default)`. On a
  profile a paladin made, its first load adds Caster 40 and assigns it, not the Demon Hunter set.
  Respec to Havoc → still Caster 40. Result: owner reported pass (2026-12-25). Superseded by BANDS-47:
  a Devourer starts on its own set, and an unedited set follows the spec (RangeMaster#25).
- **BANDS-39. A profile copy carries the assignments; a reset forgets them.** On the hunter (assigned
  Caster 40 or Hunter on SmokeR4), Profiles → new profile `SmokeR4b` → Copy from **SmokeR4** → the Band
  sets page opens on the same set, marked `(default)`. Reset `SmokeR4b` → **Your band sets** holds the
  hunter's class set alone, `(default)`, and the paladin, switching to `SmokeR4b`, gets its own Paladin
  set assigned on its load. Result: owner reported pass (2026-12-25)
- **BANDS-40. Use for this character on a profile older than the band set per character.** Log in on a
  profile made before the band set per character (SmokeTest4, or your main profile), on the character
  that loaded it first after that upgrade → Containers → a container on the profile's old set → **Band
  set** names that set (the upgrade pinned it as this character's pick). Band sets → pick another set
  of yours → **Use for this character** → that container, and every other one that was on the old set,
  now reads **Default band set (<the new set>)** and draws its bands. A container on any other set keeps
  it. Log onto a second character → its containers are unchanged. Result: owner reported pass (2026-12-25)

BANDS-41 to BANDS-44 are the band set picker's looks and the one auto-created set (the owner's round 5
of 2026-11-26; Ka0sAddonsCommonTasks `docs/2026-11-26-OWNER_FEEDBACK_ROUND5/`, R5-RM-01 to R5-RM-04).
Check each under Ka0s Default and one other skin (Obsidian, or WoW Forever on Forever).

- **BANDS-41. The group rows stand out** ("Make the category headers more obvious (larger font,
  background color, etc)"). Band sets → open the **Band set** picker → **Your band sets**, **Shipped
  presets · Classes** and **Shipped presets · General** each draw larger than the rows under them,
  flush left, in the heading color, with **no colored band behind them** (R6-RM-01, the owner's round 6
  of 2026-11-27: "remove that yellow band from headers, looks ugly"), and clicking one changes nothing.
  **New band set…**, **Copy bands from…** and **Restore** → their preset dropdowns show their group rows the
  same way, with no band. Close the panel, open another addon's settings dropdown (any AceGUI one) →
  its rows are the normal size. Result: owner reported pass (2026-12-25)
- **BANDS-42. Your class sets wear their class color** ("Color code your band sets which are spawned
  from a class reset by that class color"). On the paladin, Band sets → the picker → under **Your band
  sets**, **Paladin (default)** is in the paladin's pink, as **Paladin (your class)** is under the
  classes. Pick **Shipped presets · Classes → Warrior** → **Use this preset…** → Create → the new
  Warrior set is in the warrior's tan; rename it (General → Name) and change a band's label → still
  tan, now tagged `· modified`. Make **Caster 40** yours the same way → it stays plain white. The
  closed picker shows the chosen set in its color too. Result: owner reported pass (2026-12-25)
- **BANDS-43. The general presets have colors of their own** ("Give unique non class colors for
  Shipped Presets"). The picker → **Shipped presets · General** → Melee / Ranged reads lime, Caster 40
  rose and Healer aqua: none looks like any class color above it, and no two match. **New band set…** → its
  preset dropdown shows them the same. Result: owner reported pass (2026-12-25)
- **BANDS-44. Only the class's set is made for you** ("Why is Healer a 'your bandset' preset for my
  level 11 retribution paladin? it should only be there if i create it - only that should get auto
  created is the class one"). On the paladin, Profiles → New profile `SmokeR5` → the first-run preset
  picker → pick **Ka0s** → **Apply** → Band sets → **Your band sets** lists **Paladin (default)**
  alone, no Healer. Containers → Target → **Friendly band set** reads Same as Band set; target a
  friendly player → the Paladin bands. General → Presets → **Apply Expert…** → still Paladin alone.
  Now Band sets → **Shipped presets · General → Healer** → **Use this preset…** → Create, and apply
  **Ka0s** again → Target, Focus and Mouseover read **Healer** for friends, Pet does not, and no second
  Healer set appears. On **SmokeTest5** (the profile from the report) the old Healer set is still
  there: no update removes it (it cannot be told from one you made); delete it by hand if you want it
  gone, and the three displays read Same as Band set for friends after. Result: owner reported pass (2026-12-25)
- **BANDS-46. The header's acts name their noun, and three tooltips (settings review 2026-12-30, D-15
  and D-16).** Band sets → the header reads the picker, then **New band set…**, **Duplicate band set**,
  **Copy bands from…** and **Delete band set…**, all on one row and each label whole, at the settings
  window's usual size and in the skin you use; the picker still shows the set's name. General: hover
  **Match band by** → `Default: Upper bound (farthest range).`, and **Unknown label** → its default.
  Bands: hover a band's **Label** → *The band's name, which Show band label draws.* **Fail:** a button
  wrapped to a second row or cut off. Result: pass (the owner's word, 2027-01-01)
- **BANDS-47. A shipped set follows your spec (Retail; a Demon Hunter, a Rogue or a Druid).** On a
  character whose band set is unedited, change to Devourer (or Outlaw, or Balance) → the display and
  Band sets use **Devourer** (Outlaw, Caster Druid), marked `(default)`, with no /reload. Change back →
  the Demon Hunter (Rogue, Druid) set is used again. Result: pass (owner, 2027-01-01: Devourer and Vengeance Demon Hunter)
- **BANDS-48. Your own set stays.** Edit one band's label on the set in use, change spec → the set does
  not change. Restore the preset, press **Use for this character** on any set, change spec and /reload →
  that set is still the one in use. With `/rm debug on`, a spec change that leaves the set writes one
  `[BandSets] spec <id>: band set <n> stays, not <preset>:` line with the reason, and `/rm diagnostics`
  gives the same reason after `follows the spec=no:`. Result: pass (the owner's word, 2027-01-01)
- **BANDS-49. The labels of Outlaw and the caster Druids (Retail).** An Outlaw's set has MELEE, RANGE and
  OOR and never says STEP; a Balance or Restoration Druid's has MELEE, RANGE and OOR and never says
  BASH. Result: pass (the owner's word, 2027-01-01)

## Presets

- **PRESET-1. First-run picker.** On a new profile the **Choose a preset** window opens above the
  center, the containers unlocked and test mode on (its two toggles say so), and Simple's four
  displays already on screen with the status line showing, no pick needed. The dropdown lists five:
  Simple, Intermediate (Range Text), Intermediate (Range Numbers), Advanced, Expert. Pick **Expert**
  → six displays; pick **Simple** → four, and the Band sets page lists no Healer set Expert's pick
  made. In every preset each unit sits at the same home: target and focus side by side below the
  center, pet and mouseover under them, the two nameplate containers (each beside its preview
  nameplate) in a third row; no two drag strips overlap. **Not now** → your own displays are back, test mode off, the lock as it was,
  then the skin picker opens. On another new profile pick **Intermediate (Range Text)** and **Apply** → kept with
  no confirm on an empty profile, displays locked, test mode off. The window does not return after a
  `/reload`; `/rm preset` opens it again. Entering combat while a pick is previewed puts your own
  displays back; entering combat before it shows holds it until combat ends. The gear opens General
  → Presets. Result: PASS (owner, 2026-11-24, both clients)
- **PRESET-2. Apply on an empty profile.** With no container, **Apply Simple…** → applied at once, no
  confirm: four containers (Target, Focus, Pet, Mouseover) free on screen, and a chat line naming
  `/rm preset undo`. Result: PASS (owner, 2026-11-24, both clients)
- **PRESET-3. Apply over containers, then Undo.** With containers, **Apply Expert…** → a confirm
  naming the preset and how many displays it replaces; **Cancel** changes nothing; **Apply** leaves
  six containers (target, focus, pet and mouseover free on screen, target on its own plate, one on
  every other plate, friend or foe). **Undo last preset** puts the earlier ones back. Result: PASS (owner, 2026-11-24, both clients)
- **PRESET-4. What each preset shows.** (Every preset container shows for any unit, friend or foe:
  target a friendly player and every display still shows; in Expert and Ka0s target, focus and
  mouseover read the Healer set on friends. Every preset container on a nameplate attaches to
  the cast bar while casting, at offsets 0.) Ka0s: five containers, target, focus, pet and mouseover
  with the number above the band name (stacked, not one line) and no border or background (the
  only preset without the faint frame), on the class's own band set (Hunter on a hunter, even
  when another set is the default), shown for any unit, the Healer set on
  friends for target, focus and mouseover, no sound (only Expert sounds), and the target plate showing the
  number alone. Apply each in turn from General → Presets; every one puts
  target, focus, pet and mouseover free on screen at their homes, each with its name (Target, Focus,
  Pet, Mouseover) as a caption above its border, on a faint band-tinted background with a faint
  border, and differs only in what they show: Simple a matte dot; Intermediate (Range Text) the
  band's name (MELEE, LONG, ...); Intermediate (Range Numbers) the range number; Advanced dot, number
  and name; Expert all three with spell chips, plus the two nameplate containers (shown out of
  combat too: target a hostile mob out of combat → the target-plate container shows under its plate,
  and every other plate, friendly ones too, wears a dot; no caption on either),
  the out-of-range chime on target and the Healer set as the friendly override on target, focus and
  mouseover. `/rm preset text`, `/rm preset numbers` and `/rm preset expert` reach the same; `/rm
  preset intermediate` prints the usage line. Result: PASS (owner, 2026-11-24, both clients)
- **PRESET-5. The dropdown's selected row stands apart (FB2-RM-01, amended by FB2-RM-02 for the
  owner's ruling of 2026-11-24: gold in every skin; LibKa0s v1.113.0, WidgetsDropdown minor 4;
  skinning-§4 *A selected entry reads apart*, standard v2.120.0).** `/rm preset`, pick
  **Intermediate (Range Text)**, then open the dropdown again → its row is Ka0s Default's gold and
  plainly a different color from the five other rows. `/rm skin`, choose **Azeroth**, then
  **Obsidian**, and open the dropdown again under each → the selected row is the same gold in both,
  not the skin's accent and unlike the other rows. On WoW Forever, under the default **WoW Forever**
  skin → the selected row is gold too, not the skin's tan accent. Put the skin back when done.
  **Fail:** a selected row the same color as the rows around it, or in a skin's accent rather than
  gold. Result: owner reported pass (2026-12-25)
- **PRESET-6. No note sits flush on the control under it (LibKa0s#127, v1.129.0's `TextRow{gapBelow}`).**
  General > **Presets** → each card's last item line has the same 8 px gap above its **Apply …** button
  that a settings row has above the next one. Containers > Display > **Layout** → the element order's
  note has that gap above the drag list; on Containers > General > **General** for a single-unit
  container, the Sounds note has it above Duplicate container (the Dot tab's no-style note is gone: the
  2026-12-09 settings rework hides the Style subsection for Bar and Spell icon). **Fail:** a line of
  text touching the button, the list or the acts. Result: pass (owner-marked 2026-12-10)
- **PRESET-7. The picker never opens under a sweep, and leaves Test mode as it found it (test-sim
  2026-12-26, TS-1 and TS-2).** Retail, then WoW Forever. On a new character (so the first-run picker is
  owed after login; a new profile on an old character asks at once instead), type `/rm sim` within 5 s
  of the world loading → the sweep plays and no preset picker appears over it; `/rm sim off` → the
  picker appears a moment later, once. With the sweep running again, `/rm preset` → one gray line
  (cannot open the preset picker while Sim mode runs) and nothing previewed or changed on screen. Then
  on another new character tick Test mode within 5 s of login; when the picker comes, close it with
  **Not now** → Test mode stays on (its amber strip and the placeholder ranges stay). **Fail:** a picker
  over the sweep's cyan strip, a first-run picker that never comes after the stop, or Test mode off after
  Not now when you had turned it on. Result: ruled passed (owner, 2026-12-26)
- **PRESET-8. The preset picker over the skin picker turns Test mode off at its close (test-sim
  2026-12-30, TS-2; fixed in c102b25).** On a profile you have used before, with Test mode off, `/rm skin`
  → the skin picker opens and every display shows its placeholder under the amber strip. `/rm preset` →
  the skin picker goes away and the preset picker shows, the displays still in test mode. **Not now** →
  the preset picker closes, Test mode is off (the Master controls box is clear, no amber strip) and your
  displays read live ranges. **Fail:** Test mode still on after **Not now**, both pickers on screen at
  once, or a Lua error. Result: pass (the owner's word, 2027-01-01)
- **PRESET-9. The cards' lines, and Undo with no heading (settings review 2026-12-30, D-6).** General →
  **Presets** → six headings, one per card; **Undo last preset** stands last with no *Undo* heading over
  it. The Advanced card reads `Dot, range number and band label`, and the Expert card `Target on its own
  nameplate, and a dot on every other plate, friend or foe`. **Fail:** a seventh heading, or a plus sign
  in a card's lines. Result: pass (the owner's word, 2027-01-01)

## Anchors

Set a container's placement on Containers → General → Position (**Attach to**, then the rows under
it), or from chat with `/rm set container.anchor.mode frame` (`screen`, `frame`, `nameplate`,
`cursor`). Each check is a row of the matrix: run it on both clients and fill both cells.

- **ANCHOR-1. Free on screen.** With no focus and no mouseover, `/rm unlock` → every container shows
  (focus and mouseover on the placeholder range, a `nameplates` one through its stand-in, no amber
  strip); entering combat puts each back on its own visibility rules, leaving combat shows them again,
  `/rm lock` hides the ones with no unit. A drag strip (name, then ?, gear, X) shows above every
  container: the gear opens it on the Containers page, the X disables it with one chat line. Drag a
  free-on-screen one, then `/reload` → it is where it was dropped. With the Expert preset and its
  mouseover container set to Cursor, the mouseover (cursor) and target-plate containers sit still at their screen points while unlocked,
  not on the cursor or a plate, and drag; each container on a nameplate (and the `nameplates`
  stand-in) sits beside a red preview nameplate named for whose plate it stands for, its drag strip
  above the plate, and dragging the strip moves both; a container on a unit frame stays on it with
  its name grayed and does not drag (its Position tab reads Unit frame anchor point, This container
  anchor point, X offset, Y offset, and each moves it on the frame); the `nameplates` stand-in wears one strip, a real plate's instance none.
  With Test mode on, each drag strip ends in TEST and no amber strip shows beside it; `/rm lock`
  brings the amber strip back on each display (Sim mode: SIM, the cyan strip). Entering combat
  puts the cursor container back on the cursor and drops the strips of the non-screen ones.
  `/rm lock` hides the strips; in combat a drag does not start. `/rm resetposition` puts them back
  near the center.
- **ANCHOR-2. Blizzard unit frames.** Target, focus and pet containers on Unit frames from Blizzard sit
  just above TargetFrame, FocusFrame and PetFrame; a mouseover container on a unit frame follows the
  cursor (mouseover has no frame). On WoW Forever, a client with no focus frame leaves the focus
  container hidden with one `[Anchor]` debug line, and no error.
- **ANCHOR-3. EllesmereUI unit frames.** With EllesmereUI Unit Frames enabled and its target, focus
  and pet frames on, Unit frames from EllesmereUI → each sits on EllesmereUI's frame from login, with
  no `/reload`. With EllesmereUI off, the container is hidden and the console shows one `[Anchor]`
  line.
- **ANCHOR-4. Custom frame, missing, and combat.** Type a frame name that does not exist in Frame
  name → hidden, one `[Anchor]` line. Enter combat with a container waiting for a frame that loads
  late → no `ADDON_ACTION_BLOCKED`; it attaches after combat. Changing a unit-frame container's
  offset in combat moves it after combat, not during.
- **ANCHOR-5. Own nameplate.** A target container on Nameplate sits under the target's plate, follows
  a retarget, hides when the plate leaves the screen, and comes back with it. Unlocked, it sits
  under its preview nameplate instead; changing Nameplate anchor point, This container anchor point
  or the offsets moves it against the preview at once, and `/rm lock` with a target puts it on the
  real plate in the same place. In Test mode, locked, the container on the target's plate wears the
  amber strip on its top edge and BugSack shows no *Can't measure restricted regions* error.
- **ANCHOR-6. All nameplates.** An All nameplates container draws on every hostile plate in a pack
  and on none of the friendly ones; with Friendly nameplates too on, friendly plates too. Pulling a
  pack and killing it (plates recycling fast) raises no error. In an instance, friendly plates
  (forbidden) draw nothing and raise nothing. On WoW Forever, a plate's container appears on the
  plate, not at the screen's corner, when the plate first shows.
- **ANCHOR-7. Cursor.** A mouseover container on Cursor follows the cursor while hovering a unit and
  hides when hovering nothing; with the UI scale changed, it stays on the cursor; its X and Y offset
  rows move it relative to the cursor.
- **ANCHOR-8. Frame picker.** `/rm pick` (or **Pick on screen**) → an outline follows the named frame
  under the cursor; Enter attaches the selected container to it (`Attached to <name>.`), with
  Unit frames from set to Custom frame (by name); Escape cancels; a mouse click during a pick reaches
  only the game (it neither picks nor cancels); entering combat ends it with no error; starting it in
  combat prints one gray line.
- **ANCHOR-9. All nameplates except target.** Beside a container on the target's own plate, an All
  nameplates except target container draws on every hostile plate but the target's, so the two never
  stack on one plate; retargeting moves the gap to the new target's plate at once, the old target's
  plate gets its copy back, and clearing the target puts a copy on every hostile plate. Expert's
  every-plate container uses this unit.
- **ANCHOR-10. The drag strip's marks (LibKa0s v1.107.0).** `/rm unlock` → each container's drag
  strip reads, left to right at its right end, `?`, gear, X, packed close together; at rest the three
  take the tint of the settings window's title-bar marks, and under the pointer the `?` and the gear
  light the header's hover color and the X lights red, as the settings window's close does. Hovering
  the strip, the `?`, the gear or the X opens its tooltip centered above the strip (below it only
  near the top of the screen), never beside it: the gear's says it opens this display's settings, the
  X's says it disables the display, keeps its settings and names Enable on the Containers page.
  Click the gear → the settings panel opens on Containers with that display selected. Click the X →
  that display disappears with one chat line; on Containers its Enable is off and every other
  setting is as it was; turning Enable back on brings it back where it was, looking the same.
- **ANCHOR-11. The cast bar part, and strata on a plate.** Run it with EllesmereUI Nameplates on, its
  Casts In Front of Nameplates (Cast Overlay) first off, then on, and once with EllesmereUI
  Nameplates off (Blizzard plates).
  1. A target container on Nameplate and an All nameplates container: Containers → Position →
     On the nameplate shows **Attach to part** for both, offering Nameplate, Cast bar and Cast bar
     while casting, else nameplate (and not for a container on screen, a unit frame or the cursor).
     **Nameplate** (the default): each sits under its plate's health bar, as before.
  2. **Cast bar** → each sits under its plate's cast bar (TOP to BOTTOM, 2 px), not under the health
     bar; with the cast bar hidden between casts it stays in the same place and does not jump. The
     same with Cast Overlay on (the bar lifted out of the plate) and on Blizzard plates (the game's
     own cast bar). Retarget, pull a pack and kill it (plates recycling): each copy stays on its own
     plate's cast bar, no error.
  3. **Cast bar while casting, else nameplate** → between casts each sits under its plate; the moment
     the mob starts a cast or a channel its copy drops under the cast bar, and when the cast ends,
     is interrupted (kick it) or fails, it goes back under the plate, with no lag of a frame or more
     and no flicker on the other plates. In combat, in a pack where several mobs cast at once, each
     copy follows its own mob. Target a mob that is already casting → the target container appears
     on the cast bar. !!AddonProfiler shows Range Master's cost only as casts start and stop, none per frame. On WoW Forever (no
     cast read in the client) the same, and a plate that comes into view mid-cast starts on the bar.
  4. A plate with no cast bar EllesmereUI or the game knows of (a friendly name-only plate with
     Friendly nameplates too) keeps its copy on the plate under every choice, no error.
  5. Frame strata **Background** on a container on a plate, a cast overlapping it: with Cast
     Overlay **on**, the cast bar draws over the container; record what draws with Cast Overlay
     **off** (expected: the container over the bar; see `docs/known-limitations.md`).
     Then Frame level **1** with Background, Cast Overlay off, and record again. The probe below,
     with the target's plate casting, records the numbers:
     `/run local p=C_NamePlate.GetNamePlateForUnit("target") local e=EllesmereNameplates_NS and EllesmereNameplates_NS.plates[p.namePlateUnitToken] print(p:GetFrameStrata(),p:GetFrameLevel(),e and e.cast:GetFrameStrata(),e and e.cast:GetFrameLevel())`
  6. Frame level: two screen containers overlapping in one strata, the older one on **1** → it draws
     under the newer Auto one; **100** → over it; **0** → back to Auto. Changing Frame strata on a
     container with every element on keeps the number, text and chips over the fill and the border
     (nothing drops behind the background).
- **ANCHOR-12. The preview nameplate keeps a nameplate's look.** A target container on Nameplate,
  `/rm unlock`: the red preview nameplate beside it has a dark ground, a black edge, a red health
  fill and the client's small white name line. General → Skin → pick each of two other skins (say
  WoW Default, then a dark one), with Ignore fonts off: the container beside it repaints in each
  skin, the preview nameplate does not change at all (skinning-§9 Preview stand-ins, owner U-24,
  2026-11-20). Result: PASS (owner, 2026-11-24, both clients)
- **ANCHOR-13. A right-click anywhere on the drag strip opens what its gear opens (SRC-RM-01, LibKa0s
  v1.111.0; standalone-windows *A right-click opens what the gear opens*, standard v2.118.0).** Two
  screen containers, `/rm unlock`, out of combat, the settings closed. Right-click the second
  container's strip (its name) → the settings panel opens on Containers with that display selected,
  exactly where a left click on its gear lands. Close the panel and right-click the strip's `?`, then
  the gear, then the X → each opens the same page on the same display, and the X's right-click
  disables nothing. Repeat on the first container's strip → it is the one selected. Fail: a right-click
  that opens another page or display, opens nothing, or disables the display. Result: owner reported pass (2026-12-25)
- **ANCHOR-14. The drag strip is placed by the library (PS-RM, LibKa0s#120 place spec).** A screen
  container and a target container on Nameplate, `/rm unlock`, out of combat. Each strip (name, ?,
  gear, X) sits centered 2 px above its display, as wide as the display, or as its own name and
  marks where the display is narrower (a wide display now gets a strip as wide as it). Give the
  screen container an outside-top caption (Display → Text → Label, Position Outside top): the strip sits 2 px over
  the caption, never on it. The nameplate container's strip sits over the red preview nameplate and
  its name line. Change the screen container's layout so it grows (add an element, or Fixed size and
  a larger width): the strip follows the new width at once. Drag each by its strip, then `/reload`
  → each is where it was dropped (the save is unchanged), and the gear and a right-click still open
  the Containers page on that display (ANCHOR-13). `/rm resetposition` and switching profile move the
  displays and each strip goes with its display. Fail: a strip off-center, narrower than its display,
  over a caption or the preview plate, left behind after a move, or a drop that does not stick. Result: owner reported pass (2026-12-25)
- **ANCHOR-15. The strip flips under the display at the screen's top (PS-RM).** `/rm unlock`, drag a
  screen container until its strip touches the screen's top edge and release → the strip now sits 2
  px under the display, not off the screen. Drag it back to mid-screen → the strip is on top again.
  Give it an outside-bottom caption (Outside bottom) and push it to the top again → the flipped strip
  sits under the caption, not over it. With a target container on Nameplate whose preview plate hangs
  under it (Nameplate point Bottom, relative point Top), unlocked at the screen's top → the flipped
  strip sits under the preview plate. `/rm lock`, then Test mode on with the display still at the top
  → the amber TEST strip sits under the display too. Fail: a strip clipped by the screen's top, a
  flipped strip over the caption or the plate, or one that stays under the display mid-screen. Result: owner reported pass (2026-12-25)
- **ANCHOR-16. The TestStrip docks beyond the drag strip (PS-RM, `dock = "anchor"`).** Test mode on,
  locked: every container's amber TEST strip sits centered 2 px above its display (over an
  outside-top caption where it has one; a hair higher than before, which sat flush). It is as wide as
  the display or the drag strip's bare marks (about 116 px), whichever is wider: over a display
  narrower than that it overhangs both sides evenly (before, it was exactly the display's width).
  Two displays of the same size draw the same width, and an unlock and a lock never change it.
  `/rm unlock` → each drag strip shows, ending in TEST, and no amber strip shows
  beside it; `/rm lock` → the amber strip is back in the drag strip's place. Sim mode: the same with
  SIM and the cyan strip. An All nameplates container in Test mode, locked, with a pack in view: each
  real plate's instance wears its amber strip on its own top edge, as before. Fail: an amber strip
  over the display, beside the tagged drag strip, missing after a lock, off a plate's instance, or
  wider after an unlock and a lock than before it. Result: owner reported pass (2026-12-25)
- **ANCHOR-17. ElvUI unit frames (RM-10, RangeMaster#10).** With ElvUI's UnitFrames module on and
  its target, focus and pet frames enabled: target, focus and pet containers on Unit frames from
  ElvUI → each sits on ElvUI's frame (`ElvUF_Target`, `ElvUF_Focus`, `ElvUF_Pet`) from login, with
  no `/reload`, and moves with it when the frame is moved through ElvUI's movers (`/moveui`) and
  locked again. Entering combat raises no `ADDON_ACTION_BLOCKED`. With ElvUI off (or its focus frame
  disabled), the container is hidden with one `[Anchor]` line naming the frame. On WoW Forever, run it
  only if an ElvUI build loads there; otherwise write *no ElvUI on this client*. Fail: a container off
  its frame, a Lua error, or a frame found only after a `/reload`. Result: pass (owner-marked 2026-12-16)
- **ANCHOR-18. Shadowed Unit Frames (RM-10, RangeMaster#10).** With Shadowed Unit Frames loaded and
  its target, focus and pet units enabled: target, focus and pet containers on Unit frames from
  Shadowed Unit Frames → each sits on its frame (`SUFUnittarget`, `SUFUnitfocus`, `SUFUnitpet`) from
  login, with no `/reload`. Turn a unit on in SUF's options that was off at login (for example focus)
  → if its container stays hidden until a `/reload` or a zone change, note it: SUF builds a frame
  lazily and this addon looks again only on `ADDON_LOADED` and `PLAYER_ENTERING_WORLD`. With SUF off,
  the container is hidden with one `[Anchor]` line. On WoW Forever, run it only if a SUF build loads
  there; otherwise write *no SUF on this client*. Result: pass (owner-marked 2026-12-16)
- **ANCHOR-19. Test mode and Sim mode on ElvUI and Shadowed Unit Frames frames (test-sim re-look
  2026-12-14, TS-3).** With no target and no focus, put a target container on Unit frames from ElvUI
  and a focus container on Unit frames from Shadowed Unit Frames, then tick **Test mode** → each shows
  on its addon's frame position with the amber strip and `20–25`. Turn the provider's addon off and
  `/reload`, then tick **Test mode** again → the container shows at its screen point with the strip.
  Turn the addon back on, `/reload`, untick Test mode and `/rm sim` → the same containers carry the
  cyan strip and walk the bands on their frames. On WoW Forever, run it only where a build of the
  addon loads; otherwise write *no ElvUI / SUF on this client*. **Fail:** a container hidden in either
  mode, placed off its frame while the frame exists, or without its strip. Result: pass (owner-marked 2026-12-16)

| Check | Mode | Retail result | WoW Forever result |
|---|---|---|---|
| ANCHOR-1 | `screen` | PASS (owner, 2026-11-24) | PASS (owner, 2026-11-24) |
| ANCHOR-2 | `frame`, Blizzard | PASS (owner, 2026-11-24) | PASS (owner, 2026-11-24) |
| ANCHOR-3 | `frame`, EllesmereUI | PASS (owner, 2026-11-24) | PASS (owner, 2026-11-24) |
| ANCHOR-4 | `frame`, custom and missing, combat | PASS (owner, 2026-11-24) | PASS (owner, 2026-11-24) |
| ANCHOR-5 | `nameplate` (own plate) | PASS (owner, 2026-11-24) | PASS (owner, 2026-11-24) |
| ANCHOR-6 | All nameplates (per-plate) | PASS (owner, 2026-11-24) | PASS (owner, 2026-11-24) |
| ANCHOR-7 | `cursor` | PASS (owner, 2026-11-24) | PASS (owner, 2026-11-24) |
| ANCHOR-8 | the frame picker (`frame`, custom) | PASS (owner, 2026-11-24) | PASS (owner, 2026-11-24) |
| ANCHOR-9 | All nameplates except target | PASS (owner, 2026-11-24) | PASS (owner, 2026-11-24) |
| ANCHOR-10 | the drag strip's marks (`screen`) | | |
| ANCHOR-11 | the three Attach to part choices, strata and level on a plate (`nameplate`, All nameplates) | PASS (owner, 2026-11-24) | PASS (owner, 2026-11-24). Passed on both clients, the owner, 2026-11-24. |
| ANCHOR-12 | the preview nameplate under a skin switch (`mockplate`) | PASS (owner, 2026-11-24) | PASS (owner, 2026-11-24). Passed on both clients, the owner, 2026-11-24. |
| ANCHOR-13 | the drag strip's right-click (`screen`) | | |
| ANCHOR-14 | the library-placed drag strip (`screen`, `mockplate`) | | |
| ANCHOR-15 | the strip's flip at the screen's top (`screen`, `mockplate`) | | |
| ANCHOR-16 | the TestStrip docked beyond the drag strip (`screen`, All nameplates) | | |
| ANCHOR-17 | `frame`, ElvUI | | |
| ANCHOR-18 | `frame`, Shadowed Unit Frames | | |
| ANCHOR-19 | `frame`, ElvUI and Shadowed Unit Frames, in Test and Sim mode | | |

## Visibility

Set the rules on Containers → General → General → **Visibility** (a rail entry of its own until the
2026-12-09 settings rework).

- **VIS-1. Combat.** Show = Only in combat → the container is hidden out of combat and shows on the
  pull; Only out of combat the reverse; no `ADDON_ACTION_BLOCKED` on either edge. Result: pass (owner-marked 2026-12-10)
- **VIS-2. Reaction.** Reaction = Hostile only → shows on an enemy, hides on a friendly player; a duel
  starting (the player turning hostile) shows it without a retarget. Result: pass (owner-marked 2026-12-10)
- **VIS-3. Opacity and the master rows.** Out of combat opacity 40% → faint out of combat, full in it.
  General visibility `Never` hides every container at once, `In combat` only shows them in combat;
  Master opacity and Master scale apply to every container. Result: pass (owner-marked 2026-12-10)

## Sounds

- **SOUND-1. The out-of-range chime.** Apply Expert, target a dummy in range, walk out past 40 yd →
  one chime about 0.2 s after crossing; walking back and forth across the edge quickly does not
  chain chimes (at most one a second); retargeting while out of range is silent. Result: PASS (owner, 2026-11-24, both clients)
- **SOUND-2. None on nameplates.** Put a sound on every band of the all-nameplates container's set and
  pull a pack → no sound plays from it. Result: PASS (owner, 2026-11-24, both clients)
- **SOUND-3. Sound delay and Sound interval (settings review 2026-12-30, D-2).** With Expert applied,
  select Target → General → **Sounds** → **Sound delay (seconds)** reads 0.2 and **Sound interval
  (seconds, 0 = no limit)** reads 1. Walk out past 40 yd → the chime sounds as before. Set the delay to
  2 and walk out again → it comes two seconds after the crossing; step out and back within two seconds →
  silence. Give two neighboring bands a sound, set the delay to 0 and the interval to 0, and cross both
  quickly → each sounds at once; set the interval to 10 → the second is skipped. **Fail:** a chime at
  the old timing after a change, or the labels cut off. Result: pass (the owner's word, 2027-01-01)

## Fade

The window fade (LibKa0s#98, LibKa0s v1.134.0; Ka0sAddonsCommonTasks
`docs/2026-12-15-FADE_AND_FOLDED_MARKER/`, FF-2; standalone-windows' *Fading in and out*,
options-ui-§24). The default is 0.2 s each way: a fade is a short ramp, not a blink. For a slow look
set both durations to 1.0 first, and put them back after.

- **FADE-1. The Window tab.** General → **Window** is the third tab, after Simulator and
  before Presets and Skin. It holds **Fade windows and displays** (ticked), **Fade-in duration (s)**
  and **Fade-out duration (s)** (sliders at 0.2, 0 to 1 in 0.05 steps), with no heading. Untick the box
  → both sliders gray; tick it again → they wake. `/rm set general.fadeIn 0.6`, `/reload` → the slider
  reads 0.6. Switch to another profile → its own values (0.2 on a new one). **Fail:** the tab missing
  or misplaced, other words, sliders that stay live while the box is off, or a value lost on reload.
  Result: pass (owner-marked 2026-12-16)
- **FADE-2. A container fades in and out.** With a Target container on a profile at the defaults,
  select a target → the display fades in; clear the target (Escape) → it fades out, then is gone. Set
  General visibility to **Never** → it fades out; back to **Always** → it fades in. Set Master opacity to
  50% and repeat → it fades in to half opacity, never flashing to full. With no target, `/rm test` →
  every container fades in; `/rm test` again → those whose rules now hide them fade out. (A container you disable or
  delete goes at once, by design.) **Fail:** a blink with no ramp, a flash to full opacity before
  settling at 50%, or a display left on screen at 0 opacity. Result: pass (owner-marked 2026-12-16)
- **FADE-3. A container reversed mid-fade.** Set both durations to 1.0. Clear the target and, while
  the display is half faded, select it again → the display climbs back from where it was, never
  vanishing first. Then `/rm test` twice quickly → the same. **Fail:** the display hiding and popping
  back, or restarting from nothing. Result: pass (owner-marked 2026-12-16)
- **FADE-4. The preset picker.** `/rm preset` → the window fades in. **Not now** → it fades out, and
  the unlock hint prints once; with the durations at 1.0, `/rm preset` again while it fades → it climbs
  back and opens fresh (containers unlocked, test mode on). Click **Not now** or **Apply** quickly twice
  → the second click does nothing (one hint, one apply). Open it and press **Escape** → it closes at
  once. **Fail:** a blink, a second hint or apply, the skin picker opening over a picker still up, or
  the fade-out's end acting as a second close. Result: pass (owner-marked 2026-12-16)
- **FADE-5. The band set dialog.** Band sets → **New band set…** → the dialog fades in. **Cancel** → it fades
  out with its controls still drawn until it is gone. With the durations at 1.0, Cancel then **New band set…**
  again while it fades → it climbs back with a fresh body. Press **Create** during a fade-out → nothing
  is made. **Escape** → closes at once. **Fail:** the dialog emptying before it fades, a set made by a
  press during the fade-out, or the dialog popping out and back. Result: pass (owner-marked 2026-12-16)
- **FADE-6. The library's windows.** `/rm debug` → the console fades in; `/rm debug` again → it fades
  out, and with the durations at 1.0 a third `/rm debug` during that fade brings it back rather than
  hiding it. `/rm sim` → the step panel fades in; close it (its close mark once the sweep is idle, or
  `/rm sim panel`) → it fades out. Press **Copy** on the console → the copy window fades in; its close
  fades it out. **Fail:** a blink, or a press during a fade-out hiding the window again. Result: pass (owner-marked 2026-12-16)
- **FADE-7. 0 s is no fade.** Set **Fade-in duration (s)** to 0 → select a target: the display appears
  at once; clear it: it still fades out. Set **Fade-out duration (s)** to 0 → it vanishes at once. Do the
  same with `/rm preset` / Not now and `/rm debug`. **Fail:** any ramp at 0 s. Result: pass (owner-marked 2026-12-16)
- **FADE-8. The fade off.** Untick **Fade windows and displays** → every container, the preset picker,
  the band set dialog, the console and the step panel show and hide at once, whatever the sliders say;
  tick it → they fade again. **Fail:** any fade with the box off. Result: pass (owner-marked 2026-12-16)
- **FADE-9. Left out, and combat.** An **All nameplates** container: its per-plate displays come and
  go with their plates at once, with no fade (C8, by design); the preview nameplate shown while unlocked
  does not fade either. With the durations at 1.0, clear the target and pull a dummy while the display
  fades out → the fade ends at once as combat starts. **Fail:** a per-plate display fading, or a
  fade-out still running into combat. Result: pass (owner-marked 2026-12-16)
- **FADE-10. Previews reversed mid-fade (test-sim re-look 2026-12-16, TS-3).** Set both durations to
  1.0, with no target. `/rm sim`, then stop it and start it again while the containers fade → they
  climb back from where they were, wearing the cyan strip, never vanishing. `/rm unlock` → every
  container fades in with its drag strip. `/rm lock`, then `/rm unlock` while they fade → the same.
  Put the durations back. **Fail:** a display hiding and popping back, or restarting from nothing.
  Result: pass (owner-marked 2026-12-17)
- **FADE-11. Tool window scale (RV-RM, LibKa0s#167).** General → **Window** → a fourth row, **Tool
  window scale**, 0.5 to 2, at 1. Set it to 1.5 with the debug console open (`/rm debug`) → the console
  grows around its own center. Open the copy window (the console's **Copy**), the simulator's step panel
  (`/rm sim panel`), the performance panel (`/rm perf`) and the skin picker (`/rm skin`) → each is larger,
  and each opens where it did before. No range display changes size, nor does the preset picker. Set the
  row back to 1 → every open window returns to its size. **Fail:** a window that jumps, one that opens
  somewhere else or off screen, a range display that changes size, or a Lua error. Result: pass (owner-marked 2026-12-29)
- **FADE-12. A composed row's tooltip says its default (RV-RM, LibKa0s#168).** Hover General → Master
  controls → **Master scale**, then General → Window → **Fade-in duration (s)** and **Tool window scale**.
  Each tooltip gives the default once (`Default: 1.`, `Default: 0.2 seconds.` and `Default: 1.`), before
  any "Needs ..." line. Then a container's *Color from* for its number → `Default: Band color.` **Fail:** no default, the default twice, or a Lua error. Result: pass (owner-marked 2026-12-29)
- **FADE-13. Tool window scale names this addon's windows (R2-RM, LibKa0s#179).** General → **Window** → hover
  **Tool window scale** → "Scales this addon's debug console, copy, simulator, performance and skin picker
  windows. Separate from Master scale.", then "Default: 1." Open each: `/rm debug`, the console's **Copy**,
  `/rm sim panel`, `/rm perf` and `/rm skin`. **Fail:** an export or icon window named, one of the five
  missing, or a Lua error. Result: pass (the owner's word, 2027-01-01)

## Pending sign-off

| ID | Origin | Why it is owed |
|---|---|---|
| every check above | the v0.1.0 build, 2026-11-18 | no client pass recorded yet. Passed on both clients, the owner, 2026-11-24. |
| RANGE-1..5 | the v0.1.0 range engine (plan Task 2), 2026-11-18 | the Forever interact distances and the seed IDs are unconfirmed in a client. Passed on both clients, the owner, 2026-11-24. |
| DRAW-1..5 | the v0.1.0 renderer (plan Task 5), 2026-11-18 | no container has been drawn in a client yet. Passed on both clients, the owner, 2026-11-24. |
| ANCHOR-1..8 | the v0.1.0 anchors (plan Task 6), 2026-11-18 | no anchor has been seen in a client yet; the EllesmereUI names are read from its source, not a running client. Passed on both clients, the owner, 2026-11-24. |
| MODES-5..7, VIS-1..3, SOUND-1..2 | the v0.1.0 behavior and modes (plan Task 7), 2026-11-18 | no preview, visibility rule or sound has been seen or heard in a client yet; the chime's file id (567397) is unconfirmed on Forever. Passed on both clients, the owner, 2026-11-24. |
| SLASH-5..8, CONT-1..6, BANDS-1..5, PRESET-1..4, PROFILE-3 | the v0.1.0 settings pages and verbs (plan Task 8), 2026-11-18 | no settings page beyond General has been opened in a client yet. Passed on both clients, the owner, 2026-11-24. |
| INSTALL-4, CONT-2, CONT-7..8, PRESET-1, PRESET-3..4 | the five presets and dot styles (plan 2026-11-19-presets-and-dot-styles), 2026-11-19 | the Dot tab, the style art, Border opacity, the v0 -> v1 migration and the five presets have not been seen in a client yet. Passed on both clients, the owner, 2026-11-24. |
| INSTALL-4, CONT-1, CONT-7, CONT-9..10, BANDS-2 | the Label tab, the removed band previews and the art fill (the same plan, M7-M9), 2026-11-19 | the caption, the settings without their band previews and the redrawn halo-free art have not been seen in a client yet. INSTALL-4, CONT-1, CONT-7, CONT-9 and BANDS-2 passed on both clients, the owner, 2026-11-24; CONT-10 is still owed. CONT-10 passed, the owner (owner-marked), 2026-12-10. |
| CONT-9, PRESET-4 | the outside caption positions and the preset defaults (the same plan, M11-M12), 2026-11-19 | the outside captions, the lifted strips, the faint preset frames and the plate containers out of combat have not been seen in a client yet. Passed on both clients, the owner, 2026-11-24. |
| ANCHOR-10 | the LibKa0s v1.107.0 re-vendor and the strip wiring (Ka0sAddonsCommonTasks 2026-11-19-ADOPTION_FEEDBACK, AF-RV-RM and AF-STRIP-RM), 2026-11-19 | the strip's new mark order, pitch, tints and the tooltip above the strip have not been seen in a client yet |
| ANCHOR-11 | the plate cast bar part and Frame level (branch feat/2026-11-20-plate-castbar), 2026-11-20 | the cast bar lookup (EllesmereUI's map, the game's `UnitFrame.castBar`), the cast events moving *Cast bar while casting*, Cast Overlay on and off, and where Background draws against a plate's cast bar have not been seen in a client yet. Passed on both clients, the owner, 2026-11-24. |
| INSTALL-5, DRAW-7..10, CONT-10, CONT-12..14 | the skin-defaults fixes (Ka0sAddonsCommonTasks 2026-11-20-LIBKA0S_94_97_99_100, SD-SK-RM: SD-SK-RM.1 to RM.6, RM.9 to RM.12, the owner's R-2 and U-30), 2026-11-20 | the HUD companions, the From skin outline, the skin's shadow and border, the chips' meaning colors, the one-time move, the tiles' Scope and the picker's label have not been seen in a client yet. DRAW-7, CONT-10 and CONT-12 passed, the owner (owner-marked), 2026-12-10. |
| INSTALL-5, DRAW-7..10, CONT-10, CONT-12..14 (amended) | the owner's restore of 2026-11-23 (Ka0sAddonsCommonTasks `docs/2026-11-23-R2_RESTORE_AND_PROBE_FIXES/`, R2P-RM) | wherever one of these expects a default on the skin it is superseded: each companion starts off and draws the skin's only once ticked |
| ANCHOR-12 | the review of SD-SK-RM (Ka0sAddonsCommonTasks 2026-11-20-LIBKA0S_94_97_99_100; skinning-§9 Preview stand-ins, owner U-24, in place of SD-SK-RM.7 and RM.8), 2026-11-21 | the preview nameplate's stock look under a skin switch has not been seen in a client yet. Passed on both clients, the owner, 2026-11-24. |
| DRAW-6 | the LibKa0s v1.108.0 re-vendor (Ka0sAddonsCommonTasks 2026-11-20-LIBKA0S_94_97_99_100, SD-RV-RM), 2026-11-20 | the Bar dot's skin border and Glass gloss have not been seen in a client yet. Passed on both clients, the owner, 2026-11-24. |
| RANGE-6..11, BANDS-6..10 | the spell-driven dynamic bands (plan 2026-11-19-dynamic-bands, D1-D7), 2026-11-19 | whether the client reports talented ranges and answers by rank ID, which event a talent point fires, the rule controls, the owner's Hawk Eye case and the v1 -> v2 conversion have not been seen in a client yet. Passed on both clients, the owner, 2026-11-24. |
| DIAG-4, DRAW-11, DRAW-12 | the LibKa0s v1.112.0 re-vendor and the preview stand-in (Ka0sAddonsCommonTasks 2026-11-24-FEEDBACK_BATCH, FB-RM-01), 2026-11-24 | the copy window's close-only title bar, Class mode's stand-in class in test mode and unlock, and High Contrast's one-pixel HUD shadow have not been seen in a client yet |
| MODES-8, PRESET-5 | the LibKa0s v1.113.0 re-vendor (Ka0sAddonsCommonTasks 2026-11-24-FEEDBACK_BATCH, round 2, FB2-RM-01), 2026-11-24 | the step panel on every start path and the preset dropdown's selected row in gold under every skin (Azeroth, Obsidian, WoW Forever on Forever; amended by FB2-RM-02) have not been seen in a client yet |
| ANCHOR-13 | the LibKa0s v1.111.0 re-vendor (Ka0sAddonsCommonTasks 2026-11-23-STRIP_RIGHT_CLICK, SRC-RM-01), 2026-11-23 | the strip's right-click on the band and each mark, now the gear's own action with no `onRightClick` (DragHandle minor 17), has not been seen in a client yet |
| RANGE-18 | the hunter dead-zone fix (RM-DZ-02, then branch feat/2026-11-24-rangemaster-wingclip, RM-DZ-03), 2026-11-24 | Wing Clip (2974) as the Forever hunter's melee anchor and the dead zone's number pulled in to 8 yd: whether MELEE holds in melee, DEAD at 5-8 yd reading `5–8`. Passed on WoW Forever, the owner, 2026-11-25. |
| BANDS-12..17 | the class band sets (Ka0sAddonsCommonTasks `docs/2026-11-25-SEEDS_AND_FOREVERDB/`, SF-RM-02; RangeMaster#20), 2026-11-25 | every class's own preset per client and the tier roles (`tier10` to `tier30`) have not been seen in a client yet: whether each tier spell answers as DB2 says, and the walk steps through each set's bands. The owner plays at least the WoW Forever Paladin and Hunter. BANDS-12 to BANDS-14 passed on WoW Forever, BANDS-15 on Retail, and BANDS-16 and BANDS-17 on both clients, the owner, 2026-11-25. |
| RANGE-19..21 | the first seed validation (Ka0sAddonsCommonTasks `docs/2026-11-25-SEEDS_AND_FOREVERDB/`, SF-RM-01), 2026-11-25 | Throw 2764 out of the Forever warrior's and rogue's ladders and Heroic Throw 57755 out of the Retail warrior's, each a min-range spell DB2 says could never be a rung: whether the client reports that min range and the brackets are unchanged. RANGE-19 and RANGE-20 passed on WoW Forever and RANGE-21 on Retail, the owner, 2026-11-25. |
| BANDS-18..25 | the band set manager (branch feat/2026-11-25-band-set-manager, BS-01 to BS-04; RangeMaster#21), 2026-11-25 | the header row, the grouped picker, the origin line, the read-only preset view, the three dialogs, Add band beside Remove band and `/rm bands undo` have not been seen in a client yet. Passed, the owner, 2026-11-25. |
| BANDS-26..30 | the band set per character (branch feat/2026-11-26-band-set-per-character, BSC-1; the owner's report of 2026-11-26) | each character's own Band set and Friendly band set on a shared profile, the class default and "(default)", the v5 upgrade, a deleted set and a profile copy and reset have not been seen in a client yet |
| BANDS-31..40 | the band set assigned to each character and the one-set seed (branch feat/2026-11-26-owner-feedback-round4, R4-RM-01 and R4-RM-02, and the review's R4-REV; the owner's round 4 of 2026-11-26) | the assignment written at a character's first load, the page opening on it, Use for this character, a deleted assigned set, the Ka0s preset, the one-set seed on a new profile, an old profile kept, the Devourer's deferred assignment, a profile copy and reset and Use for this character on a profile older than v5 have not been seen in a client yet |
| BANDS-41..43 | the band set picker's looks (branch feat/2026-11-26-owner-feedback-round5, R5-RM-01 to R5-RM-03; the owner's round 5 of 2026-11-26) | the group rows' larger font (and the band R6-RM-01 has since removed), in the page picker and the dialogs, another addon's dropdown drawing stock after them, your sets from class presets in class colors and the general presets' own colors have not been seen in a client yet |
| BANDS-41 (amended) | the picker's group rows without the band (branch feat/2026-11-27-owner-feedback-round6, R6-RM-01; the owner's round 6 of 2026-11-27), 2026-11-27 | BANDS-41 now expects the group rows larger and flush left with no colored band behind them, in the page picker and the New…, Copy bands from… and Restore dialogs; it has not been seen in a client yet |
| BANDS-44 | the one auto-created set (branch feat/2026-11-26-owner-feedback-round5, R5-RM-04; the owner's round 5 of 2026-11-26) | Expert and Ka0s making no Healer set, using the player's own for friends when there is one, and an old preset-made Healer set left in place have not been seen in a client yet |
| BANDS-30, BANDS-36, PRESET-1, PRESET-4 (amended) | the one auto-created set (R5-RM-04), 2026-11-26 | wherever these expect Expert or Ka0s to read the Healer set on friends, or Your band sets to gain Healer when one is applied, BANDS-44 supersedes them: a preset makes no Healer set, and its friendly override is your own Healer set only when you made one (else Same as Band set) |
| BANDS-1, BANDS-13, BANDS-14, BANDS-15 (amended) | the one-set seed (R4-RM-02), 2026-11-26 | wherever these expect a new profile's picker to list the four generic sets (Melee / Ranged, Caster 40, Healer, Hunter) after the class's own, or a Devourer's new profile to list the Demon Hunter set second, BANDS-31 and BANDS-38 supersede them: a new profile holds its creator's set alone, and the generic sets are under Shipped presets · General. Each class's own bands (BANDS-14, BANDS-15) are unchanged. Since RangeMaster#25 BANDS-38 is itself superseded by BANDS-47, and an Outlaw's and the caster Druids' bands by BANDS-49 (next row) |
| RANGE-16, BANDS-15, BANDS-20, BANDS-38 (amended) | the per-spec ranges (RangeMaster#25), 2027-01-01 | wherever these expect a Devourer on Caster 40, or staying on it after a respec, BANDS-47 supersedes them; wherever they give an Outlaw the Rogue bands or a Balance or Restoration Druid the Druid bands, BANDS-49 does. Retail's Shipped presets · Classes now lists 16 rows, the 13 classes and the three spec sets. Their recorded results stand for what was tested then |
| BANDS-26, BANDS-27, BANDS-29 (amended) | the band set assigned to each character (R4-RM-01), 2026-11-26 | wherever these expect a character with no set of its own on the profile (a rogue on the paladin's profile) to read Melee / Ranged, a container whose own set is generic to keep it, or a deleted set's character to fall back by class, BANDS-32, BANDS-35 and BANDS-37 supersede them: every character is assigned its own class set at its first load, a container with no pick follows the assignment, and a delete moves the assignment where the containers went |
| BANDS-1, BANDS-2, BANDS-11 (amended) | the band set manager (RangeMaster#21), 2026-11-25 | wherever these name **New band set**, **Duplicate band set** or **Delete band set…** on the General tab, or Remove band among a band's controls, BANDS-18, BANDS-19 and BANDS-21 supersede them: the acts are in the header as New…, Duplicate and Delete…, and Remove band sits beside Add band under the rail |
| CONT-15, CONT-16 | the LibKa0s v1.124.0 adoptions (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, RV124A-RM), 2026-12-01 | the Frame name row gated on both Attach to and Unit frames from (OptionsSwitch 2's `all` form), and the element tick's tooltip drawn and hidden through LibKa0s-Tooltip ShowLines and HideFor, have not been seen in a client yet |
| ANCHOR-14..16 | the LibKa0s v1.124.0 place spec adoption (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, PS-RM; LibKa0s#120), 2026-12-01 | the drag strip placed and sized by the library on an extent over the display and its outside caption or preview plate, its flip with the TestStrip under the display at the screen's top, and the TestStrip docked `dock = "anchor"` (2 px off the display where the HUD dock sat flush, and as wide as the display or the drag strip's bare marks, about 116 px, whichever is wider, where it was exactly the display's width) have not been seen in a client yet |
| CONT-7, CONT-9 (amended) | the caption folded into the Text tab (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, RNG-11; options-ui-§13, six tabs on a rail page), 2026-12-08 | wherever these name a Label tab, Display's tabs now read Layout, Frame, Number, Text, Dot, Spell chips, and the caption's rows (Show label, Label text, Position, Align, Gap (px)) sit on the Text tab under a **Label** heading after the text element's own Font block, with its Font block under **Label font**; no stored path moved. The six-tab strip and the merged Text tab have not been seen in a client yet. The 2026-12-09 settings rework renamed these Caption, Show caption, Caption text and Caption font (its row, below) |
| MODES-9 | the LibKa0s v1.129.0 Sim pin (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, RNG-3; LIB-RNG-3), 2026-12-08 | the step panel pinned by its descriptor (`panel.close = false`) rather than composed on the frame: no close mark and off `UISpecialFrames` while idle as well as while a sweep runs, closed through `/rm sim panel` or the stop; not seen in a client yet. Passed, the owner (owner-marked), 2026-12-10. |
| PRESET-6 | the LibKa0s v1.129.0 note gap (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, RV-RangeMaster; LibKa0s#127), 2026-12-08 | the 8 px gap under the preset cards' last item line, the element order note and the Dot tab's no-style note has not been seen in a client yet. Passed, the owner (owner-marked), 2026-12-10. |
| DIAG-5 | the LibKa0s v1.129.0 perf-hold refusal (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, RV-RangeMaster; LIB-ABT-6), 2026-12-08 | the dispatcher's own refusal under the `perf` hold, in place of the host's per-verb wrap: the line and its `[Cmd]` console line have not been seen in a client yet |
| PANEL-3, DRAW-7, CONT-1, CONT-2, CONT-5, CONT-7, CONT-9, CONT-11, VIS-1..3 | the settings rework (`docs/settings-rework/2026-12-09/`; Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`), 2026-12-09 | Visibility and Sounds folded into Containers → General → General as subsections (the rail now General, Display; Sounds hidden for a plate unit), Enable this container alone above Name and what it tracks, Layout under Arrangement and Size and opacity with Width and Height shown for Fixed size only, Number and text on one line on Number → Reading, Show band label and the Caption block's new words, Dot under Shape and size, Style (hidden for Bar and Spell icon) and Color, and the General page's Defaults tooltip; no stored path moved. Not seen in a client yet. Passed, the owner (owner-marked), 2026-12-10. |
| MODES-4 (amended), MODES-10..14 | the test-sim re-look (`docs/test-sim/2026-12-09/`, TS-1 to TS-5; Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`), 2026-12-09 | a sim is now refused while Test mode is on, on every start route, so MODES-4 checks each mode's combat end on its own (its steps changed, so its old pass is cleared) and MODES-10 checks the refusal on each route; a sim is refused in a group and in an instance (MODES-11); the Sim mode box and the launcher entry tick while the idle panel shows (MODES-12); the sweep walks a 7 yd step out and back and draws a 5–8 band (MODES-13); the sweep ends on an unknown step (MODES-14); not seen in a client yet. Passed, the owner (owner-marked), 2026-12-10. |
| COMBAT-2 | the LibKa0s v1.130.0 confirmation refusal (`O.RefuseInCombat`, Options minor 41; Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`, G-37), 2026-12-09 | a settings-page confirmation's Yes in combat refused with the library's one gray notice, while the slash verbs' Yes acts, has not been seen in a client yet. Passed, the owner (owner-marked), 2026-12-10. |
| BANDS-18 (amended) | the LibKa0s v1.130.0 header group (OptionsHeader minor 2, `layout = "Flow"`; Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`, G-36), 2026-12-09 | the Band sets header now drawn in the library's own Flow group, released one render late, in place of this addon's bridge: the picker and four acts on the first open and after each act (New, Duplicate, Copy bands from, Delete) re-renders the page have not been seen in a client yet. Passed, the owner (owner-marked), 2026-12-10. |
| MODES-9 (rewritten) | the LibKa0s v1.130.0 session pin (`panel.close = "session"`, Sim minor 8; Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`, G-21), 2026-12-09 | the idle step panel's close mark and Escape close, and the pin coming back at the next start, have not been seen in a client yet; the row's earlier pass was of the v1.129.0 idle pin it replaces. Passed, the owner (owner-marked), 2026-12-10. |
| DIAG-6 | the 2026-12-10 perf findings (Ka0sAddonsCommonTasks `docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`, PF-RM-02), 2026-12-10 | the `/rm diagnostics` ticker section (watched units, ticks, forced refreshes) has not been seen in a client yet |
| INSTALL-6 | the first-run default preset (Ka0sAddonsCommonTasks `docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`, PF-PR-RM; the owner, 2026-12-10), 2026-12-10 | closing a new profile's preset picker without a pick now keeps Simple; not yet seen in a client. Retired 2026-12-10, superseded by RM-SEED-01 (INSTALL-7..9, passed). |
| INSTALL-6 (retired), INSTALL-7..9, PRESET-1 (amended) | the starter seed (branch feat/2026-12-10-rm-seed-simple, RM-SEED-01; spec `docs/superpowers/specs/2026-12-10-seed-simple-design.md`; the owner, 2026-12-10: "yes, seed Simple up front like Aura Master"), 2026-12-10 | a new profile seeded with Simple before the picker, Not now / close / Escape keeping it, Apply over the untouched seed with no confirm, no reseed of an emptied profile, reset reseeding and a copy not, and the seed on each character's band set have not been seen in a client yet; INSTALL-6's close-mark default is retired. PRESET-1 now opens over the seeded Simple with no preview status line until a pick, and its Apply of Intermediate (Range Text) on a new profile skips the confirm because the seed is untouched, not because the profile is empty; its earlier pass was of the empty new profile. Passed on both clients, 2026-12-10 (owner: "smokes pass"). |
| PANEL-5, MODES-15 | the LibKa0s v1.132.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, RV-RM; LibKa0s#135 row RangeMaster S-1 and LibKa0s#138), 2026-12-13 | the General page's Defaults keeping `skin.pickerSeen` (the skin picker stays closed after a reload), and no character name or realm in Test mode, an unlock or a whole sweep, have not been seen in a client yet |
| ANCHOR-17, ANCHOR-18 | the ElvUI and Shadowed Unit Frames providers (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, RM-10; RangeMaster#10), 2026-12-13 | neither provider has been seen in a client yet: the frame names are read from each addon's source (ElvUI v15.22's installed Classic copy, Shadowed Unit Frames' GitHub master), not a running client, and whether either addon has a WoW Forever build is unchecked |
| CONT-17..20 | the spell chip list editor (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, RM-14; RangeMaster#14; the owner's ruling of 2026-12-13: keyed by class), 2026-12-13 | the Spell list's drag, remove, add by ID and by name, a list per class on a shared profile, Use class defaults, unknown spells and the cap of 12 have not been seen in a client yet, on either client |
| FADE-1..9, PANEL-2 (rewritten), PANEL-3 (rewritten) | the window fade (Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`, FF-1 and FF-2; LibKa0s#98, LibKa0s v1.134.0), 2026-12-15 | the General > Window tab, the fader on the containers, the preset picker, the band set dialog and the library's windows, the reversals, 0 s and the fade off, the per-plate instances left out and combat ending a fade-out have not been seen in a client yet, on either client. PANEL-2 now expects Master controls, Window, Presets, Skin (Presets placed before Skin by `before = "Appearance"`) and PANEL-3 the Window rows in the page reset, so their earlier passes are cleared |
| DIAG-7 | the LibKa0s v1.133.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, M6, RV133-RM; LK-139), 2026-12-14 | the debug console's minimize mark (its two faces declared on the `LibKa0s icons:` line) and its fold to the title bar for the session have not been seen in a client yet, on either client |
| MODES-16 | the test-sim re-look (`docs/test-sim/2026-12-14/`, TS-1; Ka0sAddonsCommonTasks `docs/2026-12-14-TEST_SIM_NEW_FEATURES/`), 2026-12-14 | Test mode and the sweep now ask `NS.Range.ChipAsks` before a chip answers, so a question-mark chip and a spell the character does not know draw the unknown color in both; not seen in a client yet |
| CONT-21 | the test-sim re-look (`docs/test-sim/2026-12-14/`, TS-2 and TS-4; Ka0sAddonsCommonTasks `docs/2026-12-14-TEST_SIM_NEW_FEATURES/`), 2026-12-14 | the Spell list edited with no target in Test mode, a full row of 12 chips under the amber strip, Use class defaults in Test mode and the tab's note naming `/rm sim` have not been seen in a client yet |
| ANCHOR-19 | the test-sim re-look (`docs/test-sim/2026-12-14/`, TS-3; Ka0sAddonsCommonTasks `docs/2026-12-14-TEST_SIM_NEW_FEATURES/`), 2026-12-14 | Test mode and the sweep on an ElvUI and a Shadowed Unit Frames container, on the frame and at the screen point while the provider is off, have not been seen in a client yet; whether either addon has a WoW Forever build is unchecked |
| MODES-17 | the test-sim re-look (`docs/test-sim/2026-12-16/`, TS-1 and TS-2; the pre-release run), 2026-12-16 | a display that fades out as Test mode or a sweep ends now keeps that preview's strip until its fade-out ends, and a live show mid-fade takes it off at once; an All nameplates stand-in fades out with the others when a preview or the unlock ends; not seen in a client yet, on either client |
| FADE-10 | the test-sim re-look (`docs/test-sim/2026-12-16/`, TS-3; the pre-release run), 2026-12-16 | a sweep stopped and started again, and the unlock locked and unlocked again, while the containers fade, and the unlock's own fades, have not been seen in a client yet, on either client |
| INSTALL-10, PERF-1..7 | the perf loads and windows run (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`, PL-R-RangeMaster; LibKa0s v1.137.0, standard v2.136.0 performance-§13), 2026-12-20 | the first-run prompts waiting for idle after login and for the frame after combat ends, the open timers' `[TIMING]` lines on the preset picker, a pick and its close, the band set dialog, the Containers and Band sets pages, the diagnostics `timing` section and the long-frame watch have not been seen in a client yet, on either client; INSTALL-2's steps are unchanged, but its picker now opens about 5 s after the loading screen |
| PANEL-6, DRAW-13, CONT-22, CONT-23 | the Item Search redesign and LibKa0s #140+ rollout (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, IR-R-RangeMaster; LibKa0s v1.138.0), 2026-12-22 | window titles bounded (#140) and kept tab bodies (#160) on the library, the HUD's spell chips and the dot's Spell icon shape cropped 0.08 (drawn whole before), the Spell list's icons moved from 0.07 to 0.08, and both Display drag lists moved to the pooled `ReorderPool` (#161) have not been seen in a client yet, on either client |
| PRESET-7 | the test-sim re-look (`docs/test-sim/2026-12-26/`, TS-1 and TS-2; the 2026-12-26 release run), 2026-12-26 | the preset picker refused while a sweep runs, the first-run picker waiting for the sweep's stop, and a picker opened over Test mode leaving it on at its close have not been seen in a client yet, on either client |
| FADE-11, FADE-12 | the LibKa0s v1.148.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`, RV-RM; `docs/revendor/2026-12-28-v1.148.0/`; LibKa0s#167, #168), 2026-12-28 | the Tool window scale row, the library's windows resizing while open, and a composed row's tooltip giving its default have not been seen in a client yet, on either client |
| FADE-13 | the LibKa0s v1.149.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/`, R2-RM; `docs/revendor/2026-12-29-v1.149.0/`; LibKa0s#179), 2026-12-29 | the scale row's tooltip naming this addon's own five tool windows has not been seen in a client yet, on either client |
| PRESET-8 | the test-sim re-look (`docs/test-sim/2026-12-30/`, TS-2; the pre-release run), 2026-12-30 | the preset picker opened over the skin picker putting Test mode back to the player's own state at its close (c102b25, in 2.2.0) has a headless case and has not been seen in a client yet, on either client |
| PANEL-7 | the window titles read from one constant (the 2026-12-30 audit, RM-30; the pre-release run), 2026-12-31 | no row read what each window's title says before this one; the words did not change, and have not been checked in a client since, on either client |
| PANEL-8, PRESET-9 | the settings review (`docs/settings/2026-12-30/`, D-5 and D-6; the pre-release run), 2026-12-31 | the Window tab's rows right way up, the Undo heading gone and the two reworded card lines have not been seen in a client yet, on either client |
| CONT-25, CONT-26 | the settings review (`docs/settings/2026-12-30/`, D-7 to D-14; the pre-release run), 2026-12-31 | the grayed rows under each switch, the style tiles gray with the dot off, the hidden Hide with no unit and Band tint opacity, and the tooltips' defaults have not been seen in a client yet, on either client |
| DRAW-14 | the settings review (`docs/settings/2026-12-30/`, D-1; the pre-release run), 2026-12-31 | the spell chips' own Spacing slider has not been seen in a client yet, on either client |
| SOUND-3 | the settings review (`docs/settings/2026-12-30/`, D-2; the pre-release run), 2026-12-31 | the two timing sliders have not been seen, nor other timings heard, in a client yet, on either client |
| MODES-18 | the settings review (`docs/settings/2026-12-30/`, D-3; the pre-release run), 2026-12-31 | the Simulator tab and a sweep at another pace have not been seen in a client yet, on either client |
| MODES-19 | the test-sim re-look (`docs/test-sim/2026-12-31/`, TS-1; the pre-release run), 2026-12-31 | a sweep's band sounds have not been counted at any pace in a client yet, on either client: whether the default pace, whose step equals the sound interval, plays every one |
| DIAG-8 | the debug coverage check (`docs/debug-coverage/2026-12-30/`, DC-1 and DC-2; the pre-release run), 2026-12-31 | the band, shown and hidden lines have not been seen in a client yet, on either client: how often they come while walking, and whether a range the client keeps back reads as one |
| DIAG-9 | the debug coverage check (`docs/debug-coverage/2026-12-30/`, DC-3, DC-4 and DC-6; the pre-release run), 2026-12-31 | the login's held lines and the spells line have not been seen in a client yet, on either client: whether the spec is known by the time logging starts, and whether the spells named are the character's own |
| DIAG-10 | the debug coverage check (`docs/debug-coverage/2026-12-30/`, DC-5, DC-15 and DC-18; the pre-release run), 2026-12-31 | the band set edits' lines, the color picker's one line and the single line of a preset or a reset have not been seen in a client yet, on either client |
| DIAG-11 | the debug coverage check (`docs/debug-coverage/2026-12-30/`, DC-7, DC-8 and DC-10; the pre-release run), 2026-12-31 | the nameplate, close mark and held work lines have not been seen in a client yet, on either client: whether the client ever refuses a plate the anchor is one of the things they are for |
| DIAG-12 | the debug coverage check (`docs/debug-coverage/2026-12-30/`, DC-11 and DC-12; the pre-release run), 2026-12-31 | the report's displays and band sets sections have not been read against a real character yet, on either client |
| DIAG-13 | the debug coverage check (`docs/debug-coverage/2026-12-30/`, DC-13, DC-14, DC-16, DC-17 and DC-19; the pre-release run), 2026-12-31 | the refusal, held window and sound lines, and the single line of a mode or the lock, have not been seen in a client yet, on either client |
| DIAG-14 | the debug coverage check (`docs/debug-coverage/2026-12-31/`, DC-1 and DC-2; the pre-release run), 2026-12-31 | the lines for the spell list edited on the page, and for what a page or a band set dialog turns down, have not been seen in a client yet, on either client |
| BANDS-46 | the settings review (`docs/settings/2026-12-30/`, D-15 and D-16; the pre-release run), 2026-12-31 | the longer act names on the header's one row, their widths and the narrower picker have not been seen in a client yet, on either client |
| RANGE-22..25, BANDS-47..49 | the per-spec ranges (RangeMaster#25), 2027-01-01 | worked out from the build's data and the real code, never seen in a client: where each spec's range ends, and a shipped set following a spec change |

## Release load check

- **REL-LOAD-1. The release build loads clean on each client (releasing-§2.B7).** With Lua errors on
  (`/console scriptErrors 1`, or BugSack), log in to the world on Retail, then `/reload`; repeat on WoW
  Forever. No Lua error and no taint warning at login or after the reload, on either client. **Fail:**
  any Lua error naming this addon or LibKa0s, at login or after the reload.
  Result: Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)
