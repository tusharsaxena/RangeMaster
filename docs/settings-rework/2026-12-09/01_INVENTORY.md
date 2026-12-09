# Settings rework 2026-12-09: inventory and diagnosis

Phase 1 of `/dev-copilot:wow-settings-rework`, read-only on addon code. It covers the whole panel.

- **Standard:** v2.128.0 (2026-12-08), fetched from the WowAddonStandards `master` branch. The sections
  read: options-ui, skinning, preview-mode, launcher, savedvariables, localization, testing,
  documentation and anti-patterns.
- **Library:** LibKa0s v1.129.0, vendored (`CLAUDE.md` provenance line). LibKa0s-Options-1.0 minor 40
  (`libs/LibKa0s/Options.lua:54`).
- **Register:** `docs/ARCHITECTURE.md` → `## Documented deviations` has two rows, `skinning-§9` (the
  container looks) and `options-ui-§14` (the Band sets origin line, a second band row). Neither is
  touched by this rework.
- **Earlier bundles:** none. This is the first `docs/settings-rework/` bundle. The 2026-12-08 audit's
  one settings finding, RM-17 (seven Display tabs), was closed by RNG-11, which folded Label into Text.
  The six tabs are still there today.
- **Method:** I built the row table from the live schema, not from `docs/settings-panel.md`. The
  addon's own TOC and the vendored library were loaded headless, through the same bootstrap as
  `tests/run.lua`. Each page was then read through `NS.SchemaForPage` (`settings/Schema.lua:462-483`),
  which is the order the renderer draws. The schema holds 121 rows.

## 1.1 The row inventory

The rows are listed in render order: page, then tab, then `order`. *Read by* names the runtime files
that read the stored value, found by grepping `core/` and `modules/` for the field. Every Containers and
Band sets row is selection-relative (`NS.StampSelectionRows`, `settings/Schema.lua`), so it reads and
writes the container or band set shown in the band.

