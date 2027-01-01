# Architecture — Ka0s Range Master

The engineer's hub for this addon. Each mandated section summarizes and links out; the detail lives
in the topic docs registered under [Documentation map](#documentation-map) (documentation-§3).

## Overview

Ka0s Range Master draws player-built range **containers**: one unit each (`target`, `focus`, `pet`,
`mouseover`, every enemy nameplate, or every enemy nameplate but the target's), showing a range bracket as a number, a band label, an
indicator and a row of spell chips, with an optional caption naming it, colored by a shared **band set**. The design and the plan of
record are `docs/superpowers/specs/2026-11-18-rangemaster-design.md` and
`docs/superpowers/plans/2026-11-18-rangemaster-v0.1.0.md`.

**State of the tree: 2.3.0, released 2027-01-02, grown from the v0.1.0 plan's Tasks 1 to 8.** The born-compliant shell every Ka0s
addon shares (the Ace3 addon object, AceDB with its migration runner, the LibKa0s setup files, the
slash surface, the launcher, the stand-down latch and the diagnostics report), and on it the range
engine, the band sets, the container registry and its presets, the renderer, the four anchor modes,
the visibility and sound rules, Test mode and Sim mode, and the settings pages (General with its
Simulator, Window, Presets and Skin tabs, Containers, Band sets, Profiles). On top of it the spell-driven dynamic bands
(`docs/superpowers/plans/2026-11-19-dynamic-bands.md`): a band may carry a spell rule decided each
tick by the class's anchor spells, with its yards as the fallback, and schema v2 converts every
stored set. The owner ran the v0.1.0 in-game checks on both clients on 2026-11-24; what each later
change still owes a client is the *Pending sign-off* table in `docs/smoke-tests.md`. 2.1.0
added, since the 2.0.0 tag: the ElvUI and Shadowed Unit Frames frame providers (RangeMaster#10), a spell chip
list per class (RangeMaster#14) and the window and display fade (General > Window, LibKa0s#98). 2.2.0 is a
fix and performance release: the first-run pickers wait for an idle moment, the drag lists moved to the
pooled ReorderPool, and the preset picker is refused while Sim mode runs and leaves Test mode as it found it.

**The design is dictated by one client fact.** The game answers "is this unit within reach of
spell or item X", never "how far". The range engine asks LibRangeCheck-3.0 (vendored,
`libs/LibRangeCheck-3.0/`) for the narrowest bracket those answers allow, behind `pcall` and an
`issecretvalue` check (`NS.Compat.IsSecret`), and one shared ticker publishes `RANGE_UPDATED` on
change. A secret or failed answer reads as *unknown*, never as out of range.

### The components

| Component | Files | What it does |
|---|---|---|
| Range engine | `modules/Range.lua` (`NS.Range`), `modules/Ticker.lua` (`NS.Ticker`), `core/Compat.lua` | A guarded, memoized bracket per unit token per tick; the per-class anchor spells resolved at rebuild and asked once per spell per unit per tick (shared with the chips); one adaptive ticker that sends `RANGE_UPDATED` on change |
| Band set picks | `modules/BandSetChoice.lua` (`NS.BandSetChoice`) | Each character's assigned band set per profile and its own Band set and Friendly band set per container, in `db.char`; with no pick, the character's assignment (written at its first load on the profile, R4-RM-01; an untouched shipped one follows the spec, RangeMaster#25), and only while none is written the old chain: its class default set (by `origin`), then the container's profile field unless it is another class's set, then the first set that is no other class's |
| Band sets | `modules/BandSets.lua` (`NS.BandSets`), `defaults/BandSetPresets.lua` | Named, shared, normalized bands of yards, each of which may carry a spell, dead-zone or beyond rule (its yards then the fallback); `Resolve` turns a bracket into a band, `ForUnit` picks the friendly override; a set remembers the preset it came from (`origin`), so `Diff`, `RestorePreset` and `CopyFrom` can compare with it, restore it or copy from it |
| Containers and presets | `modules/ContainerManager.lua` (`NS.CM`), `modules/Presets.lua` (`NS.Presets`) | The container registry's one writer and its coalesced, combat-held apply; Simple, Intermediate (Range Text), Intermediate (Range Numbers), Advanced, Expert and Ka0s, with a one-level Undo; the starter seed, Simple written once into a brand-new profile at the end of the load pass (`core/Database.lua`'s `SeedStarters` decides, `NS.Presets.Seed` writes through `NS.CM.Create` as an Apply does), with the untouched-seed fingerprint `profile.seedPrint` that lets the first-run picker's Apply replace it without a confirm (spec `docs/superpowers/specs/2026-12-10-seed-simple-design.md`) |
| Rendering | `modules/Container.lua` (`NS.Container`), `modules/Trace.lua` (`NS.Trace`, its debug lines), `modules/Style.lua`, `modules/Elements_*.lua` | One pooled instance per enabled container (one per plate for `nameplates` and `nameplatesExceptTarget`), repainted only on a band or text change |
| Anchors | `modules/Anchors.lua` (`NS.Anchors`), `modules/Anchors_*.lua`, `modules/FrameProviders.lua`, `modules/FramePicker.lua` | Free on screen, on a unit frame, on a nameplate (own plate or every plate), at the cursor |
| Behavior and modes | `modules/Visibility.lua`, `modules/Sounds.lua`, `modules/Preview.lua`, `modules/Sim.lua` | The visibility rules, the debounced band sounds, Test mode's placeholder and Sim mode's distance sweep |
| Settings | `settings/*.lua` | The schema runtime, the slash descriptor and the pages (below, and `docs/settings-panel.md`) |

How each one works, its seams and its edge cases: `docs/data-flow.md`, *Components*.

### Libraries

Everything is vendored under `libs/`: LibStub and CallbackHandler, the Ace3 stack, LibSharedMedia,
LibDataBroker and LibDBIcon (the launcher), LibKa0s v1.152.0 (whole, its icons and sounds pruned to
`CLAUDE.md`'s declarations, its Forever data files left out: `LibKa0s forever: no.`) and LibRangeCheck-3.0 MINOR 39 (commit and source in root
`DEPENDENCIES.md`). Which LibKa0s modules are wired, one setup file each: `docs/module-map.md`.

Every game icon the addon draws (the HUD's spell chips, the dot's Spell icon shape and the Spell
list's rows) is cropped 0.08 a side through Core's `SetIcon`, bound as `NS.SetIcon` in
`core/CoreSetup.lua` (skinning-§11, the owner's R10 of 2026-12-21); the shape glyphs and the flat bar
go through the same call and draw whole. There is no player icon zoom setting, so nothing reads
`IconFloor`. `tests/test_icon_rule.lua` guards against a hand-written crop.

## Module Map

Every non-vendored file, its responsibility and the TOC load order: `docs/module-map.md`. In short:
`locales/enUS.lua` first; `core/` holds the namespace, the compat seam, the LibKa0s setup files,
the stand-down latch, the database and the AceAddon entry (`core/RangeMaster.lua`); `defaults/`
the AceDB defaults, the templates and the data tables; `modules/` the band sets, the range engine
and its ticker, the container registry and presets, the renderer with its style and element files,
and the diagnostics sections; `settings/` the schema runtime, the slash
descriptor, the options descriptor and the pages (General with its Simulator, Window, Presets and Skin tabs, Containers with
its rail entries General and Display, Band sets, Profiles).

### Per-client features

All features serve both clients. The client is asked only through `core/Compat.lua`'s routing of
`LibKa0s-Compat-1.0` (clients-§3); no file reads a `WOW_PROJECT_*` global or decides the client from
an interface number (`tests/test_compat.lua` pins that). What differs per client is data, picked by
`NS.Compat.ClientKey()` at call time (clients-§5): the range ladder (`core/Compat.lua`, Forever only:
items and interact distances; spells on both) and the spell seeds (`defaults/SpellSeeds.lua`, keyed
`[client][classFile]`, with a spec's own list where its spells end elsewhere, Retail only; Forever has no
Death Knight, Monk, Demon Hunter or Evoker), and the spec band sets (`defaults/BandSetPresets.lua`,
Retail only, RangeMaster#25). Forever's
`PLAYER_FOCUS_CHANGED` is registered only where `NS.Compat.IsEventValid` says the client knows it.

**How the seed lists are maintained (clients-§10).** Both per-client lists in
`defaults/SpellSeeds.lua` are hand-kept, a short list per class of long-stable spell IDs (rank 1 on
Forever), and **re-validated** against each client's own DB2 on wago.tools by `tools/seeds/seeds.py`,
the contract `docs/validate-seeds.md` (`/dev-copilot:wow-validate-seeds RangeMaster retail|forever`). A
run pins one `wow` or `wowf` build and checks every shipped id's name, class, rank (Forever) and
range (SpellMisc `RangeIndex` into SpellRange) against what the code asks of its list: a ladder rung
has no min range, a melee anchor reaches no farther than `MELEE_REACH_YD`, a role's longest reach
meets its preset band's far edge, a `tier<N>` anchor reaches N yd (the class presets' tier bands,
RangeMaster#20), the Forever hunter's anchors fit the dead zone. Rulings are data
(`tools/seeds/<flavor>_rulings.json`), and each run is a frozen bundle under `docs/seed-research/`;
the first, 2026-11-25 (wow 12.1.5.70961, wowf 1.60.1.71091), took Throw and Heroic Throw out of the
ladders, where neither could ever be a rung. The newest, 2026-12-30 (wow 12.1.7.71586, wowf
1.60.1.71619), changed no id. `docs/smoke-tests.md` RANGE-5 still checks every seed resolves in a
client. A stale ID cannot report a wrong range: the range engine trusts a spell only while it is
known and usable, so an ID the client does not know is skipped.

## Settings Schema

One schema row per setting, `NS.Schema`, driving the panel, the slash CLI and the resets through one
write seam, `NS.SetByPath` (architecture-§5), on `LibKa0s-Schema-1.0` (`settings/Schema.lua`). The
rows are General's composed Master controls, its Simulator row, the library's Window rows and the
Skin tab's skip-render rows (`settings/General.lua`), the Containers page's `container.<field>` rows
(`settings/Containers*.lua`) and the Band sets page's `bandSet.<field>` rows
(`settings/BandSets.lua`). The full shape, every default and the migration path: `docs/schema.md`.

The selection-relative paths (`container.<field>`, `bandSet.<field>`) and their write route, the two
structural registries with every runtime writer, the member shapes and the named non-setting state
(`global.minimap`, `global.skinNotice`, the session-only state) are in `docs/schema.md`, *The write
routes and named state*.

## Message Bus

Five messages, declared once in `core/Bus.lua` through `LibKa0s-Bus-1.0`'s strict `Catalog`; every
receiver registers on its own `NS.NewBusTarget()` (architecture-§4), and the targets are tracked so a
stand-down takes every subscription down and a stand-up replays it.

| Constant | Wire name | Sender | Payload | Consumers |
|---|---|---|---|---|
| `RANGE_UPDATED` | `Ka0s_RangeMaster_RangeUpdated` | `modules/Ticker.lua` | `unit, state, minYd, maxYd` | `modules/Container.lua`: the instances watching that unit |
| `CONTAINERS_CHANGED` | `Ka0s_RangeMaster_ContainersChanged` | `modules/ContainerManager.lua` (`FlushPending`, coalesced to the next frame, held in combat) | none | the renderer (`NS.Container.Sync`) |
| `BANDSETS_CHANGED` | `Ka0s_RangeMaster_BandSetsChanged` | `modules/BandSets.lua` (every writer: `Create`, `Delete`, `Duplicate`, `Rename`, `SetField`, `SetBand`, `AddBand`, `RemoveBand`, `SetBandSound`, `SetBandRule`, `RestorePreset`, `CopyFrom`, `ReplaceWithPreset`, `RestoreSnapshot`; never the load pass) | none | the renderer (`Repaint`) and `settings/BandSets.lua` (a redraw of the pages, coalesced to the next frame) |
| `ANCHORS_CHANGED` | `Ka0s_RangeMaster_AnchorsChanged` | `modules/Range.lua` (the debounced rebuild, only when a band rule's resolved anchor spell, its reported range, or the anchor a druid's form puts in use moved) | none | the renderer (`Repaint`); the Band sets page (`settings/BandSets.lua`, a redraw for the spell bands' read-out) |
| `MODE_CHANGED` | `Ka0s_RangeMaster_ModeChanged` | `core/RangeMaster.lua` (`NS.SetTestMode`, `NS.SetSimMode`) | `mode` (`"test"` or `"sim"`), `on`, `why` | `modules/Preview.lua` (what the displays draw), `modules/Sim.lua` (starts or stops the sweep) and `settings/Presets.lua` (the preset picker repaints its Test mode buttons while shown, and a first-run showing held by a running sweep waits here for the sweep's stop) |

Ten or fewer messages, so `docs/message-bus.md` is not required; this table is the register.

## Slash Commands

`/rm` and `/rangemaster`, dispatched by `LibKa0s-Slash-1.0` over `NS.COMMANDS` (`settings/Slash.lua`):
`help`, `config`, `skin`, `enable`, `disable`, `list`, `get`, `set`, `reset`, `resetall`, `profile`,
`lock`, `unlock`, `resetposition`, `containers`, `select`, `new`, `delete`, `pick`, `bands`,
`preset`, `test`, `sim`, `debug`, `diagnostics`, `perf`, `version`. A bare
`/rm` opens the settings panel. While the addon is disabled the reserved verbs, the schema CLI,
`diagnostics` and `profile` keep answering, and the feature verbs refuse on the collection's one line.
Under a performance capture's `perf` hold alone a feature verb answers `Not available during a
performance capture.` instead: the dispatcher picks the line by hold (its `isPerfHeld` descriptor field).
Each verb, its arguments and its refusals: `docs/slash-dispatch.md`.

## Event Subscriptions

`core/RangeMaster.lua` registers its events from one list (`NS.__lifecycleEvents`), each through
`NS.SafeRegisterEvent` (events-frames-taint-§1), only while the addon stands up:

| Event | Handler | Why |
|---|---|---|
| `PLAYER_ENTERING_WORLD` | `addon:OnEnterWorld` | a traced world-entry edge; `NS.BandSetChoice.EnsureAssigned()` (as `SPELLS_CHANGED`, below); `NS.Anchors.Frame.Retry` (EllesmereUI spawns its unit frames at `PLAYER_LOGIN`; ElvUI and Shadowed Unit Frames build theirs at their own load) |
| `PLAYER_REGEN_DISABLED` | `addon:OnCombatChanged` | combat ends Test mode, Sim mode, a frame pick and a preset picker's preview (`NS.PresetPickerCombat`), the range ticker goes to 20 Hz, and every container's visibility is asked again (bracketed `combatEdge`) |
| `PLAYER_REGEN_ENABLED` | `addon:OnCombatChanged` | the leave edge; the ticker back to 10 Hz, every container's visibility asked again, and a container apply combat held runs (`NS.CM.FlushPending("regen")`), then every anchor write onto a unit frame combat held (`NS.Anchors.FlushDeferred`) |
| `PLAYER_TARGET_CHANGED` | `addon:OnUnitChanged` | a unit change on `"target"`: `NS.Container.UnitChanged`, then `NS.Anchors.UnitChanged` (an own-plate container moves to the new unit's plate, and every plate's eligibility for the plate containers is asked again, since a retarget moves the plate a `nameplatesExceptTarget` container skips), then `NS.Ticker.Changed` |
| `PLAYER_FOCUS_CHANGED` | `addon:OnUnitChanged` | the same on `"focus"`; registered only where `NS.Compat.IsEventValid` knows it (`ifValid`) |
| `UPDATE_MOUSEOVER_UNIT` | `addon:OnUnitChanged` | the same on `"mouseover"` |
| `UNIT_PET` | `addon:OnPetChanged` | the same on `"pet"`, for the player's own pet only, and `NS.Range.Rebuild()` |
| `NAME_PLATE_UNIT_ADDED` | `addon:OnNamePlateChanged` | `NS.Plates.Added(token)` (the plate tracked, its instances built, a re-check a frame later), then the same unit change on the plate's token |
| `UNIT_FACTION` | `addon:OnUnitFaction` | the same on the unit named, a reaction change (the band set follows `bandSetFriendly`, and `NS.Anchors.UnitChanged` moves a plate into or out of a hostile-only `nameplates` container); `ifValid` |
| `UNIT_SPELLCAST_START`, `_STOP`, `_FAILED`, `_INTERRUPTED`, `_SUCCEEDED`, `_CHANNEL_START`, `_CHANNEL_STOP`, `_EMPOWER_START`, `_EMPOWER_STOP` | `addon:OnPlateCast` | `NS.Plates.CastChanged(unit)`: for a tracked plate token only (anything else returns after one table read), every container on that plate set to *Cast bar while casting, else nameplate* is placed again from whether its cast bar is shown (the bar's own OnShow/OnHide hooks settle it when the event arrives first), per-plate and own-plate, in combat too (no secure frame). Event-driven, never polled; each `ifValid` (the empower pair is Retail's) |
| `NAME_PLATE_UNIT_REMOVED` | `addon:OnNamePlateChanged` | `NS.Plates.Removed(token)` (its instances parked, an own-plate container on that plate frame hidden), then `NS.Ticker.Removed(token)`: `"none"` is sent outright, because the client still resolves the token while this event dispatches and a re-read would see the plate as live |
| `SPELLS_CHANGED` | `addon:OnSpellsChanged` | `NS.BandSetChoice.EnsureAssigned()`, at once: a band set assignment that waited on the spec is written, and an unedited shipped set nobody chose moves to the spec's own (RangeMaster#25), after which `NS.CM.RequestApply` redraws the containers. Then `NS.Range.Rebuild()`, debounced 0.5 s: the known-spell cache is taken again, the ladder dropped (rebuilt on the next Forever walk; Retail builds none), and the band rules' anchors resolved again (`ANCHORS_CHANGED` when they moved) |
| `CHARACTER_POINTS_CHANGED`, `PLAYER_TALENT_UPDATE`, `TRAIT_CONFIG_UPDATED`, `ACTIVE_TALENT_GROUP_CHANGED`, `PLAYER_SPECIALIZATION_CHANGED`, `LEARNED_SPELL_IN_SKILL_LINE`, `PLAYER_LEVEL_UP`, `UPDATE_SHAPESHIFT_FORM`, `PLAYER_EQUIPMENT_CHANGED` | `addon:OnSpellsChanged` | the same two: a spec can move the band set, and a talent, a spec, a new rank or level, a form or gear can move an anchor or its range; each `ifValid`, and `CHARACTER_POINTS_CHANGED` is never filtered on its count |
| `CVAR_UPDATE` | `addon:OnCVarUpdate` | the rebuild alone, for `ShowAllSpellRanks` only (it changes what a spell name resolves to); `ifValid` |
| `ADDON_LOADED` | `addon:OnAddonLoaded` | `NS.Anchors.Frame.Retry`: a unit frame a container waits for may exist now |

LibRangeCheck-3.0's `CHECKERS_CHANGED` callback (`addon:OnCheckersChanged`, the rebuild alone) is
subscribed with the events and dropped with them (`addon:SubscribeRangeLibrary`, under `pcall`, only
where the library offers its CallbackHandler surface).

The ticker itself is a `C_Timer.NewTicker`, not an event; the stand-down cancels it with the pending
rebuild, which stays owed: a `Rebuild` asked while stood down arms nothing, and the stand-up runs an
owed rebuild at once (`NS.Range.RunOwedRebuild`). The skin picker holds one `PLAYER_REGEN_ENABLED`
target of its own while a first-run show waits out combat, the one-time skin notice holds another
while it is owed through combat (`core/SkinSetup.lua`), and the first-run preset picker a third while its show waits out combat (`settings/Presets.lua`, `NS.MaybeShowPresetPicker`); each is a tracked `NS.NewBusTarget()`, so the stand-down drops all three. The preset picker's first-run show also waits out a running sweep, on a fourth such target that hears `MODE_CHANGED`. Each lets go of the edge in its own handler and shows on the frame after it, through a `C_Timer.NewTimer` handle its drop cancels, so no prompt is built in the `PLAYER_REGEN_ENABLED` frame (performance-§13).

At login `addon:OnEnable` does not show the first-run prompts in `PLAYER_LOGIN`'s frame: it queues
them on LibKa0s-Stepper-1.0's idle queue (`Stepper.WhenIdle`, key `NS.FIRST_RUN_IDLE_KEY`), which runs
them 5 s after `PLAYER_ENTERING_WORLD`, out of combat, once a session; a profile event still asks at
once (`docs/performance.md`, *Login, world entry and regen*). The preset picker, a preset pick, the band
set dialog and the Containers and Band sets pages are bracketed by the debug console's open timer
(`NS.OpenTimer`, `core/DebugLogSetup.lua`), whose `[TIMING]` lines and `/rm diagnostics` `timing`
section give their in-game ms (`docs/performance.md`, *Measured in game*).

## Taint Notes

The addon hooks three things, each with `HookScript` and each once; it replaces no script and hooks no
global function:

- **A nameplate cast bar's `OnShow` and `OnHide`** (`modules/Anchors_Nameplate.lua`, `watchBar`; once per
  bar, under `pcall`, for *Cast bar while casting*). The body re-anchors this addon's own containers, and
  does nothing while the addon is stood down.
- **Blizzard's `SettingsPanel`, its `OnHide`** (`settings/BandSetDialogs.lua`, `hookSettings`; installed by
  the first band set dialog opened). The body hides this addon's own dialog and touches nothing of the
  panel's.
- **A container's own root, its `OnHide`** (`modules/Container.lua`, `leave`; once per pooled root, for an
  All nameplates stand-in that fades out). The body gives the instance back to the pool; no client frame
  is involved.

Every frame the addon draws is its own, plain and unprotected: the renderer's
container instances are `CreateFrame("Frame")` children of `UIParent`, built only on an apply, which
the container registry holds through combat (`NS.CM.FlushPending` runs it on `PLAYER_REGEN_ENABLED`;
the skin's re-apply goes through `NS.CM.RequestApply` too); a render inside combat only recolors and
re-texts frames that already exist. A Solid edge is four strips of this addon's own and reads no
size. A LibSharedMedia edge goes on a plain host frame with `BackdropTemplateMixin` mixed in and the
template's `OnSizeChanged` wiring (`OnBackdropSizeChanged`), so the edge is re-tiled each time the
layout sizes the root; the mixin reads the host's size, which is this addon's own, set from plain
numbers, never a secret geometry. The rules the range work is built to: every
range API call is wrapped in `pcall` and every result checked with `NS.Compat.IsSecret` before it is
compared (`core/Compat.lua`'s range reads, `modules/Range.lua`'s LibRangeCheck call); item and
interact checks are never made on a unit the player cannot attack while in combat; no
`SetPoint` or `SetParent` on a frame anchored to a secure frame in combat (queued for
`PLAYER_REGEN_ENABLED`); the options panel refuses to open in combat and a page shown in combat is
covered by the library's lock (options-ui-§2). Preview modes end on `PLAYER_REGEN_DISABLED`, while
secure writes are still allowed.

The anchors keep the same rules. A container is never re-parented: it stays a child of `UIParent` and
is only anchored (`SetPoint`) to a unit frame, a nameplate or the screen. An anchor onto a unit frame
(a secure frame) is never written in combat (`modules/Anchors_Frame.lua` holds it for
`PLAYER_REGEN_ENABLED`). A nameplate is no secure frame and plates come and go in combat, so the
plate instances are built, placed and parked there (the one instance work done in combat), and the
cursor follow places its own frames every frame. A forbidden plate or frame is never called: every
plate comes through `NS.Compat`'s reads, which ask `IsForbidden` first under `pcall`, and the frame
providers and the frame picker do the same. A frame that refuses the anchor (`SetPoint` raises) is
treated as missing. The frame picker toggles keyboard propagation only out of combat, and is
refused in and ended by combat. The combat edge's visibility pass only shows, hides and fades this
addon's own frames (never a `SetPoint`); the preview modes' stand-ins and screen-point fallbacks are
placed out of combat, because both modes are refused in it and ended at its start. The window fade
(LibKa0s-Widgets-1.0's fader, LibKa0s v1.134.0; General > Window, `docs/settings-panel.md`) animates
only the alpha of this addon's own screen containers, the preset picker and the band set dialog, none
of them protected, and the library finishes every fade-out the moment combat starts.

A region anchored to a nameplate cannot be measured: the client raises *Can't measure restricted
regions* on `GetTop` and its kin. Nothing in this addon measures a container root. LibKa0s-Widgets
measures to flip a strip near the screen's top: the drag strip's place spec measures its extent (a
child of the root), and the TestStrip docked beyond it (`dock = "anchor"`, LibKa0s#120) flips with
it; a per-plate instance's HUD-docked TestStrip measures the root. Every such read is guarded (the HUD dock
from Widgets minor 28, LibKa0s v1.106.0, RangeMaster#17; the anchor dock from WidgetsDragPlace 1), so
a strip on a root riding a plate sits on its top edge, unflipped, and raises nothing. The nameplate anchors clear a root's
points when it leaves its plate, so `inst.anchorPlate` always says whether the root's points name
one. The unlocked preview nameplate (`modules/Anchors_Mockplate.lua`) is this addon's own frame,
never a real plate, and nothing measures it. It keeps an enemy nameplate's look under every skin
(skinning-§9 Preview stand-ins, owner ruling U-24 of 2026-11-20): only the container beside it
follows the skin.

## Known Limitations

The full list is `docs/known-limitations.md` (spilled, documentation-§3). In short: a few container
and band fields have no schema row (the icon indicator's spell, a band's own fields), and the spell
chips' list is kept per class and edited for the logged-in class only; a preset is copied, never synced, and a viewed one is read-only; a container on a nameplate
stays a child of `UIParent`, so it takes neither the plate's scale nor its fade, and no strata slips
between a plate and its own cast bar; the range engine never guesses a distance it was not given
(an undrawn unit, a refused check, a friend in combat with no spell) and reads *unknown* instead;
the talented-range reads rest on the smoke record, not on Blizzard's documentation; and a character's
band set is assigned at its first load, by class and spec, and follows a spec change only while it is an
unedited shipped set the player did not choose.

## Documentation map

Every `.md` under `docs/` appears in exactly one table below (documentation-§3). Frozen and
generated directories are named once and never enumerated: `docs/audits/`, `docs/reviews/`,
`docs/automated-tests/<run>/`, `docs/perf-analysis/<run>/`, `docs/revendor/<date>-v<tag>/`,
`docs/test-sim/<date>/` (the test and sim mode re-looks), `docs/settings/<date>/` (the settings
reviews), `docs/debug-coverage/<date>/` (the debug coverage checks), `docs/settings-rework/<date>/` (their older form), `docs/pre-release-checklist/<date>/` (the pre-release check's record, frozen once a release
tag carries it), `docs/superpowers/`. The kit's US-English gate skips the test-sim, settings-rework and
seed-research stores itself (kit revision 73).

### Required (documentation-§3, Tier 1)

| Doc | Covers |
|---|---|
| `scope.md` | What the addon does, and what it deliberately does not |
| `module-map.md` | Every non-vendored file, its one-line responsibility, and the TOC load order and why; the vendored libraries and which LibKa0s modules are wired |
| `schema.md` | The profile and global SavedVariables shape, every default, the migration path |
| `settings-panel.md` | The `Page \| Covers` table, the page → tab → row tree, per-option behavior and schema keys; the launcher; what stays fixed by design |
| `data-flow.md` | The pipeline: events and settings in, the latch and the modes, what the player sees |
| `common-tasks.md` | Recipes for the changes made most often here, naming real files |

### Conditional (documentation-§3, Tier 2)

| Doc | Status | Trigger |
|---|---|---|
| `perf-analysis/README.md` | Present | The performance harness is wired (`core/PerfSetup.lua`) |
| `slash-dispatch.md` | Present | 27 commands in `NS.COMMANDS` as measured on 2026-11-18, over the eight-or-more threshold |
| `midnight-quirks.md` | Present | Clients includes Retail (documentation-§3): the vendored `client-quirks` catalog block, then the addon's own section |
| `forever-quirks.md` | Present | Clients includes Forever (documentation-§3, forever-quirks-§1): the vendored `forever-quirks` catalog block, then the addon's own WoW Forever section |
| `forever-probes.md` | Present | Clients includes Forever and three WoW Forever probes are unanswered (documentation-§3, v2.127.0): which item yards answer, which events a talent point fires, and whether `NAME_PLATE_UNIT_ADDED` fires before the plate is populated |
| `compat-layer.md` | Present | `core/Compat.lua` publishes the range reads, the two band-set unit reads, the Spell list's class-name read, the anchors' four frame reads, the band rules' anchor reads (with `OverrideSpell` and the spec read `PlayerSpecID`), the simulator's two world reads and the per-client ladder, 26 shims by documentation-§3's count as measured on 2026-12-16, twenty-two of them addon-specific beyond what LibKa0s supplies, over the three-or-more threshold |
| `message-bus.md` | Not applicable | 5 messages in `NS.MSG` as measured on 2026-11-19 (`RANGE_UPDATED`, `CONTAINERS_CHANGED`, `BANDSETS_CHANGED`, `ANCHORS_CHANGED`, `MODE_CHANGED`); the trigger is more than ten. The table lives in `## Message Bus` above |
| `profiles.md` | Present | AceDB profiles are user-visible: the Profiles sub-page is a profile control in the options UI |
| `known-limitations.md` | Present | `## Known Limitations` ran over ~60 lines (106 as measured on 2026-12-08), so it spilled; the hub keeps a summary and the link |
| `taint.md` | Not applicable | `## Taint Notes` above is under ~60 lines |
| `debug.md` | Present | `/rm diagnostics` (or `/rm debug diagnostics`), the report `modules/Diagnostics.lua` writes to the console |

### Verification and record (documentation-§3)

| Doc | Covers |
|---|---|
| `testing.md` | How to run the harness and lint; the green commit gate; the four suites and their checkpoints |
| `smoke-tests.md` | The in-game smoke-test suite |
| `test-cases.md` | The generated case inventory (authoritative pass count) |
| `performance.md` | The addon performance page |
| `automated-tests/README.md` | What the automated-test record is and how to produce it |
| `automated-tests/RESULTS.md` | One row per run; generated by the runner, never hand-edited apart from the watch list's `Disposition` column (automated-tests-§4) |

### Addon-specific (documentation-§3, Tier 3)

| Doc | Covers |
|---|---|
| `validate-seeds.md` | The seed-validation contract `/dev-copilot:wow-validate-seeds RangeMaster <flavor>` runs: the tool, its checks and the code each stands for, the ruling precedent, the steps and the gate |
| `curseforge.json` | The CurseForge-only project settings (categories, flags, relations, logo hash) that `/dev-copilot:wow-update-curseforge-project` manages; absent keys are unmanaged |
| `seed-research/` | Frozen per-build bundles written by `tools/seeds/seeds.py` (`SOURCES.md`, `candidates.json`, `DIFF.md`, `RULINGS.md`, a hand-written `ANALYSIS.md`, gzipped `raw/` tables); the dated bundles are not enumerated |

## Documented deviations

| Rule | What differs | Why | Decided | Re-check trigger |
|---|---|---|---|---|
| `skinning-§9` (*Every option default follows the skin*) | A container's looks start as its own: Font flags `OUTLINE` on the caption, number and text, and every `colorFromSkin`, `shadowFromSkin` and the border's `textureFromSkin` off (`NS.CONTAINER_TEMPLATE`). Each can still be ticked. | The R-2 pass of 2026-11-20 turned the presets' white captions gold and drew borders on the frameless Ka0s preset under four skins. The owner restored the looks on 2026-11-23. Schema v3 takes back what the retired step wrote. | 2026-11-23 | The owner names these options. A collection-wide follow-the-skin sweep or audit is not a trigger |
| `options-ui-§14` (*The band is ONE ROW*) | The Band sets header draws a second row under the picker row (`settings/BandSets.lua`, `ORIGIN_H`): the origin line, with **Restore <Preset> preset…** on a set of yours from a preset, or **Use this preset…** and **Copy into a set of mine…** on a viewed preset. Only that second row differs: the picker row itself (the picker plus New band set…, Duplicate band set, Copy bands from… and Delete band set…, four acts) is within §14 since v2.127.0, which allows the picker and up to four acts on the band's one row. | The owner's approved band set manager mockup (RangeMaster#21, 2026-11-25) puts the origin and Restore under the picker. `General` cannot hold them: it is drawn disabled while a preset is viewed, and Use this preset… is the one way out of that view. | 2026-11-25 | The standard rules on a second band row (raised with the owner as an open evolution), or the owner moves the origin acts |

### Files over the 1500-line cap

Nothing is over the cap today; the census is measured by tests/_kit/test_layout_cap.lua.
