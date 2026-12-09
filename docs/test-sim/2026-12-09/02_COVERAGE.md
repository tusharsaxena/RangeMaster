# Test and sim mode re-look, 2026-12-09: coverage and standards check

The rows come from 01_INVENTORY.md's 1.1. Range Master draws a single kind of display, so one table
covers the whole addon. Columns:

- **T** is Test mode's placeholder `20–25`.
- **U** is the unlock preview.
- **S** is the `sweep` scenario, written `S:sweep#<step>` (steps 1–21 are 0, 5, …, 50, …, 0 yd; 22 ends
  the session).
- **P** is a one-shot preview (the preset picker, or the skin picker's eye).
- **K** is the headless cases.
- **M** is the smoke rows.

The marks are the command's: `—` is a gap, and a `K` alone means the player cannot see the state
before meeting it live. Where Retail and Forever differ, the Client column says how. In every other
row the reading is the same on both.

## The matrix

| # | Row | T | U | S | P | K | M | Client |
|---|---|---|---|---|---|---|---|---|
| R1 | Closed bracket, in all seven number formats | T | U | S:sweep#1-10 | P | K:test_number_format | M:DRAW-1, MODES-1 | same |
| R2 | Open-ended bracket (`50+` in every format) | — | — | S:sweep#11 | — | K:test_number_format | M:MODES-6 | same |
| R3 | **Unknown**: the set's gray `?` on number, text and indicator | — | — | — | — | K:test_container_render "an unknown range reads the set's gray ?…" (`:266`) | M:DRAW-2 (live only) | same |
| R4 | No unit (`none`): nothing drawn, `hideNoUnit` hides | n/a | U (placeholder in its place) | n/a | — | K:test_visibility | M:VIS-1 | same |
| R5 | One band's frame, text and indicator colors (band mode) | T (the band holding 20–25) | U | S | P | K:test_container_render | M:DRAW-1 | same |
| R6 | Every band of a yard set, out to beyond (`OOR`) | — | — | S:sweep#1-11 | — | K:test_modes "test_sim_sweeps_bands" | M:MODES-6 | presets differ per client; all top out at or under 40 yd, inside the sweep |
| R7 | **A 5–8 band after a melee rule band** (Forever Hunter DEAD, Warrior CLOSE, Forever Rogue CLOSE) | — | — | — (5 yd reads melee, 10 yd the next band) | — | K:test_modes "…walks through the dead zone (review D6)" (`:655`, only at `STEP_YD = 1`) | M:BANDS-9 (live only) | Retail: Warrior; Forever: Hunter, Warrior, Rogue |
| R8 | A spell band read at the anchor's reported reach (Hawk Eye's 41 yd) | — | — | S:sweep#9 (40 yd reads AUTO) | — | K:test_modes "Sim mode answers band rules…" (`:631`) | M:BANDS (the Hawk Eye row) | same |
| R9 | A rule band with no answer falls back to its yards | T | U | — | P | K:test_modes "Test mode draws its placeholder band on a set of band rules" (`:683`) | — | same |
| R10 | Spell chips in range | T | U | S | P | K:test_modes (`:469`) | M:DRAW-3 | same |
| R11 | Spell chips out of range | — | — | S (each chip dims past its reach) | — | K:test_range | M:DRAW-3 | same (each client reports its own rank's reach) |
| R12 | **Spell chips with no answer** (unknown, unusable or secret: the `none` token) | — | — | — | — | K:test_range "InSpellRange answers nil…" (`:225`) | — | same |
| R13 | Band sound on entering a band | — (silent by design) | — | S:sweep (the Expert chime on the way out) | — | K:test_modes "test_sim_sweeps_bands", K:test_sounds | M:MODES-6, SOUND-1 | same |
| R14 | No sound from a placeholder or a nameplates stand-in | T | U | — | — | K:test_sounds (`:159`) | — | same |
| R15 | Element enable and order | T | U | S | P | K:test_container_layout | M:DRAW-3 | same |
| R16 | Number and label joined on one line (`joinText`) | T | U | S | P | K:test_container_layout | M:CONT (one line) | same |
| R17 | Indicator shapes and styles; the `bar` fill moving with distance | T (shape, style; one fill) | U | S (the fill moves) | P | K:test_container_render (`:405`, `:467`) | M:DRAW (the Bar dot) | same |
| R18 | Color modes band, class and fixed, with the skin companions | T (class through the stand-in player) | U | S | P | K:test_container_render (`:687`) | M:DRAW-11 | same |
| R19 | Caption inside and outside, every position | T | U | S | P | K:test_container_caption | M:CONT (the caption rows) | same |
| R20 | Layout: direction, sizing fit or fixed, align, scale, alpha, strata, level | T | U | S | P | K:test_container_layout | M:CONT | same |
| R21 | Every skin the picker offers | T (through the eye) | — | S | P:skin picker | K:test_skin_picker_preview | M:DRAW-4 | the default skin differs per client |
| R22 | Screen anchor | T | U | S | P | K:test_anchors_screen | M:ANCHOR | same |
| R23 | Unit-frame anchor, the frame present or missing | T (missing: at its screen point) | U | S | P | K:test_anchors_frame | M:ANCHOR | same |
| R24 | Own-nameplate and all-nameplates containers | T (one stand-in) | U (beside the stand-in plate) | S | P | K:test_modes "test_test_mode_placeholders_all_containers", K:test_anchors_mockplate | M:MODES-5, ANCHOR | same |
| R25 | Cursor anchor | T | U | S | P | K:test_anchors_cursor | M:ANCHOR | same |
| R26 | Per-plate instances on real plates (many plates; no truncation, so no overflow view) | T (plates on screen) | — | S | — | K:test_modes "test_test_strip_on_late_instances" | M:ANCHOR | same |
| R27 | The marker: amber `TEST`, cyan `SIM`, the tagged drag strip in its place | T | n/a (not a test mode) | S | P | K:test_modes (`:299`, `:332`, `:388`, `:437`), K:test_anchors_screen (`:493`, `:592`) | M:MODES-5, MODES-6, ANCHOR-16 | same |
| R28 | The step panel on every start route, pinned | n/a | n/a | S | — | K:test_sim_start_panel | M:MODES-8, MODES-9 (Results blank) | same |
| R29 | **The Sim mode box and launcher entry ticked while the idle panel shows** | n/a | n/a | — | — | — | — | same |
| R30 | Visibility rules: combat, reaction, `hideNoUnit`, out-of-combat opacity | n/a (a preview shows every container, preview-mode) | n/a | n/a | — | K:test_visibility | M:VIS-1..3 | same |
| R31 | The friendly band set for a friendly unit | n/a (the sweep simulates no reaction: `docs/known-limitations.md:45-46`) | — | n/a | — | K:test_bandset_choice | M:BANDS (the friendly override) | same |
| R32 | The Forever ladder walk (`NS.Compat.RangeLadder`) | n/a (a preview replaces the engine's answer) | n/a | n/a | — | K:test_range | M:RANGE | Forever only |
| R33 | A secret bound reads unknown (Retail combat) | n/a (refused in combat) | n/a | n/a | — | K:test_range "test_secret_is_unknown" (`:84`, `Kit.secret`) | M:RANGE-2 | Retail only; n/a on Forever |
| R34 | Combat start ends both modes; a start in combat is refused | n/a | n/a | n/a | — | K:test_modes (`:49`, `:63`, `:570`) | M:MODES-3, MODES-4 | same |
| R35 | The ticker's 20 Hz in combat, the visibility combat rule | n/a | n/a | n/a | — | K:test_ticker, K:test_visibility | M:RANGE (the rate), VIS-1 | same |
| R36 | Unlocked: every container shown, an absent unit on the placeholder, the stand-in plate | n/a | U | n/a | P (the preset picker unlocks) | K:test_modes "test_unlock_shows_all", K:test_anchors_mockplate | M:ANCHOR (the preview nameplate) | same |
| R37 | The preset picker's on-screen preview of each of the six presets | T | U | — | P:preset picker | K:test_settings_presets (`:104`, `:150`, `:182`, `:261`) | M:PRESET-4 | same |
| R38 | The marker in every layout that shows placeholder data (caption hidden, outside-top caption, fixed size, a plate) | T | n/a | S | P | K:test_anchors_screen (`:493`), K:test_modes (`:388`) | M:ANCHOR-16 | same |

R33 to R35 are combat-only. They are marked `K` because the engine cases run with the kit's secret
simulator (01_INVENTORY.md 1.5). Neither mode can show them, since both are refused in combat and
ended by it.

## Totals

| | Rows | Covered by T, U, S or P | K only (with or without M) | `—` | n/a for the modes |
|---|---|---|---|---|---|
| Retail | 38 | 27 | 6: R3, R7, R12, R33, R34, R35 | 1: R29 | 4: R4, R30, R31, R32 |
| Forever | 38 | 27 | 5: R3, R7, R12, R34, R35 | 1: R29 | 5: R4, R30, R31, R32, R33 |

Every row is counted in exactly one column. R4's U cell draws the placeholder in place of the empty
state, so R4 counts as n/a, not as covered. Three of the K-only rows are **player-visible states a mode could show and none does**:

- R3, unknown.
- R7, the 5–8 band.
- R12, a chip with no answer.

The other three K-only rows are combat-only and cannot be shown.

R7 was confirmed by experiment in a scratch copy of the tree, outside the repo. A Warrior-shaped set
(0–5 MELEE on a melee rule, 5–8 CLOSE by yards, 8–25 CHARGE on `tier25`, 25–30 RANGE, 30+ OOR), swept at
the shipped `STEP_YD = 5`, drew the bands `1,1,3,3,3,3,4,5,5,5,5,5,5,5,4,3,3,3,3,1,1`, so band 2 never
appears. The shipped case at `tests/test_modes.lua:631` asserts the Hunter's DEAD band is skipped the
same way (`"1,1,3,3,…"`). That case pins the sweep as it is, so it is not a check that DEAD is shown.

## Event-driven features with no scenario step

| Feature (01_INVENTORY.md 1.1) | Step that would exercise it, or why a scenario cannot |
|---|---|
| 1. The band changes with distance | Covered: `S:sweep#1-21`. |
| 2. Entering a band plays its sound | Covered: `S:sweep`. |
| 3. A chip lights or dims | Covered: `S:sweep`. A chip with **no answer** has no step (R12); TS-5 adds one. |
| 4. Target change re-reads and forgets the sound state | Cannot: the sweep is one distance for every container and simulates no unit identity (`docs/known-limitations.md:45-46`). A step could only fake the read. |
| 5. A nameplate appears or disappears | Cannot: per-plate instances are keyed by real `nameplateN` tokens. Faking a plate would mean a frame the client does not own. Test mode's stand-in covers the look (R24). |
| 6. A talent, rank or form change moves a spell band's reach | Cannot in a meaningful way: the reach comes from the client's `GetSpellInfo` at the last rebuild (`modules/Sim.lua:17-20`). The sweep already reads the anchors' reported reach, so a talent change made before a sweep shows in it. |
| 7. Entering combat | Cannot: the sim is refused in combat and ended by it (preview-mode). |
| 8. A late unit frame re-anchors | Cannot: it waits on another addon's frame. Test mode draws a missing frame at its screen point (R23). |

Rows 4 to 8 have reasons, but none of them is written in the scenario list. The only "why not" on
record is `docs/known-limitations.md:45-46` (reaction, class, existence). TS-6 writes the rest down.
preview-mode, *Kept current at every release* (Coverage) asks for exactly that "or the scenario list
says why it is not".

## The standards check (v2.128.0)

| Rule | Reading | Verdict |
|---|---|---|
| preview-mode, *Preview / test mode*: a test mode exists, is session-only, ended by combat, refused in it, not cleared by re-locking, ended by *Reset all settings* | `core/State.lua:17`; `core/RangeMaster.lua:256,292-297`; the row's default false (`settings/General.lua:28`); re-locking does not touch it | Compliant |
| options-ui-§15, the *Test mode* row in Master controls; launcher-§2's *Test mode* entry; skinning-§10, the picker's eye on the same handler | `settings/General.lua:49,107`; `core/LauncherSetup.lua:156-157`; `core/SkinSetup.lua:213-222` | Compliant |
| preview-mode, the marker: a strip on every display showing placeholder data, in every layout, docked by the library, one marker per mode (anti-patterns #97, #118); the tagged drag strip MAY stand in (v2.114.0) | `modules/Container.lua:686-740` (`KW.TestStrip`, `dock = "anchor"` or `"hud"`, `L["TEST"]`/`L["SIM"]`); `modules/Anchors_Screen.lua:37,271` | Compliant |
| preview-mode, same render path | `NS.Range.SetSource` feeds the real ticker and renderer (`modules/Preview.lua:59-67`) | Compliant |
| preview-mode, *The in-game simulator*: built on `LibKa0s-Sim-1.0` | `modules/Sim.lua:46,183-211` | Compliant |
| preview-mode, Compat routing and `seam:Unwrapped()` asserted | The seam wraps `{}`: the sweep answers no client read. `tests/test_modes.lua:603` asserts `Unwrapped()` empty | Compliant (vacuously for the routing, since no read is simulated) |
| preview-mode, *MUST refuse to start … while test mode is on* | Nothing refuses it: `startRefusal` refuses Test mode beside Sim, not the reverse (`core/RangeMaster.lua:299-300`), and `refusal` reads combat alone (`modules/Sim.lua:126-129`). A sim started over Test mode wins and draws (`modules/Preview.lua:46-50`), which `tests/test_modes.lua:552` pins. The Sim document's H5 asks the same ("`refusal` covers stood-down, test mode…") | **Not compliant: TS-1** |
| preview-mode, *MUST refuse to start … in combat, in an instance, or in a group* | Combat yes (`modules/Sim.lua:127`, `core/RangeMaster.lua:293`); instance and group **no**. There is no `IsInInstance` or `IsInGroup` read anywhere in `core/`, `modules/` or `settings/` | **Not compliant: TS-2** |
| preview-mode, refuse while stood down, with the line by hold (slash-commands-§7) | `core/RangeMaster.lua:296`, plus the descriptor's `isStoodDown` backstop (`modules/Sim.lua:192`) | Compliant |
| preview-mode, MUST NOT send, act on a real player, or write SavedVariables | No outward member exists. The world is a local number. `tests/test_modes.lua:76` asserts neither mode is written to SavedVariables | Compliant |
| preview-mode, a clean stop | `OnStop` resets the distance, the source, the panel and the mode (`modules/Sim.lua:217-222`); timers are the library's | Compliant |
| preview-mode, the step panel marks the session, `close = false` with no window strip, the cyan strip on every display | `modules/Sim.lua:205-210`; `modules/Container.lua:698` | Compliant |
| preview-mode, the step panel on **every** start (anti-pattern #126) | The library from v1.113.0; `prepare` also shows it (`modules/Sim.lua:121`). `tests/test_sim_start_panel.lua:58` covers each route; MODES-8 is not yet signed off | Compliant (the smoke sign-off is owed) |
| preview-mode, three surfaces onto one handler and the Master controls *Sim mode* box (anti-pattern #112) | `settings/General.lua:52-54`; `core/LauncherSetup.lua:158-159`; `settings/Slash.lua:484` | Compliant on the surfaces |
| options-ui-§15, *Sim mode* "shows the live state: ticked while the sim window is shown or a session is running" (v2.100.0) | `isSimMode` is `NS.IsSimMode()`, which is `State.simMode` (`core/RangeMaster.lua:331`) and true only while a session runs. `/rm sim panel` shows the idle panel and the box stays unticked; unticking cannot hide the idle panel either. Sim 7's `d.panel.onShown` and `sim:IsPanelShown()`, built for exactly this, are not used | **Not compliant: TS-3** (the 2026-12-08 audit graded this row compliant; it read the row's presence, not its tick) |
| preview-mode, host members off the library instance | Host fields live on `NS.Sim`, the session is held separately (`modules/Sim.lua:40-48`) | Compliant |
| preview-mode, *Sample characters* rules 1 to 5, and rule 6 (anti-pattern #128) | No named person is drawn; `tests/test_sample_names.lua` holds the line. Rule 6 binds from the LibKa0s v1.113.0 re-vendor, which happened (now v1.129.0), and nothing breaks it | Compliant |
| preview-mode, *Kept current at every release*: **coverage** | R3, R7 and R12 are reachable by a mode and shown by none; event features 4–8 have no written "why not" | **Gaps: TS-4, TS-5, TS-6** |
| preview-mode, *Kept current*: **currency** | No game content in the data (01_INVENTORY.md 1.4). The TOC targets 120105 and 16001; the chips and anchors are seed data under `docs/validate-seeds.md` | Current |
| preview-mode, *Kept current*: **fidelity** | The placeholder's three fields are all read (`modules/Range.lua` source contract; `modules/Container.lua:770`). The sweep's steps set no option and drive no control. The scenario plays to its end headless (`tests/test_modes.lua:502`) | Current |
| slash-commands, the `test` and `sim` rows and their refusals | `docs/slash-dispatch.md:30-31`; the dispatcher's disabled refusal (`settings/Slash.lua`) | Compliant |
| events-frames-taint-§11, sends under either mode | Nothing is sent as the player | Compliant (n/a) |
| localization, new labels through `L`, names never | Every step label, stop line and refusal is an `L` key (`modules/Sim.lua:90,99,105,199-206`) | Compliant |
| savedvariables, session-only stores | `core/State.lua:1-19` | Compliant |
| testing-§5, the case inventory and badge | `docs/test-cases.md` was generated at 921 (920 + 1 skipped), matching the baseline | Compliant |
| automated-tests-§5, `## Preview and simulation data` at release | Present in the last release run (`docs/automated-tests/20261118-100423/ANALYSIS.md`); no release since | Compliant |
| documentation-§3, `## Documentation map` names each frozen store once | `docs/test-sim/` is not named yet (new with this bundle; Phase 2 adds it). `docs/settings-rework/` is not named either (side finding S-1) | Owed in Phase 2 |
