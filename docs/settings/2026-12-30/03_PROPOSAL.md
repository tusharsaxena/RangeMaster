# 03 - Proposal (2026-12-30)

One panel, with four new settings, one tab put the right way up, and the words brought to the standard. No stored path
moves, so no profile migrates. The id under each decision is the one it is asked by.

## The target panel

`+` new, `>` moved, `~` re-worded or grayed. Rows with no mark stay as they are.

| Page | Tab | Section | Rows |
|---|---|---|---|
| General | Master controls | | the nine rows and the two buttons |
| General | + Simulator | | + Simulation step delay (seconds) |
| General | Window | | > Fade windows and displays, > Fade-in duration (s), > Fade-out duration (s), > Tool window scale |
| General | Presets | six cards | ~ the Advanced and Expert lines; Undo last preset, without its own heading |
| General | Skin | | the library's |
| Containers | General | | ~ Enable this container |
| Containers | General | Name and what it tracks | Name, ~ Unit, ~ Band set, ~ Friendly band set |
| Containers | General | Visibility | ~ Show, ~ Reaction, ~ Hide with no unit, ~ Out of combat opacity |
| Containers | General | Sounds | ~ Play band sounds, ~ Sound channel, + Sound delay (seconds), + Sound interval (seconds, 0 = no limit), ~ the note |
| Containers | General | | Duplicate container, Delete container..., Copy settings from |
| Containers | Position | Anchor, and one mode's section | ~ all rows; *Frame level* becomes *Frame level (0 = automatic)* |
| Containers | Display: Layout | Arrangement | ~ Direction, Align, Spacing (px), Padding (px) |
| Containers | Display: Layout | Size and opacity | ~ Container scale, Container opacity, Size, Width (px), Height (px) |
| Containers | Display: Layout | Element order | ~ the list says *Band label* for *Text label* |
| Containers | Display: Frame | Border | ~ Border style, ~ Border opacity; the rest is the library's |
| Containers | Display: Frame | Background | ~ Show background, ~ Band tint opacity; the rest is the library's |
| Containers | Display: Number | | ~ Show number |
| Containers | Display: Number | Reading, Font | ~ grayed while Show number is off |
| Containers | Display: Text | | ~ Show band label |
| Containers | Display: Text | Font | ~ grayed while Show band label is off |
| Containers | Display: Text | Caption, Caption font | ~ grayed while Show caption is off; *Gap (px)* becomes *Spacing (px)* |
| Containers | Display: Dot | | ~ Show dot |
| Containers | Display: Dot | Shape and size, Style, Color | ~ grayed while Show dot is off |
| Containers | Display: Spell chips | | ~ Show spell chips, ~ Style, ~ Size (px), + Spacing (px), the Spell list |
| Band sets | header | | ~ New band set..., ~ Duplicate band set, Copy bands from..., ~ Delete band set... |
| Band sets | General | both | ~ Match band by, ~ Unknown label |
| Band sets | Bands | one band | ~ Label's tooltip |
| Profiles | | | AceDBOptions |

## Decisions

### D-1. The gap between spell chips

`SETTINGS:gap:modules/Elements_Spells.lua:chip-spacing`. SC-1. Recommended: **build**.

| Field | Value |
|---|---|
| Element | The gap between two chips, `modules/Elements_Spells.lua:27` |
| Kind | row, on each container |
| Label and tooltip | *Spacing (px)*: "Gap between two spell chips, in pixels. Default: 2 px. Needs Show spell chips." |
| Default, range | 2 (today), 0 to 20, step 1 |
| Scope, key | profile, new: `container.elements.spells.spacing`. The load pass fills it into stored containers |
| Placement | Display > Spell chips, after *Size (px)* |
| Hot path | no: read once per apply, in `Spells.Style` |
| Apply | live |
| Test | at the default, chip 2 sits at size + 2 px; `/rm set` holds 0 to 20; a new value moves the chips and the display's width |
| Smoke | 0 joins the chips, 20 spreads them; an untouched container looks as before |
| Clients | both |

