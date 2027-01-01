# 02 - Findings (2026-12-30)

Against Ka0s WoW Addon Standard v2.153.1. Nothing was changed. `D-n` is the decision in `03_PROPOSAL.md`; `E-n` and
`K-n` are inventory lines.

## Coverage now

The totals are the same on Retail and WoW Forever.

| | Covered | Slash only | Not covered |
|---|---|---|---|
| Elements (34) | 24 | 0 | 10 |
| Knobs (15) | 5 | 0 | 10 |

Of the twenty that are not covered, four are worth a setting and sixteen have a good reason to stay fixed that is not
written down. The four open issues (#9, #11, #23, #25) ask for features or a data fix, not for a missing setting, and
the CurseForge journal holds no comment for this addon, so there is no P1.

## Missing (SC)

| ID | Priority | What is missing | Evidence | Rule | Decision |
|---|---|---|---|---|---|
| SC-1 | P2 | The gap between two spell chips is typed in: 2 px. Every other gap in a container has a slider. | `modules/Elements_Spells.lua:27` (E-15) | `options-ui-§25` | D-1 |
| SC-2 | P3 | A band sound waits 0.2 seconds, and two sounds are at least 1 second apart. Two texts tell the player so, and nothing changes it. | `modules/Sounds.lua:34`, `:35` (K-5, K-6) | `options-ui-§25` | D-2 |
| SC-3 | P3 | The simulation steps once a second. The standard names a row for this, and the addon has none. | `modules/Sim.lua:49` (K-12) | `options-ui-§25`, §21 (*Shared family names*) | D-3 |
| SC-4 | P3 | Sixteen fixed values have no row and no recorded reason. | E-12, 16, 19, 20, 22, 25, 27, 29, 34; K-7 to K-11, 13, 15 | `options-ui-§27` | D-4 |

The missing section itself is the audit's RM-27 (`docs/audits/2026-12-30/`). SC-4 is about its rows.

## Misplaced (SL)

| ID | What | Evidence | Rule | Decision |
|---|---|---|---|---|
| SL-1 | **General > Window draws its four rows upside down**: Tool window scale, Fade-out, Fade-in, and the switch that governs the fades last. The library hands them over in the right order with no `order` number, all four count as 100, and the sort does not keep equal rows in place. The headless page draws them in the wrong order under both clients. `tests/test_fade.lua:45` reads the rows before the sort, so it passes. | `settings/Schema.lua:479`, `settings/General.lua:141` | `options-ui-§24` ("in this order"), §31 | D-5 |
| SL-2 | General > Presets has seven sections, one over the ceiling. The seventh is a heading named *Undo* over one button. | `settings/Presets.lua:128` | `options-ui-§34`, §7 (*No heading over an act*) | D-6 |

Everything else sits where its section says. The tabs and sections of the 2026-12-09 rework hold.

## Badly worded (SR)

Two faults run through every tab, so they are listed once per tab below:

- **No default.** 66 drawn rows do not say their default, while the library's rows beside them do (`options-ui-§32`): 62
  that the addon words itself, and four pickers whose blank first entry the addon adds.
- **Live under an off switch.** Rows that do nothing until the tab's own switch is on stay live and do not say so
  (`options-ui-§21`, §32).

### Containers > General > General (D-7)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-1 | every row but *Name* (which has no one default) | no *Default:* sentence | §32 | wording |
| SR-2 | *Sound channel* | live while *Play band sounds* is off, no *Needs* tail | §21, §32 | definition |
| SR-3 | *Sound channel* | the tooltip says "volume channel", a form the glossary rules out | §33 | wording |
| SR-4 | *Hide with no unit* | shown for the two nameplate units, where it does nothing: their displays exist only on a plate that is there | §22 | definition |
| SR-5 | *Out of combat opacity* | "How opaque ...", where the pattern is "Opacity of ..." | §33 | wording |

### Containers > General > Position (D-8)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-6 | every row | no *Default:* sentence | §32 | wording |
| SR-7 | *Frame level* | 0 means automatic and only the tooltip says so | §21 (*Units*: a sentinel shares the parenthesis) | wording |

### Containers > Display > Layout (D-9)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-8 | the nine drawn rows | no *Default:* sentence | §32 | wording |
| SR-9 | *Container scale*, *Container opacity*, *Width*, *Height* | not in the glossary's tooltip patterns; the last two give no unit | §33 | wording |
| SR-10 | *Element order* list | calls the band label *Text label*; the switch it ticks is *Show band label* | §33 (one concept, one name) | wording |

### Containers > Display > Frame (D-10)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-11 | *Border style*, *Border opacity*, *Show background*, *Band tint opacity* | no *Default:* sentence | §32 | wording |
| SR-12 | *Band tint opacity* | live while *Show background* is off, and while *Color from* is not Band color | §21, §32 | definition |
| SR-13 | *Border opacity*, *Band tint opacity* | "How opaque ..." and "How strongly ..." | §33 | wording |

### Containers > Display > Number (D-11)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-14 | *Show number*, *Format*, *Number and text on one line*, *Font* | no *Default:* sentence | §32 | wording |
| SR-15 | *Format* and the Font block | live while *Show number* is off, no *Needs* tail | §21, §32 | definition |
| SR-16 | *Number and text on one line* | names its two parents in the tooltip but never grays | §32 | definition |

### Containers > Display > Text (D-12)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-17 | *Show band label*, *Font* (twice), *Uppercase* and the five Caption rows | no *Default:* sentence | §32 | wording |
| SR-18 | the Font block and *Uppercase*; the Caption rows and Caption font block | live while *Show band label*, or *Show caption*, is off | §21, §32 | definition |
| SR-19 | *Gap (px)* | the glossary's name is *Spacing (px)* | §33 | wording |

### Containers > Display > Dot (D-13)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-20 | *Size (px)* | says it is the dot's width and height. For the Bar shape it is neither: the bar is three times as long and half as thick | §32 (what it changes) | wording |
| SR-21 | *Show dot*, *Shape*, *Size (px)* | no *Default:* sentence | §32 | wording |
| SR-22 | *Shape*, *Size (px)*, the style tiles, *Use the skin's color* | live while *Show dot* is off | §21, §32 | definition |

### Containers > Display > Spell chips (D-14)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-23 | *Show spell chips*, *Style*, *Size (px)* | no *Default:* sentence | §32 | wording |
| SR-24 | *Style*, *Size (px)* | live while *Show spell chips* is off | §21, §32 | definition |

### Band sets (D-15, D-16)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-25 | General: *Match band by*, *Unknown label* | no *Default:* sentence (*Unknown color* may leave it out; *Name* has none) | §32 | wording |
| SR-26 | Bands: *Label* | "The band's name, which the text label shows": the display's switch is *Show band label* | §33 | wording |
| SR-27 | the header's *New...*, *Duplicate*, *Delete...* | an act names its noun | §21 (*Acts on an instance*) | wording |

### General > Presets (D-6, with SL-2)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-28 | the Advanced and Expert cards | "Dot + range number + text label" and "Target on its own nameplate + dot ...": '+' used as a word | §21 (*No '+'*) | wording |

## Upstream items

| ID | What | Rule | Decision |
|---|---|---|---|
| SR-29 | Every color swatch here says "Not read while Use class color is on". There is no such box in this addon: the companion is the *Color from* list, the richer form options-ui-§17 allows. The library adds the sentence after a host's own tooltip, so the host cannot correct it (`libs/LibKa0s/OptionsCompose.lua:122`, `:275`). Six swatches. | `options-ui-§17`, §32 | D-17 |

Seen here too, and already raised by a sibling's bundle of today, so not asked again: the library's border rows stay live
while *Show border* is off (Consumable Master U-1), the *Skin* tab's rows have no default sentence (KickCD U-1), and
*Minimap button* does not say it is account-wide (Panel Master D-13).

## Side findings

- `elements.indicator.spellID` is stored and copied, but nothing writes it (`docs/known-limitations.md`, first line). The
  Spell icon shape draws the first spell in *Spell list*, which the player orders, so nothing is out of reach.
- *Out of combat opacity* does nothing while *Show* is Only in combat. It is harmless and left alone.
- `docs/settings-panel.md` describes the Window tab in the right order, which is not the order it draws in (SL-1).

## Taste notes

- *Frame strata* lists BACKGROUND, LOW, MEDIUM and HIGH in capitals while its tooltip writes them as words.
- *Sound on enter* could be plain *Sound*.
- *Direction* on Layout is not the glossary's *Growth direction*: it says side by side or stacked, not where new items go.

## For another part

None. All three parts ran.

## Carried forward

Nothing was ruled *keep* or *later* on 2026-12-09. Its side finding S-1 is closed (smoke PANEL-5).
