# Settings rework 2026-12-09: proposal

Phase 2a of `/dev-copilot:wow-settings-rework`. It rests on `01_INVENTORY.md`: the row numbers below
are that file's numbers, and so are the diagnosis IDs D-1 to D-8. Standard v2.128.0, LibKa0s v1.129.0.
**No schema path moves.** Every change below is a `page`, `group`, `subgroup`, `solo`, declaration
order, `order`, label or tooltip. A stored value does not change, so no profile migrates
(savedvariables).

## 1. What is confusing now

1. **Two "label" switches on one tab (D-1).** On Containers → Display → Text, *Show text label* (row 78)
   draws the band's label, MELEE or LONG. A heading lower, *Show label* and *Label text* (rows 88-89)
   draw the **caption** that names the container. They are two surfaces under one word, on one tab.
2. **"Number and text on one line" is on the wrong tab (D-2).** It changes how the number element
   reads (`modules/Elements_Number.lua:125`), but it sits on Layout, two tabs away from *Show number*.
   Its tooltip does not name the rows it needs.
3. **Rows lead tabs unheaded (D-3).** This happens on Containers → General, Number, Text, Dot and
   Band sets → General: more than one setting row sits above the first heading, against
   options-ui-§7's one leading master switch.
4. **Layout is ten unheaded rows about three subjects (D-4):** arrangement, size and opacity, and the
   join.
5. **"When does this container show?" is a rail entry of its own (D-5).** options-ui-§21 puts it in a
   *Visibility* subsection on the container's General tab. *Sounds* is a second rail entry that holds
   one line.
6. **Readouts and acts trail the wrong subject (D-6).** Band sets' *used by* line reads as part of
   *Unknown range*.
7. **The General page's Defaults says "reset the current profile" but resets the General page (D-7).**
8. **Rows for a value no selector picks are dimmed, not hidden (D-8):** Width and Height under *Fit its
   content*, and the Style tiles under *Bar* and *Spell icon*.

## 2. The proposed layout

### General (unchanged layout)

`[ Master controls ][ Presets ][ Skin ]`. No row moves.

- **Words:** the header Defaults tooltip drops `H.ResetAllTooltip` and says what the click does. It
  restores every Master controls and Skin setting on this profile to its default, and it keeps the
  minimap button, the containers, the band sets and the other profiles (D-7; options-ui-§12, §13).
  The alternative, making this button the global reset so the tooltip is true as it stands, is
  open decision Q5.
- **Words:** the preset picker footer *Change it later on General > Presets.* becomes *Change it
  later on the General page > Presets.* (options-ui-§21, *Location strings*).

### Containers

The band is unchanged: the picker and *New container*. **The rail goes from four entries to two:
General, Display.**

#### Rail entry General: `[ General ][ Position ]`

```
[Enable this container]                                   <- leads alone, unheaded (solo)
-- Name and what it tracks --
[Name]               [Unit]
[Band set]           [Friendly band set]
-- Visibility --                                          <- moved from the Visibility rail entry
[Show]               [Reaction]
[Hide with no unit]  [Out of combat opacity]
-- Sounds --                                              <- moved from the Sounds rail entry; hidden for a plate unit
[Play band sounds]   [Sound channel]
Each band's own sound is chosen on Band sets > Bands.     <- the note, now afterSubgroup["Sounds"]
[Duplicate container] [Delete container…]                 <- afterGroup, unchanged
-- Copy settings from --  [Source container] / [Copy onto this container]   <- unchanged
```

- **Moves:**
  - `container.enabled` (row 19) is declared first, `order` 10, `solo`.
  - `container.name` (row 18) takes `subgroup` *Name and what it tracks*, `order` 25. The subgroup is
    renamed from *What it tracks* (rows 20-22), so Name pairs with Unit.
  - Rows 112-115 move from `page = containers_visibility`, group *Visibility*, to `page = containers`,
    group *General*, `subgroup` *Visibility*, `order` 60-90.
  - Rows 116-117 move from `page = containers_sounds` to `page = containers`, group *General*,
    `subgroup` *Sounds*, `order` 100-110. They take
    `shownWhen = { path = "container.unit", equals = V.SINGLE_UNITS }`, which is the selector
    *Attach to* already uses (`settings/Containers.lua:236`). This replaces the entry's `hiddenFor`.
  - The sounds note moves from the entry's `afterGroup` to the General entry's
    `afterSubgroup = { [Sounds] = soundsNote }`. Merge it into the existing map
    (`[S_FRAME] = afterFrameRows`) rather than replace that map. The two `NS.RegisterContainerSection`
    calls for Visibility and Sounds go, and so does `hiddenFor`.
