# Range Master (Retail and Forever)

![WoW](https://img.shields.io/badge/WoW-Midnight_12.1.7_and_Forever_1.60.1-purple)
![CurseForge Version](https://img.shields.io/curseforge/v/1864883)
![License](https://img.shields.io/badge/License-MIT-orange)
![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)
![Tests](https://img.shields.io/badge/Tests-953%2F953_passing-green)

Range Master lets you build your own range displays. Each one is a
container that watches one unit: your target, your focus, your pet, whatever is under your mouse, or
every enemy nameplate on screen. You pick what it shows: the distance as a number, a word such as
"Melee" or "Out of range", a colored dot or shape, and a row of your own spells that light up when
each one would reach.

The distance is split into bands, and each band has its own colors and, if you want one, a sound, so
a glance tells you whether you can hit the thing in front of you. A band can follow one of your
spells instead of a fixed number of yards, so a range talent or gear that adds range moves it
with nothing to change. Every class starts with a band set built around its own abilities.
Band sets are shared, so one change to your caster bands updates every display that uses them.

A display can sit anywhere on screen, hang off a unit frame (Blizzard's, EllesmereUI's or any frame
you name), ride on a nameplate or its cast bar, or follow your cursor.

Supports Retail and WoW Forever.

## Screenshots

Screenshots arrive with the first release.

## Usage

A new profile starts on the Simple preset, so your target, focus, pet and mouseover each have a
colored dot from the first login. A small window called **Choose a preset** opens over them the
first time. Its dropdown holds six starting sets. Each one puts displays for your target, focus, pet and mouseover free on screen:

- Simple shows a colored dot.
- Intermediate (Range Text) shows the band's name.
- Intermediate (Range Numbers) shows the range number.
- Advanced shows the dot, the number and the band name together.
- Expert is Advanced plus spell chips, a display on your target's nameplate and one on every other plate, and a warning sound when your target goes out of range.
- Ka0s is the author's own setup: the number over the band name with no frame, and the number on your target's nameplate.

Pick one and it shows on your real screen with sample ranges. **Apply** keeps it, while **Not now**,
Escape or the close button put your own displays back (Simple, on a new profile). Applying another
preset over that untouched Simple doesn't ask first, since you'd lose nothing. The skin picker comes
up next. `/rm preset`
opens the window again and `/rm preset simple` applies one by name (`text`, `numbers`, `advanced`,
`expert` and `ka0s` work too). There's also a card for each on General → Presets. If you already have
displays, applying a preset asks first, and **Undo last preset** (or `/rm preset undo`) brings them
back.

To build a display yourself, type `/rm` to open the settings, go to the **Containers** page and press
**New container**, or type `/rm new focus` in chat. The list down the left side has two entries,
General and Display, each with its own tabs:

- General's General tab is where you name the display and pick its unit, its band set and a Friendly band set for when the unit is friendly. It also decides when the display shows (always, in combat or out of it, for enemies or for friends, hidden when the unit isn't there, and how faded it is out of combat) and whether it plays band sounds. Duplicate, delete and copy settings from another display sit at the bottom.
- General's Position tab places it: on the screen, on a unit frame, on a nameplate, or at your cursor. For a unit frame choose Blizzard, EllesmereUI or a frame by name, or press **Pick on screen** and point at the one you want (`/rm pick` does the same; Enter picks, Escape cancels). On a nameplate it can sit on the plate, on its cast bar, or on the cast bar only while the unit casts.
- Display decides how it looks. Layout sets the direction, spacing, size and the order of the four elements, which you drag. Frame sets the border and the background. Number picks how the distance reads ("20–25", "25", "~22", "25 yd" and more). Text holds the band's name and, under **Caption**, an optional caption naming the display, inside its border or outside it, on any side. Dot picks a shape (a dot, ring, square, diamond, triangle, hexagon or star, a bar that fills, or a spell icon) and, for the drawn shapes, one of six styles from plain to gem. Spell chips shows your class's spells, lit while each would reach.

The **Band sets** page holds the bands every display colors by. Each band has a name, three colors
and an optional sound, and is decided by a distance, by one of your spells, by "past every spell" or,
for a WoW Forever hunter, by the dead zone between melee and Auto Shot. Every class ships a set with a
band at each range its abilities really have: a paladin's 10 yard Hammer of Justice band, a warrior's
Charge band, a WoW Forever mage's Fire Blast, Frostbolt and Fireball bands.

The picker at the top lists your own sets first, then every class's shipped set and the general ones
(Melee / Ranged, Caster 40, Healer), so you can look at another class's bands without making
anything. A shipped set is read-only, and **Use this preset…** makes your own copy. Beside the
picker, **New…** starts a set from a shipped one, from one of yours or blank, **Duplicate** copies the one shown, **Copy bands from…** swaps in another set's bands, and
**Delete…** removes it. A set made from a shipped one marks itself modified once you change it, and
its Restore button (**Restore Paladin preset…** on a paladin's set) puts it back after showing what
changes. `/rm bands undo` takes back the last copy or restore.

Displays start locked. Type `/rm unlock` and every display shows, even one whose unit isn't there,
with a placeholder range and a handle on top: its name, a **?** that says how it moves, a gear that
opens its settings and an **X** that turns it off. Drag a display that sits free on screen by its
handle. One that follows the cursor or rides a nameplate waits at a fixed spot while unlocked, and
dragging it moves that spot. One on a unit frame stays with its frame, and its handle's name is
grayed. `/rm lock` locks them again, and `/rm resetposition` moves every free-on-screen display back
near the middle.

Test mode (`/rm test`, or the box on General → Master controls) fills every display with a
sample range so you can place and style it without a target. Sim mode (`/rm sim`) walks a
pretend target in and out of your bands so you can see every color and hear every sound, and ends on
a moment where the range is unknown, so you see the gray `?` too. While either is on, an unlocked
display's handle name ends in TEST or SIM, and a locked display carries an amber TEST strip or a cyan SIM strip.
Neither can start in combat, and combat ends both.

`/rm skin` opens the skin picker, which sets how Range Master's windows, settings pages and displays
look. While it's open your displays show sample ranges, and its eye button turns them off and on.
**Apply** keeps your choice, and closing the picker without it puts the old look back. Clicking the
minimap button opens the settings. Right-click it for a menu that turns the addon on or off, locks
the displays, starts Test or Sim mode and opens the skin picker. `/rm disable` turns Range Master off
and `/rm enable` turns it back on.

Everything else is on the addon's page under Settings → AddOns (`/rm` on its own opens it), and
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
| My characters share a profile. Does each one keep its own band set? | Yes. Each character is given its own class's band set the first time it loads a profile, so a hunter and a paladin on one profile see the Hunter and Paladin sets. It stays that character's until you change it: Band sets → pick a set → **Use for this character**. A Band set or Friendly band set you pick for one display also belongs to the character you are on. |
| Why does a new profile list only one band set? | A new profile starts with its creator's class set. Each character that loads it adds its own, and any set you make joins the list. Every shipped set is still under **Shipped presets** in the picker. |
| Does it follow range talents such as Hawk Eye? | Yes, on bands defined by a spell. The shipped band sets use them, so a WoW Forever hunter with Hawk Eye sees Auto Shot's band reach past 35 yards without changing anything. A band you set to yards stays at its yards. |
| I changed my class's band set. Can I get the original back? | Yes. Band sets → pick the set, then its Restore button under the picker (**Restore Paladin preset…** on a paladin's set). It lists what changes first, and can keep the sounds you added. `/rm bands undo` takes the restore back. |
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
| A display meant for a unit frame is missing | The frame it waits for isn't there: EllesmereUI is turned off, that EllesmereUI frame is disabled, or a custom frame name is misspelled. Fix the name on Containers → General → Position, or use **Pick on screen**. |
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

Bugs, ideas and planned work all go in the GitHub issue tracker:
[https://github.com/tusharsaxena/RangeMaster/issues](https://github.com/tusharsaxena/RangeMaster/issues).
Please file reports there rather than in comments, so nothing gets lost.

## Version History

| Version | Date | Highlights |
|---------|------|------------|
| 0.1.0 | Unreleased | - Range displays for your target, focus, pet, mouseover and every enemy nameplate, each showing a range bracket as a number, a band name, a colored shape and your own spells<br>- Shared band sets with their own colors and sounds, and a separate set for friendly units<br>- Bands that follow your own spells, so range talents, gear and forms move them<br>- Displays free on screen, on Blizzard or EllesmereUI unit frames or any frame you point at, on nameplates (every nameplate, or every one but your target's, on the plate or on its cast bar while the unit casts), or at the cursor<br>- Six presets (Simple, two Intermediates for range text or range numbers, Advanced, Expert and Ka0s, the author's own), offered on first run, with Undo<br>- Dot shapes in six styles (plain, matte, glossy, glowing, neon, gem)<br>- An optional caption naming each display, on any side, inside or outside its border, in its own font and color<br>- Visibility by combat, reaction and missing unit<br>- Test mode and Sim mode for placing and checking your displays<br>- A band set for every class on Retail and WoW Forever, with a band at each range its abilities have (a paladin's 10 yard band, a warrior's Charge band)<br>- A band set manager: every shipped band set listed read-only beside your own, new sets from any of them, Copy bands from, Restore preset with a list of what changes, and Undo<br>- Works on Retail and WoW Forever |

## Credits

The addon's icons, such as the **?**, gear and **X** on each display's handle, the debug console's
buttons and the skin picker's preview and settings buttons, are drawn from
[Open Iconic](https://github.com/iconic/open-iconic) by Waybury (MIT). Only the icons the addon draws
are shipped, with their license text beside them.