### D-2. When band sounds play

`SETTINGS:gap:modules/Sounds.lua:sound-timing`. SC-2. Recommended: **build**, both rows together.

| Field | Sound delay | Sound interval |
|---|---|---|
| Element | How long a band must hold, `modules/Sounds.lua:34` | Shortest time between two sounds, `:35` |
| Label | *Sound delay (seconds)* | *Sound interval (seconds, 0 = no limit)* |
| Tooltip | "How long the unit must stay in a band before its sound. A longer delay skips a band the unit only passes through. Default: 0.2 seconds. Needs Play band sounds." | "The shortest time between two of this container's sounds. A sound that comes sooner is skipped. Default: 1 second. Needs Play band sounds." |
| Default, range | 0.2 (today), 0 to 2, step 0.1 | 1 (today), 0 to 10, step 0.5 |
| Key | `container.sounds.delay`, new | `container.sounds.interval`, new |

Profile scope, both clients, live. **Hot**: `Sounds.OnBand` runs on every steady read of a container with sounds on. The
two values are read from the container record the instance already holds, beside `sounds.enabled`, which the same function
reads today, so every route that changes a container reaches them. The test pins both defaults to today's timing and
walks a band change with other values.

**Consequences.** The *Play band sounds* tooltip and the note under Band sets > Bands both spell out 0.2 seconds and once
a second. They point at the two rows instead. The rows sit in *Sounds*, under their parent, and not in an *Advanced*
section: the section still has only four rows. *Copy settings from* carries them, as it does the rest of the sounds.

### D-3. The simulation's pace

`SETTINGS:gap:modules/Sim.lua:step-delay`. SC-3. Recommended: **build**.

| Field | Value |
|---|---|
| Element | The pause between two steps, `modules/Sim.lua:49` |
| Kind | row |
| Label and tooltip | *Simulation step delay (seconds)*: "Paces /rm sim: how long to wait before the next step. Default: 1 second." |
| Default, range | 1 (today), 0.2 to 5, step 0.1 |
| Scope, key | profile, new: `general.simStepDelay` |
| Placement | General, a tab named *Simulator* after *Master controls* and before *Window* |
| Hot path | no: read once a step, through the function the library already calls |
| Apply | live, from the next step |
| Test | the default reproduces 1 second; the bounds hold; a new value reaches `stepDelay` |
| Smoke | 0.2 runs the sweep fast, 5 slows it |
| Clients | both |

**Consequence.** It is a tab with one row. options-ui-§13 and §21 allow exactly that here, because *Master controls* and
*Window* are the library's and take no row of the addon's. General then has five tabs. The simulator's lowest value stays
at 0.2 because each step redraws every container.

### D-4. Sixteen things that stay fixed

`SETTINGS:gap:docs/settings-panel.md:fixed-by-design`. SC-4. Recommended: **fixed**: the rows of the draft below go into
`## Fixed by design`. Audit finding RM-27 creates that section; if it is ruled *no*, this creates it.

**Consequence:** one document changes and nothing in game does. The owner may take any single row out and ask for a
setting instead.

### D-5. General > Window, the right way up

`SETTINGS:move:general/window`. SL-1. Recommended: **do it**.

*Fade windows and displays* leads, then the two durations, then *Tool window scale*, as the standard and this addon's own
documentation say. The sort in `NS.SchemaForPage` keeps equal rows in the order they were declared, which protects any
later row with no number too. **Consequence:** `/rm list` prints the four rows in the same new order. The test draws the
tab and reads its labels from top to bottom; it is red today.

### D-6. General > Presets, one heading fewer

`SETTINGS:move:general/presets`. SL-2, SR-28. Recommended: **do it**.

The *Undo* heading goes. **Undo last preset** names its own object and stays last on the tab. That leaves six sections,
which is the ceiling. The Advanced card reads "Dot, range number and band label", and the Expert card "Target on its own
nameplate, and a dot on every other plate, friend or foe".

