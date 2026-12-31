# Settings panel — Ka0s Range Master

Settings → AddOns → **Ka0s Range Master**, built by `LibKa0s-Options-1.0` from the schema
(`settings/OptionsSetup.lua`). The category registers eagerly at load; each page's body builds on its
first show (options-ui-§5). Every page but the landing page and Profiles is a tab strip
(options-ui-§13). Opening the panel in combat is refused with a gray line, and a page shown in combat
by the sidebar is covered by the library's lock (options-ui-§2). The four confirmations a page opens
(Delete container…, Delete band set…, Reset all settings, a Presets tab Apply…) refuse a
Yes given after combat started through the library's `O.RefuseInCombat` (LibKa0s v1.130.0): its gray
notice, once per combat, and nothing written. The press that opens each one is a library button, refused
there. The same confirmation opened by `/rm delete` or `/rm preset`, or by the first-run preset window,
keeps this addon's own rule and acts in combat.

| Page | Covers |
|---|---|
| Ka0s Range Master (landing) | The logo, the TOC Notes line and the slash command list (`settings/About.lua`) |
| General | Master controls, the simulation's pace, the window fade, the presets and the skin, as the tabs Master controls, Simulator, Window, Presets and Skin (`settings/General.lua`, `settings/Presets.lua`) |
| Containers | One range container at a time: a banner picker with New container, and a nav rail of two entries: General, Display (`settings/Containers.lua`, `settings/Containers_Display.lua`) |
| Band sets | One band set at a time, or a shipped preset viewed read-only: a header with the grouped picker, New band set…, Duplicate band set, Copy bands from… and Delete band set…, the origin line under it, the General tab and the Bands editor (`settings/BandSets.lua`); the New, Copy bands from and Restore dialogs (`settings/BandSetDialogs.lua`) |
| Profiles | AceDB profiles: switch, copy, delete, reset (`settings/Profiles.lua`) |

Every Containers and Band sets row is selection-relative, `container.<field>` or `bandSet.<field>`
(`docs/schema.md`), so `/rm get` and `/rm set` reach the item the banner shows, through the registry's
own writer.

## General

### Master controls

Composed by `H.MasterControls` from one declaration; the words and the order are the library's
(options-ui-§15).

| Row | Schema key | Behavior |
|---|---|---|
| Enable Range Master | `enabled` | moves the `disabled` hold on the one latch (`NS.SyncEnabledHold`); off stands the addon down |
| General visibility | `visibility` | always, in combat, out of combat or never; asked by every container on each render and at once on a write (`modules/Visibility.lua`) |
| Master scale | `scale` | scales every display |
| Master opacity | `alpha` | fades every display |
| Lock frame | `locked` | locked displays cannot be dragged; unlocked, every screen container shows its drag strip (`NS.Anchors.RefreshLock`) and, out of combat, every container shows, an absent unit on the placeholder range, each wears the drag strip (name, then the help, settings and close marks; the library places it over the display and flips it under the display at the screen's top), and a cursor or own-plate container waits at its screen point (`NS.Container.RefreshLock`) |
| Debug console | `state.debugConsole` | session-only; shows or hides the console window |
| Minimap button | `global.minimap.shown` | stored in the global store under LibDBIcon's `hide`, inverted; survives every reset (launcher-§3) |
| Test mode | `state.testMode` | session-only; placeholders on every display; refused in combat and ended by it, and ended by Reset all settings and General's Defaults (the row's `default = false`, LibKa0s v1.130.0) (`NS.SetTestMode`) |
| Sim mode | `state.sim` | session-only; the launcher's pair, `NS.SimShown` / `NS.ToggleSimMode`: ticked while a sweep runs or the sim window shows, idle or not (options-ui-§15); unticking stops the sweep or hides the idle window, and ticking with nothing shown starts the sweep, as `/rm sim` does |
| Reset position (button) | — | `NS.ResetPositions`, the same handler as `/rm resetposition`: every screen container back at its new-container point |
| Reset all settings (button) | — | confirms, then `NS.Helpers.RestoreAllDefaults`, the same as `/rm resetall` |

The header **Defaults** button is a page reset, not the global one: it restores every Master controls, Simulator, Window and Skin row on this profile except the minimap row, and keeps the containers, the band sets and the other profiles. Its tooltip says so (options-ui-§12, §13); **Reset all settings** above is the global reset.

### Simulator

