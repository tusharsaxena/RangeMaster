# Data flow — Ka0s Range Master

The core mechanic as a pipeline. The README's `## How it works` is the player-facing view of the same
pipeline; the two must not contradict each other.

## The range pipeline (plan Tasks 2 to 5)

```
consumer ─► NS.Ticker.Watch(unit)     a count per unit token; the first live unit starts the ticker
game events (target, focus, pet, mouseover, nameplate added, UNIT_FACTION): a unit change
  ─► NS.Container.UnitChanged(unit)   its instances forget the band, set, colors and chip answers
  ─► NS.Ticker.Changed(unit)          re-read now, between ticks, and sent even when the triple did
                                      not move; restarts a stopped ticker
NAME_PLATE_UNIT_REMOVED
  ─► NS.Ticker.Removed(token)         "none" at once: the token still resolves while the event runs
the ticker (one C_Timer.NewTicker, 10 Hz idle / 20 Hz in combat, stopped while no watched unit exists)
  ─► each tick: NS.Range.BeginTick()  the per-tick memo goes stale
  ─► NS.Range.Get(unit), once per unit however many consumers watch it
        no unit                        → "none"
        pcall(LibRangeCheck:GetRange(unit, true, nil, 0)); raised or secret → "unknown"
                                       (maxCacheAge 0: the library's own 0.1 s cache, keyed by
                                       token when the GUID is a secret, is never read)
        no answer, on WoW Forever      → the Compat ladder walk (spell rungs only on a friendly
                                         unit in combat; a spell rung only while it is usable)
        still no answer                → "unknown"
        otherwise                      → "known", minYd, maxYd (maxYd nil: open-ended)
  ─► RANGE_UPDATED (unit, state, minYd, maxYd)   sent only when the triple moved (or on Changed)
  ─► else NS.Ticker.OnSteady(unit)    the renderer: an instance asks its spell chips and its band
                                      rules again and renders only when an answer or the band moved
                                      (an edge inside a bracket)
  ─► modules/Container.lua: the instances watching that unit, and no other (bucket container.render)
        NS.Range.InSpellRange per spell chip → inst:Render(state, minYd, maxYd, spellResults)
        the anchor's say, then NS.Visibility.Evaluate → shown, alpha, why (hidden: stop here)
        NS.BandSets.ForUnit (the friendly override) → NS.BandSets.Resolve(…, unit) → band index
          (a rule band asks NS.Range.RoleInRange / NS.Range.Near; the spell memo, one ask a tick)
        band or set changed → recolor the border, the fill and every element (else nothing)
        text changed        → SetText (else nothing); a cell's width moved → re-layout
        sounds on           → NS.Sounds.OnBand(inst, band, GetTime()) (also on each steady read;
                              never for the unlocked placeholder)
the combat edge, a General visibility or Master opacity write ─► NS.Container.RefreshVisibility
SPELLS_CHANGED ─► NS.BandSetChoice.EnsureAssigned()  at once: a first assignment that waited on the spec, or an unedited shipped set moved to
                                      the spec's own (RangeMaster#25); a write ─► NS.CM.RequestApply, the containers redraw on it
               ─► NS.Range.Rebuild()  0.5 s after the last one: the known-spell cache again, the ladder dropped (rebuilt on the next Forever walk),
                                      the anchors resolved again (ANCHORS_CHANGED ─► Container.Repaint, only when they moved)
the talent, spec, level, form and gear events ─► the same two; PLAYER_ENTERING_WORLD ─► EnsureAssigned alone;
the rank-cvar and pet events and LibRangeCheck's CHECKERS_CHANGED ─► the rebuild alone
```

Every container instance watches its unit through `NS.Ticker.Watch` when it is acquired and
`Unwatch`es it when it goes back to the pool, so the ticker runs exactly while a drawn container has
a live unit. A `nameplates` container watches through its per-plate instances, one per eligible plate
token, each watched from `NAME_PLATE_UNIT_ADDED` (`NS.Plates.Added`) until `_REMOVED` parks it.

## The preview modes (plan Task 7)

```
NS.SetTestMode / NS.SetSimMode (the one writer each) ─► MODE_CHANGED (mode, on, why)
  ─► modules/Sim.lua: Sim on ─► LibKa0s-Sim session "sweep" Start + Run; off ─► Stop(reason)
  ─► modules/Preview.lua: NS.Preview.Refresh ─► Kind(): "sim" (a session runs) / "test" / nil
        NS.Range.SetSource(the sweep's or the 20–25 placeholder, or nil)   a new tick
        NS.Container.SetPreview(kind)   stand-ins for nameplates containers, strips, every
                                        instance redrawn from the source, sound state forgotten
        NS.Ticker.Refresh()             the live ticker carries the fake range from here
sweep step (general.simStepDelay) ─► the distance ─► NS.Ticker.Refresh ─► RANGE_UPDATED ─► the render above
session ends (last step, stop, combat, stand-down) ─► OnStop ─► Refresh ─► NS.SetSimMode(false)
```