| # | Path | Page | Tab (`group`) | Subsection (`subgroup`) | Type | solo / skipRender / disabledIf / shownWhen | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|
| 1 | `enabled` (Enable Range Master) | General | Master controls | — | bool | — | core/LifecycleSetup.lua (NS.SyncEnabledHold) | the whole addon (stand-down latch) |
| 2 | `visibility` (General visibility) | General | Master controls | — | string | — | modules/Visibility.lua | a decision: whether every display shows |
| 3 | `scale` (Master scale) | General | Master controls | — | number | — | modules/ContainerManager.lua (apply) | every display's look |
| 4 | `alpha` (Master opacity) | General | Master controls | — | number | — | modules/Visibility.lua | every display's look |
| 5 | `locked` (Lock frame) | General | Master controls | — | bool | — | modules/Anchors.lua, modules/Container.lua | every display (drag strip, unlocked preview) |
| 6 | `state.debugConsole` (Debug console) | General | Master controls | — | bool | — | core/DebugLogSetup.lua | a window (debug console) |
| 7 | `global.minimap.shown` (Minimap button) | General | Master controls | — | bool | — | core/Data.lua, core/LauncherSetup.lua | the minimap button |
| 8 | `state.testMode` (Test mode) | General | Master controls | — | bool | — | core/RangeMaster.lua (NS.SetTestMode), modules/Container.lua | a mode (placeholders on every display) |
| 9 | `state.sim` (Sim mode) | General | Master controls | — | bool | — | core/RangeMaster.lua (NS.IsSimMode / ToggleSimMode), core/LauncherSetup.lua | a mode (sim window and session) |
| 10 | `skin.source` (Skin source) | General | Skin (host tab over `Appearance`) | — | string | skipRender | core/SkinSetup.lua | every surface's look (skin) |
| 11 | `skin.skin` (Skin) | General | Skin (host tab over `Appearance`) | — | string | skipRender | core/SkinSetup.lua | every surface's look (skin) |
| 12 | `skin.ignorePanel` (Ignore settings panel) | General | Skin (host tab over `Appearance`) | — | bool | skipRender | core/SkinSetup.lua | every surface's look (skin) |
| 13 | `skin.ignoreFonts` (Ignore fonts) | General | Skin (host tab over `Appearance`) | — | bool | skipRender | core/SkinSetup.lua | every surface's look (skin) |
| 14 | `skin.font` (Font) | General | Skin (host tab over `Appearance`) | — | string | skipRender | core/SkinSetup.lua | every surface's look (skin) |
| 15 | `skin.texture` (Texture) | General | Skin (host tab over `Appearance`) | — | string | skipRender | core/SkinSetup.lua | every surface's look (skin) |
| 16 | `skin.outline` (Font outline) | General | Skin (host tab over `Appearance`) | — | string | skipRender | core/SkinSetup.lua | every surface's look (skin) |
| 17 | `skin.pickerSeen` (Skin picker seen) | General | Skin (host tab over `Appearance`) | — | bool | skipRender | core/SkinSetup.lua | a data flag (first-run skin picker) |
| 18 | `container.name` (Name) | Containers (rail: General) | General | — | string | — | modules/ContainerManager.lua, settings/Containers.lua | the picker, `/rm containers`, the caption fallback |
| 19 | `container.enabled` (Enable this container) | Containers (rail: General) | General | — | bool | — | modules/ContainerManager.lua, modules/Container.lua | a decision: whether this display draws |
| 20 | `container.unit` (Unit) | Containers (rail: General) | General | What it tracks | string | — | modules/ContainerManager.lua, modules/Range.lua | a data source (whose range) |
| 21 | `container.bandSet` (Band set) | Containers (rail: General) | General | What it tracks | number | — | modules/BandSetChoice.lua, modules/Container.lua | a data source (bands) |
| 22 | `container.bandSetFriendly` (Friendly band set) | Containers (rail: General) | General | What it tracks | number | — | modules/BandSetChoice.lua, modules/Container.lua | a data source (bands for a friendly unit) |
| 23 | `container.anchor.mode` (Attach to) | Containers (rail: General) | Position | Anchor | string | shownWhen | modules/Anchors_*.lua, modules/Container.lua | this display's position |
| 24 | `container.anchor.strata` (Frame strata) | Containers (rail: General) | Position | Anchor | string | — | modules/Anchors_*.lua, modules/Container.lua | this display's position |
| 25 | `container.anchor.level` (Frame level) | Containers (rail: General) | Position | Anchor | number | — | modules/Anchors_*.lua, modules/Container.lua | this display's position |
| 26 | `container.anchor.frame.provider` (Unit frames from) | Containers (rail: General) | Position | On the unit frame | string | shownWhen | modules/Anchors_*.lua, modules/Container.lua | this display's position |
| 27 | `container.anchor.frame.name` (Frame name) | Containers (rail: General) | Position | On the unit frame | string | shownWhen | modules/Anchors_*.lua, modules/Container.lua | this display's position |
| 28 | `container.anchor.frame.relPoint` (Unit frame anchor point) | Containers (rail: General) | Position | On the unit frame | string | shownWhen | modules/Anchors_*.lua, modules/Container.lua | this display's position |
| 29 | `container.anchor.frame.point` (This container anchor point) | Containers (rail: General) | Position | On the unit frame | string | shownWhen | modules/Anchors_*.lua, modules/Container.lua | this display's position |
| 30 | `container.anchor.frame.x` (X offset) | Containers (rail: General) | Position | On the unit frame | number | shownWhen | modules/Anchors_*.lua, modules/Container.lua | this display's position |
| 31 | `container.anchor.frame.y` (Y offset) | Containers (rail: General) | Position | On the unit frame | number | shownWhen | modules/Anchors_*.lua, modules/Container.lua | this display's position |
| 32 | `container.anchor.relPoint` (Screen anchor point) | Containers (rail: General) | Position | On screen | string | shownWhen | modules/Anchors_*.lua, modules/Container.lua | this display's position |
| 33 | `container.anchor.point` (This container anchor point) | Containers (rail: General) | Position | On screen | string | shownWhen | modules/Anchors_*.lua, modules/Container.lua | this display's position |
| 34 | `container.anchor.x` (X position) | Containers (rail: General) | Position | On screen | number | shownWhen | modules/Anchors_*.lua, modules/Container.lua | this display's position |
| 35 | `container.anchor.y` (Y position) | Containers (rail: General) | Position | On screen | number | shownWhen | modules/Anchors_*.lua, modules/Container.lua | this display's position |
| 36 | `container.anchor.cursor.point` (This container anchor point) | Containers (rail: General) | Position | At the cursor | string | shownWhen | modules/Anchors_*.lua, modules/Container.lua | this display's position |
| 37 | `container.anchor.cursor.x` (X offset) | Containers (rail: General) | Position | At the cursor | number | shownWhen | modules/Anchors_*.lua, modules/Container.lua | this display's position |
| 38 | `container.anchor.cursor.y` (Y offset) | Containers (rail: General) | Position | At the cursor | number | shownWhen | modules/Anchors_*.lua, modules/Container.lua | this display's position |
| 39 | `container.nameplate.attachTo` (Attach to part) | Containers (rail: General) | Position | On the nameplate | string | shownWhen | modules/ContainerManager.lua, settings/Containers.lua | the picker, `/rm containers`, the caption fallback |
| 40 | `container.nameplate.relPoint` (Nameplate anchor point) | Containers (rail: General) | Position | On the nameplate | string | shownWhen | modules/ContainerManager.lua, settings/Containers.lua | the picker, `/rm containers`, the caption fallback |
| 41 | `container.nameplate.point` (This container anchor point) | Containers (rail: General) | Position | On the nameplate | string | shownWhen | modules/ContainerManager.lua, settings/Containers.lua | the picker, `/rm containers`, the caption fallback |
| 42 | `container.nameplate.x` (X offset) | Containers (rail: General) | Position | On the nameplate | number | shownWhen | modules/ContainerManager.lua, settings/Containers.lua | the picker, `/rm containers`, the caption fallback |
| 43 | `container.nameplate.y` (Y offset) | Containers (rail: General) | Position | On the nameplate | number | shownWhen | modules/ContainerManager.lua, settings/Containers.lua | the picker, `/rm containers`, the caption fallback |
| 44 | `container.nameplate.includeFriendly` (Friendly nameplates too) | Containers (rail: General) | Position | On the nameplate | bool | shownWhen | modules/ContainerManager.lua, settings/Containers.lua | the picker, `/rm containers`, the caption fallback |
| 45 | `container.layout.direction` (Direction) | Containers (rail: Display) | Layout | — | string | — | modules/Container.lua | this display's arrangement |
| 46 | `container.layout.spacing` (Spacing (px)) | Containers (rail: Display) | Layout | — | number | — | modules/Container.lua | this display's arrangement |
| 47 | `container.layout.padding` (Padding (px)) | Containers (rail: Display) | Layout | — | number | — | modules/Container.lua | this display's arrangement |
| 48 | `container.layout.scale` (Container scale) | Containers (rail: Display) | Layout | — | number | — | modules/Container.lua | this display's size |
| 49 | `container.layout.joinText` (Number and text on one line) | Containers (rail: Display) | Layout | — | bool | — | modules/Elements_Number.lua | the number element AND the text element (one line) |
| 50 | `container.layout.align` (Align) | Containers (rail: Display) | Layout | — | string | — | modules/Elements_Number.lua, modules/Container.lua | this display's look (content alignment) |
| 51 | `container.layout.alpha` (Container opacity) | Containers (rail: Display) | Layout | — | number | — | modules/Container.lua | this display's look (opacity) |
| 52 | `container.layout.sizing` (Size) | Containers (rail: Display) | Layout | — | string | — | modules/Container.lua | this display's size |
| 53 | `container.layout.width` (Width (px)) | Containers (rail: Display) | Layout | — | number | disabledIf | modules/Container.lua | this display's size |
| 54 | `container.layout.height` (Height (px)) | Containers (rail: Display) | Layout | — | number | disabledIf | modules/Container.lua | this display's size |
| 55 | `container.elements.order` (Element order) | Containers (rail: Display) | Layout | — | string | skipRender | modules/Container.lua, modules/ContainerManager.lua | this display's arrangement |
| 56 | `container.frame.border.enabled` (Show border) | Containers (rail: Display) | Frame | Border | bool | disabledIf | modules/Container.lua | this display's frame (border, background) |
| 57 | `container.frame.border.texture` (Border style) | Containers (rail: Display) | Frame | Border | string | disabledIf | modules/Container.lua | this display's frame (border, background) |
| 58 | `container.frame.border.size` (Border thickness (px)) | Containers (rail: Display) | Frame | Border | number | disabledIf | modules/Container.lua | this display's frame (border, background) |
| 59 | `container.frame.border.color` (Border color) | Containers (rail: Display) | Frame | Border | color | — | modules/Container.lua | this display's frame (border, background) |
| 60 | `container.frame.border.colorMode` (Color from) | Containers (rail: Display) | Frame | Border | string | — | modules/Container.lua | this display's frame (border, background) |
| 61 | `container.frame.border.textureFromSkin` (Use the skin's border) | Containers (rail: Display) | Frame | Border | bool | — | modules/Container.lua | this display's frame (border, background) |
| 62 | `container.frame.border.colorFromSkin` (Use the skin's color) | Containers (rail: Display) | Frame | Border | bool | — | modules/Container.lua | this display's frame (border, background) |
| 63 | `container.frame.border.alpha` (Border opacity) | Containers (rail: Display) | Frame | Border | number | — | modules/Container.lua | this display's frame (border, background) |
| 64 | `container.frame.background.enabled` (Show background) | Containers (rail: Display) | Frame | Background | bool | — | modules/Container.lua | this display's frame (border, background) |
| 65 | `container.frame.background.color` (Background color) | Containers (rail: Display) | Frame | Background | color | — | modules/Container.lua | this display's frame (border, background) |
| 66 | `container.frame.background.colorMode` (Color from) | Containers (rail: Display) | Frame | Background | string | — | modules/Container.lua | this display's frame (border, background) |
| 67 | `container.frame.background.bandAlpha` (Band tint opacity) | Containers (rail: Display) | Frame | Background | number | — | modules/Container.lua | this display's background (band tint) |
| 68 | `container.frame.background.colorFromSkin` (Use the skin's color) | Containers (rail: Display) | Frame | Background | bool | — | modules/Container.lua | this display's frame (border, background) |
| 69 | `container.elements.number.enabled` (Show number) | Containers (rail: Display) | Number | — | bool | — | modules/Elements_Number.lua | the number element |
| 70 | `container.elements.number.format` (Format) | Containers (rail: Display) | Number | — | string | — | modules/Elements_Number.lua | the number element |
| 71 | `container.elements.number.font` (Font) | Containers (rail: Display) | Number | Font | string | — | modules/Elements_Number.lua | the number element |
| 72 | `container.elements.number.size` (Font size) | Containers (rail: Display) | Number | Font | number | — | modules/Elements_Number.lua | the number element |
| 73 | `container.elements.number.color` (Font color) | Containers (rail: Display) | Number | Font | color | — | modules/Elements_Number.lua | the number element |
| 74 | `container.elements.number.colorMode` (Color from) | Containers (rail: Display) | Number | Font | string | — | modules/Elements_Number.lua | the number element |
| 75 | `container.elements.number.outline` (Font flags) | Containers (rail: Display) | Number | Font | string | — | modules/Elements_Number.lua | the number element |
| 76 | `container.elements.number.shadow` (Font shadow) | Containers (rail: Display) | Number | Font | bool | disabledIf | modules/Elements_Number.lua | the number element |
| 77 | `container.elements.number.colorFromSkin` (Use the skin's color) | Containers (rail: Display) | Number | Font | bool | — | modules/Elements_Number.lua | the number element |
| 78 | `container.elements.number.shadowFromSkin` (Use the skin's shadow) | Containers (rail: Display) | Number | Font | bool | — | modules/Elements_Number.lua | the number element |
| 79 | `container.elements.text.enabled` (Show text label) | Containers (rail: Display) | Text | — | bool | — | modules/Elements_Text.lua | the text element (band label) |
| 80 | `container.elements.text.upper` (Uppercase) | Containers (rail: Display) | Text | — | bool | — | modules/Elements_Text.lua, modules/Elements_Number.lua | the text element AND the joined number line |
| 81 | `container.elements.text.font` (Font) | Containers (rail: Display) | Text | Font | string | — | modules/Elements_Text.lua | the text element (band label) |
| 82 | `container.elements.text.size` (Font size) | Containers (rail: Display) | Text | Font | number | — | modules/Elements_Text.lua | the text element (band label) |
| 83 | `container.elements.text.color` (Font color) | Containers (rail: Display) | Text | Font | color | — | modules/Elements_Text.lua | the text element (band label) |
| 84 | `container.elements.text.colorMode` (Color from) | Containers (rail: Display) | Text | Font | string | — | modules/Elements_Text.lua | the text element (band label) |
| 85 | `container.elements.text.outline` (Font flags) | Containers (rail: Display) | Text | Font | string | — | modules/Elements_Text.lua | the text element (band label) |
| 86 | `container.elements.text.shadow` (Font shadow) | Containers (rail: Display) | Text | Font | bool | disabledIf | modules/Elements_Text.lua | the text element (band label) |
| 87 | `container.elements.text.colorFromSkin` (Use the skin's color) | Containers (rail: Display) | Text | Font | bool | — | modules/Elements_Text.lua | the text element (band label) |
| 88 | `container.elements.text.shadowFromSkin` (Use the skin's shadow) | Containers (rail: Display) | Text | Font | bool | — | modules/Elements_Text.lua | the text element (band label) |
| 89 | `container.label.enabled` (Show label) | Containers (rail: Display) | Text | Label | bool | — | modules/Container.lua | the caption naming the container |
| 90 | `container.label.text` (Label text) | Containers (rail: Display) | Text | Label | string | — | modules/Container.lua | the caption naming the container |
| 91 | `container.label.position` (Position) | Containers (rail: Display) | Text | Label | string | — | modules/Container.lua | the caption naming the container |
| 92 | `container.label.align` (Align) | Containers (rail: Display) | Text | Label | string | shownWhen | modules/Container.lua | the caption naming the container |
| 93 | `container.label.gap` (Gap (px)) | Containers (rail: Display) | Text | Label | number | — | modules/Container.lua | the caption naming the container |
| 94 | `container.label.font` (Font) | Containers (rail: Display) | Text | Label font | string | — | modules/Container.lua | the caption naming the container |
| 95 | `container.label.size` (Font size) | Containers (rail: Display) | Text | Label font | number | — | modules/Container.lua | the caption naming the container |
| 96 | `container.label.color` (Font color) | Containers (rail: Display) | Text | Label font | color | — | modules/Container.lua | the caption naming the container |
| 97 | `container.label.colorMode` (Color from) | Containers (rail: Display) | Text | Label font | string | — | modules/Container.lua | the caption naming the container |
| 98 | `container.label.outline` (Font flags) | Containers (rail: Display) | Text | Label font | string | — | modules/Container.lua | the caption naming the container |
| 99 | `container.label.shadow` (Font shadow) | Containers (rail: Display) | Text | Label font | bool | disabledIf | modules/Container.lua | the caption naming the container |
| 100 | `container.label.colorFromSkin` (Use the skin's color) | Containers (rail: Display) | Text | Label font | bool | — | modules/Container.lua | the caption naming the container |
| 101 | `container.label.shadowFromSkin` (Use the skin's shadow) | Containers (rail: Display) | Text | Label font | bool | — | modules/Container.lua | the caption naming the container |
| 102 | `container.elements.indicator.enabled` (Show dot) | Containers (rail: Display) | Dot | — | bool | — | modules/Elements_Indicator.lua | the dot element |
| 103 | `container.elements.indicator.shape` (Shape) | Containers (rail: Display) | Dot | — | string | — | modules/Elements_Indicator.lua | the dot element |
| 104 | `container.elements.indicator.size` (Size (px)) | Containers (rail: Display) | Dot | — | number | — | modules/Elements_Indicator.lua | the dot element |
| 105 | `container.elements.indicator.color` (Dot color) | Containers (rail: Display) | Dot | — | color | — | modules/Elements_Indicator.lua | the dot element |
| 106 | `container.elements.indicator.colorMode` (Color from) | Containers (rail: Display) | Dot | — | string | — | modules/Elements_Indicator.lua | the dot element |
| 107 | `container.elements.indicator.colorFromSkin` (Use the skin's color) | Containers (rail: Display) | Dot | — | bool | — | modules/Elements_Indicator.lua | the dot element |
| 108 | `container.elements.indicator.style` (Style) | Containers (rail: Display) | Dot | Style | string | skipRender,disabledIf | modules/Elements_Indicator.lua | the dot element |
| 109 | `container.elements.spells.enabled` (Show spell chips) | Containers (rail: Display) | Spell chips | — | bool | — | modules/Elements_Spells.lua, modules/ContainerManager.lua | the spell chips element |
| 110 | `container.elements.spells.style` (Style) | Containers (rail: Display) | Spell chips | — | string | — | modules/Elements_Spells.lua, modules/ContainerManager.lua | the spell chips element |
| 111 | `container.elements.spells.size` (Size (px)) | Containers (rail: Display) | Spell chips | — | number | — | modules/Elements_Spells.lua, modules/ContainerManager.lua | the spell chips element |
| 112 | `container.visibility.combat` (Show) | Containers (rail: Visibility) | Visibility | — | string | — | modules/Visibility.lua | a decision: whether this display shows |
| 113 | `container.visibility.reaction` (Reaction) | Containers (rail: Visibility) | Visibility | — | string | — | modules/Visibility.lua | a decision: whether this display shows |
| 114 | `container.visibility.hideNoUnit` (Hide with no unit) | Containers (rail: Visibility) | Visibility | — | bool | — | modules/Visibility.lua | a decision: whether this display shows |
| 115 | `container.visibility.oocAlpha` (Out of combat opacity) | Containers (rail: Visibility) | Visibility | — | number | — | modules/Visibility.lua | this display's look (opacity out of combat) |
| 116 | `container.sounds.enabled` (Play band sounds) | Containers (rail: Sounds) | Sounds | — | bool | — | modules/Container.lua, modules/Sounds.lua | band sounds |
| 117 | `container.sounds.channel` (Sound channel) | Containers (rail: Sounds) | Sounds | — | string | — | modules/Sounds.lua | band sounds |
| 118 | `bandSet.name` (Name) | Band sets | General | — | string | — | modules/BandSets.lua | the band-set picker and `/rm bands` |
| 119 | `bandSet.matchBy` (Match band by) | Band sets | General | — | string | — | modules/BandSets.lua | a decision: which band a reading picks |
| 120 | `bandSet.unknown.label` (Unknown label) | Band sets | General | Unknown range | string | — | modules/BandSets.lua, modules/Elements_Text.lua, modules/Style.lua | what every container using the set shows while range is unknown |
| 121 | `bandSet.unknown.color` (Unknown color) | Band sets | General | Unknown range | color | — | modules/BandSets.lua, modules/Elements_Text.lua, modules/Style.lua | what every container using the set shows while range is unknown |

Rows 107 (`indicator.style`) and 111 (`elements.order`) are `skipRender`. Their surfaces are host
widgets: the Style tiles and the Element order drag list. Rows 10 to 17 are `skipRender` because
`O.AppearanceTab` draws them.

### Library drop-ins

| Drop-in | Where it lands | Where its page, group and words come from |
|---|---|---|
| `H.MasterControls` (rows 1-9, plus the *Reset position* / *Reset all settings* pair as `masterTail`) | General → Master controls | `page = "general"`; the group is the composer's `H.MASTER_GROUP`; the words are the composer's, plus one `notes.testMode` sentence (`settings/General.lua:35-69`) |
| `H.AppearanceTab` (rows 10-17) | General → Skin, a host tab keyed `Appearance` and labeled *Skin* | the library's `O.AppearanceTab`; the words are the library's (`settings/General.lua:174-176`) |
| `NS.PRESETS_TAB` | General → Presets, a host tab | host-drawn (`settings/Presets.lua`) |
| `H.BorderGroup` (rows 55-62) | Containers → Display → Frame → Border | host `page`, `group` and `subgroup`; canonical words, with *Border opacity* as an `extra` (`settings/Containers_Display.lua:159-170`) |
| `H.ColorPair` (rows 64-66, 104-106) | Frame → Background; Dot | host `page`, `group` and `subgroup`; canonical words |
| `H.FontGroup` (rows 70-77, 80-87, 93-100) | Number → Font; Text → Font; Text → Label font | host `page`, `group` and `subgroup`, through `fontBlock` (`settings/Containers_Display.lua:194-206`) |
| `O.PageBanner` (picker plus *New container*) | Containers band | host (`settings/Containers.lua:514`) |
| `O.NavRail` | Containers, left of the strip | host entries (`settings/Containers.lua:578-586`) |
| `O.PageHeader` (picker plus four acts, and the origin line) | Band sets band | host (`settings/BandSets.lua`); the origin row is the ratified `options-ui-§14` deviation |
| `O.SideTabs` | Band sets → Bands, one entry per band | host editor (`settings/BandSets.lua`) |

### Host tabs, hooks and Defaults

| Page | `opts.tabs` | `afterGroup` | `afterSubgroup` | Defaults resets | Defaults tooltip |
|---|---|---|---|---|---|
| General | Presets, then Skin (last; there is no Keybindings tab because `Bindings.xml` ships no binding) | Master controls → the reset pair | — | `H.RestoreDefaults("general")`: every General row (Master controls and the skin rows, `skin.pickerSeen` included), but not the minimap row (`settings/General.lua:209-211`) | `H.ResetAllTooltip(<General sentence>)`, which renders the library's *profile reset* text and then the page sentence (`settings/General.lua:203-206`) |
| Containers, rail entry General (`containers`) | — | General → Duplicate / Delete, then *Copy settings from* with a builder `Section` over its source dropdown (`settings/Containers.lua:420-429`) | *On the unit frame* → *Pick on screen* (`settings/Containers.lua:445-454`) | the active rail entry: every tab of it, for the container in the band | the fixed rail-page sentence (options-ui-§13) |
| Containers, Display (`containers_display`) | — | Layout → *Element order* `Section` and the drag list | *Style* → the style tiles | the active rail entry | the same |
| Containers, Visibility (`containers_visibility`) | — | — | — | the active rail entry | the same |
| Containers, Sounds (`containers_sounds`) | — | Sounds → *Each band's own sound is chosen on Band sets > Bands.* | — | the active rail entry | the same |
| Band sets | Bands, a host editor; while a preset is viewed, General is host-drawn too (`VIEW_OPTS`) | General → the *used by* readout (`settings/BandSets.lua:180-186`) | — | the match rule and the unknown label and color; refused while a preset is viewed | names what it resets and what it keeps (`settings/BandSets.lua:988`) |

- **Rail hiding.** The Sounds entry is `hiddenFor` a plate unit (`settings/Containers_Sounds.lua:38`),
  and the rail heals to General.
- **Optional libraries.** No page builder skips registration when an optional library is missing.
  Each builder returns nil only when `Settings.RegisterCanvasLayoutSubcategory` is absent.
- **Sub-pages:** General, Containers, Band sets and Profiles, four in all. That is below options-ui-§4's
  five.

### Duplicates

No settings control is drawn on two settings pages. Two surfaces come close and are not duplicates:

- The first-run **preset picker** (`settings/Presets.lua`) is a standalone window. It shows once per
  profile and on a bare `/rm preset`, and the Presets tab is its settings-page counterpart. Its
  footer points to that tab. The shape follows AuraMaster's `PresetPicker`.
- **Sim mode** is on Master controls and on the launcher menu. options-ui-§15 and launcher-§2 mandate
  both.

### Location strings and dependent-row tails

| String | File | Status |
|---|---|---|
| *Multiplied by Master scale / opacity on the General page > Master controls.* | `locales/enUS.lua:372-373` | correct (options-ui-§21: the addon has General tabs and a rail entry, so it reads "the General page") |
| *When this container shows. Inside General visibility (the General page > Master controls).* | `locales/enUS.lua:484` | correct |
| *Each band's own sound is chosen on Band sets > Bands.* | `locales/enUS.lua:504` | correct |
| *Change it later on General > Presets.* (the preset picker's footer) | `locales/enUS.lua:699`, `settings/Presets.lua:547` | **wrong form**: the addon also has General tabs, so options-ui-§21 wants *the General page > Presets* |
| *... Needs Unit frames from set to Custom frame (by name).* | `locales/enUS.lua:300` | same tab; acceptable |
| *Number and text on one line*: *... Needs both Number and Text shown; ...* | `locales/enUS.lua:369` | **not the options-ui-§21 form**: the parents are *Show number* (Display → Number) and *Show text label* (Display → Text), on other tabs, and neither is quoted by its label |

## 1.2 The renderer's rules (read from the vendored library)

- **Tab order.** `O.RenderTabbedSchema` makes one tab per `group`, in the order each group's first row
  appears in the page's row list (`collectTabs`, `libs/LibKa0s/OptionsTabbed.lua:93-115`). This
  addon's `rowsForPage` is `NS.SchemaForPage`, which keeps each group in first-registration order and
  sorts by `order` inside a group (`settings/Schema.lua:462-483`). The TOC load order of the settings
  files therefore decides the first tab, and `order` decides the row order inside a tab. Two rows with
  the same `order` in one group have no fixed order, because `table.sort` is not stable.
- **Subsection headings.** `startSubgroup` draws a heading whenever a row's `subgroup` differs from the
  last one drawn (`libs/LibKa0s/OptionsFlow.lua:107-112`). It runs per contiguous run, so a subgroup
  that comes back after another draws its heading twice. The tracker is cleared at each group
  boundary (`OptionsFlow.lua:87-91`).
- **Rows with no `subgroup`** draw no heading and do not reset the tracker. Above a tab's first
  subgroup, such a row sits unheaded, which is how a master switch leads a tab. **After** a subgroup,
  it reads as part of that subgroup.
- **Hooks.** `afterSubgroup[name]` fires after a subgroup's last row, before any `afterGroup` for the
  same row. `afterGroup[name]` fires after the group's last row (`OptionsFlow.lua:165-190`). Both are
  called for `skipRender` rows too, because the loop calls them outside the `skipRender` test
  (`OptionsFlow.lua:384-385`). So a `skipRender` last row still fires its hooks: that is how the Style
  tiles and the Element order list draw.
- **`shownWhen`.** `switchedRows` drops hidden rows before the loop runs (`OptionsFlow.lua:350`). A
  hidden subgroup therefore draws no heading and fires no hook.
- **Host tabs.** A host tab keyed by a group takes that group's place in the strip. Otherwise it goes
  before the tab its `before` names, or last (`placeTab`, `OptionsTabbed.lua:83-88, 111`).

## 1.3 Diagnosis

| ID | Pattern | Evidence (row, tab, surface) |
|---|---|---|
| D-1 | **A name collides with another label.** The Text tab holds *Show text label* (row 78, the element that draws the **band's** label, MELEE or LONG), and three rows down a **Label** subsection whose *Show label* and *Label text* (rows 88-89) are the **caption** naming the container. A third *Label* sits on Band sets → Bands (each band's Label), and a fourth is *Unknown label* (row 120). A player who wants to rename the container's caption meets two "label" switches on one tab. | rows 78, 88-100; `settings/Containers_Display.lua:216-222, 238-256`; surfaces: the text element vs the caption |
| D-2 | **A dependent row on a different tab from its parent.** *Number and text on one line* (row 50) sits on Layout, but its surface is the number element: the number writes the band's label too (`modules/Elements_Number.lua:19, 125`). It needs *Show number* (Number tab) and *Show text label* (Text tab), and its tooltip names neither by its label. | row 50; `settings/Containers_Display.lua:120-122`; `locales/enUS.lua:369` |
| D-3 | **Rows lead a tab unheaded, beyond the one master switch** (options-ui-§7, U-05b). Containers → General: *Name* and *Enable this container* (rows 18-19). Number: *Show number* and *Format* (68-69). Text: *Show text label* and *Uppercase* (78-79). Dot: *Show dot*, *Shape*, *Size*, *Dot color*, *Color from* and *Use the skin's color* (101-106), above the one *Style* heading. Band sets → General: *Name* and *Match band by* (118-119), with no master switch at all. | `settings/Containers.lua:173-180`; `settings/Containers_Display.lua:208-222, 282-296`; `settings/BandSets.lua:97-104` |
| D-4 | **An overloaded tab with no subsections.** Containers → Display → Layout holds three subjects as ten unheaded rows: arrangement (Direction, Spacing, Padding, Align), size and opacity (Container scale, Container opacity, Size, Width, Height) and the one-line join. The *Element order* list follows them. options-ui-§7 requires headings on a tab that covers more than one subject. | rows 45-54; `settings/Containers_Display.lua:105-134` |
| D-5 | **The decision "when does this container show?" lives on a rail entry of its own, not where the standard puts it.** options-ui-§21 (*Shared family names*) puts per-instance visibility and fade under a *Visibility* subsection on the instance's General tab. Here they are a one-tab rail entry (rows 112-115). The *Sounds* entry is one more one-tab entry, two rows on one line (116-117). The rail lists four entries where two hold real tab strips. | `settings/Containers_Visibility.lua:22-39`; `settings/Containers_Sounds.lua:23-40`; design spec 5.6 is the source, not a standard ruling |
| D-6 | **A readout reads as part of the wrong subject.** Band sets → General's *used by* line (`afterGroup`) is drawn after the *Unknown range* subsection, so it reads as an unknown-range fact. Containers → General's *Duplicate container* / *Delete container…* pair is drawn after *What it tracks* in the same way. | `settings/BandSets.lua:180-186`; `settings/Containers.lua:420-429` |
| D-7 | **A Defaults tooltip that misdescribes its act.** The General page's header Defaults passes `H.ResetAllTooltip(...)`, so it opens with the library's *Reset the current profile to its defaults ...* text. Its click is `H.RestoreDefaults("general", ctx)`, a page reset that leaves containers, band sets and the other pages alone. options-ui-§12 lets the General Defaults be either act, but the words have to match the act it is. | `settings/General.lua:201-211`; `libs/LibKa0s/Options.lua:276-278` |
| D-8 | **Dimmed where the standard says hidden** (options-ui-§22). *Size* picks Fit its content or Fixed size, and *Width* and *Height* belong to Fixed size alone, yet they are dimmed (`disabledIf`, rows 53-54), not hidden. *Shape* picks an art shape or Bar / Spell icon, and the *Style* group (row 107 and its tiles) belongs to the art shapes alone, yet it is dimmed (`disabledIf noStyle`). | `settings/Containers_Display.lua:129-134, 297-302` |

No page is named for a code module: General, Containers, Band sets and Profiles are all the
player's own words. The Position tab is already split by placement through `shownWhen`, and it reads
well.