### D-7. Words on Containers > General > General

`SETTINGS:words:containers/general`. SR-1 to SR-5. Recommended: **fix**. *Hide with no unit* hides for the two nameplate
units, through the same condition the Sounds rows use. *Sound channel* grays while *Play band sounds* is off.

### D-8. Words on Containers > General > Position

`SETTINGS:words:containers/position`. SR-6, SR-7. Recommended: **fix**. *Frame level* becomes *Frame level (0 =
automatic)*. The offsets and positions keep the glossary's bare names, with the unit in the tooltip.

### D-9. Words on Containers > Display > Layout

`SETTINGS:words:containers_display/layout`. SR-8 to SR-10. Recommended: **fix**. The Element order list says *Band label*.
The name `text` that `/rm set container.elements.order` takes does not change.

### D-10. Words on Containers > Display > Frame

`SETTINGS:words:containers_display/frame`. SR-11 to SR-13. Recommended: **fix**. *Band tint opacity* shows only while the
background's *Color from* is Band color, and grays while *Show background* is off.

### D-11. Words on Containers > Display > Number

`SETTINGS:words:containers_display/number`. SR-14 to SR-16. Recommended: **fix**. *Format* and the Font block gray while
*Show number* is off, and end with "Needs Show number." The one-line box grays until both elements are on.

### D-12. Words on Containers > Display > Text

`SETTINGS:words:containers_display/text`. SR-17 to SR-19. Recommended: **fix**. The two blocks gray under their own
switches, with the tails "Needs Show band label." and "Needs Show caption."

### D-13. Words on Containers > Display > Dot

`SETTINGS:words:containers_display/dot`. SR-20 to SR-22. Recommended: **fix**. The size tooltip says what the bar does
with it.

### D-14. Words on Containers > Display > Spell chips

`SETTINGS:words:containers_display/spell-chips`. SR-23, SR-24. Recommended: **fix**. *Style* and *Size (px)* gray while
*Show spell chips* is off. The Spell list stays live, because the dot's Spell icon shape reads it too.

### D-15. Words on Band sets > General and Bands

`SETTINGS:words:bandsets/general`. SR-25, SR-26. Recommended: **fix**. Three tooltips.

### D-16. Names of the acts in the Band sets header