## Placement (plan Task 6)

```
CONTAINERS_CHANGED ─► NS.Container.Sync ─► inst:Apply ─► NS.Anchors.Apply(inst, c)
     screen     stored point on UIParent; unlocked: drag strip ─► drag stop ─► NS.CM.SetPosition
     frame      NS.FrameProviders.Resolve ─► found: SetPoint on it (held in combat → PLAYER_REGEN_ENABLED)
                                          └► missing: hidden, one debug line ─► ADDON_LOADED /
                                             PLAYER_ENTERING_WORLD ─► Retry
     nameplate  NS.Plates.Get(unit) ─► on the plate, or hidden; re-placed on the unit change and plates
     plates     (nameplates / nameplatesExceptTarget container) NS.Plates.SyncAll ─► one instance per
                hostile plate (all with includeFriendly; the target's skipped by nameplatesExceptTarget,
                every plate asked again on a retarget)
                both: nameplate.attachTo "castbar" ─► NS.FrameProviders.PlateCastBar ─► EllesmereUI's
                      cast bar, else the client's, else (or refused) the plate itself;
                      "castbarWhenCasting" the same while the plate's cast bar is shown, else the plate
cast bar OnShow / OnHide (hooked once per bar) ─► the "castbarWhenCasting" instances it pins placed again
UNIT_SPELLCAST_* ─► addon:OnPlateCast ─► NS.Plates.CastChanged (tracked plate tokens only) ─►
                    the same instances placed again (a nudge: the event can precede the bar)
     cursor     one shared OnUpdate while a cursor container is shown ─► GetCursorPosition / scale
NAME_PLATE_UNIT_ADDED ─► NS.Plates.Added ─► track (forbidden: nil) ─► instances built, own plates placed
                      └► next frame: the same again (a plate populated late)
NAME_PLATE_UNIT_REMOVED ─► NS.Plates.Removed ─► instances parked; own-plate container on that plate
                           frame hidden ─► next frame: placed again ─► NS.Ticker.Removed
```

## Container writes (plan Task 4)

```
NS.CM.Create / Delete / Duplicate / Rename / CopySettings / RestoreSnapshot, NS.Presets.Apply / Undo
  ─► the registry written at once
  ─► NS.CM.RequestApply()             one zero-delay C_Timer per frame, however many writes
  ─► next frame: FlushPending         in combat: held (one debug line) until PLAYER_REGEN_ENABLED
  ─► CONTAINERS_CHANGED               once; the renderer
  ─► NS.Container.Sync()              an instance for every enabled container (Acquire: the pooled
                                      frame, its settings applied, its unit watched), back to the
                                      pool for a deleted or disabled one
BANDSETS_CHANGED ─► NS.Container.Repaint()   every instance repaints from its last triple
the skin's OnLooksChanged ─► NS.CM.RequestApply()   the HUD face follows the skin, next frame,
                                                    held through combat like every apply
```

A stood-down addon arms no timer; the stand-up asks for one apply.

## Startup and the latch (plan Task 1)

```
login ─► OnInitialize: InitDB → RunMigrations → ApplySkinChoice → slash → launcher
      ─► OnEnable: SyncEnabledHold (the latch, from the stored `enabled`)
                   ─► if up: RegisterLifecycleEvents
                   ─► NS.CM.RequestApply (the first draw of the stored containers, next frame;
                      stood down, it is owed to the stand-up), whatever the skin did
                   ─► CreateOptionsPanel (eager category)
                   ─► queueFirstRunPickers (Stepper.WhenIdle: 5 s after PLAYER_ENTERING_WORLD, out of
                      combat) ─► MaybeShowPresetPicker, else MaybeShowSkinPicker
```

- **Settings.** Every write, from the panel or `/rm set`, goes through `NS.SetByPath`: validate,
  store, one `[Set]` debug line, the row's `onChange`. `enabled`'s onChange moves the latch.
- **The latch.** `core/LifecycleSetup.lua` holds two named holds, `disabled` (the stored switch) and
  `perf` (a capture's suspended arm). The first hold taken runs `StandDown` (both modes end, the skin
  picker goes down, the lifecycle events unregister, the range ticker and the pending spell rebuild
  are canceled, the visibility rules' combat flag is dropped, and every tracked bus subscription
  unregisters); the last released runs `StandUp`, which reads the combat flag again off
  `InCombatLockdown` (a leave edge inside a hold is never heard), re-registers from the settings as
  they are then and re-reads every watched unit.
- **The preview modes.** `NS.SetTestMode` and `NS.SetSimMode` are the one writer of each. A start is
  refused in combat and while stood down; a change sends `MODE_CHANGED (mode, on)` and refreshes an
  open panel. `PLAYER_REGEN_DISABLED` ends both (`addon:OnCombatChanged`, bracketed `combatEdge`).
- **Profiles.** A switch, copy or reset is traced once, the skin picker goes down unmarked, the new
  profile is migrated and backfilled, its skin applied, the latch re-read, and the panel refreshed.

