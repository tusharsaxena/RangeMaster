# 01 - Inventory (2026-12-31, second)

- **Addon:** Ka0s Range Master 2.2.0, branch `feat/2026-12-30-pre-release` at 58711aa.
- **Standard:** v2.154.0
- **LibKa0s:** v1.152.0, vendored (`CLAUDE.md` provenance line).
- **Clients:** Retail and WoW Forever. Every row below is on both. Only the default of *Skin* differs, and the
  library chooses that.
- **Follows:** `docs/settings/2026-12-31/`, which found nothing new.
- **What was read again:** options-ui gained §36 in v2.154.0 and the code changed, so the row table was printed anew on
  both clients and compared with the last one field by field, and every element, knob and control reference was checked
  against today's code. Every change to `core/`, `modules/` and `settings/` since that inventory was read: the save box
  taken off the settings pages, the debug lines, two sections in the diagnostics report, and unused functions removed.
- **Result of the comparison:** the same 130 rows, with no change to a label, tooltip, section, default or range.
- **Method:** the row table was printed from the live schema, loaded headless the way `tests/run.lua` loads it, in the
  order `NS.SchemaForPage` hands the renderer. *Drawn tooltip* is the text after the library has added its default
  sentence. The client was not run.

## Settings rows

*Words by* says who owns the label and tooltip. Rows with `skipRender` are drawn by a host widget (the drag lists,
the style tiles) or by the library's Skin tab.

