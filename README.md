# Range Master (Retail and Forever)

![Interface](https://img.shields.io/badge/Midnight-12.1.7-purple)
![Interface](https://img.shields.io/badge/Forever-1.60.1-brown)
![CurseForge Version](https://img.shields.io/curseforge/v/1864883)
<br>
[![License](https://img.shields.io/badge/License-MIT-orange)](LICENSE)
[![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)](https://github.com/tusharsaxena/WowAddonStandards)
[![Tests](https://img.shields.io/badge/Tests-1084%2F1084_passing-green)](docs/automated-tests/RESULTS.md)

![Range Master: See your range at a glance](https://media.forgecdn.net/attachments/2505/609/rangemaster-showcase-webp.webp)

Range Master lets you build your own range displays. Each one is a
container that watches one unit: your target, your focus, your pet, whatever is under your mouse, or
every enemy nameplate on screen. You pick what it shows: the distance as a number, a word such as
"Melee" or "Out of range", a colored dot or shape, and a row of your own spells that light up when
each one would reach. A display can sit anywhere on screen, hang off a unit frame (Blizzard's,
EllesmereUI's, ElvUI's, Shadowed Unit Frames' or any frame you name), ride on a nameplate or its cast
bar, or follow your cursor.

The distance is split into bands, and each band has its own colors and, if you want one, a sound, so
a glance tells you whether you can hit the thing in front of you. A band can follow one of your
spells instead of a fixed number of yards, so a range talent or gear that adds range moves it
with nothing to change. Every class starts with a band set built around its own abilities.
Band sets are shared, so one change to your caster bands updates every display that uses them.

Supports Retail and WoW Forever.

## Screenshots

**_Know if it will reach_**

![Know if it will reach](https://media.forgecdn.net/attachments/2505/610/rangemaster-showcase-01-jpg.jpg)

**_A full setup in one click_**

![A full setup in one click](https://media.forgecdn.net/attachments/2505/611/rangemaster-showcase-02-jpg.jpg)

**_One display per unit_**

![One display per unit](https://media.forgecdn.net/attachments/2505/612/rangemaster-showcase-03-jpg.jpg)

**_Bands built around your spells_**

![Bands built around your spells](https://media.forgecdn.net/attachments/2505/613/rangemaster-showcase-04-jpg.jpg)

**_Anywhere you want it_**

![Anywhere you want it](https://media.forgecdn.net/attachments/2505/614/rangemaster-showcase-05-jpg.jpg)

**_Nine skins, one click_**

![Nine skins, one click](https://media.forgecdn.net/attachments/2505/615/rangemaster-showcase-06-jpg.jpg)

## Usage

### Getting started

A new profile starts on the Simple preset, so your target, focus, pet and mouseover each get a colored
dot from the first login. The first time, a **Choose a preset** window opens over them with six
starting sets, each placing displays for those four units free on screen:

- Simple shows a colored dot.
- Intermediate (Range Text) shows the band's name.
- Intermediate (Range Numbers) shows the range number.
- Advanced shows the dot, the number and the band name together.
- Expert is Advanced plus spell chips, a display on your target's nameplate and one on every other plate, and a warning sound when your target goes out of range.
- Ka0s is the author's own setup: the number over the band name with no frame, and the number on your target's nameplate.

Picking one previews it on your screen with sample ranges. **Apply** keeps it; **Not now**, Escape
or the close button puts your own displays back. The skin picker comes up next. `/rm preset` opens the
window again, `/rm preset simple` applies one by name (`text`, `numbers`, `advanced`, `expert` and
`ka0s` work too), and General → Presets has a card for each. Applying a preset
asks first when it would replace displays you have, except in that first-run window while the Simple
start is untouched. **Undo last preset** (or `/rm preset undo`) brings the old ones back. The Profiles page shares or copies a setup between characters,
and `/rm profile` lists your profiles or switches to one by name.

### Containers

To build a display yourself, type `/rm` (or `/rm config`) to open the settings, go to the
**Containers** page and press **New container**, or type `/rm new focus`. `/rm delete 2` removes one
by number or name, after asking. Each display has two entries, General and Display, each with its own
tabs:

- General → General names the display and picks its unit, its band set and a Friendly band set for friendly units. It decides when the display shows (always, in or out of combat, for enemies or friends, hidden when the unit isn't there, and how faded out of combat) and whether it plays band sounds, how soon and how often. Duplicate, delete and copy settings from another display sit at the bottom.
- General → Position places it on the screen, on a unit frame, on a nameplate, or at your cursor. For a unit frame choose Blizzard, EllesmereUI, ElvUI, Shadowed Unit Frames or a frame by name, or press **Pick on screen** and point at it (`/rm pick` does the same; Enter picks, Escape cancels). On a nameplate it can sit on the plate, on its cast bar, or on the cast bar only while the unit casts.

### A display's look

The Display entry sets the look. Layout sets direction, spacing, size and the order of the four
elements, which you drag. Frame sets the border and background. Number picks how the distance reads
("20–25", "25", "~22", "25 yd" and more). Text holds the band's name and an optional **Caption**
naming the display, inside or outside its border. Dot picks a shape (dot, ring, square, diamond,
triangle, hexagon, star, a filling bar, or a spell icon) and, for drawn shapes, one of six styles from
plain to gem. Spell chips shows your class's spells, lit while each would reach: add one by ID, link
or name, drag to reorder, remove one, or go back to your class's defaults. Each class keeps its own
list, so your alts on the same profile see their own spells.

### Band sets

The **Band sets** page holds the bands every display colors by. Each band has a name, three colors and
an optional sound, and is decided by a distance, by one of your spells, by "past every spell" or by the
dead zone between melee and your ranged spell (a WoW Forever hunter's gap before Auto Shot). Every class ships a set with a band
at each range its abilities really have, such as a paladin's 10 yard Hammer of Justice or a warrior's
Charge. The picker at the top lists your own sets, then every class's shipped set and the general ones
(Melee / Ranged, Caster 40, Healer). A set's General tab picks which end of a range reading matches a
band and what an unknown range shows. A shipped set is read-only; **Use this preset…** makes your own copy. Beside the picker, **New band set…** starts
a set from a shipped one, one of yours or blank, **Duplicate band set** copies the one shown, **Copy bands
from…** swaps in another set's bands, and **Delete band set…** removes it. A set made from a shipped one marks
itself modified once you change it, and its Restore button (**Restore Paladin preset…** on a paladin's
set) puts it back after showing what changes. `/rm bands undo` takes back the last copy or restore.

### Unlocked displays

Displays start locked. `/rm unlock` shows every display, even one whose unit isn't there, with a
placeholder range and a handle on top: its name, a **?** that says how it moves, a gear for its
settings and an **X** that turns it off. Drag a free-on-screen display by its handle. One that follows
the cursor or rides a nameplate waits at a fixed spot while unlocked, and dragging moves that spot. One
on a unit frame stays with its frame, its handle name grayed. `/rm lock` locks them again, and
`/rm resetposition` moves every free-on-screen display back near the middle.

### Test mode, Sim mode and skins

Test mode (`/rm test`, or the box on General → Master controls) fills every display with a sample
range so you can place and style it without a target. Sim mode (`/rm sim`) walks a pretend target
through your bands so you see every color and hear your band sounds, ending on an unknown range (the gray `?`).
If a sound gets skipped, slow the walk down under General → Simulator. While either is on, displays carry an amber TEST or cyan SIM strip (on an unlocked
one, the handle name says so). Neither starts in combat, and combat ends both.

`/rm skin` opens the skin picker, which sets how Range Master's windows, settings pages and displays
look. While it's open your displays show sample ranges, and its eye button turns them off and on.
**Apply** keeps your choice; closing without it puts the old look back. General → Skin holds the same choice, plus your own font,
texture and outline, or hands the look to EllesmereUI. Left-click the minimap button
for the settings, or right-click it to turn the addon on or off, lock the displays, start Test or Sim
mode, or open the skin picker. `/rm disable` and `/rm enable` do the same from chat.

Displays and windows fade in and out. General → Window sets how long each way takes (0.2 seconds to
start, 0 for none), and unticking **Fade windows and displays** makes them appear and vanish at once.
**Tool window scale**, on the same tab, resizes the skin picker, the debug window and the Sim mode panel
without touching your displays.

Everything else is on the addon's page under Settings → AddOns, which `/rm` on its own (or `/rm config`) opens, and
`/rm help` (or `/rangemaster help`) lists every command.

## How the range reading works

- The game lets an addon ask whether a unit is within reach of one of your spells or items, not how
  far away it is. Range Master asks that question for a ladder of spells and items at known
  distances and turns the answers into a bracket such as "20 to 25 yards".
- One shared timer does the asking, ten times a second out of combat and twenty times in it, and
  only for units a display is watching. It stops when nothing needs it.
- Each display looks the bracket up in its band set and colors itself by the band it lands in. It
  only redraws when the band or the text changes, and a band sound plays when the band changes.
- A band can instead be defined by a spell: "Auto Shot reaches it" rather than "8 to 35 yards". Range
  Master then asks the game whether your own spell for that role (melee, ranged, a heal, or one of
  your class's range tiers, such as the 10 yards of a paladin's Hammer of Justice) would reach the
  unit, so the band follows your talents, gear and form. Its yards stay as a fallback for when the
  spell isn't learned yet or the game won't answer.
- When the game won't answer, for example because the unit is out of sight, the display shows a gray
  `?` rather than guessing. Unknown is never shown as out of range.

## FAQ

| Question | Answer |
|----------|--------|
| Do I need to install anything else? | No. Everything the addon needs comes inside it. |
| Does it show the exact distance? | No addon can. The game only answers "in range of this spell or not", so Range Master shows the narrowest bracket the answers allow. |
| Does it work on WoW Forever? | Yes, from the same download. Range Master uses each client's own spells and items to measure distance, and every WoW Forever class has its own band set. Profiles don't carry over between the two games, because each keeps its own saved settings. |
| Can I track my party or raid? | Not yet. Target, focus, pet, mouseover and nameplates work today. |
| Can I have a different band set for friends? | Yes. Each display has a Friendly band set, used whenever its unit is friendly. The Expert and Ka0s presets set it to your Healer set when you have one (make one from **Shipped presets · General → Healer** → **Use this preset…**); a preset never makes it for you. |
| My characters share a profile. Does each one keep its own band set? | Yes. Each character is given its own class's band set the first time it loads a profile, so a hunter and a paladin on one profile see the Hunter and Paladin sets. Devourer, Outlaw, and Balance and Restoration Druid have sets of their own, and a shipped set you have not edited follows your spec. To keep one set on every spec: Band sets → pick a set → **Use for this character**. A Band set or Friendly band set you pick for one display also belongs to the character you are on. |
| Why does a new profile list only one band set? | A new profile starts with its creator's class set. Each character that loads it adds its own, and any set you make joins the list. Every shipped set is still under **Shipped presets** in the picker. |
| Does it follow range talents such as Hawk Eye? | Yes, on bands defined by a spell. The shipped band sets use them, so a WoW Forever hunter with Hawk Eye sees Auto Shot's band reach past 35 yards without changing anything. A band you set to yards stays at its yards. |
| I changed my class's band set. Can I get the original back? | Yes, with its Restore button on the Band sets page (see Usage). It lists what changes first and can keep the sounds you added. |
| Can I show nameplates of friends too? | Yes. On a display set to all nameplates, tick **Friendly nameplates too** on Containers → General → Position. |
| My nameplate display doesn't fade with the plate, or draws over its cast bar | A nameplate display is pinned to the plate but drawn on its own, so it keeps its own size and opacity. To keep it off the cast bar, set **Attach to part** on Containers → General → Position to the cast bar, or to the cast bar only while the unit casts. |
| Can I change settings from chat? | Yes. `/rm list` shows every setting and `/rm set` changes one, for example `/rm set container.anchor.mode cursor`. Settings that start with `container.` mean the selected display: `/rm containers` lists them and `/rm select 2` picks one. |
| Why won't the settings open in combat? | The game protects its settings window during combat, so `/rm` prints a gray line instead of opening it. Try again once combat ends. |
| Will it slow my game down? | It does one small pass ten or twenty times a second, only while a display is watching a unit, and none at all when the addon is turned off. |

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| Nothing shows at all | On General → Master controls, check that **Enable Range Master** is ticked (`/rm enable` ticks it) and that **General visibility** isn't set to *Never*, or to a combat state you're not in. |
| One display never shows | Check its **Enable this container** box at the top of Containers → General, then Visibility on the same tab: it may be set to combat only, to one reaction, or to hide when it has no unit. |
| A display vanished after I clicked the X on its handle | The X turns the display off. Tick its **Enable this container** box on Containers → General to bring it back. Its settings were kept. |
| A display meant for a unit frame is missing | The frame it waits for isn't there: the unit-frame addon you picked (EllesmereUI, ElvUI or Shadowed Unit Frames) is turned off, its frame for that unit is disabled, or a custom frame name is misspelled. Fix the name on Containers → General → Position, or use **Pick on screen**. |
| I can't drag a display | Type `/rm unlock`. A display on a unit frame follows its frame and can't be dragged (its handle's name is grayed), and nothing drags during combat. |
| A display shows a gray `?` | The game isn't giving a range for that unit right now, usually because it is out of sight. It is not the same as out of range. |
| I only see sample ranges | Test mode is on. Type `/rm test off`, or untick **Test mode** under General → Master controls. |
| Test mode or Sim mode won't start | Neither can start during combat. Only one can be on at a time: type `/rm sim off` before turning Test mode on, and `/rm test off` before starting Sim mode. Sim mode also won't start in an instance or in a group, so try it solo in the open world. |
| Every control on the Band sets page is grayed out | You're looking at a shipped set, which is read-only. Press **Use this preset…** to make your own copy, or pick one of your sets from the picker. |
| My band sound doesn't play | Check **Play band sounds** on Containers → General, and that the band has a **Sound on enter** on Band sets → Bands. A display that covers every nameplate plays no sounds. |
| Something looks wrong and I want to report it | Follow [Reporting a bug](#reporting-a-bug) below. |

## Reporting a bug

- Type `/rm debug on` and reproduce the bug.
- Type `/rm diagnostics`.
- If the debug window isn't open, open it with `/rm debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

Bugs, ideas and planned work go in the GitHub issue tracker:
[https://github.com/tusharsaxena/RangeMaster/issues](https://github.com/tusharsaxena/RangeMaster/issues).
Please file reports there rather than in comments, so nothing gets lost.

## Version History

| Version | Date | Highlights |
|---------|------|------------|
| 2.3.0 | 2027-01-02 | - Fixed on Retail: some specs were shown in range at the wrong distance. Devourer now stops at 25 yards instead of 30, Survival at 40 instead of 50, and Holy Paladin reaches 40 instead of 30. Death Knights with Death's Reach and Augmentation with Arcane Reach are corrected too<br>- On Retail, Devourer, Outlaw, and Balance and Restoration Druid have band sets of their own. When you change spec, a shipped set you have not edited or chosen yourself changes with it. A set you picked with Use for this character before this version may change once; pick it again to keep it<br>- Added two sliders for each display's band sounds: how long a unit must stay in a band before its sound plays, and the shortest time between two sounds<br>- Added a Spacing slider for the gap between spell chips, and a Simulator tab under General that sets how fast Sim mode steps through your bands<br>- Added Tool window scale under General → Window. It resizes the skin picker, the debug window and the Sim mode panel, and leaves your displays alone |
| 2.2.0 | 2026-12-26 | - The first-run preset and skin pickers now open a few seconds after you log in and out of combat, instead of during the loading screen or the moment combat ends<br>- `/rm preset` is refused while Sim mode runs, and a first-run picker due during a sweep waits until it stops<br>- Fixed: closing the preset picker no longer turns Test mode off when you had it on<br>- The element order and spell chip lists draw faster, and icons are trimmed the same way as in the other Ka0s addons |
| 2.1.0 | 2026-12-17 | - Displays can now sit on ElvUI and Shadowed Unit Frames target, focus and pet frames<br>- Spell chips gained a spell list for each class: add a spell by ID, link or name, drag to reorder or remove one, up to 12. Alts on a shared profile keep their own lists, and Use class defaults goes back to the shipped spells<br>- Displays and the preset picker fade in and out. General gained a Window tab to turn the fade off or set how long it takes<br>- Test mode and the sweep light a spell chip only for a spell your character knows, as a live display does<br>- General's Defaults no longer brings back the first-run skin picker |
| 2.0.0 | 2026-12-13 | - First release, on Retail and WoW Forever: range displays for your target, focus, pet, mouseover and every enemy nameplate, showing the range as a number, a band name, a colored shape or a row of your own spells<br>- A band set for every class on both clients, with a band at each range the class's abilities reach<br>- A band set manager: make a set from any shipped one, copy bands between sets, restore a preset after seeing what changes, and give each character its own set inside a shared profile<br>- Displays sit anywhere on screen, on Blizzard or EllesmereUI unit frames, on nameplates (or their cast bar while the unit casts) or at the cursor<br>- Six presets offered on first run, with Undo, and a new profile starts on Simple |

## Credits

The addon's icons, such as the **?**, gear and **X** on each display's handle, the debug console's
buttons and the skin picker's preview and settings buttons, are drawn from
[Open Iconic](https://github.com/iconic/open-iconic) by Waybury (MIT). Only the icons the addon draws
are shipped, with their license text beside them.