## Components

The hub's components table (`docs/ARCHITECTURE.md`, Overview), one at a time: what each holds,
its seams and the edge cases it is built for.

### The range engine

`NS.Range.Get(unit)` answers `state, minYd, maxYd`: `"none"` (no such unit), `"unknown"` (it exists
and nothing could bound it: no answer, a raise, a secret) or `"known"` (`minYd` a number, `maxYd` a
number or nil for open-ended). It is memoized per tick and keyed by unit token, never by GUID (a GUID
can be secret on 12.x), so N containers on one unit cost one query per tick. On WoW Forever, when
LibRangeCheck answers nothing for a unit that exists, the Compat ladder is walked instead
(`NS.Compat.RangeLadder()`: items at the three reliable yards 20/30/35, the duel and follow interact
distances race-adjusted, known seed spells); in combat on a unit the player cannot attack it asks the
spell rungs only, because the client refuses item and interact checks there. `NS.Range.InSpellRange`
asks `C_Spell.IsSpellInRange` only for a spell the player knows. A spell answer, a chip's or a band
rule's (`NS.Range.RoleInRange`, the role's anchor through `NS.Compat.AnchorInRange`), is asked once
per spell per unit per tick: the spell memo, keyed by unit token then spell ID.

`NS.Ticker` holds the watch list (a count per unit token) and the one `C_Timer.NewTicker`: 10 Hz out of
combat, 20 Hz in combat (re-armed on the combat edge), stopped while no watched unit exists and
restarted by the event that brings one back. Each tick reads every watched unit once and sends
`RANGE_UPDATED` only for a unit whose triple changed; mouseover, which has no "cleared" event, is
re-read through `UnitExists` every tick. `NS.Ticker.Changed(unit)` is the unit-change read: a
different unit now sits behind the token, so the triple is sent even when it did not move. A read
whose triple did not move reaches the `NS.Ticker.OnSteady` listeners instead (the renderer re-asks
its spell chips there). The stand-down cancels the ticker and the debounced spell
rebuild; the stand-up re-reads and re-announces every watched unit. Pipeline: *The range pipeline*, above.

### Band sets

A band set is a named, ordered list of yard bands shared by every container that picks it
(`modules/BandSets.lua`, `NS.BandSets`). `Resolve(setId, state, minYd, maxYd, unit)` turns a range triple
into a band index: `"none"` answers nil, `"unknown"` answers `"unknown"` (the set's own label and
gray), `"known"` picks by the far bound (`matchBy = "max"`, a band holds `(from, to]`, an open-ended
bracket reads as infinitely far) or the near one (`"min"`, `[from, to)`). Every stored set is
normalized on each write and on load (sorted, contiguous from 0, last band open-ended, no zero-width
band, at least one band), so `Resolve` is total over [0, infinity). `ForUnit(container, unit)` picks
the container's `bandSetFriendly` when it is set, exists and `NS.Compat.IsFriend` says the unit is
friendly, else its `bandSet`, else the default. The default set is the first in `bandSetOrder`; the
first-run seed puts the creating character's class (and spec) default there, alone (`NS.BandSetPresets.DefaultFor`: the class's own preset on the running client, RangeMaster#20; its spec's own where there is one, RangeMaster#25; R4-RM-02). With a character scope, a container with no pick of its own reads the character's assigned set instead (`modules/BandSetChoice.lua`, R4-RM-01). Deleting a set moves
every container on it to the named replacement or the default (a friendly override on it falls away
unless a replacement was named), and the last set cannot be deleted. Names stay unique, case-blind:
`Create`, `Duplicate` (`"<name> copy"`) and `Rename` all go through `UniqueName` (`Caster 40 copy`,
`Caster 40 copy 2`), as containers do, so `/rm bands <name>` names one set. A set remembers the preset
it was made from (`origin`, RangeMaster#21): `Diff` compares it with a fresh copy of that preset (sounds
never counted), `RestorePreset` takes that copy's bands, match rule and unknown label and color, and
`CopyFrom` replaces a set's bands with another set's or a preset's; both keep the set's name, id and
containers and normalize before they announce. A band may carry a rule
(dynamic-bands plan): `spell(role)` holds on its anchor's true, `gap` when the ranged anchor says
false, the melee one does not say true and a shorter check confirms near (`NS.Range.Near`), and
`beyond` when no spell band's anchor said true and the farthest one said false past its reach (a
min-range anchor's false counts only once the bracket's near bound reaches its min), whatever its
fallback yards say, unless the bracket's near bound still lies inside a gap band's yards (an
unconfirmed dead zone). `Resolve` asks beyond first, so it wins over a yard band whose yards match
too; otherwise it walks the bands in order and takes the first that holds, a yard band or a spell
band with no answer holding by its yards; with none, the yards' band unless its own anchor
contradicts it, else `"unknown"`, never out of range. A role's anchor is a list of candidates
(a ranged or friendly list longest reported reach first, a melee list in seed order without a spell
reported past 8 yd; the first candidate that can vouch answers, an unusable one passing to the next), and a melee true is voided for every
class at a bracket near bound of 8 yd or more, while a min-range ranged anchor says true, or when the
melee spell (or its live override) reaches past 8 yd. The Hunter preset is two lists,
one per client, picked once at load (clients-§5): WoW Forever's has the 5-8 yd Auto Shot dead zone.