| # | Page | Tab | Section | Path | Type | Label | Chars | Drawn tooltip | Default | min / max / step | Flags | Words by |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | General | Master controls |  | `enabled` | bool | Enable Range Master | 19 | Turn the addon off without unloading it. Default: on. | `true` |  | startsLine | library |
| 2 | General | Master controls |  | `visibility` | string | General visibility | 18 | When this addon's display is shown at all. Default: Always. | `always` |  |  | library |
| 3 | General | Master controls |  | `scale` | number | Master scale | 12 | Scales the whole addon's display. Default: 1. | `1` | 0.5 / 2 / 0.05 | startsLine | library |
| 4 | General | Master controls |  | `alpha` | number | Master opacity | 14 | Opacity of the whole addon's display. Default: 100%. | `1` | 0 / 1 / 0.05 |  | library |
| 5 | General | Master controls |  | `locked` | bool | Lock frame | 10 | Stop the frame being dragged or resized. Default: on. | `true` |  | startsLine | library |
| 6 | General | Master controls |  | `state.debugConsole` | bool | Debug console | 13 | Show this session's developer log window. Default: off. | `nil` |  |  | library |
| 7 | General | Master controls |  | `global.minimap.shown` | bool | Minimap button | 14 | Show this addon's button on the minimap. Default: on. | `true` |  | startsLine | library |
| 8 | General | Master controls |  | `state.testMode` | bool | Test mode | 9 | Show placeholder content, so the display can be seen and placed without waiting for the real thing. Refused in combat, and entering combat turns it off. Default: off. | `false` |  |  | library |
| 9 | General | Master controls |  | `state.sim` | bool | Sim mode | 8 | Run the addon's simulation, the same as its sim slash command, so the display plays scripted data. Untick it to stop the simulation. Session state: a reload ends it. Default: off. | `false` |  | startsLine | library |
| 10 | General | Simulator |  | `general.simStepDelay` | number | Simulation step delay (seconds) | 31 | Paces /rm sim: how long to wait before the next step. Default: 1 second. | `1` | 0.2 / 5 / 0.1 |  | library |
| 11 | General | Window |  | `general.fade` | bool | Fade windows and displays | 25 | Fade this addon's windows and displays in when they open and out when they close, instead of showing and hiding them at once. Default: on. | `true` |  |  | library |
| 12 | General | Window |  | `general.fadeIn` | number | Fade-in duration (s) | 20 | How long a window or display takes to fade in, in seconds. 0 shows it at once. Default: 0.2 seconds. | `0.2` | 0 / 1 / 0.05 | disabledIf | library |
| 13 | General | Window |  | `general.fadeOut` | number | Fade-out duration (s) | 21 | How long a window or display takes to fade out, in seconds. 0 hides it at once. Default: 0.2 seconds. | `0.2` | 0 / 1 / 0.05 | disabledIf | library |
| 14 | General | Window |  | `general.toolScale` | number | Tool window scale | 17 | Scales this addon's debug console, copy, simulator, performance and skin picker windows. Separate from Master scale. Default: 1. | `1` | 0.5 / 2 / 0.05 |  | library |
| 15 | General | Appearance |  | `skin.source` | string | Skin source | 11 | Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI. | `ka0s` |  | skipRender | host |
| 16 | General | Appearance |  | `skin.skin` | string | Skin | 4 | The Ka0s skin this addon wears. Changes the range displays, the tool windows and the settings pages right away. | `ka0s` |  | skipRender | host |
| 17 | General | Appearance |  | `skin.ignorePanel` | bool | Ignore settings panel | 21 | Keep this addon's settings panel in the game's own look. Its other surfaces still wear the skin. | `true` |  | skipRender | host |
| 18 | General | Appearance |  | `skin.ignoreFonts` | bool | Ignore fonts | 12 | Keep every font in this addon as the game draws it. The skin still colors the text. | `false` |  | skipRender | host |
| 19 | General | Appearance |  | `skin.font` | string | Font | 4 | The font this addon's text uses, over the skin's own. Empty keeps the skin's. | `` |  | skipRender | host |
| 20 | General | Appearance |  | `skin.texture` | string | Texture | 7 | The texture this addon's displays use, over the skin's own. Empty keeps the skin's. | `` |  | skipRender | host |
| 21 | General | Appearance |  | `skin.outline` | string | Font outline | 12 | Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere. | `hud` |  | skipRender | host |
| 22 | General | Appearance |  | `skin.pickerSeen` | bool | Skin picker seen | 16 | Whether the first-run skin picker was closed on this profile. | `false` |  | skipRender | host |
| 23 | Containers > General (rail) | General |  | `container.enabled` | bool | Enable this container | 21 | Draw this container. A disabled container keeps its settings. Default: on. | `true` |  | solo | library |
| 24 | Containers > General (rail) | General | Name and what it tracks | `container.name` | string | Name | 4 | What this container is called in the picker and in /rm containers. Press Enter to apply. | `` |  |  | library |
| 25 | Containers > General (rail) | General | Name and what it tracks | `container.unit` | string | Unit | 4 | Whose range this container shows. All nameplates draws one copy on every hostile nameplate; All nameplates except target skips the target's, so it never overlaps a container on the target's own plate. Default: Target. | `target` |  |  | library |
| 26 | Containers > General (rail) | General | Name and what it tracks | `container.bandSet` | number | Band set | 8 | The bands this container colors by. Band sets are shared and edited on the Band sets page. Default: Default band set. | `0` | 0 / 1000000 / nil |  | library |
| 27 | Containers > General (rail) | General | Name and what it tracks | `container.bandSetFriendly` | number | Friendly band set | 17 | The bands used while the unit is friendly, for healing ranges. Same as Band set uses one set for every unit. Default: Same as Band set. | `0` | 0 / 1000000 / nil |  | library |
| 28 | Containers > General (rail) | General | Visibility | `container.visibility.combat` | string | Show | 4 | When this container shows. Inside General visibility (the General page > Master controls). Default: Always. | `any` |  |  | library |
| 29 | Containers > General (rail) | General | Visibility | `container.visibility.reaction` | string | Reaction | 8 | Show this container only for a hostile unit, only for a friendly one, or for any. Default: Any unit. | `any` |  |  | library |
| 30 | Containers > General (rail) | General | Visibility | `container.visibility.hideNoUnit` | bool | Hide with no unit | 17 | Hide this container while its unit does not exist, instead of showing the unknown label. Default: on. | `true` |  | shownWhen {equals={1=target,2=focus,3=pet,4=mouseover},path=container.unit} | library |
| 31 | Containers > General (rail) | General | Visibility | `container.visibility.oocAlpha` | number | Out of combat opacity | 21 | Opacity of this container while you are out of combat. Default: 100%. Multiplied by Master opacity on the General page > Master controls. | `1` | 0 / 1 / 0.05 |  | library |
| 32 | Containers > General (rail) | General | Sounds | `container.sounds.enabled` | bool | Play band sounds | 16 | Play a band's sound when the unit enters it. Never plays for the first band after the unit changes. Default: off. | `false` |  | shownWhen {equals={1=target,2=focus,3=pet,4=mouseover},path=container.unit} | library |
| 33 | Containers > General (rail) | General | Sounds | `container.sounds.channel` | string | Sound channel | 13 | The game's volume slider the sounds follow. Default: Master. Needs Play band sounds. | `Master` |  | disabledIf; shownWhen {equals={1=target,2=focus,3=pet,4=mouseover},path=container.unit} | library |
| 34 | Containers > General (rail) | General | Sounds | `container.sounds.delay` | number | Sound delay (seconds) | 21 | How long the unit must stay in a band before its sound. A longer delay skips a band the unit only passes through. Default: 0.2 seconds. Needs Play band sounds. | `0.2` | 0 / 2 / 0.1 | disabledIf; shownWhen {equals={1=target,2=focus,3=pet,4=mouseover},path=container.unit}; startsLine | library |
| 35 | Containers > General (rail) | General | Sounds | `container.sounds.interval` | number | Sound interval (seconds, 0 = no limit) | 38 | The shortest time between two of this container's sounds. A sound that comes sooner is skipped. Default: 1 second. Needs Play band sounds. | `1` | 0 / 10 / 0.5 | disabledIf; shownWhen {equals={1=target,2=focus,3=pet,4=mouseover},path=container.unit} | library |
| 36 | Containers > General (rail) | Position | Anchor | `container.anchor.mode` | string | Attach to | 9 | Where this container sits: free on screen (drag it while unlocked), on its unit's frame, on its unit's nameplate, or following the cursor. Default: Free on screen. | `screen` |  | shownWhen {equals={1=target,2=focus,3=pet,4=mouseover},path=container.unit} | library |
| 37 | Containers > General (rail) | Position | Anchor | `container.anchor.strata` | string | Frame strata | 12 | The layer this frame draws in. Background and Low draw under most of the interface, Medium is the default for displays, and High draws over other windows, in the same layer as the game's Settings window. Default: MEDIUM. | `MEDIUM` |  |  | library |
| 38 | Containers > General (rail) | Position | Anchor | `container.anchor.level` | number | Frame level (0 = automatic) | 27 | Where this container sits among the frames of its strata. On automatic each container takes its own place, the newest on top. 1 is the lowest, under every automatic container. Higher numbers draw over lower ones, and two containers on the same number can draw through each other. Default: 0. | `0` | 0 / 100 / 1 | startsLine | library |
| 39 | Containers > General (rail) | Position | On the unit frame | `container.anchor.frame.provider` | string | Unit frames from | 16 | Whose unit frame to attach to. Custom frame takes a frame's name: type it, or use Pick on screen. Default: Blizzard. | `blizzard` |  | shownWhen {equals=frame,path=container.anchor.mode} | library |
| 40 | Containers > General (rail) | Position | On the unit frame | `container.anchor.frame.name` | string | Frame name | 10 | The global name of the frame to attach to. Needs Unit frames from set to Custom frame (by name). | `` |  | shownWhen {all={1={equals=frame,path=container.anchor.mode},2={equals=custom,path=container.anchor.frame.provider}}} | library |
| 41 | Containers > General (rail) | Position | On the unit frame | `container.anchor.frame.relPoint` | string | Unit frame anchor point | 23 | The point of the unit frame this container is attached to. Default: Top. | `TOP` |  | shownWhen {equals=frame,path=container.anchor.mode}; startsLine | library |
| 42 | Containers > General (rail) | Position | On the unit frame | `container.anchor.frame.point` | string | This container anchor point | 27 | The point of this container that is pinned to the anchor point beside it. Default: Bottom. | `BOTTOM` |  | shownWhen {equals=frame,path=container.anchor.mode} | library |
| 43 | Containers > General (rail) | Position | On the unit frame | `container.anchor.frame.x` | number | X offset | 8 | Horizontal offset from the attachment point, in pixels. Default: 0. | `0` | -500 / 500 / 1 | shownWhen {equals=frame,path=container.anchor.mode}; startsLine | library |
| 44 | Containers > General (rail) | Position | On the unit frame | `container.anchor.frame.y` | number | Y offset | 8 | Vertical offset from the attachment point, in pixels. Default: 2. | `2` | -500 / 500 / 1 | shownWhen {equals=frame,path=container.anchor.mode} | library |
| 45 | Containers > General (rail) | Position | On screen | `container.anchor.relPoint` | string | Screen anchor point | 19 | The point of the screen X position and Y position are measured from. Default: Center. | `CENTER` |  | shownWhen {equals=screen,path=container.anchor.mode}; startsLine | library |
| 46 | Containers > General (rail) | Position | On screen | `container.anchor.point` | string | This container anchor point | 27 | The point of this container placed at the position measured from the screen anchor point. Dragging it while unlocked sets these for you. Default: Center. | `CENTER` |  | shownWhen {equals=screen,path=container.anchor.mode} | library |
| 47 | Containers > General (rail) | Position | On screen | `container.anchor.x` | number | X position | 10 | Horizontal position, in pixels, measured from the screen anchor point. Dragging it while unlocked sets this too. Default: 0. | `0` | -2000 / 2000 / 1 | shownWhen {equals=screen,path=container.anchor.mode}; startsLine | library |
| 48 | Containers > General (rail) | Position | On screen | `container.anchor.y` | number | Y position | 10 | Vertical position, in pixels, measured from the screen anchor point. Dragging it while unlocked sets this too. Default: 0. | `0` | -2000 / 2000 / 1 | shownWhen {equals=screen,path=container.anchor.mode} | library |
| 49 | Containers > General (rail) | Position | At the cursor | `container.anchor.cursor.point` | string | This container anchor point | 27 | The point of this container that follows the cursor. Default: Center. | `CENTER` |  | shownWhen {equals=cursor,path=container.anchor.mode}; startsLine | library |
| 50 | Containers > General (rail) | Position | At the cursor | `container.anchor.cursor.x` | number | X offset | 8 | Horizontal offset from the cursor, in pixels. Default: 12. | `12` | -500 / 500 / 1 | shownWhen {equals=cursor,path=container.anchor.mode}; startsLine | library |
| 51 | Containers > General (rail) | Position | At the cursor | `container.anchor.cursor.y` | number | Y offset | 8 | Vertical offset from the cursor, in pixels. Default: -40. | `-40` | -500 / 500 / 1 | shownWhen {equals=cursor,path=container.anchor.mode} | library |
| 52 | Containers > General (rail) | Position | On the nameplate | `container.nameplate.attachTo` | string | Attach to part | 14 | What on the nameplate this container is pinned to: the nameplate, its cast bar (EllesmereUI's, else the game's own), or the cast bar only while the unit casts and the nameplate otherwise. With no cast bar it stays on the nameplate. The anchor points and offsets below are measured from it. Default: Nameplate. | `plate` |  | shownWhen {any={1={equals=nameplate,path=container.anchor.mode},2={equals={1=nameplates,2=nameplatesExceptTarget},path=container.unit}}} | library |
| 53 | Containers > General (rail) | Position | On the nameplate | `container.nameplate.relPoint` | string | Nameplate anchor point | 22 | The point of the nameplate this container is attached to. While unlocked, a preview nameplate shows where it sits. Default: Bottom. | `BOTTOM` |  | shownWhen {any={1={equals=nameplate,path=container.anchor.mode},2={equals={1=nameplates,2=nameplatesExceptTarget},path=container.unit}}}; startsLine | library |
| 54 | Containers > General (rail) | Position | On the nameplate | `container.nameplate.point` | string | This container anchor point | 27 | The point of this container that is pinned to the anchor point beside it. Default: Top. | `TOP` |  | shownWhen {any={1={equals=nameplate,path=container.anchor.mode},2={equals={1=nameplates,2=nameplatesExceptTarget},path=container.unit}}} | library |
| 55 | Containers > General (rail) | Position | On the nameplate | `container.nameplate.x` | number | X offset | 8 | Horizontal offset from the attachment point, in pixels. Default: 0. | `0` | -500 / 500 / 1 | shownWhen {any={1={equals=nameplate,path=container.anchor.mode},2={equals={1=nameplates,2=nameplatesExceptTarget},path=container.unit}}}; startsLine | library |
| 56 | Containers > General (rail) | Position | On the nameplate | `container.nameplate.y` | number | Y offset | 8 | Vertical offset from the attachment point, in pixels. Default: -2. | `-2` | -500 / 500 / 1 | shownWhen {any={1={equals=nameplate,path=container.anchor.mode},2={equals={1=nameplates,2=nameplatesExceptTarget},path=container.unit}}} | library |
| 57 | Containers > General (rail) | Position | On the nameplate | `container.nameplate.includeFriendly` | bool | Friendly nameplates too | 23 | Draw this container on friendly nameplates as well as hostile ones. Default: off. | `false` |  | shownWhen {equals={1=nameplates,2=nameplatesExceptTarget},path=container.unit} | library |
| 58 | Containers > Display (rail) | Layout | Arrangement | `container.layout.direction` | string | Direction | 9 | Whether the elements sit side by side or stacked. Default: Row (side by side). | `row` |  |  | library |
| 59 | Containers > Display (rail) | Layout | Arrangement | `container.layout.align` | string | Align | 5 | Where the content sits in the container: left, center or right. Shows when the container is wider than its content (Fixed size, a wider caption, or a short reading). Default: Center. | `center` |  |  | library |
| 60 | Containers > Display (rail) | Layout | Arrangement | `container.layout.spacing` | number | Spacing (px) | 12 | The gap between two elements, in pixels. Default: 4 px. | `4` | 0 / 40 / 1 |  | library |
| 61 | Containers > Display (rail) | Layout | Arrangement | `container.layout.padding` | number | Padding (px) | 12 | The space between the elements and the container's edge, in pixels. Default: 4 px. | `4` | 0 / 40 / 1 |  | library |
| 62 | Containers > Display (rail) | Layout | Size and opacity | `container.layout.scale` | number | Container scale | 15 | Scales this container. Default: 1. Multiplied by Master scale on the General page > Master controls. | `1` | 0.5 / 3 / 0.05 |  | library |
| 63 | Containers > Display (rail) | Layout | Size and opacity | `container.layout.alpha` | number | Container opacity | 17 | Opacity of this container. Default: 100%. Multiplied by Master opacity on the General page > Master controls. | `1` | 0 / 1 / 0.05 |  | library |
| 64 | Containers > Display (rail) | Layout | Size and opacity | `container.layout.sizing` | string | Size | 4 | Fit its content: the container grows and shrinks with what it shows, so a longer number or label widens it. Fixed size: it keeps the width and height below, the elements centered in it. Default: Fit its content. | `fit` |  | startsLine | library |
| 65 | Containers > Display (rail) | Layout | Size and opacity | `container.layout.width` | number | Width (px) | 10 | Width of this container, in pixels. Default: 120 px. | `120` | 10 / 600 / 1 | shownWhen {equals=fixed,path=container.layout.sizing}; startsLine | library |
| 66 | Containers > Display (rail) | Layout | Size and opacity | `container.layout.height` | number | Height (px) | 11 | Height of this container, in pixels. Default: 28 px. | `28` | 10 / 300 / 1 | shownWhen {equals=fixed,path=container.layout.sizing} | library |
| 67 | Containers > Display (rail) | Layout |  | `container.elements.order` | string | Element order | 13 | The order the elements are drawn in, along the direction. Drag a row on the Layout tab, or name them: number,text puts those first. Default: indicator,number,text,spells. | `indicator,number,text,spells` |  | skipRender | library |
| 68 | Containers > Display (rail) | Frame | Border | `container.frame.border.enabled` | bool | Show border | 11 | Draw a border around this element. Default: on. | `true` |  | disabledIf; startsLine | library |
| 69 | Containers > Display (rail) | Frame | Border | `container.frame.border.texture` | string | Border style | 12 | The border texture. Default: Solid. | `` |  | disabledIf; startsLine | library |
| 70 | Containers > Display (rail) | Frame | Border | `container.frame.border.size` | number | Border thickness (px) | 21 | Border edge width, in pixels. Default: 1 px. | `1` | 0 / 16 / 1 | disabledIf | library |
| 71 | Containers > Display (rail) | Frame | Border | `container.frame.border.color` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | `255,255,255,1.00` |  | startsLine | library |
| 72 | Containers > Display (rail) | Frame | Border | `container.frame.border.colorMode` | string | Color from | 10 | Where the color comes from: the current band's, the swatch beside this, or the tracked unit's class (the swatch's opacity always applies). Default: Band color. | `band` |  |  | library |
| 73 | Containers > Display (rail) | Frame | Border | `container.frame.border.textureFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. A skin with no border style of its own leaves them to the pickers and Show border. Default: off. | `false` |  | startsLine | library |
| 74 | Containers > Display (rail) | Frame | Border | `container.frame.border.colorFromSkin` | bool | Use the skin's color | 20 | While Color from is Fixed color, draw this in the skin's color instead of the swatch. Band color and Class color are not changed by it. Default: off. | `false` |  |  | library |
| 75 | Containers > Display (rail) | Frame | Border | `container.frame.border.alpha` | number | Border opacity | 14 | Opacity of the border. Multiplies its color's own opacity in every color mode. Default: 25%. | `0.25` | 0 / 1 / 0.05 | startsLine | library |
| 76 | Containers > Display (rail) | Frame | Background | `container.frame.background.enabled` | bool | Show background | 15 | Fill the container behind its elements. Default: on. | `true` |  | startsLine | library |
| 77 | Containers > Display (rail) | Frame | Background | `container.frame.background.color` | color | Background color | 16 | The background color. Not read while Use class color is on, except for its opacity, which always applies. | `0,0,0,0.50` |  | startsLine | library |
| 78 | Containers > Display (rail) | Frame | Background | `container.frame.background.colorMode` | string | Color from | 10 | Where the color comes from: the current band's, the swatch beside this, or the tracked unit's class (the swatch's opacity always applies). Default: Band color. | `band` |  |  | library |
| 79 | Containers > Display (rail) | Frame | Background | `container.frame.background.colorFromSkin` | bool | Use the skin's color | 20 | While Color from is Fixed color, draw this in the skin's color instead of the swatch. Band color and Class color are not changed by it. Default: off. | `false` |  | startsLine | library |
| 80 | Containers > Display (rail) | Frame | Background | `container.frame.background.bandAlpha` | number | Band tint opacity | 17 | Opacity of the band's color in the background. Default: 15%. Needs Show background. | `0.15` | 0 / 1 / 0.05 | disabledIf; shownWhen {equals=band,path=container.frame.background.colorMode} | library |
| 81 | Containers > Display (rail) | Number |  | `container.elements.number.enabled` | bool | Show number | 11 | Draw the distance as a number. Default: on. | `true` |  | solo; startsLine | library |
| 82 | Containers > Display (rail) | Number | Reading | `container.elements.number.format` | string | Format | 6 | How the distance reads. An open-ended reading shows as 40+ in every format, and an unknown one as its band set's unknown label. Default: Range (20–25). Needs Show number. | `range` |  | disabledIf | library |
| 83 | Containers > Display (rail) | Number | Reading | `container.layout.joinText` | bool | Number and text on one line | 27 | Write the range number and the band's name as one line (28+ OOR), instead of two elements side by side. The text keeps its own color and case. Default: on. Needs Show number and Show band label (Containers > Display > Text). | `true` |  | disabledIf | library |
| 84 | Containers > Display (rail) | Number | Font | `container.elements.number.font` | string | Font | 4 | The face this text is drawn in. Default: the skin's font. Needs Show number. | `` |  | disabledIf; startsLine | library |
| 85 | Containers > Display (rail) | Number | Font | `container.elements.number.size` | number | Font size | 9 | Height of the text, in points. Default: 14. Needs Show number. | `14` | 6 / 32 / 1 | disabledIf | library |
| 86 | Containers > Display (rail) | Number | Font | `container.elements.number.color` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Needs Show number. | `255,255,255,1.00` |  | startsLine | library |
| 87 | Containers > Display (rail) | Number | Font | `container.elements.number.colorMode` | string | Color from | 10 | Where the color comes from: the current band's, the swatch beside this, or the tracked unit's class (the swatch's opacity always applies). Default: Band color. Needs Show number. | `band` |  |  | library |
| 88 | Containers > Display (rail) | Number | Font | `container.elements.number.outline` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. Default: Outline. Needs Show number. | `OUTLINE` |  | disabledIf | library |
| 89 | Containers > Display (rail) | Number | Font | `container.elements.number.shadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. Default: off. Needs Show number. | `false` |  | disabledIf | library |
| 90 | Containers > Display (rail) | Number | Font | `container.elements.number.colorFromSkin` | bool | Use the skin's color | 20 | While Color from is Fixed color, draw this in the skin's color instead of the swatch. Band color and Class color are not changed by it. Default: off. Needs Show number. | `false` |  | disabledIf; startsLine | library |
| 91 | Containers > Display (rail) | Number | Font | `container.elements.number.shadowFromSkin` | bool | Use the skin's shadow | 21 | Draw this text with the skin's shadow. Font shadow is not read while this is on. Default: off. Needs Show number. | `false` |  | disabledIf | library |
| 92 | Containers > Display (rail) | Text |  | `container.elements.text.enabled` | bool | Show band label | 15 | Draw the current band's label (MELEE, LONG, ...). Default: off. | `false` |  | solo; startsLine | library |
| 93 | Containers > Display (rail) | Text | Font | `container.elements.text.font` | string | Font | 4 | The face this text is drawn in. Default: the skin's font. Needs Show band label. | `` |  | disabledIf; startsLine | library |
| 94 | Containers > Display (rail) | Text | Font | `container.elements.text.size` | number | Font size | 9 | Height of the text, in points. Default: 12. Needs Show band label. | `12` | 6 / 32 / 1 | disabledIf | library |
| 95 | Containers > Display (rail) | Text | Font | `container.elements.text.color` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Needs Show band label. | `255,255,255,1.00` |  | startsLine | library |
| 96 | Containers > Display (rail) | Text | Font | `container.elements.text.colorMode` | string | Color from | 10 | Where the color comes from: the current band's, the swatch beside this, or the tracked unit's class (the swatch's opacity always applies). Default: Band color. Needs Show band label. | `band` |  |  | library |
| 97 | Containers > Display (rail) | Text | Font | `container.elements.text.outline` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. Default: Outline. Needs Show band label. | `OUTLINE` |  | disabledIf | library |
| 98 | Containers > Display (rail) | Text | Font | `container.elements.text.shadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. Default: off. Needs Show band label. | `false` |  | disabledIf | library |
| 99 | Containers > Display (rail) | Text | Font | `container.elements.text.colorFromSkin` | bool | Use the skin's color | 20 | While Color from is Fixed color, draw this in the skin's color instead of the swatch. Band color and Class color are not changed by it. Default: off. Needs Show band label. | `false` |  | disabledIf; startsLine | library |
| 100 | Containers > Display (rail) | Text | Font | `container.elements.text.shadowFromSkin` | bool | Use the skin's shadow | 21 | Draw this text with the skin's shadow. Font shadow is not read while this is on. Default: off. Needs Show band label. | `false` |  | disabledIf | library |
| 101 | Containers > Display (rail) | Text | Font | `container.elements.text.upper` | bool | Uppercase | 9 | Draw the band's label in capitals. Default: on. Needs Show band label. | `true` |  | disabledIf | library |
| 102 | Containers > Display (rail) | Text | Caption | `container.label.enabled` | bool | Show caption | 12 | Draw a caption naming this container. Default: off. | `false` |  | startsLine | library |
| 103 | Containers > Display (rail) | Text | Caption | `container.label.text` | string | Caption text | 12 | What the caption reads. Leave it empty to show the container's name. Press Enter to apply. Default: the container's name. Needs Show caption. | `` |  | disabledIf | library |
| 104 | Containers > Display (rail) | Text | Caption | `container.label.position` | string | Position | 8 | Where the caption sits: inside the container, beside the elements and within its border, or outside it, beyond the border. Default: Inside top. Needs Show caption. | `top` |  | disabledIf; startsLine | library |
| 105 | Containers > Display (rail) | Text | Caption | `container.label.align` | string | Align | 5 | Where the caption sits along the container's top or bottom. Default: Center. Needs Show caption. | `center` |  | disabledIf; shownWhen {equals={1=top,2=bottom,3=outsideTop,4=outsideBottom},path=container.label.position} | library |
| 106 | Containers > Display (rail) | Text | Caption | `container.label.gap` | number | Spacing (px) | 12 | Gap between the caption and the elements (inside) or the container's edge (outside), in pixels. Default: 2 px. Needs Show caption. | `2` | 0 / 40 / 1 | disabledIf; startsLine | library |
| 107 | Containers > Display (rail) | Text | Caption font | `container.label.font` | string | Font | 4 | The face this text is drawn in. Default: the skin's font. Needs Show caption. | `` |  | disabledIf; startsLine | library |
| 108 | Containers > Display (rail) | Text | Caption font | `container.label.size` | number | Font size | 9 | Height of the text, in points. Default: 12. Needs Show caption. | `12` | 6 / 32 / 1 | disabledIf | library |
| 109 | Containers > Display (rail) | Text | Caption font | `container.label.color` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Needs Show caption. | `255,255,255,1.00` |  | startsLine | library |
| 110 | Containers > Display (rail) | Text | Caption font | `container.label.colorMode` | string | Color from | 10 | Where the color comes from: the current band's, the swatch beside this, or the tracked unit's class (the swatch's opacity always applies). Default: Fixed color. Needs Show caption. | `fixed` |  |  | library |
| 111 | Containers > Display (rail) | Text | Caption font | `container.label.outline` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. Default: Outline. Needs Show caption. | `OUTLINE` |  | disabledIf | library |
| 112 | Containers > Display (rail) | Text | Caption font | `container.label.shadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. Default: off. Needs Show caption. | `false` |  | disabledIf | library |
| 113 | Containers > Display (rail) | Text | Caption font | `container.label.colorFromSkin` | bool | Use the skin's color | 20 | While Color from is Fixed color, draw this in the skin's color instead of the swatch. Band color and Class color are not changed by it. Default: off. Needs Show caption. | `false` |  | disabledIf; startsLine | library |
| 114 | Containers > Display (rail) | Text | Caption font | `container.label.shadowFromSkin` | bool | Use the skin's shadow | 21 | Draw this text with the skin's shadow. Font shadow is not read while this is on. Default: off. Needs Show caption. | `false` |  | disabledIf | library |
| 115 | Containers > Display (rail) | Dot |  | `container.elements.indicator.enabled` | bool | Show dot | 8 | Draw a shape colored by the current band. Default: off. | `false` |  | solo | library |
| 116 | Containers > Display (rail) | Dot | Shape and size | `container.elements.indicator.shape` | string | Shape | 5 | The dot's shape. Spell icon shows the first spell chip's icon. Default: Dot. Needs Show dot. | `dot` |  | disabledIf | library |
| 117 | Containers > Display (rail) | Dot | Shape and size | `container.elements.indicator.size` | number | Size (px) | 9 | Width and height of the dot, in pixels. The Bar shape is three times as long and half as thick. Default: 12 px. Needs Show dot. | `12` | 4 / 64 / 1 | disabledIf | library |
| 118 | Containers > Display (rail) | Dot | Style | `container.elements.indicator.style` | string | Style | 5 | The dot's finish. Bar and Spell icon take no style. Default: Matte. | `matte` |  | skipRender; shownWhen {equals={1=dot,2=ring,3=square,4=diamond,5=triangle,6=hexagon,7=star},path=container.elements.indicator.shape} | library |
| 119 | Containers > Display (rail) | Dot | Color | `container.elements.indicator.color` | color | Dot color | 9 | The dot color. Not read while Use class color is on, except for its opacity, which always applies. Needs Show dot. | `255,255,255,1.00` |  | startsLine | library |
| 120 | Containers > Display (rail) | Dot | Color | `container.elements.indicator.colorMode` | string | Color from | 10 | Where the color comes from: the current band's, the swatch beside this, or the tracked unit's class (the swatch's opacity always applies). Default: Band color. Needs Show dot. | `band` |  |  | library |
| 121 | Containers > Display (rail) | Dot | Color | `container.elements.indicator.colorFromSkin` | bool | Use the skin's color | 20 | While Color from is Fixed color, draw this in the skin's color instead of the swatch. Band color and Class color are not changed by it. Default: off. Needs Show dot. | `false` |  | disabledIf; startsLine | library |
| 122 | Containers > Display (rail) | Spell chips |  | `container.elements.spells.enabled` | bool | Show spell chips | 16 | Draw a chip per spell in the list below, its edge lit while the unit is in that spell's range. Default: off. | `false` |  |  | library |
| 123 | Containers > Display (rail) | Spell chips |  | `container.elements.spells.style` | string | Style | 5 | A chip with a colored edge, or the icon alone, dimmed while out of range. Default: Chip (colored edge). Needs Show spell chips. | `chip` |  | disabledIf | library |
| 124 | Containers > Display (rail) | Spell chips |  | `container.elements.spells.size` | number | Size (px) | 9 | Width and height of each chip, in pixels. Default: 20 px. Needs Show spell chips. | `20` | 10 / 48 / 1 | disabledIf | library |
| 125 | Containers > Display (rail) | Spell chips |  | `container.elements.spells.spacing` | number | Spacing (px) | 12 | Gap between two spell chips, in pixels. Default: 2 px. Needs Show spell chips. | `2` | 0 / 20 / 1 | disabledIf | library |
| 126 | Containers > Display (rail) | Spell chips |  | `container.elements.spells.list` | string | Spell list | 10 | Which spells the chips show for your class, by spell ID, comma-separated. default returns your class to its own spells. | `` |  | skipRender | library |
| 127 | Band sets | General | Name and matching | `bandSet.name` | string | Name | 4 | What this band set is called in the pickers. Press Enter to apply. | `` |  |  | library |
| 128 | Band sets | General | Name and matching | `bandSet.matchBy` | string | Match band by | 13 | Which end of a range reading picks the band: the farthest the unit may be, or the nearest. Default: Upper bound (farthest range). | `max` |  |  | library |
| 129 | Band sets | General | Unknown range | `bandSet.unknown.label` | string | Unknown label | 13 | What a container shows while the range cannot be read. An unknown range never counts as out of range. Default: ?. | `?` |  |  | library |
| 130 | Band sets | General | Unknown range | `bandSet.unknown.color` | color | Unknown color | 13 | The color a container takes while the range cannot be read. | `156,163,175,1.00` |  |  | library |

No row is new, gone, moved or re-worded since the last bundle, and no module stopped reading a path.

Seven text boxes are AceGUI's own again (options-ui-§36): *Name* and *Frame name* (`settings/Containers.lua:229`, `:334`),
*Caption text* (`settings/Containers_Display.lua:286`), the band set's *Name* and *Unknown label*
(`settings/BandSets.lua:107`, `:115`), and each band's *Spell IDs* and *Label* (`settings/BandSets.lua:409`, `:435`).
Enter or the box's `Okay` button stores the text.

### Host-drawn controls

| Where | Control | Source |
|---|---|---|
| General > Master controls | Reset position, Reset all settings | library composer |
| General > Presets | one card and **Apply <name>...** per preset (6), **Undo last preset** | `settings/Presets.lua:110` |
| Containers, band | Container picker, **New container** | `settings/Containers.lua:611` |
| Containers > General > General, foot | Duplicate container, Delete container..., Copy settings from | `settings/Containers.lua:520` |
| Containers > General > Position | Pick on screen (unit frame mode only) | `settings/Containers.lua:548` |
| Containers > Display > Layout | Element order list, each row with an on/off tick | `settings/Containers_Display.lua:386` |
| Containers > Display > Dot | Style tiles | `settings/Containers_Display.lua:737` |
| Containers > Display > Spell chips | Spell list, add box, Use class defaults | `settings/Containers_SpellChips.lua` |
| Band sets, band | Band set picker, New band set..., Duplicate band set, Copy bands from..., Delete band set..., the origin line | `settings/BandSets.lua:800` |
| Band sets > Bands | per band: Defined by, Role, Spell IDs, Up to (yards) or Fallback (yards), Label, three colors, Sound on enter; Add band, Remove band | `settings/BandSets.lua:386` |
| Profiles | AceDBOptions | `settings/Profiles.lua` |

No control is drawn on two pages. There is no Keybindings tab, because the addon ships no binding.

### Density

The state that shows the most rows at once.

| Page and tab | Sections | Rows per section |
|---|---|---|
| General > Master controls | 1 | 9, and 2 buttons |
| General > Simulator | 1 | 1 |
| General > Window | 1 | 4 |
| General > Presets | 6 (the cards) | host-drawn, then Undo last preset |
| Containers > General > General | 5 | 1 unheaded, 4, 4, 4, 1 |
| Containers > General > Position | 2 | 3, 6 |
| Containers > Display > Layout | 3 | 4, 5, the list |
| Containers > Display > Frame | 2 | 8, 5 |
| Containers > Display > Number | 2 | 1 unheaded, 2, 8 |
| Containers > Display > Text | 3 | 1 unheaded, 9, 5, 8 |
| Containers > Display > Dot | 3 | 1 unheaded, 2, the tiles, 3 |
| Containers > Display > Spell chips | 1 | 4, the list |
| Band sets > General | 2 | 2, 2 |
| Band sets > Bands | 1 a band | 10 for a spell band |

Nothing is over a ceiling. No label is over 40 characters; the longest is 38, *Sound interval (seconds, 0 = no limit)*.

### Defaults

Every row's default equals the value in `defaults/Profile.lua`. The differences the comparison prints are by design:
session rows, the inverted minimap row, "0 means none" for the two band set pickers, and the two lists that read as text.
Every key in the profile, container and band set templates has a row, apart from `bands`, which the Bands editor owns.
One more stored field, `elements.indicator.spellID`, is nil in the template and has no control (E-13).

## Elements

What a player sees. Marks: `R` a settings row, `T` a skin token, `L` a library field, `K` a kit allow-list row, `-` not
covered. A `-` with *register* has its row under `## Fixed by design` in `docs/settings-panel.md`.

| # | Element | Where | Today | Reached by |
|---|---|---|---|---|
| E-1 | Container width, height, padding | `modules/Container.lua:665` | fit; 4 px padding | R: layout.sizing, width, height, padding |
| E-2 | Container scale | `modules/Container.lua:362` | 1 | R: layout.scale, scale |
| E-3 | Container opacity | `modules/Visibility.lua` | 100% | R: layout.alpha, alpha, visibility.oocAlpha |
| E-4 | Container position, all four modes | `modules/Anchors_*.lua` | per mode | R: anchor.*, nameplate.* |
| E-5 | Strata and level | `modules/Container.lua:327` | Medium, automatic | R: anchor.strata, anchor.level |
| E-6 | Border | `modules/Style.lua:185` | 1 px, band color, 25% | R: frame.border.*, T: bar.border |
| E-7 | Background and band tint | `modules/Container.lua:703` | band color, 15% | R: frame.background.*, T: bar.bg |
| E-8 | The range number | `modules/Elements_Number.lua` | range, 14 pt | R: elements.number.*, layout.joinText |
| E-9 | The band label | `modules/Elements_Text.lua` | off, 12 pt | R: elements.text.* |
| E-10 | The caption | `modules/Container.lua:518` | off | R: label.* |
| E-11 | The dot: shape, size, style, color | `modules/Elements_Indicator.lua:75` | off, matte dot, 12 px | R: elements.indicator.* |
| E-12 | The bar shape's length and thickness against *Size (px)* | `modules/Elements_Indicator.lua:64` | 3 times, and half | - register |
| E-13 | Which spell the Spell icon shape shows | `modules/Elements_Indicator.lua:42` | the first spell in Spell list | R: elements.spells.list |
| E-14 | Spell chips: on, style, size, which spells | `modules/Elements_Spells.lua:70` | off, chip, 20 px | R: elements.spells.* |
| E-15 | Gap between two spell chips | `modules/Elements_Spells.lua:71` | 2 px | R: elements.spells.spacing |
| E-16 | Thickness of a chip's colored edge | `modules/Elements_Spells.lua:49` | 1 px | - register |
| E-17 | A chip's three answer colors | `modules/Elements_Spells.lua:32` | the skin's | T: sem.good, sem.bad, sem.unknown |
| E-18 | Element order, direction, spacing, side alignment | `modules/Container.lua:590` | row, 4 px, center | R: layout.*, elements.order |
| E-19 | Alignment of the elements across the direction | `modules/Container.lua:590` | centered | - register |
| E-20 | Room kept for the number, so the display does not jitter | `modules/Elements_Number.lua:74` | the format's widest usual figure | - register |
| E-21 | The unknown range's label and color | `modules/Style.lua` | ?, gray | R: bandSet.unknown.* |
| E-22 | Draw order inside one container | `core/Constants.lua:125` | fill, border, elements, drag strip | - register |
| E-23 | Drag strip, test and sim strips, launcher tooltip | LibKa0s-Widgets, LibKa0s-Launcher | the library's | L |
| E-24 | The preview nameplate's colors | `modules/Anchors_Mockplate.lua:71` | an enemy plate's | K (skinning-§9, preview stand-ins) |
| E-25 | The preview nameplate's size | `modules/Anchors_Mockplate.lua:35` | 120 x 12 px, 70% full | - register |
| E-26 | The preset picker's look | `settings/Presets.lua:541` | the skin's | T |
| E-27 | The preset picker's size and scale | `settings/Presets.lua:195` | 300 px wide | - register |
| E-28 | The band set dialogs' look | `settings/BandSetDialogs.lua:124` | the skin's | T |
| E-29 | The band set dialogs' size and scale | `settings/BandSetDialogs.lua:55` | 440 px wide | - register |
| E-30 | The frame picker's overlay | `modules/FramePicker.lua` | the skin's | T |
| E-31 | The minimap button | `core/LauncherSetup.lua` | shown | R: global.minimap.shown |
| E-32 | The library's tool windows, and every fade | LibKa0s | 1; 0.2 seconds | R: general.* |
| E-33 | Each band's label and three colors | `settings/BandSets.lua:433` | the preset's | R: Bands editor |
| E-34 | Row heights, tiles and the band rail on the settings pages | `settings/Containers_Display.lua`, `settings/Containers_SpellChips.lua`, `settings/BandSets.lua:478` | 30, 28 and 170 px | - register |

## Knobs

| # | Knob | Where | Today | Reached by |
|---|---|---|---|---|
| K-1 | When displays show | `modules/Visibility.lua` | always | R: visibility, visibility.* |
| K-2 | Which end of a reading picks the band | `modules/BandSets.lua` | farthest | R: bandSet.matchBy |
| K-3 | Each band's edge and rule | `modules/BandSets.lua` | the preset's | R: Bands editor |
| K-4 | Band sounds: on, channel, each band's sound | `modules/Sounds.lua` | off, Master, none | R: sounds.*, Bands editor |
| K-5 | How long a band must hold before its sound | `modules/Sounds.lua:126` | 0.2 seconds | R: sounds.delay, hot |
| K-6 | Shortest time between two sounds | `modules/Sounds.lua:109` | 1 second | R: sounds.interval |
| K-7 | No sound for the first band after a unit change, or for an unknown range | `modules/Sounds.lua:105` | silent | - register |
| K-8 | How often range is read | `modules/Ticker.lua:38` | 0.1 seconds, 0.05 in combat | - register, hot |
| K-9 | Wait before spells are looked up again after a talent or form change | `modules/Range.lua:108` | 0.5 seconds | - register |
| K-10 | Most spells one chip list holds | `modules/ContainerManager.lua:198` | 12 | - register, hot |
| K-11 | Farthest a melee answer is believed | `modules/Range.lua:131` | 8 yards | - register, hot |
| K-12 | Pause between two steps of the simulation | `modules/Sim.lua:59` | 1 second | R: general.simStepDelay |
| K-13 | The simulation's walk | `modules/Sim.lua:50` | 50 yards to 0 in fives, 7, then unknown | - register |
| K-14 | Test mode, Sim mode, lock | `core/RangeMaster.lua` | off, off, locked | R |
| K-15 | Longest name, band label and caption | `settings/BandSets.lua:107`, `settings/Containers.lua:229` | 40 and 12 characters | - register |

The debug log's one-second hold on a repeated line (`modules/Trace.lua:31`) is new, and is no player's knob: it paces the
developer log alone.

`hot` is a read in the range ticker's path (10 or 20 times a second).

## How the renderer draws (LibKa0s v1.152.0)

- A page's rows become tabs by `group`, in the order each group first appears. Inside a group they are sorted by `order`,
  a row with none counting as 100, and equal rows keep the order they were declared in (`settings/Schema.lua:490`).
- A section heading is drawn when `subgroup` changes. A subgroup that comes back later would draw its heading twice; none
  does. A row with no subgroup draws no heading.
- `afterSubgroup` fires at the end of a section and `afterGroup` at the end of the tab, a `skipRender` last row included.
- A host tab goes where its `before` says (Presets, before Skin).
- `disabledIf` takes a path or a function (OptionsWidgets minor 16). The library adds the default sentence only to rows
  stamped with `defaultAfter` (`libs/LibKa0s/OptionsDefaultLine.lua:12`).

- The host stamps each Containers and Band sets row with its default and its *Needs* tail
  (`NS.StampSelectionRows`), so a tooltip cannot disagree with the stored default.
- A `dialogControl = "EditBox"` row is AceGUI's own box, stored on Enter or `Okay` (OptionsWidgets minor 52).

## Baseline

- `lua tests/run.lua`: 1071 passed, 0 failed, 1 skipped. The same under `KA0S_KIT_CLIENT=forever`, and serial or with
  `--jobs 4`.
- `luacheck .`: 0 warnings, 0 errors in 137 files.
- `lua tests/perf.lua`: 56 budget checks, 0 over, under both clients.
- `pytest tools/seeds`: 23 passed.
