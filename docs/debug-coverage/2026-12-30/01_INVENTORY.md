# Range Master: debug coverage, inventory, 2026-12-30

- **Standard:** v2.153.1
- **Evaluated:** 50fdc5049812fd07186e269e1cd15fa95c520db4
- **Clients:** Retail and WoW Forever (`standards/ADDONS.md`). Everything was measured under both kit profiles.
- **LibKa0s:** v1.150.0, vendored
- **The standard's text** was read from the sibling checkout, clean and equal to `origin/master` (2a41941c).

`main` marks a class debug-logging-§8 names. The rest is `minor`.

## The flows

| # | Flow | Where | Kind |
|---|---|---|---|
| F1 | Login: saved data, upgrade, the first displays, the character's band set | `core/Database.lua:446`, `:467`, `:193`, `modules/BandSetChoice.lua:517` | main |
| F2 | The range read, the band it falls in, and the display drawn | `modules/Range.lua:200`, `modules/BandSets.lua:394`, `modules/Container.lua:735` | main |
| F3 | The spells the bands ask, chosen again after a spell, talent, spec or level change | `modules/Range.lua:393`, `:580`, `:607`, `core/RangeMaster.lua:128` | main |
| F4 | A display shown or hidden, and by which rule | `modules/Container.lua:809`, `modules/Visibility.lua:98` | main |
| F5 | Displays made, moved, deleted, copied, applied; held by combat; put on a frame, a nameplate or the cursor | `modules/ContainerManager.lua:97`, `:276`, `:382`, `:400`, `modules/Anchors_Frame.lua:49`, `modules/Anchors_Nameplate.lua:159`, `modules/Anchors_Cursor.lua:88` | main |
| F6 | The band set chosen for this character: by class or spec, by hand, forgotten | `modules/BandSetChoice.lua:251`, `:292`, `:375`, `:413` | main |
| F7 | Band sets made, edited, deleted, copied, restored | `modules/BandSets.lua:493-740`, `settings/BandSetDialogs.lua:359-623` | main |
| F8 | Presets: applied, previewed, undone; the first-run window | `modules/Presets.lua:260-367`, `settings/Presets.lua:675` | main |
| F9 | Settings written; pages and dialogs opened | `settings/Schema.lua:393`, `settings/OptionsSetup.lua:49` | main |
| F10 | The profile switched, copied, reset, deleted; the addon turned off and on | `core/RangeMaster.lua:449-482`, `core/LifecycleSetup.lua:152` | main |
| F11 | Test mode, Sim mode, unlock; combat and loading screens | `core/RangeMaster.lua:270`, `:282`, `:338`, `modules/Container.lua:1094` | main |
| F12 | Band sounds, spell chips, the reading rate | `modules/Sounds.lua:103`, `modules/Container.lua:865`, `modules/Ticker.lua:235` | minor |
| F13 | The first-run skin window and its notice | `core/SkinSetup.lua:272`, `:343` | minor |
| F14 | Commands turned down; the frame picker | `settings/Slash.lua:187-331`, `modules/FramePicker.lua:182` | minor |
| F15 | Errors a `pcall` of the addon caught | `settings/BandSetDialogs.lua:274`, `settings/BandSets.lua:590`, `:826`, `:847` | minor |

## The lines

| Tag | Where | What it says | How often |
|---|---|---|---|
| `[Migrate]` | `core/Database.lua:452`, `:457` | each upgrade step, or why it failed | once per step |
| `[Profile]`, `[Set]` | `core/RangeMaster.lua:427` | a profile switched, copied, reset | an event |
| `[Mode]` | `core/RangeMaster.lua:346`, `:351`, `modules/Preview.lua:70` | Test and Sim mode on, off, refused; what is drawn | an event |
| `[Combat]`, `[World]` | `core/RangeMaster.lua:302`, `:271` | combat edges, loading screens | an edge |
| `[Events]` | `core/RangeMaster.lua:150` | an event the client refused | once per event |
| `[Position]` | `core/RangeMaster.lua:409` | how many displays went back | an event |
| `[Containers]` | `modules/ContainerManager.lua:106`, `:287`, `:390`, `:407`, `:427`, `:459`, `:488`, `modules/Container.lua:1098` | made, moved, deleted, copied, held, restored, unlocked | an event |
| `[Anchor]` | `modules/Anchors_Frame.lua:45`, `:58`, `:101`, `modules/FramePicker.lua:102`, `:109`, `:182`, `:190` | held, frame missing, found; the picker | on change |
| `[BandSets]` | `modules/BandSetChoice.lua:259`, `:284`, `:304`, `:384`, `settings/BandSetDialogs.lua:199`, `:375`, `:417`, `:517`, `:614` | assigned, picked, the dialogs | an event |
| `[Presets]` | `modules/Presets.lua:267`, `:295`, `:307`, `:310`, `:317`, `:342`, `:348`, `:438`, `modules/ContainerManager.lua:499`, `settings/Presets.lua:719` | applied, previewed, undone, seeded, the first-run window | an event |
| `[Sim]` | `modules/Sim.lua:228`, `:234`, `:253` | the simulator's own lines | one per step |
| `[Bus]`, `[Launcher]`, `[Cmd]` | `core/Bus.lua:83`, `core/LauncherSetup.lua:64`, `settings/Slash.lua:317` | a refused subscription, a menu entry with no command, a refused reset | an error |

Written by the library, through the sink the addon hands it: `[Set]` (`settings/Schema.lua:393`), `[Cmd]`
(`settings/Slash.lua:454`), `[Cfg]` (`settings/OptionsSetup.lua:49`), `[Launcher]` (`core/LauncherSetup.lua:165`, `:171`),
`[Lifecycle]` (`core/LifecycleSetup.lua:124`), `[TIMING]` (six labels, through `core/DebugLogSetup.lua:22`), and the
`[Init]` summary (`core/DebugLogSetup.lua:199`).

## The report's sections (`modules/Diagnostics.lua`)

| Section | What it prints |
|---|---|
| `state` | schema, profile, client, enabled, stood down, the two modes |
| `lifecycle` | the holds, a running perf capture, the bus |
| `ticker` | running, its rate, the units watched, the counts since login |
| `settings` | what differs from the defaults, for the selected display and the selected band set only |
| `events`, `rejected` | the events registered, and those the client refused |
| `ui` | the settings panel, the launcher, missing libraries |
| `timing` | the library's timed opens |