### Containers and presets

`NS.CM` (`modules/ContainerManager.lua`) is the container registry's one runtime writer: `Create(unit?,
opts?)` (a deep copy of the template on the default band set with no spell list, so its chips read the
logged-in class's seeds from `defaults/SpellSeeds.lua` through `SpellChips`, `opts` merged over it but never over the checked positional unit, a
screen container staggered by id), `Delete`,
`Duplicate` (after its source, `"<name> copy"`, a screen copy offset), `Rename`, `UniqueName`
(`Target`, `Target 2`, case-insensitive), `SetField` (one dotted field; `elements.order` only as an
arrangement of the four elements, `IsElementOrder`), `CopySettings` (never name, enabled, unit or anchor, nor the caption's own `label.text`),
`Clear`, and `Snapshot` / `RestoreSnapshot`, which carry both registries, ids included, the band-set
half through `NS.BandSets.Snapshot` / `RestoreSnapshot`. A restore never rewinds either id counter
(each keeps the higher of its own and the snapshot's), so an id is never reused. Every write calls `RequestApply`, which
arms one zero-delay `C_Timer`: a whole preset announces `CONTAINERS_CHANGED` once, on the next frame.
A flush under combat lockdown is held (one debug line) and runs on `PLAYER_REGEN_ENABLED`; a stood-down
addon arms no timer, and the stand-up asks for one apply. A profile switch, copy or reset (the
three AceDB callbacks, `adoptProfile` in `core/RangeMaster.lua`) replaces the registry whole, so it
asks for one apply too.

`NS.Presets.Apply(key)` (`simple`, `text`, `numbers`, `advanced`, `expert`, `ka0s`) snapshots, clears and creates through
`NS.CM`, and answers the snapshot; `Undo` restores it (one level). The Undo slot belongs to the
profile it was taken on: `adoptProfile` calls `ForgetUndo` on a switch, copy or reset. Every preset puts target, focus, pet and
mouseover free on screen at their homes (`Presets.HOME`), each named by its caption at Outside top,
shown for any unit, friend or foe (`visibility.reaction = "any"`, every preset container), on a faint frame (background
and band-colored border on, the border and the band tint at 10%, the plate containers too) and the
matte dot; a plate container sits on the cast bar while casting, else the plate, at offset 0
(`nameplate.attachTo = "castbarWhenCasting"`); only the elements differ. Simple: the dot. Intermediate
(Range Text, `text`): the band's text label. Intermediate (Range Numbers, `numbers`): the range
number. Advanced: dot + number + text. Expert: Advanced with spell chips, the player's own Healer set as the
friendly override on target, focus and mouseover (the set named Healer, else the first made from the healer preset; never created, R5-RM-04: with none, a friend reads the same set as a foe), sounds on target (its set's out-of-range band gets `NS.Presets.OOR_SOUND` through
`NS.BandSets.SetBandSound` when it has no sound), plus target on its own nameplate (diamond + number)
and every other nameplate, friendly ones too (`nameplatesExceptTarget` with `includeFriendly`, dot + the `max` number), both
shown whenever their unit is there. Ka0s (five containers, every one frameless: no border, no background): the four with the number
above the band name (`layout.direction = "column"`, `joinText` off) on this character's assigned band set (with none assigned, its class default by name, else created), the player's Healer set (as Expert's) on friendly target, focus and
mouseover, and the target's own plate with the number alone; no every-plate container and no sound. `Describe(key)` feeds the
preset cards on General › Presets. `PickerDue` / `MarkPickerSeen` are the one runtime reader and
writer of `profile.seeded`, the first-run preset picker's sentinel (`settings/Presets.lua` shows the
picker and marks it seen as it shows). The picker's picks preview through `BeginPreview` /
`EndPreview(keep)`: one snapshot of the player's set at the first pick (a later pick restores it
before it builds, so what one preview added to the band sets never outlives it), restored on Not now, combat,
the take-down and AceDB's shutdowns, or made the Undo slot when Apply keeps it. Its own take-down
(`NS.HidePresetPicker`: the stand-down, every profile event, the shutdowns) closes it quietly and
offers no skin picker; the player's close does, and a profile event asks for both prompts afresh, the skin picker still behind. A running sweep holds the picker: `/rm preset` is refused with one gray line, and a first-run showing (the idle job or a profile event) waits for the sweep's stop (`MODE_CHANGED` sim off) and shows the frame after it. The picker turns Test mode on as it opens and puts it back at its close as it found it, so a Test mode the player had on stays on. Opened over the skin picker, it takes that one down first, so the Test mode it finds is the player's and not the skin picker's preview.

### Rendering

`NS.Container` (`modules/Container.lua`) keeps one instance per enabled container, from a
LibKa0s-Pool-1.0 keyed pool (`core/PoolSetup.lua`) keyed by container id. `CONTAINERS_CHANGED` runs
`Sync`: `Acquire(id)` for every enabled container (the pooled frame, its settings applied, its unit
watched through `NS.Ticker.Watch`) and back to the pool for a deleted or disabled one; a release
parks the one object, drops its watch and forgets what it drew. `BANDSETS_CHANGED` repaints every
instance from its last triple, and the skin's `OnLooksChanged` asks for an apply
(`NS.CM.RequestApply`, the next frame and held through combat) so the HUD face follows the skin.
`RANGE_UPDATED` reaches the instances watching that unit and no other (bucket `container.render`);
each asks its spell chips' answers (`NS.Range.InSpellRange`) and renders. A unit change (a retarget,
a new focus, mouseover or pet, a plate token handed to a new plate, `UNIT_FACTION`) runs
`NS.Container.UnitChanged`, which makes the instances on that token forget what they drew, then
`NS.Ticker.Changed`, so the band set is resolved again for the new unit's reaction, the class color
is the new unit's and every chip is asked again, whatever the bracket did. On a read whose triple did
not move (`NS.Ticker.OnSteady`) an instance asks its chips and its band rules again and renders only
when an answer or the band moved, because a spell's range edge can fall inside one LibRangeCheck
bracket.

A render resolves the band (`NS.BandSets.ForUnit`, then `Resolve`) and recolors the border, the fill
and every element only when the band index or the set changed; an element sets its text only when
the string changed, and the layout runs on an apply or when a cell's width moved. An unknown range
draws the set's unknown label (`?`) in its gray, never a band; no unit hides a container that hides
with no unit. Colors read `band` (the band's frame, text or indicator color), `fixed` (the swatch, or
the skin's color while the row's `colorFromSkin` companion is on, `NS.Style.SkinColor`) or
`class` (the TRACKED unit's class color, the swatch's alpha kept, an unresolvable class falling
through to the swatch; options-ui-§17, because a range container describes its unit; the
color rows declare `classColorSource = "unit"`). The elements follow
`elements.order` along `layout.direction`, `spacing` apart, centered across, the block placed by
`layout.align` (left, center, right) against the caption and inside a fixed box; only an enabled element
is ever built, and one turned off is hidden. The caption (`label`, while enabled; no element of the
order) sits between the padding and the elements' block on its side (top, bottom, left or right),
`gap` px from it (no gap with no element shown), and the cells are offset by it: the block and the
caption are centered on each other, and the root grows to hold both (a fixed-size box keeps its size,
the caption inside it). Paint colors the caption with the frame and measures it again, so a width
that moved lays the container out again. The number writes the bracket in one
of six formats and `40+` for an open-ended one, never an invented far bound, or in format `band` the
drawn band's own span (a spell band's reported reach, beyond from the reach before it); with
`layout.joinText` (on by default) it writes the band's label on the same line, in the text element's
color, and the text element takes no cell. The indicator draws
this addon's shape art in the stored style (`media/textures/indicators/<shape>_<style>`, matte by
default; plain, matte, glossy and gem fill the box as the v0.1.0 art did, so a migrated `plain` dot
keeps its size, and glowing and neon draw a smaller core inside their halo), LibKa0s-Widgets' data bar (fuller the nearer
the band, empty when unknown) or a spell icon. The spell chips are an array pool per element, each
chip colored by its own answer and repainted only when that answer moves. Placement is
`NS.Anchors.Apply` (below). A `nameplates` container has no single instance: it owns one per eligible
plate, from a second keyed pool (`AcquirePlate`, `ReleasePlate`, `GetPlate`, `ForEachPlate`), each
watching its plate token; which plates get one is the plate registry's call. Frames stack by
`NS.Constants.LAYERS` (the HUD strata; fill, border and overlay offset over the root). Each instance
takes its own root level when built (`BASE + slot * STRIDE` over UIParent, the slot cycling 1..`SLOTS`),
so overlapping displays stack whole rather than band by band (frame-layering-§3), unless the
container sets its own Frame level (`anchor.level` 1..`SLOTS`, `FLOOR + (level - 1) * STRIDE`; 0 is
the slot). The root's strata is the container's Frame strata only when the row offers it
(`NS.ContainerValues.STRATA`), else HUD. The client resets a frame's level and its children's on a
strata write, so every apply lays the ladder again after it: the root, fill, border, overlay, each
element's frame (`ELEMENT` over the overlay) and the drag strip (`ApplyLevel`).

### Anchors

`NS.Anchors.Apply(inst, container)` (`modules/Anchors.lua`) picks the mode and hands the instance to
that mode's file, detaching the old one first; a mode may hide the instance while what it belongs on
is missing (`inst:SetAnchorHidden`), and the renderer tells the anchors each show and hide
(`ShownChanged`). The six modes:

- **screen** (`modules/Anchors_Screen.lua`): the stored point on `UIParent`. While `locked` is false
  each screen container wears LibKa0s-Widgets' drag strip (`RefreshLock`, from the Master controls'
  `locked` row); a drag ends in `NS.CM.SetPosition`, the registry's own writer, rounded to whole
  pixels, and cannot start in combat. `NS.ResetPositions` (`/rm resetposition`, the Reset position
  button) puts every screen container back at the new-container point (`NS.CM.ResetPosition`).
- **frame** (`modules/Anchors_Frame.lua`): on a unit frame from `NS.FrameProviders`
  (`modules/FrameProviders.lua`): `blizzard` (TargetFrame, FocusFrame, PetFrame), `ellesmere`
  (EllesmereUIUnitFrames_Target, _Focus, _Pet, read as globals, never `EllesmereUIDB`), `elvui`
  (ElvUF_Target, _Focus, _Pet), `suf` (SUFUnittarget, SUFUnitfocus, SUFUnitpet) or `custom` (a
  global frame name, typed or picked), at the container's own `anchor.frame` point (above the frame by
  default), never its screen point, so a drag or a new container's screen stagger never carries onto
  the unit frame. A missing frame hides the container at its screen point with
  one debug line, and is looked for again on `ADDON_LOADED` and `PLAYER_ENTERING_WORLD`. No anchor
  write onto a unit frame happens in combat: it is held and runs on `PLAYER_REGEN_ENABLED`
  (`FlushDeferred`). Mouseover has no frame from any provider, so a mouseover container with no custom
  frame follows the cursor instead.
- **nameplate** (`modules/Anchors_Nameplate.lua`): on the unit's own plate
  (`NS.Plates.Get(unit)`), at the container's `nameplate` point, re-placed on a unit change and on a
  plate coming or going; pet has no plate in practice, so it is hidden.
- **The part of the plate** (both nameplate modes): `nameplate.attachTo` `plate` (the default),
  `castbar`, or `castbarWhenCasting` (the cast bar while the plate's unit casts, else the plate). On a
  cast bar the same point and offsets pin the root to the plate's cast bar,
  `NS.FrameProviders.PlateCastBar(plate, token)`: EllesmereUINameplates' own plate for the token
  (`EllesmereNameplates_NS.plates[token]`, taken only while its `.nameplate` is this plate) and its
  `cast`, else the client's `UnitFrame.castBar` (or `CastBar`), every read under `pcall` and
  forbidden-checked. No cast bar, or one refusing the anchor, leaves it on the plate. `anchorPlate`
  stays the plate (the removal compare), `anchorPart` is what it is pinned to, and the part is asked
  again on every placing, so the one-frame re-check after `ADDED` moves it onto a cast bar EllesmereUI
  built after this addon heard the event. A hidden cast bar keeps its place, so nothing moves between
  casts. The unlocked preview nameplate does not draw a cast bar: it shows the plate's point.
  `castbarWhenCasting` follows the cast bar itself, never polled: "casting" is whether the plate's
  cast bar is shown, and the bar's own OnShow and OnHide (hooked once per bar) place the instances it
  pins again, after the nameplate addon has shown or hidden it. `UNIT_SPELLCAST_*` (start, stop,
  failed, interrupted, succeeded, the channel and empower pairs; each `ifValid`) →
  `addon:OnPlateCast` → `NS.Plates.CastChanged(token)` still re-places a tracked plate's instances,
  as a nudge only: the event can arrive before EllesmereUI shows or hides the bar (the owner,
  2026-11-20: deciding at the event left the container under the lifted bar mid-cast and on the
  bar's spot after it).
- **plates**: a `nameplates` container's per-plate instance, on its plate. `NS.Plates` tracks every
  plate token from `NAME_PLATE_UNIT_ADDED` / `_REMOVED`; a plate is hostile through
  `NS.Compat.CanAttack`, and a container with `nameplate.includeFriendly` takes every plate. A
  `nameplatesExceptTarget` container is the same but skips the target's plate (compared by frame
  with `NS.Compat.NamePlateForUnit("target")`), and a retarget asks every plate again. A plate
  is identified by its frame, never through `UnitIsUnit`: a removed token's plate is compared with
  the frame an own-plate container sits on, which is hidden at once, and looked for again a frame
  later. Every `ADDED` is re-checked one frame later (WoW Forever can announce a plate before it is
  populated). A forbidden plate never comes back from `NS.Compat`'s plate reads, so it is never
  touched.
- **cursor** (`modules/Anchors_Cursor.lua`): one shared driver frame, its `OnUpdate` armed only while
  a cursor container is shown, places each at `GetCursorPosition()` over `UIParent`'s effective
  scale plus the container's own `anchor.cursor` offset (below and right of the cursor by default,
  never the screen point) (bucket `cursor.follow`).
- **mockplate** (`modules/Anchors_Mockplate.lua`), unlocked out of combat only: an own-plate
  container and a `nameplates` container's stand-in sit at their screen point (and drag, as a screen
  container does) beside a stand-in nameplate, a child of the root hung off it by the inverse of
  the container's `nameplate` point and offsets, so the pair reads as the container will sit on a
  real plate. A write to those rows re-places it at once. The drag strip's extent reaches over the
  stand-in, and under it when it hangs below (`NS.Anchors.Screen.SetLift`), worked out from the
  stored points and the laid-out size alone.
  Locking or combat puts the container back on `nameplate` (or its per-plate instances).

`NS.FramePicker.Start(onPick)` (`modules/FramePicker.lua`) is the custom provider's pick on screen: an
overlay outlines the nearest named ancestor of the frame under the cursor; Enter picks it and Escape
cancels. The overlay takes no mouse, so a click would reach the frame under it; the pick reads the
keyboard only (frame-layering-§4 retired the full-screen click catcher). It is refused in combat and the combat edge cancels one in progress.
`/rm pick` and the Containers page's **Pick on screen** button call it through
`NS.PickFrameForSelected` (`settings/Containers.lua`): a pick sets the selected container to the
`frame` mode, the `custom` provider and the picked frame's name, through `NS.CM.SetField`.

### Behavior and modes

- **Visibility** (`modules/Visibility.lua`): `NS.Visibility.Evaluate(container, unit, state?)` answers
  `shown, alpha, why` (`why`: the rule that hid it, for the log and the report). The Master controls' General visibility (always, inCombat, outOfCombat, never) wraps
  the container's `visibility.combat` (any, in, out); with no unit `hideNoUnit` decides; with one,
  `visibility.reaction` (any, hostile, friendly) through `NS.Compat.CanAttack` / `IsFriend`, an
  unreadable reaction passing neither. The opacity is Master opacity times `oocAlpha` out of combat,
  times the layout's own. The renderer asks on every render (the anchor's say first), and again over
  every instance on the combat edge (`NS.Visibility.SetCombat`, then
  `NS.Container.RefreshVisibility`, from `OnCombatChanged`) and on a write of the General visibility
  or Master opacity rows; a unit or reaction change re-renders through the ticker. Master scale
  multiplies each container's scale on its next apply (`NS.CM.RequestApply`, held through combat).
- **Band sounds** (`modules/Sounds.lua`): the renderer reports each shown instance's band on every
  render and every steady read (`NS.Ticker.OnSteady`) to `NS.Sounds.OnBand(inst, band, now)`, except
  the unlocked placeholder (`inst.stand`), which is no real read and reports on neither path. State
  lives on the render instance (`inst.sound`): a band plays its LibSharedMedia sound once it has held
  the container's `sounds.delay` (0.2 s), not within its `sounds.interval` (1 s; 0 is no limit) of the
  last sound, never for the first band after the unit
  changed (`NS.Container.UnitChanged`, or the unit going away), and a flicker back into the band that
  had settled is quiet. `NS.Sounds.Reset` (a unit change, a faction change, a preview starting or
  ending) forgets the bands but keeps the last sound's time, so the interval is the container's and
  survives a retarget. A `nameplates` container never sounds: its per-plate instances keep no state,
  and its Test or Sim mode stand-in is turned down by `NS.Sounds.Wants`. The Expert preset's out-of-range key is built in (`NS.Sounds.BUILTIN`: the raid warning
  chime, file id 567397) and registered with LibSharedMedia at load.
- **Test mode** (`modules/Preview.lua`): `NS.Preview.Refresh` is the one caller of
  `NS.Range.SetSource` (a fake range every read answers, for any token) and
  `NS.Container.SetPreview`. Test mode's source is the `20–25` placeholder (every spell chip in range that the live engine would
  ask about, `NS.Range.ChipAsks`: the client names it and the character knows it; any other chip no
  answer, as live).
  While a preview runs every enabled container shows, whatever its visibility says: one whose frame
  or plate is missing at its screen point, and a `nameplates` container through a stand-in instance
  in the main pool that goes with the preview. Each wears LibKa0s-Widgets' TestStrip (amber `TEST`,
  cyan `SIM`), including an instance acquired while the preview runs (a container created or
  enabled, a plate added, a pooled frame coming back). A container instance's strip docks beyond its
  drag strip (`dock = "anchor"`, LibKa0s#120), which is built hidden for it if need be: while the
  drag strip is hidden the TestStrip takes its slot on the display's top edge, and near the screen's
  top both flip under the display together. The drag strip itself is placed and sized by the
  library (the place spec: an extent over the root and any outside caption or stand-in reach, no
  growth, no drop record), and every move calls its `Place()`. A per-plate instance wears no drag
  strip, so its TestStrip docks on its own top edge (`dock = "hud"`). Both docks answer a refused
  measurement (a root on a nameplate) as "no flip" (LibKa0s v1.106.0; ARCHITECTURE.md, *Taint
  Notes*). While a display's drag
  strip shows, its label ends in the TEST or SIM tag and the TestStrip is hidden: the tagged drag
  strip is that display's marker (preview-mode, *Where the strip sits*, v2.114.0;
  `NS.Anchors.Screen.Tagged`), and the TestStrip returns when the drag strip hides. When the preview
  ends, a display that fades out keeps the ended preview's strip until its fade-out's real Hide (the
  strip is a child of the root, so it fades with it), and a live show mid-fade takes it off at once
  (`inst.trail`, test/sim TS-1). A `nameplates` stand-in fades out with the others when the preview
  or the unlock ends, and is parked at its root's real Hide (an `OnHide` hooked once on the pooled
  root); a preview or unlock starting again mid-fade takes the same stand-in back and reverses its
  fade (TS-2). Disabling or deleting the container, and the stand-down, still park it at once. The ticker, the memo, `RANGE_UPDATED` and the render are the live
  ones.
- **Sim mode** (`modules/Sim.lua`): a LibKa0s-Sim-1.0 session on an empty seam (it simulates no
  client read), one scenario `sweep`: 0, 5, 7, 10, … 50, … 10, 7, 5, 0 yd, one step every
  `general.simStepDelay` seconds (1 by default), then the step that ends it. The 7 yd step (`Sim.EXTRA_YD`) draws a 5–8 band the 5 yd steps jump (the
  Forever Hunter's DEAD, the Warrior's CLOSE); it is fixed, so the sweep is the same on every run,
  client and character. The step before the end, *Range unknown*, makes the fake range answer
  `unknown` and every chip and band rule no answer, so each container draws its set's unknown label
  and color and every chip its no-answer look through the live renderer; the unknown band carries no
  sound, and the stop clears the flag with the distance. Band sounds are the live ones, on each container's
  own Sound delay and Sound interval, so a pace quicker than either skips some of them. The range is the bracket a yard either side (`50+` at the far end); a chip is in range while the
  distance is inside the spell's own range, and a chip `NS.Range.ChipAsks` says no to (unnamed, or not
  known) has no answer at any distance. The step panel shows for the whole session and is pinned
  while it runs by its descriptor: no window strip marks this addon's session, so `panel.close =
  "session"` (LibKa0s-Sim-1.0 minor 8) draws no close mark and keeps it off `UISpecialFrames` while a
  session runs. The idle panel (`/rm sim panel`) has its close mark and closes on Escape as well as
  through its toggle or the stop's hide; the library pins it again at the next start. Sim mode on
  starts and runs the session; the session ending (its last step, `/rm sim stop`, the panel, combat,
  a stand-down, Sim mode off) turns the mode off and the live range back on; a typed `/rm sim start
  sweep` turns the mode on. The two modes are never on together: Test mode is refused while a sweep
  runs, and a sweep is refused while Test mode is on, on every start route (the box, the launcher,
  `/rm sim [on]`, `/rm sim start sweep`, the panel's Start), through one `NS.Sim.Refusal()` that
  `startRefusal("sim")` asks and the descriptor hands the library as its `refusal`. The Master
  controls **Sim mode** box and the launcher's entry read `NS.SimShown()`, ticked while a sweep runs
  or the sim window shows (an idle `/rm sim panel` included; options-ui-§15), and the descriptor's
  `panel.onShown` (LibKa0s-Sim-1.0 minor 7) redraws an open settings panel on every show and hide.
  Their toggle stops a running sweep, hides an idle window, or starts the sweep when nothing shows. The library's lines go to the debug console; a typed `/rm sim <verb>` answers in chat.
- **Both modes** keep one writer each (`NS.SetTestMode`, `NS.SetSimMode`, `core/RangeMaster.lua`; the
  plan's `NS.Preview.SetTestMode` and `NS.Sim.SetSimMode` call them), are refused in combat and while
  stood down, and end on `PLAYER_REGEN_DISABLED` and at the stand-down (the sweep stops with reason
  `combat` or `standDown`). Nothing either draws is stored.
- **Lock**: the Master controls' Lock frame row, `/rm lock` / `/rm unlock` and the launcher's Locked
  entry show LibKa0s-Widgets' drag strip on every screen container while unlocked (Anchors, above),
  and, out of combat, every container shows as in a preview (`NS.Container.RefreshLock`): no
  visibility rule asked, a missing frame or plate at its screen point, a `nameplates` stand-in, and a
  container whose unit is absent drawing `NS.Preview.PLACEHOLDER` with its state kept "none" and no
  band sound. Every container instance but a per-plate one wears the drag strip then
  (`NS.Anchors.Screen.Track`), and a cursor or own-plate container is placed on the screen anchor at
  its stored point (`NS.Anchors.Refresh`, modules/Anchors.lua's mode choice), so it holds still and
  drags; a unit-frame one stays on its frame and does not drag. The combat edge ends it and the leave
  edge brings it back.