- **The rules this fixes:** options-ui-§7 (U-05b, one unheaded master switch) and options-ui-§21
  (*Shared family names*: a *Visibility* subsection on the instance's General tab). The tab still
  covers several subjects, so each has a heading (§7).
- **Stays:** Position and every one of its rows, Pick on screen, the acts and Copy settings from. The
  header Defaults keeps the fixed rail sentence (options-ui-§13, XC-28). Its blast radius, the active
  rail entry, now covers the visibility and sound rows, because they carry this entry's page key
  (options-ui-§14: a row is stamped to the page that draws it). The *Copy onto this container* tooltip
  already names visibility and sounds.
- **Words:** the General entry's rail tooltip becomes *Name this container, choose its unit and band
  sets, when it shows, its sounds, and where it sits.* The *Visibility* and *Sounds* rail tooltips go,
  and so does the *Visibility* tab label (`L["Visibility"]` stays as the subsection name).
  `L["Sounds"]` stays as the subsection name.

#### Rail entry Display: `[ Layout ][ Frame ][ Number ][ Text ][ Dot ][ Spell chips ]`

Six tabs, the same strip. That is at options-ui-§13's rail ceiling and not over it.

**Layout**

```
-- Arrangement --
[Direction]          [Align]
[Spacing (px)]       [Padding (px)]
-- Size and opacity --
[Container scale]    [Container opacity]
[Size]
[Width (px)]         [Height (px)]                        <- hidden while Size is Fit its content (Q3)
-- Element order --  the drag list                        <- afterGroup, unchanged
```

- **Moves:** rows 45-47 and 51 take `subgroup` *Arrangement*, with Align (row 51) re-ordered beside
  Direction. Rows 48-49 and 52-54 take `subgroup` *Size and opacity*. Row 50 (*Number and text on one
  line*) leaves for Number. Row 111 (`elements.order`, skipRender) stays last, with no subgroup, so
  `afterGroup` still draws the list.
- **The rule this fixes:** options-ui-§7 (a multi-subject tab is broken up by headings, D-4).

**Frame:** unchanged. *Border* and *Background* each have a heading. The background rows carry an
`order` tie that is a side finding (S-3, below).

**Number**

```
[Show number]                                             <- master switch, unheaded
-- Reading --
[Format]             [Number and text on one line]        <- moved from Layout
-- Font --           the composed Font block, unchanged
```

- **Moves:** row 69 (*Format*) takes `subgroup` *Reading*. Row 50 (`layout.joinText`) moves to
  `group` Number, `subgroup` *Reading*, `order` 30. Its path stays `container.layout.joinText`.
- **Words:** row 50's tooltip ends with the options-ui-§21 dependent form: *Needs Show number and Show
  band label (Containers > Display > Text).* The *Show band label* wording assumes Q2 (a). Under Q2 (b)
  it quotes *Show text label* instead.
- **The rule this fixes:** options-ui-§7 and options-ui-§21 (*Dependent rows*; D-2, D-3).

**Text**

```
[Show band label]                                         <- master switch, unheaded (renamed, Q2)
-- Font --           the composed Font block, then [Uppercase]   <- Uppercase moved into Font
-- Caption --        [Show caption] [Caption text] / [Position] [Align] / [Gap (px)]   <- renamed from Label (Q2)
-- Caption font --   the composed Font block              <- renamed from Label font (Q2)
```

- **Moves:** row 79 (*Uppercase*) takes `subgroup` *Font* and `order` 180, so it is declared after the
  composed block's last row (170). It is then the block's last row, in the same contiguous run, with no
  second heading.
- **Words (Q2 a):** the caption block reads *Caption*, *Show caption*, *Caption text* and *Caption
  font*. *Show text label* becomes *Show band label*. The row tooltips say *caption* for the container's
  name and *band label* for the band's word. The *Copy onto this container* tooltip's *label* and
  *label text* become *caption* and *caption text*. The old keys (*Show text label*, *Show label*,
  *Label text*, *Label font*, and *Label* where nothing else uses it) are removed from
  `locales/enUS.lua` in the same change.
- **The rule this fixes:** options-ui-§7 (D-3) and the label collision (D-1).

**Dot**

```
[Show dot]                                                <- master switch, unheaded
-- Shape and size --
[Shape]              [Size (px)]
-- Style --          the tiles                            <- hidden for Bar and Spell icon (Q3)
-- Color --
[Dot color]          [Color from]
[Use the skin's color]
```

- **Moves:** rows 102-103 take `subgroup` *Shape and size*. The color pair (rows 104-106) takes
  `subgroup` *Color* and `order` 200, through `H.ColorPair`'s own `subgroup` and `order` fields, so it is
  declared after Style. Row 107 and its tiles stay in *Style*.
- **The rule this fixes:** options-ui-§7 (D-3).

**Spell chips:** unchanged. It is one subject and three rows.

### Band sets

The band and the Bands tab are unchanged. **General:**

```
-- Name and matching --
[Name]               [Match band by]
Used by: Target, Focus                                    <- the readout, now afterSubgroup["Name and matching"]
-- Unknown range --
[Unknown label]      [Unknown color]
```

- **Moves:** rows 118-119 take `subgroup` *Name and matching*. The *used by* readout moves from
  `afterGroup[General]` to `afterSubgroup[Name and matching]`, so it reads under the set's name and
  not under *Unknown range* (D-6).
- **The rule this fixes:** options-ui-§7 (D-3). There is no master switch here, so no row leads the
  tab unheaded.
- **Stays:** the Defaults tooltip. The set it resets does not change. The viewed-preset render
  (`VIEW_OPTS`) passes no hooks, as it does today, so the readout stays absent while a preset is
  viewed.

### Profiles

Unchanged (options-ui-§3).

## 3. Why it stays inside the standard

| Check | Rule | How the proposal meets it |
|---|---|---|
| Landing page | options-ui-§5 | Not touched |
| General page, Master controls first and canonical | options-ui-§15, anti-pattern #68 | Not touched: composed, first, canonical, with Test mode and Sim mode |
| Keybindings tab | options-ui-§20, anti-pattern #98 | Not owed: `Bindings.xml` ships no binding (launcher-§6) |
| Profiles page | options-ui-§3 | Not touched |
| Tab strip: one tab per group, ceilings, minimum size, page-wide Defaults, unpersisted tab state | options-ui-§13, anti-pattern #69 | Every row keeps a `group`. Display keeps six tabs, at the rail ceiling. Removing two one-tab rail entries ends two thin entries, and neither Sounds nor Visibility survives as a one-line tab. Defaults stays page-wide (per rail entry), and no selection is stored |
| Nav rail and band | options-ui-§13, §14 | The band still holds only the picker and its create act. The General entry still holds the acts (§14's `General` escape). The rail is still not a picker |
| Row stamped to the page that draws it | options-ui-§14 | The moved visibility and sound rows take the General entry's page key, so the button on screen resets them |
| Subsection headings: one unheaded master switch, no restating, one-row merge | options-ui-§7, anti-pattern #71 | D-3 and D-4 are fixed. No new heading restates its tab (*Reading* under Number, *Caption* under Text, *Color* under Dot). No new one-row subsection is made: each holds two or more rows. Each moved block is contiguous, so no subgroup comes back. Every heading is declared by a row's `subgroup`, and none is builder-drawn |
| Sub-page count | options-ui-§4 | Four (General, Containers, Band sets, Profiles), unchanged and below five |
| Labels: case, units, location strings, dependent rows | options-ui-§21 | New labels are sentence case. The *General > Presets* location string is fixed. Row 50 gets the dependent tail. The moved rows' *Multiplied by Master opacity ...* tail is unchanged |
| Hidden sections | options-ui-§22 | The Sounds subsection is hidden for a plate unit through `shownWhen`, the library's row key. Q3 extends this to Width / Height and to Style. Under Q3 (b) they stay dimmed, as today, and the D-8 finding stands |
| Class-color companion | options-ui-§17 | Not touched: every swatch keeps its three-value *Color from* (`classColorSource = "unit"`), and the band and unknown colors are palette swatches |
| Reorder lists | options-ui-§18, anti-pattern #75 | Element order is unchanged; the bands' order is still derived |
| Skin tab | skinning-§3 | Last on General; not touched |
| Test mode switch | preview-mode, options-ui-§15 | Not touched |
| Default keys | launcher | There are none; not touched |
| Defaults | savedvariables | No path and no default value moves, so nothing migrates. A label and a `page` key are not stored |
| Case inventory and badge | testing | Phase 2b regenerates `docs/test-cases.md` and the README badge if case names or counts change |
| Doc homes | documentation | `docs/settings-panel.md` stays the page-by-page home. `docs/module-map.md`, `docs/smoke-tests.md`, `docs/common-tasks.md` and the settings file headers follow |
| Register | `docs/ARCHITECTURE.md` | Neither existing row is touched. Under the recommended answers the proposal needs no new row |

## 4. The trade-offs

- **Folding Visibility and Sounds into the General tab, or keeping them as rail entries.** A rail
  entry named *Visibility* is easy to find. But options-ui-§21 names the subsection home, and two
  one-tab entries make the rail look twice as big as it is. **Choice:** fold them in (Q1 a). The General
  tab grows from three lines to seven, which is still about one screen.
- **What the General entry's Defaults now resets.** It adds Show, Reaction, Hide with no unit, Out of
  combat opacity, Play band sounds and Sound channel. All of these are cheap per-container settings;
  none is costly user data. The band sets, the only costly data on this page set, sit on their own page
  with their own button. **Choice:** accept it.
- **Acts after subsections.** After the fold, *Duplicate container* / *Delete container…* follow the
  *Sounds* heading, or *Visibility* on a plate container. options-ui-§7 puts an act last on its tab with
  no heading, and the standard is silent on how that reads after a subsection. That gap is already
  filed by OutfitterReborn and corroborated by this addon's row. **Choice:** leave the acts last, as §7
  says. The same reading exists today under *What it tracks*.
- **Cross-addon consistency.** AuraMaster's proposal of the same day puts *Enable this container* alone
  and *Name* in *Name and what it shows*. This proposal uses the same shape and the same word,
  *container*, so the two addons' General tabs read alike.
- **Library-owned words.** No library-owned word changes. The composed blocks keep their labels.
  *Uppercase* joins the Font run as a host row and is not written into the composer. `H.FontGroup`'s
  `extra` slot (`libs/LibKa0s/OptionsCompose.lua:304-312`) would also take it, but the plain `subgroup`
  and `order` move stays inside this command's row fields.
- **Tabs or subsections.** The Display strip is at its ceiling, so every split here is a subsection.
- **Test churn.** These suites pin what moves:
  - `tests/test_schema.lua` and `tests/test_settings_containers.lua` (the `containers_visibility` and
    `containers_sounds` page keys, `NS.__containerRail`, the caption labels)
  - `tests/test_locale.lua` (unused keys)
  - `tests/test_docs.lua`, if it pins the settings doc

  The case to look for is one that drew the Sounds entry to check its note. After the fold, that case
  has to select the General entry with a single-unit container. Phase 2b adds one strip-order or
  row-order case per changed page, each with a `-- red under:` comment.
- **Smoke records.**
  - CONT-2 (the rail) is rewritten: General, Display, and the Sounds subsection hides for a plate unit.
    It owes a new sign-off.
  - CONT-5 (Defaults) and the *Visibility* and *Sounds* sections (`docs/smoke-tests.md:1009-1030`) get
    new step paths.
  - CONT-7 already names a Label tab that RNG-11 removed, so it gets the current strip.
  - CONT-9 and CONT-10 get the caption words.

  Every other signed-off row keeps its sign-off.

## 5. Side findings (reported, not changed)

| ID | Finding | Evidence |
|---|---|---|
| S-1 | The General page's Defaults resets `skin.pickerSeen` with the other skin rows (`H.RestoreDefaults("general")`). A player who presses it may see the first-run skin picker again, at the next login or profile change. A memory flag sitting under a reset meant for settings is a defect, not a layout question. | `settings/General.lua:166-169, 209-211`; `core/SkinSetup.lua:194` |
| S-2 | *Show* (per container) offers Always, Only in combat and Only out of combat, but not *Never*. options-ui-§21 (*Shared family names*) says per-instance visibility values match *General visibility*'s four. *Enable this container* already covers *Never*, and the standard is silent on that overlap, so a gap row is filed. Adding the value is a behavior change, outside this rework. | `settings/Containers_Visibility.lua:16-17` |
| S-3 | Frame → Background has two rows at `order` 130: *Band tint opacity* (row 67) and the composed *Use the skin's color* (row 66). `table.sort` is not stable, so the two can swap between builds or loads. Phase 2b, or a fix before it, should move *Band tint opacity* to 140. | `settings/Containers_Display.lua:182`; `settings/Schema.lua:477-481` |
| S-4 | `docs/smoke-tests.md` CONT-7 still lists the Display tabs with *Label*, which RNG-11 folded into Text. | `docs/smoke-tests.md:419` |

## 6. Open decisions

Each has a recommendation. I decided everything not listed here myself.

- **Q1. Visibility and Sounds:**
  - **(a) Fold both into Containers → General → General as subsections** (*Visibility*, and *Sounds*
    hidden for a plate unit). The rail becomes General and Display. **Recommended**: options-ui-§21
    names this home, and it ends two one-tab rail entries.
  - **(b) Make them tabs of the General entry:** General, Position, Visibility, Sounds. A *Sounds* tab
    of one line is under options-ui-§13's two-line SHOULD, and options-ui-§21's SHOULD is not met. This
    needs a register row.
  - **(c) Keep the rail of four.** This needs a register row against options-ui-§21:
    `| options-ui-§21 (Shared family names) | Per-container visibility is a rail entry of its own, not a subsection of the General tab | <owner's reason> | 2026-12-09 | the rail gains or loses an entry |`.
- **Q2. The caption and band-label words:**
  - **(a) Rename** the caption block to *Caption* (*Show caption*, *Caption text*, *Caption font*) and
    *Show text label* to *Show band label*. **Recommended**: it ends D-1. Only labels and locale keys
    change; every path stays `container.label.*` and `container.elements.text.*`.
  - **(b) Keep the words.** D-1 stands.
- **Q3. Hidden, not dimmed (options-ui-§22):**
  - **(a) Swap `disabledIf` for `shownWhen`** on Width / Height (`shownWhen` Size = Fixed size) and on
    the Style row (`shownWhen` Shape is an art shape). The tiles then draw only when the Style row is
    shown, through the existing `afterSubgroup` (`OptionsFlow.lua:350`). **Recommended**: §22 says so,
    and the row key is the library's. This goes past the command's move-only fence, which is why it is
    asked.
  - **(b) Leave it.** D-8 stands as a finding.
- **Q4. The unheaded first rows:**
  - **(a) Enable this container leads alone, and Name joins the subsection** (Containers), with *Name
    and matching* on Band sets. **Recommended**: options-ui-§7. A gap row asks the standard to rule on
    an instance's Name row.
  - **(b) Keep Name beside Enable, unheaded.** This needs a register row against options-ui-§7 until
    the standard rules.
- **Q5. The General page's Defaults:**
  - **(a) Keep it a page reset and rewrite its tooltip** to say so. **Recommended**: it is the smaller
    blast radius, and *Reset all settings* sits two lines up on the same tab.
  - **(b) Make it the global reset** (`H.RestoreAllDefaults` behind the existing confirmation), so the
    current `H.ResetAllTooltip` text becomes true (options-ui-§12, U-04).

**Stop.** Phase 2b runs only on the owner's approval of this proposal.
