# Known limitations — Ka0s Range Master

What the addon does not do, or does only partly, and why. Spilled out of `docs/ARCHITECTURE.md`'s
`## Known Limitations` (documentation-§3: over ~60 lines), which keeps a summary and a link here.
A limitation that rests on an in-game check names its `docs/smoke-tests.md` row.

- One container field has no settings row: the icon indicator's spell (`elements.indicator.spellID`,
  nil = the first chip). It keeps its stored value and is copied by Duplicate and Copy settings from.
- The spell chips' list (`elements.spells.list`, RangeMaster#14) is kept per class and edited for the
  logged-in character's class only: a mage's list is set on a mage, a priest's on a priest. A class
  with no list shows its seeds for this client (`NS.CM.SpellChips`). A list holds at most 12 spells
  (`NS.CM.MAX_SPELL_CHIPS`), each asked every tick the container shows. The add box names a spell
  this client knows of; an ID typed on the CLI is stored as given, and a spell the character does not
  know reads as unknown (smoke CONT-19). Removing a class's last spell returns it to its seeds, as Use
  class defaults does: to show no chips, turn Show spell chips off.
- The ElvUI and Shadowed Unit Frames providers find a frame only once the addon has built it, and the
  frame anchor looks again on `ADDON_LOADED` and `PLAYER_ENTERING_WORLD` only. Shadowed Unit Frames
  builds a unit's frame when that unit is enabled, so a unit turned on in its options mid-session
  leaves its container hidden until the next `/reload` or loading screen (smoke ANCHOR-18). Neither
  addon is verified on WoW Forever.
- A band's own fields (its edge, label, three colors, sound and rule) and Add band / Remove band are the
  Band sets page's Bands editor only: a band is one of a list the player grows, which no schema path
  can name, so `/rm get|set` reaches a band set's name, match rule and unknown label and color, not
  its bands (design spec 5.6 records this).
