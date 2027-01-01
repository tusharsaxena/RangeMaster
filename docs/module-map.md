# Module map — Ka0s Range Master

Every non-vendored file, its one-line responsibility, in TOC load order (`RangeMaster.toc`). The
folder order is `libs/*` → `locales/*` → `core/*` → `defaults/*` → `modules/*` → `settings/*`
(layout-§1); inside each folder the order is dependency-correct, and every load-bearing position
carries a `# LOAD-BEARING:` note at its TOC line (toc-file-§5). `tests/test_loadorder.lua` holds the
runner's load list to the TOC.

## Locales

| File | Responsibility |
|---|---|
| `locales/enUS.lua` | `NS.L` with its key-echo fallback; the generated key set. LOAD-BEARING: first, every file reads `NS.L` |

## Core

| File | Responsibility |
|---|---|
| `core/Namespace.lua` | `NS.name`, the fallback `NS.version`, the cyan `[RM]` `NS.PREFIX`. LOAD-BEARING |
| `core/Compat.lua` | The client seam (`IsForever`, `IsRetail`, `ClientKey`, `ForClient`), the secret guards and `GetSpellInfo`, routed from `LibKa0s-Compat-1.0` with library-absent stand-ins; the range reads (`IsEventValid`, `IsSpellKnown`, `IsSpellUsable`, `SpellInRange`, `ItemInRange`, `InteractInRange`, `CanAttack`), the band sets' unit reads (`IsFriend`, `PlayerClass`), the Spell list's class name (`PlayerClassName`), the band rules' anchor reads (`CurrentSpellID`, `OverrideSpell`, `AnchorInRange`, `ShapeshiftFormID`), the band-set default's spec read (`PlayerSpecID`), the anchors' frame reads (`NamePlateForUnit`, `PlateToken`, `NamePlates`, `GetMouseFocus`), the simulator's world reads (`IsInInstance`, `IsInGroup`) and the per-client `RangeLadder` (`docs/compat-layer.md`) |
| `core/EnvSetup.lua` | `LibKa0s-Env-1.0`: `NS.Meta(field)` and `NS.Version()` |
| `core/MediaSetup.lua` | `LibKa0s-Media-1.0`: `NS.Icon`, `NS.MediaFont`, the one `RegisterLSM`. LOAD-BEARING: before Constants |
| `core/Constants.lua` | Fallback media, `FONT_MONO`, the logo paths, `BRAND`, `BRAND_SHORT` (the window titles), `MINIMAP_PATH`, `INDICATOR_PATH`, the band color ramp and `HexColor`, `LAYERS` (the HUD and the picker strata, the level ladder with `ELEMENT`, the per-instance `BASE` / `STRIDE` / `SLOTS` and the Frame level `FLOOR`) |
| `core/State.lua` | Session-only state: `debug`, `testMode`, `simMode`, `rejectedEvents` |
| `core/CoreSetup.lua` | `LibKa0s-Core-1.0`: `NS.Print` / `NS.Printf`, `SafeToString`, `ResolveColor`, `SafeRegister*`, `SKIN`, the one `NS.MakeCloseButton` wrapper, and the icon crop (`NS.ICON_CROP`, `NS.CropIcon`, `NS.SetIcon`: Core's own, 0.08 a side, skinning-§11). LOAD-BEARING |
| `core/SkinSetup.lua` | `LibKa0s-Skin-1.0`: the owner registered at load, the skin choice seam, the first-run picker (preview in Test mode) and `/rm skin`. LOAD-BEARING |
| `core/Bus.lua` | `LibKa0s-Bus-1.0`: `NS.bus`, the strict `NS.MSG` catalog, tracked `NS.NewBusTarget()`. LOAD-BEARING |
| `core/LifecycleSetup.lua` | `LibKa0s-Lifecycle-1.0`: the one latch, `StandDown` / `StandUp`, `NS.SyncEnabledHold`. LOAD-BEARING: before PerfSetup |
| `core/PerfSetup.lua` | `LibKa0s-Perf-1.0`: `NS.Perf`, the declared buckets, `RangeMasterPerfDB`. LOAD-BEARING |
| `core/PoolSetup.lua` | `LibKa0s-Pool-1.0`: `NS.Pool`, the library's pool or a local copy of its eight members (the array and the keyed shapes) |
| `core/Data.lua` | `NS.GetSetting`, the minimap row's inverted storage, `NS.GetLSM` |
| `core/Database.lua` | AceDB, the profile backfill, the migration runner, the registries' load pass (`PrepareProfile`), and `SeedStarters`, which seeds a brand-new profile with Simple once, at the end of the load pass |
| `core/DebugLogSetup.lua` | `LibKa0s-DebugLog-1.0`: `NS.DebugLog`, `NS.Debug` and its gates, the diagnostics brand and sections. LOAD-BEARING |
| `core/LauncherSetup.lua` | `LibKa0s-Launcher-1.0`: one broker object registered twice, menu Enabled · Locked · Test mode · Sim mode · Open settings · Open skin selector |
| `core/RangeMaster.lua` | The AceAddon; `OnInitialize` / `OnEnable`; the lifecycle events (routing the unit and plate events to the renderer, the anchors and the ticker); Test mode and Sim mode's one writer each; `NS.ResetPositions`; the profile callbacks. LOAD-BEARING: reclaims `NS.Print` |

## Defaults, modules, settings

| File | Responsibility |
|---|---|
| `defaults/Profile.lua` | `NS.defaults`: the Master controls, the skin choice, the global schema stamp and `minimap`; `NS.CONTAINER_TEMPLATE`, `NS.BANDSET_TEMPLATE`, `NS.BAND_TEMPLATE` |
| `defaults/SpellSeeds.lua` | `NS.SpellSeeds[client][classFile] = { chips, ladder, anchors, specs? }`: the per-client, per-class spell seeds (`anchors`: the band rules' ordered melee / ranged / friendly lists, druid melee keyed by form, and a class's `tier<N>` range tiers; `specs`: `[specID] = { <role> = {...} }`, a spec's own list for a role, asked in place of the class's, RangeMaster#25); data only |
| `defaults/BandSetPresets.lua` | `NS.BandSetPresets`: the generic preset band sets and a preset per class per client (`<CLASS>_BY_CLIENT`, RangeMaster#20), each carrying band rules, `ORDER`, `CLASS_KEYS`, `SPEC_KEYS` (a class's spec preset keys on this client), `CLASS_OF` (the class a class or spec preset belongs to, either client's), `BY_CLIENT`, `DefaultFor(classFile, specID?)` (a spec with a preset of its own wins: Devourer, Outlaw, Caster Druid; RangeMaster#25), `SpecDependent(classFile)`; data only |
| `modules/BandSets.lua` | `NS.BandSets`: the band-set registry's writer (`Create`, `Delete`, `Duplicate`, `Rename`, `SetField`, `SetBand`, `AddBand`, `RemoveBand`, `SetBandSound`, `SetBandRule`, `RestorePreset`, `CopyFrom`, `ReplaceWithPreset`, `RestoreSnapshot`), the preset reads (`PresetKeys`, `PresetSet`, `Diff`, `IsModified`), `UniqueName`, `Snapshot`, `List`, `Get`, `DefaultId`, `Resolve`, `ForUnit` (this character's, through `NS.BandSetChoice`), the load pass's `Seed` and `NormalizeSet`, and the v2 migration step's `ConvertSet`; sender of `BANDSETS_CHANGED` |
| `modules/BandSetChoice.lua` | `NS.BandSetChoice`: each character's band set assignment per profile (`db.char.bandSetAssigned`, R4-RM-01), the mark that the player chose it (`db.char.bandSetHeld`, RangeMaster#25) and picks (`db.char.bandSetChoice`), the store's writer (`Set`, `Assign`, `EnsureAssigned`, which writes the first assignment and moves an unedited shipped set nobody chose with the spec, `Forget`, `CopyContainer`, `CopyProfile`, `ForgetProfile`, the load pass's `Prepare`, schema v5's `Migrate`, v6's `MigrateAssigned`), and the resolution `ForUnit` reads (`Hostile`, `Friendly`, `FallbackId`, `CharacterDefaultId`, `Assigned`, `OthersUsing`, the rows' `Read`), and `FollowText`, whether the assignment follows the spec, in words for the diagnostics report; `Invalidate` drops the class-set cache |
| `modules/Range.lua` | `NS.Range`: `Get` (the guarded LibRangeCheck bracket, the per-tick memo by unit token, Forever's ladder fallback), `InSpellRange`, `ChipAsks` (whether the live engine would ask about a chip at all; the previews' chip rule), `Anchor` (the first usable of a role's candidate list, resolved at rebuild from the spec's own list for the role when the player knows a spell of it, else the class's, RangeMaster#25: ranged and friendly longest reported reach first, melee in seed order without a spell past 8 yd; a druid's melee by form), `AnchorFor` (the anchor a band asks, its own spell list's or its role's; the Band sets read-out), `RoleInRange` and `Near` (a band rule's reads, through the per-tick spell memo the chips share), `BeginTick`, `SetPerfParent`, `Rebuild` (and the stand-up's `RunOwedRebuild`), the preview's fake source (`SetSource`, `HasSource`). LOAD-BEARING: before Ticker |
| `modules/Ticker.lua` | `NS.Ticker`: the watch list, the one adaptive `C_Timer` ticker, `RANGE_UPDATED` on change, `Changed` for a new unit behind a token (sent even unmoved), `OnSteady` listeners for an unmoved read, `Removed` for a plate going away; `StandDown` / `StandUp`; `WatchList` and `Counts` (ticks, forced refreshes, their unit reads) for `/rm diagnostics` |
| `modules/ContainerManager.lua` | `NS.CM`: the container registry's writer (`Create`, `Delete`, `Duplicate`, `Rename`, `UniqueName`, `CopySettings`, `Clear`, `Snapshot`, `RestoreSnapshot`, `SetField`, and `MarkSeeded` for `profile.seeded`), `IsElementOrder`, the spell chip lists (`SpellChips`, `StoredSpellChips`, `SeedChips`, `IsSpellList`, `MAX_SPELL_CHIPS`; a list per class, RangeMaster#14), `IsPlates` (a `nameplates` or `nameplatesExceptTarget` unit), `List`, `Get`, `SetPosition` / `ResetPosition` (a drag's result, Reset position), the coalesced, combat-deferred `RequestApply` / `FlushPending`; sender of `CONTAINERS_CHANGED` |
| `modules/Trace.lua` | `NS.Trace`: the debug lines of a display's band and shown state (`Band`, `Shown`, `Steady`), on change and at most once a second per display and kind, with the last change held until the second is over; `HideReason` (words, shared with the report), `Settled` (a control written while it is dragged), `Forget`, `Rearm` (logging turned on, Clear), `StandDown`. Entered only while logging is on |
| `modules/Presets.lua` | `NS.Presets`: `Apply` (Simple, Intermediate (Range Text), Intermediate (Range Numbers), Advanced, Expert, Ka0s, through `NS.CM`), the first-run picker's `BeginPreview` / `EndPreview`, the one-level `Undo` / `CanUndo`, `Describe` for the preset cards, `OOR_SOUND`, `PickerDue` / `MarkPickerSeen` (`profile.seeded`, written through `NS.CM.MarkSeeded`), and the starter seed: `Seed` (the writer of `profile.seedPrint`), `SeedUntouched`, `ForgetSeed` (which clears it) and `Fingerprint` |
| `modules/Style.lua` | `NS.Style`: a setting's color (band, fixed, class; Fixed follows the skin while its `colorFromSkin` companion is on, `Style.SkinColor`), the HUD face, flags and shadow through the skin's `S.HudFont`, measured text width, edge strips, the media border (through `S.BarBorder` while `textureFromSkin` is on), frame levels over a root. LOAD-BEARING: before the element files |
| `modules/Elements_Number.lua` | `NS.Elements.Number`: `Format` (the six bracket formats, `40+`, the unknown label), `BandSpan` (format `band`: the drawn band's own span), `Joins` (`layout.joinText`: number and band label as one line) and the number element, aligned in its cell by `layout.align` |
| `modules/Elements_Text.lua` | `NS.Elements.Text`: the band label element (hidden while `layout.joinText` has the number write the label on its line) |
| `modules/Elements_Indicator.lua` | `NS.Elements.Indicator`: the shapes (this addon's art), the bar (LibKa0s-Widgets' `W.Bar`) and the spell icon |
| `modules/Elements_Spells.lua` | `NS.Elements.Spells`: the spell chips, pooled per element, colored by each spell's own answer in the skin's `sem.good`, `sem.bad` and `sem.unknown` |
| `modules/Container.lua` | `NS.Container`: the renderer: one pooled instance per enabled container (`Acquire`, `Get`, `ForEach`, `Sync`, `Repaint`, `UnitChanged`, `RefreshVisibility`, `RefreshLock`, `SetPreview`, `StandDown`; `inst:Render`, `inst:Update`, `inst:PollSpells`, `inst:Release`, `inst:SetAnchorHidden`) and one per plate for a `nameplates` container (`AcquirePlate`, `GetPlate`, `ReleasePlate`, `ForEachPlate`), the `RANGE_UPDATED` fan-out by unit, the spell chips' steady re-ask, the visibility and band-sound calls, the preview's stand-ins and TestStrips; a screen instance's root shown and hidden through the LibKa0s fader at its opacity (a per-plate one at once) |
| `modules/Anchors.lua` | `NS.Anchors`: the dispatcher (`Apply`, `Detach`, `Refresh`, `ShownChanged`, `UnitChanged`, `FlushDeferred`, `RefreshLock`, `StandDown`), the mode registry and the point and offset readers. LOAD-BEARING: before the mode files |
| `modules/FrameProviders.lua` | `NS.FrameProviders`: the `blizzard`, `ellesmere`, `elvui`, `suf` and `custom` frame names per unit (`NameFor`), the guarded global lookup (`Resolve`, `Lookup`), and a nameplate's cast bar (`PlateCastBar`: EllesmereUI's, else the client's) |
| `modules/Anchors_Screen.lua` | The `screen` mode (`NS.Anchors.Screen`): the stored point on `UIParent`, LibKa0s-Widgets' drag strip (name, then the help, settings and close marks), placed and sized by the library's place spec on an extent over the root (LibKa0s#120; the TestStrip docks beyond it, `dock = "anchor"`), on every container instance but a per-plate one while unlocked (`Track`, `Untrack`, `RefreshLock`), a drag saved through `NS.CM.SetPosition` |
| `modules/Anchors_Frame.lua` | The `frame` mode (`NS.Anchors.Frame`): a unit frame from the providers, a missing one hidden and retried, a write held through combat, mouseover to the cursor |
| `modules/Anchors_Nameplate.lua` | `NS.Plates`, the plate registry (`Get`, `Added`, `Removed`, `SyncAll`, `CastChanged`, the one-frame re-check, a retarget re-asking every plate for `nameplatesExceptTarget`), the `nameplate.attachTo` part (plate, cast bar, or the cast bar while shown, followed through its hooked OnShow / OnHide), and the `nameplate` (own plate) and `plates` (per-plate instance) modes |
| `modules/Anchors_Cursor.lua` | The `cursor` mode (`NS.Anchors.Cursor`): one shared OnUpdate for every cursor container, armed only while one is shown |
| `modules/Anchors_Mockplate.lua` | The `mockplate` mode (`NS.Anchors.Mockplate`): unlocked out of combat, a container on a nameplate waits at its screen point beside a stand-in plate placed by its `nameplate` point and offsets (`Rect`, `Relaid`, `PLATE`) |
| `modules/FramePicker.lua` | `NS.FramePicker`: the pick-on-screen overlay, Enter picks and Escape cancels (`Start`, `Stop`, `Cancel`, `IsActive`, `NamedAncestor`), refused in and ended by combat |
| `modules/Visibility.lua` | `NS.Visibility`: `Evaluate(container, unit, state?) -> shown, alpha` (General visibility, the combat, no-unit and reaction rules, Master opacity times `oocAlpha`), the combat edge's flag (`SetCombat`, `InCombat`), dropped and re-read by the latch (`StandDown`, `StandUp`) |
| `modules/Sounds.lua` | `NS.Sounds`: `OnBand(inst, band, now)` (the container's `sounds.delay` and `sounds.interval`, 0.2 s and 1 s by default, the silent first band, per-instance state), `Reset`, `Wants` (never a plate container: `nameplates` or `nameplatesExceptTarget`), `BUILTIN` (the out-of-range chime, registered with LibSharedMedia at load) |
| `modules/Sim.lua` | `NS.Sim`: Sim mode's 0 to 50 to 0 yd sweep (5 yd steps and a 7 yd step, `EXTRA_YD`; `StepDelay`, the player's seconds between steps) on LibKa0s-Sim-1.0 (an empty seam, the session, its step panel), `Source` (a bracket around the distance, chips by their own range, band rules by their anchors' reported range, a reported max of 0 read as a 5 yd melee reach), `IsRunning`, `Refusal` (the one sim refusal every start route asks), `RunVerb` (`/rm sim <verb>`), `SetSimMode` through the one writer |
| `modules/Preview.lua` | `NS.Preview`: what Test mode draws (the `20–25` placeholder), `Kind` (a sweep first, a tie-break: the two modes refuse beside each other), `Refresh`, the one caller of `NS.Range.SetSource` and `NS.Container.SetPreview`; `SetTestMode` through the one writer |
| `modules/Diagnostics.lua` | The `/rm diagnostics` report's sections |
| `settings/Schema.lua` | `LibKa0s-Schema-1.0` instance and its runtime-completing stub: `NS.SetByPath`, `NS.FindSchemaRow`, `NS.ApplyDefault`, `NS.SchemaForPage`, `NS.ValidateSchema`; the selection-relative paths (`NS.SelectedContainer`, `NS.SelectedBandSet`, `NS.SelectContainer`, `NS.SelectBandSet`, `NS.NeighborAfterDelete`, `NS.StampSelectionRows`). LOAD-BEARING |
| `settings/Slash.lua` | `NS.COMMANDS` and the `LibKa0s-Slash-1.0` descriptor. LOAD-BEARING |
| `settings/OptionsSetup.lua` | `LibKa0s-Options-1.0`: `NS.Helpers`, eager category registration, the reset vetoes. LOAD-BEARING |
| `settings/About.lua` | The landing page's spec, drawn by `BuildLandingPage` |
| `settings/General.lua` | The General page: Master controls (composed; the `locked` row shows the screen drag strips), the Simulator tab (`general.simStepDelay`), the Window tab (the library's `FadeRows`, `general.*`, Tool window scale with them), the Presets tab and the Skin tab |
| `settings/Containers.lua` | The Containers page: the banner (picker, New container), the nav rail (`NS.RegisterContainerSection`), the General entry's rows (Enable, Name and what it tracks, Visibility, Sounds, Position) and acts (Duplicate, Delete, Copy settings from, Pick on screen); `NS.ContainerValues`, `NS.RequestPanelRefresh`, `NS.ShowContainer`, `NS.NewContainer`, `NS.DeleteContainer`, `NS.PickFrameForSelected`, `NS.BandRibbon` (the `/rm bands` chat line). LOAD-BEARING: before `settings/Containers_Display.lua` |
| `settings/Containers_Display.lua` | The Display entry: Layout (Arrangement, Size and opacity, and the Element order drag list, `NS.CancelElementOrder`), Frame (the composed border block with Border opacity, the background pair), Number (Reading, with Number and text on one line, and the composed Font block), Text (the composed Font block, then Caption: the `container.label.*` caption rows and their composed Font block), Dot (Shape and size, the Style tiles, `NS.ReleaseStyleTiles`, and its composed color pair) and Spell chips (its three rows; the Spell list below them is `settings/Containers_SpellChips.lua`'s) |
| `settings/Containers_SpellChips.lua` | The Spell chips tab's Spell list (RangeMaster#14): the `container.elements.spells.list` row (skipRender; IDs as text on the CLI, `default` back to the seeds) and the editor under the tab's rows: a `ReorderPool` of the logged-in class's spells (seeds until a list is stored), a remove mark per row, the library's `IdInput` add box and Use class defaults; `NS.RenderSpellChipList`, `NS.CancelSpellChipList`. After `settings/Containers_Display.lua`, which reaches it at render time |
| `settings/BandSets.lua` | The Band sets page: the header (the grouped picker of your sets and every shipped preset, New band set…, Duplicate band set, Copy bands from…, Delete band set…, and the origin line with Restore preset… or, on a preset viewed read-only, Use this preset… and Copy into a set of mine…), General (`bandSet.*` rows, with Used by under Name and matching) and the Bands tab (a side rail of one entry per band with Add band and Remove band side by side under it, the selected band's host editor beside it); `NS.ShowBandSet`, `NS.DeleteBandSet`, `NS.BandSetsPage` |
| `settings/BandSetDialogs.lua` | The Band sets page's three dialogs in one companion window (MODAL, toplevel, close mark only): New band set… (`NS.ShowNewBandSetDialog`), Copy bands from… (`NS.ShowCopyBandsDialog`) and Restore <Preset> preset… (`NS.ShowRestoreBandSetDialog`), and the one-level Undo after a copy or a restore (`NS.UndoBandSets`, `/rm bands undo`) |
| `settings/Presets.lua` | The General page's Presets tab (`NS.PRESETS_TAB`), `NS.ConfirmPreset`, `NS.ApplyPresetNow`, `NS.UndoPreset`, the preset picker window (`NS.MaybeShowPresetPicker`, `NS.ShowPresetPicker`, `NS.HidePresetPicker`, `NS.PresetPickerCombat`) and `NS.OpenGeneralTab` |
| `settings/Profiles.lua` | The Profiles sub-page (AceDBOptions) |

## LibKa0s modules: wired and vendored

Wired, one setup file each: Core, Env, Compat, Media, Skin, Bus, Lifecycle, Perf, DebugLog, Launcher,
Schema (in `settings/Schema.lua`), Slash, Options, Pool (`core/PoolSetup.lua`: the container
instances and the spell chips). Stepper is read at call time: its idle queue (`Stepper.WhenIdle`)
holds the first-run preset and skin pickers past the login frame (`core/RangeMaster.lua`). Widgets is read where it is drawn, as the library's optional
widgets are: `W.Bar` for the bar indicator (`modules/Elements_Indicator.lua`, a flat strip without
it), the drag strip on unlocked containers, placed by its place spec (`modules/Anchors_Screen.lua`),
the TestStrip a container wears in Test mode and Sim mode (`modules/Container.lua`), the Element
order `ReorderPool` (`settings/Containers_Display.lua`; LibKa0s#161, built once and bound again on each render) and the spell list's (`settings/Containers_SpellChips.lua`, with the Options `IdInput` add box), the preset picker's `Dropdown`
(`settings/Presets.lua`) and the title marks (`HeaderButtons`) of the preset picker and the Band sets
dialogs (`settings/BandSetDialogs.lua`), and the fader (`WidgetsFade`, LibKa0s v1.134.0): its config
registered in `core/RangeMaster.lua`, the screen containers (`modules/Container.lua`), the preset
picker and the band set dialog routed through it. Tooltip is read
the same way: `ShowLines` and `HideFor` draw and hide the element tick's tooltip
(`settings/Containers_Display.lua`) and the spell list's remove mark tooltip
(`settings/Containers_SpellChips.lua`). Sim is wired in `modules/Sim.lua` (Sim mode's sweep, on an
empty seam). Vendored but not yet wired (normal: adoption is per module): Role, Item, Glow, Callout,
Charts, IconBrowser, Toast, WaypointArrow, Feed, TooltipBlock, Verdict and Export (the Forever data
files, ForeverDB and Recipes among them, are not vendored: `LibKa0s forever: no.`, LibKa0s#153).

## Media

`media/logos/` (the addon logo, layout-§4) and `media/textures/indicators/` (the indicator art:
`<shape>_<style>` for the shapes `dot`, `ring`, `square`, `diamond`, `triangle`, `hexagon`, `star` and
the styles `plain`, `matte`, `glossy`, `glowing`, `neon`, `gem`, each a white 128x128 uncompressed
32-bit TGA tinted at draw time, drawn by `tools/indicator_art.py`; plain, matte, glossy and gem fill
the box as the v0.1.0 single-file art did (the dot 87.5%), glowing and neon draw a smaller core (about
70%) so their halo fits; `tests/test_container_art.lua` checks the headers and the fill).

## Tests

`tests/run.lua` (the load list, the lifecycle kick and the suite list), `tests/wow_mock.lua` (a thin
extender over the kit's base mock), `tests/degraded_env.lua` (a second environment with LibKa0s
absent), `tests/mock_menu.lua` (the context-menu stand-in), `tests/anchors_env.lua` (the five anchor suites' shared harness, loaded too by the visibility, sounds, modes, Sim panel, fade, diagnostics, disabled and four of the debug-line suites), `tests/debug_env.lua` (the shared harness of the `test_debug_*` suites, `test_debug_cost` apart: the real console with logging on, its lines read back, and a clock moved by hand), `tests/container_render_env.lua` (the three renderer suites' shared harness: render, art and caption), `tests/settings_env.lua` (the
settings suites' shared harness, loaded too by the slash, modes, fade, seed, open-timing and two of the debug-line suites), `tests/perf.lua` (offline scenarios,
outside the gate), `tests/spec_reach.lua` (each Retail spec's spells and ranges, written by `tools/seeds/spec_reach.py` and read by `tests/test_spec_reach.lua`; never edited by hand), `tests/client_globals_allow.lua` (the kit gate's allowlist), `tests/prose_waivers.lua`
(the per-file, per-word waivers the kit's US-English gate reads) and one
`tests/test_*.lua` per seam. `tests/_kit/` is vendored and never edited.