`SETTINGS:words:bandsets/header`. SR-27. Recommended: **fix**: *New band set...*, *Duplicate band set*, *Delete band
set...*, as *New container* and *Delete container...* already read on the other page. **Consequences:** these are the
short names of the mockup the owner approved on 2026-11-25 (RangeMaster#21), so *keep* is a fair answer. Its reason would
be that mockup, and it would be a row in `## Documented deviations`. The longer names need wider buttons, so the picker
gives up some width.

### D-17. A library sentence that names a missing box

`SETTINGS:words:libka0s/class-color-note`. SR-29. Recommended: **report it on LibKa0s**. The composers would take the
companion's own words, so a host with a *Color from* list gets "Not read while Color from is Band color or Class color,
except for its opacity, which always applies." No file changes here until a re-vendor.

## The new words

Tooltips not listed keep their words and only gain the default. Every host row is stamped the way *Color from* already is
(`settings/Containers.lua:122`), so the library writes "Default: ..." from the live default and it cannot go stale. A
blank default is named in words: *the skin's font* for a font, *Solid* for the border style, *the container's name* for the
caption, *Default band set* and *Same as Band set* for the two band set pickers. Tails follow the default.

| Row | Label now | Label after | Tooltip after, without the default |
|---|---|---|---|
| `container.visibility.oocAlpha` | Out of combat opacity | same | Opacity of this container while you are out of combat. |
| `container.sounds.enabled` | Play band sounds | same | Play a band's sound when the unit enters it. Never plays for the first band after the unit changes. |
| `container.sounds.channel` | Sound channel | same | The game's volume slider the sounds follow. |
| `container.anchor.level` | Frame level | Frame level (0 = automatic) | Where this container sits among the frames of its strata. On automatic each container takes its own place, the newest on top. 1 is the lowest, under every automatic container. Higher numbers draw over lower ones, and two containers on the same number can draw through each other. |
| `container.layout.scale` | Container scale | same | Scales this container. |
| `container.layout.alpha` | Container opacity | same | Opacity of this container. |
| `container.layout.width` | Width (px) | same | Width of this container, in pixels. |
| `container.layout.height` | Height (px) | same | Height of this container, in pixels. |
| `container.frame.border.alpha` | Border opacity | same | Opacity of the border. Multiplies its color's own opacity in every color mode. |
| `container.frame.background.bandAlpha` | Band tint opacity | same | Opacity of the band's color in the background. |
| `container.label.gap` | Gap (px) | Spacing (px) | Gap between the caption and the elements (inside) or the container's edge (outside), in pixels. |
| `container.elements.indicator.size` | Size (px) | same | Width and height of the dot, in pixels. The Bar shape is three times as long and half as thick. |
| `container.elements.spells.size` | Size (px) | same | Width and height of each chip, in pixels. |
| a band's *Label* | Label | same | The band's name, which Show band label draws. |

## The changed tabs, drawn

General > Window (D-5) and General > Simulator (D-3):

```
[x] Fade windows and displays      Fade-in duration (s)   [--|------] 0.2
Fade-out duration (s) [--|------] 0.2      Tool window scale [---|-----] 1

Simulation step delay (seconds) [--|------] 1
```

Containers > General, the Sounds section (D-2):

```
------------------------------ Sounds ------------------------------
[ ] Play band sounds                    Sound channel [ Master  v ]
Sound delay (seconds) [|------] 0.2     Sound interval (seconds, 0 = no limit) [-|----] 1
Each band's own sound is chosen on Band sets > Bands.
```

Containers > Display > Spell chips (D-1):

```
[ ] Show spell chips                    Style [ Chip (colored edge) v ]
Size (px) [---|-----] 20              + Spacing (px) [-|------] 2
(the Spell list)

Spacing 0: [a][b][c]     2 (today): [a] [b] [c]     20: [a]        [b]        [c]
```

## Fixed by design (draft)

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Length and thickness of the dot's Bar shape | `modules/Elements_Indicator.lua:64` | 3 times *Size (px)* long, half of it thick, at least 4 px | *Size (px)* already sets both at once; a second pair of sliders would be read by one shape of nine. | A player asks for a longer or thinner bar, or the bar gains a display of its own. | pending |
| Thickness of a spell chip's colored edge | `modules/Elements_Spells.lua:50` | 1 px | A value a setting would break: the edge is drawn inside the icon, so a thicker one covers the art of a 10 px chip. | A player says the edge is hard to see, or the edge moves outside the icon. | pending |
| Alignment of the elements across the direction | `modules/Container.lua:579` | centered | The cells are the elements' own heights (or widths, when stacked), and a shared center line is what keeps a number, a dot and a chip row reading as one line. *Align* moves the whole content. | A player asks for elements lined up at the top or the left edge. | pending |
| Room kept for the range number | `modules/Elements_Number.lua:74` | the widest usual figure of the chosen format | A value a setting would break: with less room the display changes width as the figure moves. *Fixed size* is the player's control over the width. | A format is added, or a player reports a gap beside the number. | pending |
| Draw order inside a container | `core/Constants.lua:121` | background, border, elements, drag strip | A value a setting would break: another order hides an element behind the background or puts the strip out of reach. | An element is added that must sit under another. | pending |
| Size of the preview nameplate | `modules/Anchors_Mockplate.lua:35` | 120 x 12 px, 70% full | It is a stand-in for the client's plate, shown only while unlocked. Its size changes nothing a player keeps. | The client's default plate changes size, or offsets tuned on the preview do not match a real plate. | pending |
| Size and scale of the preset picker | `settings/Presets.lua:193` | 300 px wide, as tall as its text | Complex window geometry, and a window that is answered once per profile. It follows the game's UI Scale. | The picker becomes a window that stays open, or a player asks. | pending |
| Size and scale of the band set dialogs | `settings/BandSetDialogs.lua:55` | 440 px wide, as tall as its controls | Complex window geometry. The dialogs belong to the settings panel and close with it, and that panel follows the game's UI Scale. | A dialog can stay open without the panel, or a player asks. | pending |
| Row heights, tile sizes and the band rail on the settings pages | `settings/Containers_Display.lua`, `settings/Containers_SpellChips.lua`, `settings/BandSets.lua:471` | 30 and 28 px rows, a 170 px rail | Complex window geometry: the lists' drag math and the longest rail entry are sized to them. | Text is clipped in a locale, or a list gains a compact mode. | pending |
| No sound for the first band after a unit change, and none for an unknown range | `modules/Sounds.lua:92` | silent | A value a setting would break: every change of target would make a noise, whether or not anything moved. | A player asks to hear the band of a new target. | pending |
| How often range is read | `modules/Ticker.lua:38` | every 0.1 seconds, 0.05 in combat | A performance value. The addon's time and memory limits are measured at these rates, and a slower one shows the wrong band for longer. | A capture shows the reads cost too much, or a player asks for a slower rate on an old machine. | pending |
| Wait before spells are looked up again after a talent, form or gear change | `modules/Range.lua:106` | 0.5 seconds | No player meaning: it joins the burst of events one change sends into one look-up. | A band stays wrong after a talent change. | pending |
| Most spells one chip list holds | `modules/ContainerManager.lua:193` | 12 | Each spell is asked of the client up to 20 times a second while the container shows. | The reads get cheaper, or a player runs out of room. | pending |
| Farthest a melee spell's answer is believed | `modules/Range.lua:129` | 8 yards | A fact about the client, not a preference: a melee spell can answer yes from anywhere. | The client gives a melee attack a longer reach, or stops answering so. | pending |
| The simulation's walk | `modules/Sim.lua:49` | 50 yards to 0 in steps of 5, with a stop at 7, then unknown | It is chosen to pass through every shipped band, so each run shows the same thing on every client. D-3 sets its speed. | A shipped band falls between two steps. | pending |
| Longest name, caption and band label | `settings/BandSets.lua:100`, `settings/Containers.lua:196` | 40, 40 and 12 characters | A longer name does not fit the pickers, and a longer label does not fit the band rail. | A player or a translation needs more. | pending |

## The standards check

| Rule | Result |
|---|---|
| Landing page (options-ui-§5), Profiles (§3) | not touched |
| Master controls first and canonical (§15) | not touched |
| Window after the addon's own tabs, Skin last (§24, skinning-§3) | met: Master controls, Simulator, Window, Presets, Skin |
| Keybindings (§20) | not owed |
| Tab count and the two-line floor (§13) | five tabs on General; the Simulator exception is the rule's own |
| Unheaded master switch, no one-row section, no heading over an act (§7) | met once D-6 is done |
| Sub-pages (§4) | four with Profiles, under the threshold |
| Hidden, not grayed, for a value no selector picks (§22) | D-7 and D-10 use `shownWhen` |
| Swatch companion (§17), drag lists (§18) | not touched |
| Density (§34) after the change | most rows in a section 9, most sections on a tab 6 |
| Labels (§35) | longest 38 characters (*Sound interval (seconds, 0 = no limit)*) |
| Defaults keep today (§26) | all four new settings start at today's value |
| Documented deviations | none added; the two there are not touched |

## Trade-offs

- **Swatches stay live** under an off switch. `tests/test_schema.lua:250` pins that no color row ever grays, and
  options-ui-§17 allows either. The rows around them gray.
- **Default sentences from the live default** instead of 66 typed ones. The words cannot disagree with the value.
- **Two sound rows on each container,** not one pair for the addon: a marker on the focus and one on the target can want
  different timing, and the switch they depend on is already per container.
- **No migration.** The four new keys are additive. A profile from 2.2.0 gets them at today's value from the load
  pass.