- A Healer set the Expert or Ka0s preset made before R5-RM-04 (round 5: a preset now makes no set but
  the class's) stays under Your band sets, and so does the old seed's on a profile older than R4-RM-02.
  No migration removes it: such a set is byte for byte the set the player gets from Shipped presets
  · General → Healer → Use this preset…, a container's friendly field pointing at it is written the
  same by a preset and by a pick made before the band set per character, and nothing records which
  made it. The player deletes it on the Band sets page (Delete band set…; the containers on it fall back to
  their own set for friends).
- A set's `origin` on a profile stored before schema v4 is a guess by name: a set still named after one
  preset (case-blind, trimmed) gets that preset, and a renamed one, or a name two presets share, gets
  none and so has no origin line and no Restore. Copy bands from a preset gives it one.
- A set is never synced to its preset: when an addon update changes a preset, a set made from it reads
  `· modified` (the differences are the update's), and Restore takes the new preset. An origin whose
  preset this client lacks (a Retail class key on a profile opened on WoW Forever) is kept, but shows no
  origin line and no Restore there. A sound never counts as a difference, because no preset carries one.
- The Undo after Copy bands from or Restore preset is `/rm bands undo`, named in the chat line: neither
  the addon nor LibKa0s has a clickable chat link. It is one level, per profile and this session only,
  puts back only the set that was written, and is refused once that set is deleted.
- A shipped preset viewed on the Band sets page is read-only: it is never seeded into the profile and a
  first edit never makes a copy (the owner, 2026-11-25). While one is viewed, every `bandSet.*` write is
  refused; `/rm get bandSet.*` still reads the selected set of yours.
- The picker's group names (Your band sets, Shipped presets · Classes, Shipped presets · General) are
  disabled rows, not true headers: AceGUI's dropdown takes one item type for every row. Each is dressed
  after `SetList` (a larger font, flush left, nothing drawn behind it; R5-RM-01, R6-RM-01) and
  undressed on the pooled item's next release, so another addon's dropdown that reuses the item draws
  it stock.
- The preset picker (a window shaped as AuraMaster's: a dropdown, each pick previewed on the real
  screen in test mode, Apply / Not now) has no style switch and no Empty preset, which this addon's
  presets do not have; a disabled addon that is enabled later is not offered it on first run.
- Sim mode's sweep moves every container through one simulated distance; it does not simulate a
  unit's reaction, class or existence. Its one scenario walks the distance (every band, its sound and
  the chips lighting and dimming) and ends on an unknown range. Its sounds keep each container's own
  Sound delay and Sound interval, as live ones do: a band crossed quicker than the delay, or sooner after
  the last sound than the interval, is silent. At the defaults a step and the interval are both one
  second; a Simulation step delay (General > Simulator) longer than both leaves room for every sound. The
  other event-driven features have
  no step, each for a reason (preview-mode, *Kept current at every release*, Coverage):
  - **A target change** (the re-read and the band sound's state forgotten): the sweep has one
    distance for every container and no unit identity, so a step could only fake the read.
  - **A nameplate appearing or going**: per-plate instances are keyed by the client's own
    `nameplateN` tokens, and faking one would mean a frame the client does not own. Test mode's
    stand-in plate shows the look.
  - **A talent, rank or form change moving a spell band's reach**: the reach is the client's at the
    last rebuild, and the sweep already reads it, so a change made before a sweep shows in it.
  - **A spec change that moves the band set** (RangeMaster#25): the spec is the character's own, and a
    sweep writes nothing to saved data, so a step cannot change it. A real spec change while Test mode
    or a sweep runs is followed: the display redraws on the new spec's set, and its spells are read
    half a second later. A sweep started on a spec ends its range where that spec does.
  - **Entering combat**: the sweep is refused in combat and ended by it.
  - **A late unit frame re-anchoring**: it waits on another addon's frame. Test mode draws a
    container whose frame is missing at its screen point.
- A container on a nameplate is anchored to the plate (or, with Attach to part on Cast bar, to the
  plate's cast bar) but stays a child of `UIParent`: it does not take the plate's scale or fade, and
  it draws in its own strata, outside the plate. A nameplate composites as one unit (EllesmereUI's
  `EllesmereUINameplates_CastOverlay.lua` and `EUI_MythicTimer_KickPlates.lua` record it, live-verified
  there), so no strata or level on a `UIParent` frame can slip between a plate and that plate's own
  cast bar: with EllesmereUI's cast bar left on its plate, Frame strata Background has been seen to
  draw over it (the owner, 2026-11-20). With EllesmereUI's **Casts In Front of Nameplates** on, the
  cast bar leaves the plate for a `UIParent` frame at `HIGH`, and any Frame strata below High puts the
  container under it. Whether Frame level 1 at Background reaches under a plate drawn in the same
  strata is unconfirmed (smoke check ANCHOR-11 records it). Attach to part on Cast bar (or Cast bar
  while casting, else nameplate) moves the container off the bar instead.
- *Cast bar while casting* is decided on both clients by whether the plate's cast bar is shown: the bar's own `OnShow` / `OnHide` (hooked once per bar) place the container, and the cast events only nudge it. No cast read (`UnitCastingInfo` / `UnitChannelInfo`) is made. The unlocked preview nameplate draws no cast bar.
- Without LibKa0s-Widgets-1.0 the bar indicator draws as a flat strip in the band color, not a fill.
- The built-in out-of-range chime is a stock game sound by file id (567397, the raid warning), not a
  sound the addon ships: a client build that drops the file id silences it. It was heard on both
  clients (`docs/smoke-tests.md`, SOUND-1, PASS, the owner, 2026-11-24).
- On a load where LibKa0s is missing, the bus's degraded stub keeps no stand-down record, so a disable
  leaves bus subscriptions live there (the untracked-target stub, `core/Bus.lua`).
- A unit LibRangeCheck will not measure because the client does not draw it (`UnitIsVisible` false)
  reads *unknown*, not out of range: the engine never guesses a distance it was not given.
- Forever's interact rungs (duel 10 yd, follow 28 yd, race-adjusted) and both clients' seed spell IDs
  (`defaults/SpellSeeds.lua`) were confirmed in a client on 2026-11-24 (`docs/smoke-tests.md` RANGE-3
  and RANGE-5, PASS, the owner). They are that build's: a new client build can move a rung or retire
  an ID, which `docs/validate-seeds.md` re-checks per build and RANGE-3 / RANGE-5 re-confirm.
- A spell band trusts the anchor's own answer. Whether `C_Spell.IsSpellInRange` follows range talents,
  and whether `C_Spell.GetSpellInfo` reports the talented range, are undocumented by Blizzard on both
  clients and rest on the smoke record alone: WoW Forever's reported range measured talented (41 yd
  with Hawk Eye 3/3, RANGE-6), Auto Shot's in-range answer followed Hawk Eye (RANGE-7) and the Balance
  anchor's (5176) followed Astral Influence on Retail (RANGE-10), all PASS (the owner, 2026-11-24). A client build
  that reported the base range would show the base number in the Bands page read-out and Sim while
  the band still follows the spell (`docs/forever-quirks.md`, `docs/midnight-quirks.md`).
- A dead-zone (gap) band holds by rule only where the ranged anchor reports a minimum range (the
  WoW Forever hunter's 8 yd); on Retail no ranged anchor has one, so a gap band there falls to its
  yards. In combat on a unit the player cannot attack the interact check is refused, so the dead
  zone is confirmed by LibRangeCheck's bracket alone.
- Harmful anchors give no answer on a friendly unit, so a friendly container reads its yards unless
  its set has a friendly spell band. Melee reach is the client's own, so against a large boss or a
  player the melee band follows the spell, not 5 yd.
- `beyond` holds whenever no spell band's anchor says true and the farthest one says false past its
  reach (a nearer band with no answer, a class with no melee spell, does not stop it), even while the
  bracket is short of the beyond band's fallback edge, and it beats a yard band whose yards match too
  (the owner's rulings, 2026-11-19: a Forever caster's 30 yd spell out of range reads OOR at 30-40,
  and an Evoker's 25-30 yd friend is not NEAR). Two exceptions read *unknown* instead, never out of
  range on a guess: a bracket that still reaches into a gap band's yards (an unconfirmed dead zone),
  and a min-range anchor's false with no bracket at its min (Auto Shot, Throw or Charge may only be
  saying "too close").
- For a friendly unit in combat LibRangeCheck answers from spells only, and a Retail Priest, Paladin
  or Druid has none under 40 yd, so the Healer set reads FAR from 0 to 40 there (NEAR needs the
  out-of-combat checks); a class with no friendly spell (Warrior, Hunter, Death Knight, Demon Hunter;
  Forever Warrior, Hunter, Rogue) reads *unknown* on a friend in combat. LibRangeCheck's own
  restriction (the cross-validation review, 2026-11-19).
- A role's candidates are ordered at rebuild by the range the client reports; a buff that stretches a
  ranged spell for a few seconds (Spatial Paradox, Sniper Shot) is read through that spell's own
  in-range answer, but does not reorder the candidates until the next rebuild.
- A character's band set is assigned at its first load on a profile, by class and spec. A spec change
  moves it only while it is a shipped set nobody edited, renamed or chose (RangeMaster#25); an edited
  one stays, so a Demon Hunter who edited it picks Devourer with **Use for this character**, and that
  choice then stays too. A container with a **Band set** of its own keeps it through a spec change. Only
  Devourer, Outlaw, and Balance and Restoration Druid have sets of their own. A Devourer whose spec the client cannot read at load
  is assigned at the first event that can. Deleting a set with no replacement named moves every other
  character's assignment on it to the profile's first set, which may be another class's (their classes
  are not stored; the deleting character's own goes to its class set or a generic one): that
  character picks its own again with **Use for this character** (the assignment is never cleared, so
  a deleted class set is never re-created behind the player's back). A profile made before R4-RM-02
  keeps every set the older seed gave it (the owner: "New profiles only").
- **Use for this character** pressed in 2.2.0 or earlier on an unedited class set is not known as a
  choice: those versions did not record it (`db.char.bandSetHeld` is new with RangeMaster#25). Such a
  character, on a spec with a set of its own (a Devourer on Demon Hunter or Caster 40, say), is moved
  once to its spec's set, at the first login on the new version or at the next change to such a
  spec. Pressing the button again records the choice, and the set then stays; without that, it follows
  the spec like any set nobody chose. An edited or renamed set is not moved.
- A tier band (`tier10` ... `tier30`) asks a spell the class learns at some level or through a talent
  (Shadowstep, Felblade, Skull Bash, WoW Forever's Drain Life); until it is learned, and while it is
  unusable (WoW Forever's spell 20271 with no seal up, Charge in combat), the band reads its yards.
