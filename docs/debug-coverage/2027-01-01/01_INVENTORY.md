# Range Master: debug coverage, inventory, 2027-01-01

- **Standard:** v2.154.0
- **Evaluated:** 511b679eb4ce44771706c5adecd51e0dd8a465f8
- **Clients:** Retail and WoW Forever (`standards/ADDONS.md`). Everything was measured under both kit profiles.
- **LibKa0s:** v1.152.0, vendored
- **The standard's text** was read from the sibling checkout, clean, at e0d5927b, the head of its GitHub `master`. It is the
  commit the check of 2026-12-31 read.

One commit changed Lua since that check: `4cb9103` (RangeMaster#25). A spec can have a spell list of its own, three band sets
belong to a spec, and a shipped set follows a spec change. It adds flow F16 and changes F3 and F6. The rest of the inventory was
carried over, with the line numbers of the changed files read again.

`main` marks a class debug-logging-§8 names. The rest is `minor`.

## The flows

| # | Flow | Where | Kind |
|---|---|---|---|
| F1 | Login: saved data, upgrade, the first displays, the character's band set | `core/Database.lua:447`, `:474`, `modules/BandSetChoice.lua:585` | main |
| F2 | The range read, the band it falls in, and the display drawn | `modules/Range.lua:209`, `modules/BandSets.lua:403`, `modules/Container.lua:746` | main |
| F3 | The spells the bands ask, chosen again after a spell, talent, spec or level change | `modules/Range.lua:447`, `:465`, `:654`, `:681` | main |
| F4 | A display shown or hidden, and by which rule | `modules/Container.lua:820`, `modules/Visibility.lua:102` | main |
| F5 | Displays made, moved, deleted, copied, applied; held by combat; put on a frame, a nameplate or the cursor | `modules/ContainerManager.lua:97`, `:282`, `:407`, `modules/Anchors_Frame.lua:64`, `modules/Anchors_Nameplate.lua:177`, `modules/Anchors_Cursor.lua:86` | main |
| F6 | The band set chosen for this character: by class or spec, by hand, forgotten | `modules/BandSetChoice.lua:257`, `:343`, `:435`, `:473` | main |
| F7 | Band sets made, edited, deleted, copied, restored | `modules/BandSets.lua:522-794`, `settings/BandSetDialogs.lua:359-648` | main |
| F8 | Presets: applied, previewed, undone; the first-run window | `modules/Presets.lua:263`, `settings/Presets.lua:677` | main |
| F9 | Settings written; pages and dialogs opened; a settings box or list that refuses | `settings/Schema.lua:398`, `settings/OptionsSetup.lua:49`, `settings/Containers_SpellChips.lua:76`, `settings/BandSets.lua:423` | main |
| F10 | The profile switched, copied, reset, deleted; the addon turned off and on | `core/RangeMaster.lua:426`, `:474`, `core/LifecycleSetup.lua:126` | main |
| F11 | Test mode, Sim mode, unlock; combat and loading screens | `core/RangeMaster.lua:271`, `:302`, `:338`, `modules/Container.lua:1113`, `modules/Preview.lua` | main |
| F12 | Band sounds, spell chips, the reading rate | `modules/Sounds.lua:83`, `:116`, `modules/Ticker.lua:235` | minor |
| F13 | The first-run skin window and its notice | `core/SkinSetup.lua:288` | minor |
| F14 | Commands turned down; the frame picker | `settings/Slash.lua:177`, `modules/FramePicker.lua:182` | minor |
| F15 | Errors a `pcall` of the addon caught | `settings/BandSets.lua:92`, used at four places | minor |
| F16 | A spec change: the character's shipped band set follows it to the spec's own, or stays | `modules/BandSetChoice.lua:319`, called from `:343`, `core/RangeMaster.lua:247`, `:254`, `:270` | main |

## The lines

| Tag | Where | What it says | How often |
|---|---|---|---|
| `[Migrate]` | `core/Database.lua:451`, `:459` | an upgrade, one line for all its steps, or the step that failed and its error | once per login that did one; held until logging starts |
| `[Range]` | `modules/Trace.lua` | a display shows another band, and what picked it; unknown, with its reason; no unit | on change, one a second per display at most |
| `[Range]` | `modules/Range.lua:454`, `:686` | the spells each role asks; a change that waits while the addon is off | when they differ from the last ones |
| `[Visibility]` | `modules/Trace.lua` | a display hidden, by which rule, or shown | on change, one a second per display at most |
| `[Containers]` | `modules/ContainerManager.lua:106`, `:113`, `:293`, `:397`, `:414`, `:434`, `:466`, `:495`, `modules/Container.lua:1117`, `modules/Anchors_Screen.lua:162` | made, moved, deleted, copied, held, held work done, closed by its strip | an event |
| `[Containers]` | `settings/Containers_SpellChips.lua:91`, `:99` | the spell chips list edited on the page, and a spell it did not add | one per edit or refusal |
| `[BandSets]` | `settings/BandSets.lua:182`, `:424`, `:993` | what the Band sets page turns down | one per refusal |
| `[Anchor]` | `modules/Anchors_Frame.lua:46`, `:61`, `:104`, `:122`, `modules/Anchors_Nameplate.lua:174`, `:194`, `modules/FramePicker.lua:102`, `:109`, `:182`, `:190` | frames and nameplates: held, missing, found, refused; the picker | on change |
| `[BandSets]` | `modules/BandSetChoice.lua:266`, `:312`, `:330`, `:354`, `:364`, `:444`, `modules/BandSets.lua:555-794`, `settings/BandSetDialogs.lua:199-629`, `settings/BandSets.lua:94` | assigned, moved with the spec, waiting for the spec, picked, every edit and its refusals, the dialogs and what they turn down, a caught error | an event |
| `[Presets]` | `modules/Presets.lua:270-442`, `modules/ContainerManager.lua:506`, `settings/Presets.lua:686`, `:709`, `:723` | applied, previewed, undone, seeded; the first-run window held, shown, marked | an event |
| `[Skin]` | `core/SkinSetup.lua:251` | the skin picker held, queued, shown | once each |
| `[Sound]` | `modules/Sounds.lua:80` | a sound not found, or not played by the client | once per sound |
| `[Mode]`, `[Combat]`, `[World]` | `core/RangeMaster.lua:346`, `:351`, `:302`, `:271`, `modules/Preview.lua` | modes on, off, refused; combat edges; loading screens | an edge |
| `[Profile]`, `[Set]`, `[Position]` | `core/RangeMaster.lua:427`, `:476`, `:409` | a profile switched, copied, reset, deleted; displays put back | an event |
| `[Cmd]` | `settings/Slash.lua:178`, `:245`, `:248`, `:318`, `:322`, `:342`, `settings/Presets.lua:96`, `:742`, `:748`, `settings/BandSetDialogs.lua:362`, `:370`, `settings/Containers.lua:536` | a command this addon refused | one per refusal |
| `[Sim]` | `modules/Sim.lua:235`, `:241`, `:260` | the simulator's own lines | one per step |
| `[Events]`, `[Bus]`, `[Launcher]` | `core/RangeMaster.lua:150`, `core/Bus.lua:83`, `core/LauncherSetup.lua:64` | an event the client refused, a refused subscription, a menu entry with no command | an error |

Written by the library, through the sink the addon hands it: `[Set]` (`settings/Schema.lua:398`), `[Cmd]`
(`settings/Slash.lua:482`), `[Cfg]` (`settings/OptionsSetup.lua:49`), `[Launcher]` (`core/LauncherSetup.lua:165`, `:171`),
`[Lifecycle]` (`core/LifecycleSetup.lua:126`), `[TIMING]`, and the `[Init]` summary (`core/DebugLogSetup.lua:206`).

## The report's sections (`modules/Diagnostics.lua`)

| Section | What it prints |
|---|---|
| `state` | schema, profile, client, enabled, stood down, the two modes |
| `lifecycle` | the holds, a running perf capture, the bus |
| `ticker` | running, its rate, the units watched, the counts since login |
| `displays` | each display's unit, switch, anchor and band sets, and what it shows now and why |
| `band sets` | class, spec, the set the character was given, each set's bands, the spells asked |
| `settings` | what differs from the defaults, for the selected display and the selected band set |
| `events`, `rejected` | the events registered, and those the client refused |
| `ui` | the settings panel, the launcher, missing libraries |
| `timing` | the library's timed opens |