One row, the second tab: Master controls and Window are the library's blocks and take no row of an addon's
(options-ui-§13, §21).

| Row | Schema key | Behavior |
|---|---|---|
| Simulation step delay (seconds) | `general.simStepDelay` | 0.2 to 5 in 0.1 steps, default 1; how long `/rm sim` waits before the next step, taken by the step after a change (`NS.Sim.StepDelay`) |

### Window

The window fade (options-ui-§24; LibKa0s#98, LibKa0s v1.134.0) and Tool window scale (LibKa0s#167,
v1.148.0), the third tab: four rows composed by the library's `O.FadeRows{ base = "general", toolScale = { windows, masterScale } }`, in its
words, stored on the profile. The scale row's tooltip names the windows `settings/General.lua`'s `TOOL_SCALE` lists (LibKa0s#179):
"Scales this addon's debug console, copy, simulator, performance and skin picker windows. Separate from Master scale."

| Row | Schema key | Behavior |
|---|---|---|
| Fade windows and displays | `general.fade` | on by default; off, every window and range display below shows and hides at once |
| Fade-in duration (s) | `general.fadeIn` | 0 to 1 in 0.05 steps, default 0.2; 0 is no fade; grayed while the fade is off |
| Fade-out duration (s) | `general.fadeOut` | likewise |
| Tool window scale | `general.toolScale` | 0.5 to 2 in 0.05 steps, default 1; the size of the debug console, copy, simulator, performance and skin picker windows, separate from Master scale; a change resizes the open ones at once, each around its own center |

`core/RangeMaster.lua` registers `profile.general` with LibKa0s-Widgets-1.0's fader in `OnInitialize`
(`W.RegisterFade`), which reads it at every show and hide, so a write or a profile switch needs no
reaction. What fades (standalone-windows' *Fading in and out*): every screen container, on every show
and hide its visibility rules, a preview or the unlock make, to its opacity (the layout's times the
visibility's, its resting alpha), an All nameplates container's stand-in among them as a preview or
the unlock ends (TS-2, `docs/data-flow.md`); the preset picker; the band set dialog; and the library's own windows
(the debug console, its copy window, the sim step panel). A container deleted, disabled or stood down
goes back to its pool at once, its fade finished first, so no fade runs on a recycled frame. Left out: a per-plate
instance of a `nameplates` container, a pooled frame that comes and goes with its plate (C8 of
Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`); the stand-in preview nameplate and the
frame picker's overlay (anchoring aids, not displays); the drag strip and the TestStrip, which follow
their display; StaticPopup confirmations (the client's frame). Escape closes a window at once.

### Presets

A host tab (options-ui-§13) after Window and before Skin (`before = "Appearance"`): one card per preset (Simple,
Intermediate (Range Text), Intermediate (Range Numbers), Advanced, Expert, Ka0s), each its `NS.Presets.Describe` lines and an **Apply <name>…** button, then
**Undo last preset**, with no heading of its own (options-ui-§7, §34). Apply goes through `NS.ConfirmPreset`: a profile with containers is asked first
(the popup names the preset and the count it replaces); an empty one applies at once. `/rm preset`
takes the same route.

### The preset picker

A standalone window (`settings/Presets.lua`, shaped as AuraMaster's `settings/PresetPicker.lua`),
shown once per profile while `seeded` is false (marked seen as it shows, held through combat) and on
demand from a bare `/rm preset`. Title **Choose a preset** with the settings and close marks, the
owner line, a LibKa0s dropdown of the six presets (`Simple - 4 containers`, ..., `Expert - 6 containers`, `Ka0s - 5 containers`), a one-line
blurb, *The skin picker opens next.* while that one is due, two toggles (**Containers:
locked/unlocked**, **Test mode: on/off**), **Apply** and **Not now**, and the footer *Change it later
on the General page > Presets.* Opening records the lock, unlocks and turns test mode on. A pick previews the
preset on the real screen (`NS.Presets.BeginPreview`: the player's set snapshotted once, at the first
pick). **Apply** keeps it, behind the confirm when the player has containers of their own (the Undo
slot is then the set from before the picker), locks and puts test mode back as the window found it (off,
unless the player already had it on; so does every other close); with nothing picked it keeps what is there. A new profile already holds **Simple**, seeded by the load pass
(`core/Database.lua`'s `SeedStarters`; spec `docs/superpowers/specs/2026-12-10-seed-simple-design.md`),
so the window opens over it and previews nothing until a pick; on the first-run showing, Apply over
that untouched seed (`NS.Presets.SeedUntouched`) replaces it with no confirm, while a seed the player
has edited is confirmed as any other set. **Not now**, the close mark and Escape restore the player's
set (on a new profile, the seed) and the lock the window found; each offers the skin picker next. A
profile with no containers of its own (one the player emptied) previews Simple as the window opens
and is left empty by every close. The settings mark closes it the same way as Not now and
opens this tab instead, the skin picker left due. Combat starting restores a preview; a pick in
combat is refused. AceDB's `OnProfileShutdown` and `OnDatabaseShutdown` take it down with its
preview restored into the profile it was taken on, before a switch or a SavedVariables write; a
reset or a copy drops the preview instead.

**No minimize mark** (standalone-windows, standard v2.132.0; Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`): this picker, like AuraMaster's, and the band set
dialogs below are carved out as popups and dialogs (ruling D7), and the containers are HUDs with no
title band; the debug console carries the library's stock mark (D9). So no window here folds, and
there is no folded mode word for the fold's marker (WidgetsHeader minor 6, LibKa0s v1.134.0) to replace.

The window fades in and out (General > Window). A second `/rm preset` during its fade-out reverses
it and opens it afresh; a press on its buttons or close mark during that fade does nothing, and the
fade-out's own hide is not read as Escape.

### Skin

The library's `O.AppearanceTab` (skinning-§3), drawn over the `skin.*` skip-render rows: source, skin,
the Scope's Ignore settings panel and Ignore fonts, the Font and Texture overrides and the Font outline.
A pick lands through `NS.WriteSkinChoice` and the write seam.

## Text boxes

Every text row (Name, Frame name, Caption text, Unknown label, and a band's Label and Spell IDs) is the
library's save box (LibKa0s v1.151.0, `OptionsSaveBox.lua`). It stores on Enter or a click on the
**Save** button inside it, never on losing focus; its edge is orange while the text is not stored, and
Escape puts the stored text back. The library keeps unsaved text for the session, by what it was typed
for, which this addon names in each row's `draftKey`:

- a `container.*` or `bandSet.*` row, the container or band set selected (stamped by
  `NS.StampSelectionRows`);
- a band's Label and Spell IDs, the band itself (`NS.BandSets.BandKey`). These rows have no path, and a
  band's place moves when a band is added or removed, so neither could name it.

A profile change, copy or reset forgets all of it (`docs/profiles.md`). A list of Spell IDs that is
refused stays in its box, unsaved. The band set dialogs' boxes are plain ones: they have their own
buttons.

## Containers

The band carries the page's only picker and **New container** (`O.PageBanner` with `action`). The nav
rail picks which part of the selected container is shown; each entry is its own page key, so the
header **Defaults** restores every tab of the entry on screen, for the container in the band. The
General entry's **Sounds** subsection is not drawn for a `nameplates` or `nameplatesExceptTarget`
container (`shownWhen` the unit is a single one, options-ui-§22), and neither is **Hide with no unit**. Visibility and Sounds were rail
entries of their own until the 2026-12-09 settings rework (`docs/settings-rework/2026-12-09/`), which
folded them into the General tab (options-ui-§21, *Shared family names*); no schema path moved, and a
page held on a retired entry heals to General. No page draws a band preview: General's Preview section and the Band sets
page's band ribbon were removed (plan 2026-11-19 M8); `/rm bands` keeps its chat ribbon
(`NS.BandRibbon`, which only that verb calls now).

| Entry (page key) | Tabs | Rows |
|---|---|---|
| General (`containers`) | General, Position | Enable this container, alone and unheaded (options-ui-§7); Name and what it tracks: Name, Unit, Band set, Friendly band set (both are this character's pick, `modules/BandSetChoice.lua`: Band set's first entry, **Default band set (<name>)**, is no pick and names the set this character then uses: its assignment on this profile, chosen with **Use for this character** on the Band sets page (R4-RM-01); only while none is written, its class set when the profile has one, else the container's own set unless that is another class's, else the first set that is no class's); Visibility: Show (always, in combat, out of combat), Reaction, Hide with no unit, Out of combat opacity; Sounds (a single-unit container only): Play band sounds, Sound channel, Sound delay (`container.sounds.delay`, 0 to 2 seconds, default 0.2), Sound interval (`container.sounds.interval`, 0 to 10 seconds, default 1, 0 = no limit), then the note *Each band's own sound is chosen on Band sets > Bands.*; then Duplicate container, Delete container… (confirmed) and Copy settings from. Position: Attach to, Frame strata and Frame level (0 = automatic) (every mode; 1 is the lowest in the strata, up to 100), then the rows of the chosen placement only (`shownWhen`, options-ui-§22), read as AuraMaster's Position tab: what it attaches to's anchor point and This container anchor point side by side, then X and Y side by side. On the unit frame: Unit frames from (Blizzard, EllesmereUI, ElvUI, Shadowed Unit Frames, Custom frame (by name); every addon is offered whether it is loaded or not, since a missing frame hides the container and is asked for again), Frame name for a custom frame, **Pick on screen**, Unit frame anchor point, This container anchor point, X offset, Y offset. On screen: Screen anchor point, This container anchor point, X position, Y position. At the cursor: This container anchor point, X offset, Y offset. On the nameplate: Attach to part (Nameplate; Cast bar: EllesmereUI's cast bar, else the game's own, else the plate; or Cast bar while casting, else nameplate, which moves between the two as the unit's casts start and stop), Nameplate anchor point, This container anchor point, X offset, Y offset (and Friendly nameplates too for All nameplates and All nameplates except target); while unlocked a preview nameplate shows where the container sits on one |
| Display (`containers_display`) | Layout, Frame, Number, Text, Dot, Spell chips | Layout: **Arrangement** (Direction, Align `container.layout.align`: Left, Center, Right, Spacing, Padding), **Size and opacity** (Container scale, Container opacity, Size `container.layout.sizing`: Fit its content, or Fixed size, with Width and Height drawn for Fixed size only, options-ui-§22), then **Element order**: a LibKa0s-Widgets `ReorderPool` (LibKa0s#161: its rows built once, then bound again on each render) shaped as MultiMeters' Columns list, one row per element (the `segment` handle, an on/off tick that writes the element's own `enabled` row, its tooltip saying what a click will do, the name at the right); the elements turned on come first and only they drag (the list's `boundary`), the ones turned off sit dimmed below with no handle; a drop or a tick writes `container.elements.order` as the list shows it (options-ui-§18; on the CLI the row takes names, `number,text` putting those first); the composed border block with **Border opacity** (`container.frame.border.alpha`, 25% on a new container) as its extra, and the background pair (on for a new container), Band tint opacity last (drawn only while the background's Color from is Band color); Number: Show number, then **Reading** (Format, and Number and text on one line, `container.layout.joinText`, on by default: the number writes the band's label too, "28+ OOR", and the Text element takes no cell; its tooltip ends *Needs Show number and Show band label (Containers > Display > Text).*), then the composed Font block; Text: Show band label, then the composed Font block with Uppercase as its last row, then on the same Text tab, under a **Caption** heading, the caption naming the container (`container.label.*`, off by default; its own tab until RNG-11 held the entry to options-ui-§13's six tabs, no path moving; *Label* until the 2026-12-09 rework, which gave the caption and the band's word separate names): Show caption, Caption text (an EditBox that applies on Enter; empty shows the container's name), Position (Inside top, Outside top, Inside bottom, Outside bottom, Inside left, Outside left, Inside right, Outside right: inside sits beside the elements within the border and grows the container; outside sits beyond the border, `gap` px off its edge, and the container keeps the elements' size; `top`/`bottom`/`left`/`right` stored are the inside ones), Align (Left, Center, Right; shown for the tops and bottoms only), Spacing (px), then the composed Font block under **Caption font** (its face `Skin` = `""` stored, with the caption's color and Color from); Dot: Show dot, then **Shape and size** (Shape, Size (px)), then **Style**: a tile per style (Plain, Matte, Glossy, Glowing, Neon, Gem), each the stored shape's art in that style, a click writing `container.elements.indicator.style` (a skipRender dropdown row on the CLI; the subsection, its heading and its tiles are not drawn while the shape is Bar or Spell icon, options-ui-§22), then **Color** (the composed Dot color pair); Spell chips: Show spell chips, Style, Size, Spacing (`container.elements.spells.spacing`, 0 to 20 px, default 2), a note naming `/rm sim` (Test mode draws each chip the character knows in range and any other with no answer; only the sweep draws one out of range, or lit then dimmed: test-sim re-look 2026-12-14, TS-4), then **Spell list** (RangeMaster#14, `settings/Containers_SpellChips.lua`): a note naming whose list it is, a `ReorderPool` of the logged-in class's spells (its seeds until a list is stored: the first add, remove or drag copies them into a stored list for that class), each row the `segment` handle, the spell's icon (cropped 0.08 a side through Core's `SetIcon`, skinning-§11) and name, its ID in gray and a remove mark (an ID this client cannot name reads *Unknown spell* with the question mark), the library's `IdInput` (Add a spell: an ID, a shift-clicked link or a name), and **Use class defaults** while a list is stored; every write is `NS.CM.SetField(id, "elements.spells.list.<CLASS>", ids)`, at most 12, so the chips follow at once; on the CLI `container.elements.spells.list` reads what the chips show and takes IDs, comma-separated, or `default` |

**A row under a switch is gray while the switch is off** (`NS.ContainerValues.GrayWhileOff`), and its
tooltip ends "Needs <the switch>." (options-ui-§21, §32): Sound channel, delay and interval under Play band sounds, Band tint
opacity under Show background, and on Number, Text, Dot and Spell chips everything under Show number,
Show band label, Show caption, Show dot and Show spell chips. Number and text on one line needs both of its
elements. The swatches and Color from stay live (options-ui-§17), and so does the Spell list, whose first
spell the dot's Spell icon shape draws too. Every row's tooltip says its default: `NS.StampSelectionRows`
marks where it goes and the library writes it at the hover from the live default (options-ui-§32).

Every color swatch's companion is the container's three-value **Color from** (band, fixed, class;
options-ui-§17), declared `classColorSource = "unit"`: a range container describes its unit.

Every composed block offers the skin (LibKa0s v1.108.0, OptionsCompose minor 20), but its rows take
this addon's defaults from the template (the owner, 2026-11-23; `docs/ARCHITECTURE.md`, *Documented
deviations*): Font flags default to `OUTLINE`, with **From skin** a value to pick, and every companion
starts off. Each swatch is followed by **Use the skin's color** (`colorFromSkin`), read while Color from is Fixed color: the number, text and dot then
draw the skin's HUD text color, the caption its HUD label color, the border `bar.border` and the
background `bar.bg`; Band color and Class color are not changed by it (the band color is the range's
meaning, owner U-30). Font shadow is followed by **Use the skin's shadow** (`shadowFromSkin`; Font
shadow is grayed while it is on), and the border's style by **Use the skin's border** (`textureFromSkin`:
a skin with a real bar border draws it and grays Border style, thickness and Show border; under a
skin's None they stay the player's). The face takes no companion: its first value, Skin's font, is the
skin's own. The Dot tab's Style tiles wear the skin's input colors only with the Scope's Ignore
settings panel cleared, as the labels beside them do; it is on by default, and the tiles are stock.

## Band sets

The band set manager (RangeMaster#21, `docs/superpowers/specs/2026-11-25-band-set-manager-design.md`).

**The header** (`O.PageHeader`, one AceGUI Flow group: `O.PageBanner` holds four acts since OptionsTabs minor 18,
but not the origin line under them or the grouped picker) is the
picker, then **New band set…**, **Duplicate band set**, **Copy bands from…** and **Delete band set…**. They act on the set whole,
so they sit above the tab strip (options-ui-§14) and none is on the General tab. Delete asks first, moves
the set's containers to the default set, and is disabled while the profile has one set.

**The picker is grouped.** Each group is led by a disabled row in the skin's heading color (AceGUI's
`SetList` takes one item type, so the groups are rows a click cannot choose). In the open list a group
row draws three points larger than a set and flush left, with no band behind it (R5-RM-01; the band
R5-RM-01 drew in that same color was removed by R6-RM-01), and the New, Copy bands from and Restore
dialogs' dropdowns dress theirs the same way:

| Group | Rows |
|---|---|
| Your band sets | every stored set in `bandSetOrder`: on a new profile its creator's set alone, then each set a character is assigned or the player makes (R4-RM-02); this character's assigned set `(default)` (R4-RM-01), one that differs from its preset `· modified`; a set made from a class preset (its `origin`) in that class's color, renamed or modified, any other plain (R5-RM-02) |
| Shipped presets · Classes | every `CLASS_KEYS` preset this client has (13 on Retail, 9 on WoW Forever, Hunter among them), each in its class color, yours `(your class)` |
| Shipped presets · General | Melee / Ranged in lime, Caster 40 in rose, Healer in aqua: colors of their own, none a class's (`NS.Constants.PRESET_COLORS`, R5-RM-03) |

A preset's value is `preset:<key>` (`NS.BandSets.PresetKeys`). Choosing one **views** it
(`NS.ViewPreset`, session state `NS.State.viewedPreset`, never stored and never a container's set).

**The origin line**, under the picker:

- A set of yours with an origin on this client (`set.origin`) reads `From the Paladin preset`, then
  `· modified (match rule, band 2 label and 1 more)` when `NS.BandSets.Diff` has entries, beside
  **Restore Paladin preset…**, enabled only while modified.
- A set with no origin, or one whose preset this client lacks (a Retail class key on WoW Forever), has no
  origin text: its line holds the character act alone (below), and without a character scope it has no
  line.
- A set of yours always ends the line with its character act (R4-RM-01; the owner, round 4: "One per
  character"): **Use for this character** makes it the band set this character uses on this profile,
  which every container without a band set of its own follows. A container whose Band set this character
  had on the set it used until then follows too: the v5 upgrade pinned every container's old set as the
  loading character's pick, so on an older profile those read as picks (other characters keep theirs; chat says
  `'<name>' is now this character's band set on this profile.`). On the set already assigned it reads
  **This character's band set**, disabled. A set with no origin shows the act beside `This character
  uses this band set.` or `This character uses <name>.` The page opens on the assigned set after a
  login or a profile change (the selection is session state, never stored). Without a character scope
  (the no-AceDB fallback) there is no act.
- A viewed preset reads `A shipped preset: read-only. Make it yours to use it on a container or to edit
  it.`, beside **Use this preset…** (the New dialog, prefilled with the preset and its name) and **Copy
  into a set of mine…** (Copy bands from, the preset as the source and a dropdown of your sets as the
  target).

**While a preset is viewed**, both tabs show its values with every control disabled, Duplicate band set, Copy
bands from and Delete band set are disabled and New band set… stays enabled. Every `bandSet.*` write (`/rm set`,
`/rm reset`, the header **Defaults**) is refused with `A shipped preset is being viewed, and it is
read-only: choose one of your band sets first (/rm bands lists them).` Choosing a set of yours, `/rm
bands N` or a profile change ends the view.

**The dialogs** are one companion window (`settings/BandSetDialogs.lua`: MODAL, toplevel, clamped,
close mark only, skinned; Escape, Cancel, the Settings panel closing and a profile change take it down).

| Dialog | Controls | Writes |
|---|---|---|
| New band set | Name (unique through `UniqueName`; it follows the start until typed in), then Start from: (•) A shipped preset, a dropdown of every preset (the classes in class order, then the general ones), starting on your class; ( ) A copy of one of my sets, a dropdown; ( ) Blank: one open-ended band; Create, Cancel | `Create(name, key)`, `Duplicate` then `Rename`, or `Create(name, {})`; the new set is selected |
| Copy bands from | Into (the current set, or a dropdown of yours from Copy into a set of mine…); From (your other sets, then every preset); Bands (always on), Sounds on enter (on), Match rule and unknown label and color (off); the summary, `Paladin's 4 bands are replaced by Mage's 5. Its name and the containers using it stay.`; Copy, Cancel | `CopyFrom(id, source, opts)`, never into itself |
| Restore Paladin preset | `Put 'Paladin' back to the Paladin preset. What changes:`, then one line per `Diff` entry (`Band 2 label: HOLY -> JUDGE`), eight at most, then `and N more`; Keep my sounds (on); Restore, Cancel | `RestorePreset(id, keepSounds)`; refused aloud when the set has no preset on this client or already matches it |

**Undo.** Before Copy or Restore the dialog takes `NS.BandSets.Snapshot()`, and the chat line names the
verb: `Restored 'Paladin' to the Paladin preset. /rm bands undo puts it back.` (or `Copied the bands of
'Mage' into 'Paladin'. ...`). `/rm bands undo` (`NS.UndoBandSets`) puts back only the set that was
written, so a set made, edited or deleted since is left as it is. One level, per profile, this session;
refused when that set has been deleted since. The addon and LibKa0s have no chat-link pattern, so the
Undo is the verb the line names, as `/rm preset undo` is after a preset.

**General**: the Name and matching subsection (Name, Match band by), the containers using the set
under it, then the Unknown range subsection (Unknown label, Unknown color, a palette swatch with no
class companion).
**Bands** (a host editor, with no band ribbon above it) is a side-tab group (`O.SideTabs`, the nav
rail's look drawn inside the content, 170 px wide): a rail on the left with one entry per band,
`1 MELEE · 0–5 yd` (place, label, span) led by a chip of the band's frame color and with the band's
heading as its tooltip, and beside it only the selected band's heading and controls; **Add band**
and **Remove band** share one row under the rail (Remove band acts on the selected band and is
disabled while the set has one band), then the sounds note. The rail is the tab's second level, in the scroll
(options-ui-§13: one tab divided by like subjects; no third level). The band selected is session
state (`NS.State.selectedBand`, never persisted): it survives a redraw, **Add band** selects the new
band, **Remove band** selects its neighbor (the band after it, else the one before), an index the set
no longer has clamps to the last band, and another band set opens on band 1. A rail click is refused
in combat by the library. The selected band's controls: **Defined by** first (Yards, Spell, Dead zone,
Beyond the last spell band; written through `NS.BandSets.SetBandRule`), then the yard slider, Label,
Frame / Text / Dot color and Sound on enter. A spell
band adds **Role** (Melee, Ranged, Friendly, then the class's range tiers, "10 yd tier" to "30 yd tier", `core/Constants.lua` `TIER_ROLES`), **Spell IDs** (comma-separated, empty for the class's
anchors; a part that is not a whole ID refuses the entry aloud) and a read-out note naming the spell a
tick asks (`NS.Range.AnchorFor`) and the range the client reports ("Now: Arcane Shot (3044), 8-41 yd",
"melee range", "range not reported"), or "Not learned: using 5-30 yd" when nothing resolves. On a band
with a rule the slider reads **Fallback (yards)**; a yard band keeps **Up to (yards)**. A band's heading
carries its rule ("(Spell: Ranged)", "(Dead zone)", "(Beyond the last spell band)"). The page redraws on
`BANDSETS_CHANGED` and on `ANCHORS_CHANGED` (a talent, form, level or spell change, a band's own Spell IDs
list included), coalesced to the next frame. The bands are ordered
by their edges (`modules/BandSets.lua` normalizes every write), so a band moves by moving its edge and
there is no reorder control (options-ui-§18 binds a list whose order is the setting; this one's is
derived). The band colors are palette swatches (options-ui-§17's one exemption): each identifies a
band, so none takes a class-color companion; class color is the container's own Color from. A band's
controls are path-less (options-ui-§13 host editor), so `/rm get|set` does not reach them; every
band-set name is unique (`NS.BandSets.UniqueName`), and a name two sets still share (a hand-edited
SavedVariables file) is refused by `/rm bands` as ambiguous. The header **Defaults** restores the match rule and the unknown label and
color; the name and the bands are kept (its tooltip points to Restore preset for the bands), and it is
refused while a preset is viewed.

## The launcher

One LibDataBroker launcher object registered with LibDBIcon (`core/LauncherSetup.lua`), labeled
`Ka0s Range Master`, with the 128 logo. Left-click opens the settings; right-click opens the menu:
**Enabled**, **Locked**, **Test mode**, **Sim mode** (ticked while a sweep runs or the sim window shows, the box's own pair), each the matching slash verb's own handler, and
the library's *Open skin selector*. While disabled, every entry but Enabled is grayed. There is no
Show window entry and no key binding: the addon has no primary window.

## Fixed by design

What a player might expect a setting for and has none, by the owner's ruling (options-ui-§27). One row
per element or value, edited in place; the dated `docs/settings/<YYYY-MM-DD>/` bundles hold the drafts
and the rulings. Only what the owner has ruled fixed goes in, and a row leaves with its element.

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Length and thickness of the dot's Bar shape | `modules/Elements_Indicator.lua:64` | 3 times *Size (px)* long, half of it thick, at least 4 px | *Size (px)* already sets both at once; a second pair of sliders would be read by one shape of nine. | A player asks for a longer or thinner bar, or the bar gains a display of its own. | 2026-12-31, settings/2026-12-30 |
| Thickness of a spell chip's colored edge | `modules/Elements_Spells.lua:49` | 1 px | A value a setting would break: the edge is drawn inside the icon, so a thicker one covers the art of a 10 px chip. | A player says the edge is hard to see, or the edge moves outside the icon. | 2026-12-31, settings/2026-12-30 |
| Alignment of the elements across the direction | `modules/Container.lua:590` | centered | The cells are the elements' own heights (or widths, when stacked), and a shared center line is what keeps a number, a dot and a chip row reading as one line. *Align* moves the whole content. | A player asks for elements lined up at the top or the left edge. | 2026-12-31, settings/2026-12-30 |
| Room kept for the range number | `modules/Elements_Number.lua:74` | the widest usual figure of the chosen format | A value a setting would break: with less room the display changes width as the figure moves. *Fixed size* is the player's control over the width. | A format is added, or a player reports a gap beside the number. | 2026-12-31, settings/2026-12-30 |
| Draw order inside a container | `core/Constants.lua:125` | background, border, elements, drag strip | A value a setting would break: another order hides an element behind the background or puts the strip out of reach. | An element is added that must sit under another. | 2026-12-31, settings/2026-12-30 |
| Size of the preview nameplate | `modules/Anchors_Mockplate.lua:35` | 120 x 12 px, 70% full | It is a stand-in for the client's plate, shown only while unlocked. Its size changes nothing a player keeps. | The client's default plate changes size, or offsets tuned on the preview do not match a real plate. | 2026-12-31, settings/2026-12-30 |
| Size and scale of the preset picker | `settings/Presets.lua:195` | 300 px wide, as tall as its text | Complex window geometry, and a window that is answered once per profile. It follows the game's UI Scale. | The picker becomes a window that stays open, or a player asks. | 2026-12-31, settings/2026-12-30 |
| Size and scale of the band set dialogs | `settings/BandSetDialogs.lua:55` | 440 px wide, as tall as its controls | Complex window geometry. The dialogs belong to the settings panel and close with it, and that panel follows the game's UI Scale. | A dialog can stay open without the panel, or a player asks. | 2026-12-31, settings/2026-12-30 |
| Row heights, tile sizes and the band rail on the settings pages | `settings/Containers_Display.lua`, `settings/Containers_SpellChips.lua`, `settings/BandSets.lua:492` | 30 and 28 px rows, a 170 px rail | Complex window geometry: the lists' drag math and the longest rail entry are sized to them. | Text is clipped in a locale, or a list gains a compact mode. | 2026-12-31, settings/2026-12-30 |
| No sound for the first band after a unit change, and none for an unknown range | `modules/Sounds.lua:105` | silent | A value a setting would break: every change of target would make a noise, whether or not anything moved. | A player asks to hear the band of a new target. | 2026-12-31, settings/2026-12-30 |
| How often range is read | `modules/Ticker.lua:38` | every 0.1 seconds, 0.05 in combat | A performance value. The addon's time and memory limits are measured at these rates, and a slower one shows the wrong band for longer. | A capture shows the reads cost too much, or a player asks for a slower rate on an old machine. | 2026-12-31, settings/2026-12-30 |
| Wait before spells are looked up again after a talent, form or gear change | `modules/Range.lua:108` | 0.5 seconds | No player meaning: it joins the burst of events one change sends into one look-up. | A band stays wrong after a talent change. | 2026-12-31, settings/2026-12-30 |
| Most spells one chip list holds | `modules/ContainerManager.lua:198` | 12 | Each spell is asked of the client up to 20 times a second while the container shows. | The reads get cheaper, or a player runs out of room. | 2026-12-31, settings/2026-12-30 |
| Farthest a melee spell's answer is believed | `modules/Range.lua:131` | 8 yards | A fact about the client, not a preference: a melee spell can answer yes from anywhere. | The client gives a melee attack a longer reach, or stops answering so. | 2026-12-31, settings/2026-12-30 |
| The simulation's walk | `modules/Sim.lua:50` | 50 yards to 0 in steps of 5, with a stop at 7, then unknown | It is chosen to pass through every shipped band, so each run shows the same thing on every client. *Simulation step delay (seconds)* sets its speed. | A shipped band falls between two steps. | 2026-12-31, settings/2026-12-30 |
| Longest name, caption and band label | `settings/BandSets.lua:107`, `settings/Containers.lua:229`, `settings/Containers_Display.lua:286`, `settings/BandSets.lua:448` | 40, 40 and 12 characters | A longer name does not fit the pickers, and a longer label does not fit the band rail. | A player or a translation needs more. | 2026-12-31, settings/2026-12-30 |
