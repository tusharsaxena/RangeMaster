# Test and sim mode re-look, 2026-12-09: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data`, run read-only on addon code. No focus area was
given, so this covers the whole addon.

- **Standard:** Ka0s WoW Addon Standard **v2.128.0** (2026-12-08). Read from the sibling
  `../WowAddonStandards` checkout, which was clean and at `913f5eb`, the same commit as
  `git ls-remote origin master`. Sections read: preview-mode, then its neighbors through the Sections
  list.
- **Sim major:** LibKa0s **v1.129.0** (the root `CLAUDE.md` provenance line). Its Sim document was read
  from `git -C ../LibKa0s show v1.129.0:docs/api/Sim/version-7.3.12.5-docs.md`, whose minors match the
  vendored files: `Sim.lua` 7 (`libs/LibKa0s/Sim.lua:112`), `SimPanel.lua` 12, `SimPanelRender.lua` 5
  and `SimTimeline.lua` 3.
- **Clients:** `retail+forever` (`scripts/roster_clients.py RangeMaster`). The matrix therefore has a
  Retail and a Forever reading wherever the two can differ.
- **Documented deviations** (`docs/ARCHITECTURE.md:272-277`): there are two rows, `skinning-§9` and
  `options-ui-§14`. Neither one reaches a preview or sim surface.
- **Previous answers:** the newest release-run answer is `docs/automated-tests/20261118-100423/ANALYSIS.md`,
  `## Preview and simulation data`, which reads **Current** (2026-11-18). It reviewed
  `modules/Preview.lua`, `modules/Sim.lua` and `core/RangeMaster.lua`. No earlier `docs/test-sim/` bundle
  exists, so there are no Deferred rows to carry over. The newest audit, `docs/audits/2026-12-08/`,
  lists "Master controls incl. Test mode and Sim mode" as checked and compliant
  (`02_DEVIATIONS.md:73`), and 02_COVERAGE.md disagrees with it on one point (TS-3).

## 1.1 What the addon draws

Range Master draws one kind of display, the **range container**. One container watches one unit
(target, focus, pet, mouseover, or every enemy nameplate), and each instance draws on whichever anchor
the container uses. The surfaces and the states they can be in are below. Every state was read from
the code. They are the row axis of 02_COVERAGE.md.

**Surfaces**

| Surface | Source |
|---|---|
| Range container instance: root frame, border and background (band, class or fixed color), caption, drag strip while unlocked | `modules/Container.lua` |
| Number element: seven formats, `range`, `max`, `min`, `under`, `approx`, `suffix` and `band` | `modules/Elements_Number.lua:51-69` |
| Text element: the band label, upper-cased or not, and the unknown label | `modules/Elements_Text.lua:17-22` |
| Indicator: nine shapes in six styles; `bar` fills by distance; `icon` takes a spell icon | `defaults/Profile.lua:115-118`, `modules/Elements_Indicator.lua` |
| Spell chips: one chip per listed spell, each true, false or no answer | `modules/Elements_Spells.lua:31,93` |
| Anchors: screen, unit frame (Blizzard, EllesmereUI, custom; missing), own nameplate, all nameplates (except target), cursor; the stand-in plate while unlocked | `modules/Anchors_*.lua` |
| The amber `TEST` and cyan `SIM` TestStrip, and the tagged drag strip that stands in for it | `modules/Container.lua:686-740`, `modules/Anchors_Screen.lua:37,271` |
| The `Range Master - SIM` step panel (the library's) | `modules/Sim.lua:205-210` |
| Band sounds | `modules/Sounds.lua:103-117` |
| The preset picker window (previews on the real screen in Test mode) and the skin picker (its eye) | `settings/Presets.lua:229-300`, `core/SkinSetup.lua:183-231` |
| Chat lines: the refusals, the mode lines, the `/rm sim` verb answers | `core/RangeMaster.lua:292-301`, `settings/Slash.lua:185-205` |
| The launcher menu entries Test mode and Sim mode, and the Master controls rows | `core/LauncherSetup.lua:155-159`, `settings/General.lua:28-107` |

**Options that change rendering** (container template, `defaults/Profile.lua:68-129`): layout
direction, spacing, padding, scale, alpha, sizing (fit or fixed), width and height, joinText, align;
border (enabled, texture, size, colorMode, alpha, textureFromSkin, colorFromSkin); background
(colorMode, bandAlpha, colorFromSkin); caption (enabled, text, position inside or outside, align, gap,
font, size, outline, shadow, colorMode); per element its enable, its place in `order`, font, size,
outline, shadow, colorMode and the skin companions; number `format`; text `upper`; indicator `shape`,
`style`, `size`, `spellID`; spells `list`, `style`, `size`; anchor mode and its points, strata and
level; nameplate `attachTo` and `includeFriendly`; the band set and its friendly override; the skin.
Every one of these is drawn by whatever the player has configured. A preview draws the same
configuration over its fake source, so each option is covered by any mode that draws the container.
What a preview can fail to show is a **data** state, listed next.

**States** (each comes from `NS.Range.Get`'s answer and how the band set reads it, `modules/Range.lua:5-10`,
`modules/BandSets.lua:388-399`):

- Amount: a container with no unit (`none`) draws nothing, and its visibility rule hides it
  (`hideNoUnit`). The number of containers is whatever the player built. Per-plate instances grow
  with the plates on screen and are never truncated, so there is no overflow view.
- Values: a closed bracket (`20–25`); an open-ended bracket (`40+`, in every format); **unknown** (the
  set's gray `?` on the number, the text and the indicator, with chips that have no answer); a band
  whose span is narrower than 5 yd (`5–8`: the Forever Hunter's DEAD, the Warrior's CLOSE on both
  clients, the Forever Rogue's CLOSE, `docs/schema.md:79,87,90`).
- Variety: every band of the set and its three colors; class color through the stand-in player; the
  friendly band set for a friendly unit; per-class preset sets on each client.
- Time: the band sound settles after `Sounds.SETTLE` and plays once per band entered.
- Mode: locked or unlocked (unlocked shows every container, with the placeholder for an absent unit);
  Test mode; Sim mode; every skin; stood down (draws nothing).
- Client: the band presets differ per client (`docs/schema.md:76-99`); the Forever ladder walk
  (`NS.Compat.RangeLadder`) answers only on Forever; secret values occur only on Retail.
- Combat: the ticker runs at 20 Hz in combat and 10 Hz out of it; the visibility combat rule and the
  out-of-combat opacity apply; a friendly unit in combat gets the spell-only checkers; secret bounds
  read as unknown.

**Event-driven features**, in the player's words:

1. Moving toward or away from the unit changes the band, which repaints the colors and the label.
2. Entering a band plays its sound once, after it settles.
3. A spell coming into or going out of reach lights or dims its chip.
4. Changing target (or focus, pet, mouseover) re-reads the range and forgets the sound state.
5. A nameplate appearing or disappearing adds or removes a per-plate instance.
6. A talent, rank or form change moves a spell band's reach (`SPELLS_CHANGED`, the druid form pick).
7. Entering combat changes the ticker rate and the visibility rules, and ends both preview modes.
8. A unit frame spawning late (EllesmereUI at `PLAYER_LOGIN`) re-anchors a frame container.

## 1.2 Inventory of test and sim data

Discovery, outside `libs/`, `tests/_kit/` and `docs/`: by name it found `modules/Preview.lua`,
`modules/Sim.lua`, `modules/Anchors_Mockplate.lua` and the suites listed in F. By switch and builder
it also found `core/RangeMaster.lua`, `core/State.lua`, `core/LauncherSetup.lua`, `core/SkinSetup.lua`,
`settings/General.lua`, `settings/Slash.lua` and `settings/Presets.lua`, plus the width-reserve table
`SAMPLE` in `modules/Elements_Number.lua:74`, which is a cell-width sample and draws no data.

### A. Test mode

- **The switch:** `NS.SetTestMode`, the only writer (`core/RangeMaster.lua:326`, `setMode` at :306-323).
  It is reached from the Master controls row `state.testMode` (`settings/General.lua:28,107`), the
  launcher's `toggleTestMode` (`core/LauncherSetup.lua:156-157`), `/rm test [on|off]`
  (`settings/Slash.lua:185-193`), the skin picker's eye (`core/SkinSetup.lua:213-222`) and the preset
  picker (`settings/Presets.lua:229-262`).
- **What turns it off:** its own switch; combat start (`core/RangeMaster.lua:256`, `NS.EndModes`); a
  stand-down (`core/LifecycleSetup.lua:61`); *Reset all settings*, through the row's default `false`.
  Re-locking does not turn it off.
- **Refused:** in combat and while stood down (`core/RangeMaster.lua:292-297`), and while a sim runs
  (:299-300).
- **Data set: one.** `NS.Preview.PLACEHOLDER = { "known", 20, 25 }` (`modules/Preview.lua:30`). Every
  token answers it, every spell chip answers in range (`InSpell` true) and every band rule gets no
  answer (`InRole` nil), so a rule band reads its fallback yards (:33-37). It is deterministic and
  session-only (`core/State.lua:17`, never stored). The read path is `NS.Range.SetSource`
  (`modules/Preview.lua:59-67`), so the real ticker and the real renderer draw it. There are **no
  state words**: `/rm test` takes only `on` and `off`.
- **Every surface it fills:** every enabled container. A `nameplates` container gets one stand-in
  instance, and a container whose frame or plate is missing is drawn at its screen point
  (`modules/Container.lua:83-95`). Each wears the amber strip, or the tagged drag strip while unlocked.

### B. The unlock preview

Unlocking is **not** this addon's test mode, which has its own switch. While unlocked out of combat,
every container shows. One with no unit draws the same placeholder triple and keeps `none` as its
state, so it plays no sound (`modules/Container.lua:107-112,762-771`). A container on a nameplate is
drawn beside a stand-in plate (`modules/Anchors_Mockplate.lua:1-24`). No preview strip is worn.
Re-locking or combat clears it.

### C. The simulator

- **Setup:** `modules/Sim.lua`, loaded in the Modules block of the TOC (`RangeMaster.toc:140-143`), not
  straight after Compat. The seam wraps an empty table, `Lib:NewSeam({}, …)` (`modules/Sim.lua:183-186`),
  because the sweep answers no client read: its world is one number. The TOC comment for it is
  "Conventional", not LOAD-BEARING. With nothing to wrap, H2's slot rule binds nothing; the
  `Unwrapped()` case exists (`tests/test_modes.lua:603`).
- **Descriptor** (`modules/Sim.lua:187-211`): `slash = "/rm sim"`, `deliver` answers 0 (no event is
  delivered), `isStoodDown`, `scenarios`, `prepare`, `play`, `refusal`, `stepDelay` (1 s), `stopText`
  (finished, mode, combat), `print` (chat for a typed verb, else the debug console), `debug`, and
  `panel` (`title`, `check`, `close = false`). It has no `gate`, no host `verbs` and no `guarded`
  members, and needs none, because nothing is sent.
- **`refusal`** (`modules/Sim.lua:126-129`) checks **combat only**. The mode writer adds stood-down
  (`core/RangeMaster.lua:296`). **Nothing refuses a sim while Test mode is on, in an instance or in a
  group** (TS-1, TS-2).
- **World:** `distance`, reset to 0 by `prepare` and by the stop. `Sim.Source` (:79-83) answers the
  bracket `distance ± 1`, or `50+` at the top. A chip reads in range while the distance is inside the
  spell's own range (`NS.Compat.GetSpellInfo`, guarded against secrets, :62-67). A band rule reads in
  range while the distance is inside its anchor's reported range, and a melee anchor reported at 0 yd
  or less counts as 5 yd (:69-77).
- **Scenario table:**

  | Scenario | Label | Steps | Clients |
  |---|---|---|---|
  | `sweep` | "A target walking out to 50 yd and back" | 21 `distance` steps (0, 5, …, 50, 45, …, 0; label "Target at %d yd"), then an `end` step ("Sweep complete") that stops the session: 22 steps, about 22 s at 1 s a step | both (no gate) |

- **Start routes:** the Master controls box, the launcher's `toggleSim`, `/rm sim` and `/rm sim on`
  (all through `NS.SetSimMode` and `MODE_CHANGED`, `modules/Sim.lua:149-163`), and `/rm sim start sweep`
  and the panel's Start row (the library's verbs; the session listener at :213-215 turns the mode on).
  The library shows the panel on every start (Sim minor 5), and `prepare` also calls `ShowPanel`.
- **Stop:** the last step, `/rm sim stop`, the panel's Stop, combat (`"combat"`), a stand-down
  (`"standDown"`) and Sim mode off. `OnStop` puts the live range back, hides the panel and turns the
  mode off (:217-222).
- **The Sim mode tick:** `NS.IsSimMode()` is `State.simMode` (`core/RangeMaster.lua:331`), which is set
  only while a session runs. The Master controls row and the launcher both read it
  (`settings/General.lua:52`, `core/LauncherSetup.lua:158`). An idle panel opened by `/rm sim panel`
  therefore leaves both unticked. Sim 7's `d.panel.onShown` is not adopted (TS-3).

### D. One-shot previews and showcases

- **The preset picker** (`settings/Presets.lua:229-300`) opens unlocked in Test mode, and each pick
  previews that preset's containers on the real screen until Apply or Not now.
- **The skin picker's eye** (`core/SkinSetup.lua:183-231`) toggles Test mode through the one writer.
  Each close puts the mode back as the picker found it.
- There is no `debug hold` value and no showcase.

### E. Sample people

There are none. The sweep has no named unit, the placeholder is a range, and the stand-in plate reads
"Nameplate (<unit>)" (`modules/Anchors_Mockplate.lua:102`). No `Sim.Sample` or `Sim.SampleCrowd` call is needed or made. `tests/test_sample_names.lua`
asserts that no `Sample…` or `Mock…` word lives in tracked files outside `tests/`, `libs/` and the
frozen stores, apart from the module name `Mockplate`, which names no one. There is no real realm and
no `Name-Realm` pair.

### F. Suites

| File | Cases on the modes | Would it go red if the data stopped reaching the renderer? |
|---|---|---|
| `tests/test_modes.lua` | 23 (`:36`–`:683`): the writers and their lines, refusal in combat, combat ends both, never in SavedVariables, `/rm test` and `/rm sim`, the Master controls rows, the launcher, placeholders on every container, unlock shows all, the strips (late instances, the drag strip, the plate, cyan and pinned), the ticker on the placeholder, the sweep through every band with sounds, the run on timers, Sim wins over Test, combat stops the sim, `/rm sim` verbs, `Unwrapped()` empty, the rule bands under Sim, the dead zone at `STEP_YD = 1` (`:655`), the placeholder band on rule bands | Yes. The cases read `inst.elements.number.fs:GetText()` and `inst.bandIndex`, which only a render writes. |
| `tests/test_sim_start_panel.lua` | one case per start route (`:58`, looped) | Yes, on the panel's shown flag. |
| `tests/test_skin_picker_preview.lua` | 5 (`:51`–`:115`) | Reads the mode state, not the render. This is fine for a switch test. |
| `tests/test_anchors_mockplate.lua` | 6 (`:25`–`:143`) | Yes, on the stand-in's geometry. |
| `tests/test_settings_presets.lua`, `tests/test_presets.lua` | the picker in Test mode (`:104`, `:150`, `:182`, `:261`; `:285`) | Yes, on the containers present. |
| `tests/test_sounds.lua` | the Test mode stand-in is silent (`:159`) | Yes. |
| `tests/test_container_render.lua` | class color in Test mode (`:687`); the unknown gray `?` (`:266`, fed by a raise rather than by a preview) | Yes. |
| `tests/test_anchors_screen.lua` | the locked TestStrip on the display's edge, and its width (`:493`, `:592`) | Yes. |
| `tests/test_range.lua` | secret bounds read as unknown through the kit's `Kit.secret` (`:84`, `:209`, `:225`, `:312`, `:675`, `:1042`) | Yes. This is the engine path. |

### G. Smoke rows

`docs/smoke-tests.md`, `## Modes`:

| ID | Checks | Sign-off |
|---|---|---|
| MODES-1 | Test mode on and off, `20–25` everywhere | PASS 2026-11-24, both clients |
| MODES-2 | Sim mode on and off, launcher tick | PASS 2026-11-24, both |
| MODES-3 | refused in combat | PASS 2026-11-24, both |
| MODES-4 | Test mode, then Sim mode, then combat ends both | PASS 2026-11-24, both |
| MODES-5 | placeholders on every container (Expert), the amber strip | PASS 2026-11-24, both |
| MODES-6 | the sweep, the panel, the cyan strip, the out-of-range chime, the verbs | PASS 2026-11-24, both |
| MODES-7 | Test mode refused while Sim runs | PASS 2026-11-24, both |
| MODES-8 | the step panel on every start route | **blank** |
| MODES-9 | the idle panel pinned | **blank** |

Related rows: DRAW-2 (unknown is gray, live), DRAW-11 (class mode in Test mode), ANCHOR-16 (the
TestStrip docked beyond the drag strip), BANDS-9 (the Forever Hunter's dead zone, live), PRESET-4
(what each preset shows), SOUND-1 (the chime, live).

### H. Docs

The modes are described in `README.md:72,124-125`, `docs/slash-dispatch.md:30-31`, `docs/debug.md:22,56`,
`docs/settings-panel.md:37-38`, `docs/data-flow.md:55-61,394-430`, `docs/module-map.md:66-67`,
`docs/known-limitations.md:45-46` (the sweep simulates no reaction, class or existence) and
`docs/testing.md:63`. `docs/test-sim/` is not yet named in `docs/ARCHITECTURE.md`'s
`## Documentation map` (:222-225). Phase 2 registers it.

## 1.4 The client split

- **What exists on each client:** both modes and the sweep run on both clients with no gate. The one
  per-client drawing difference the data reaches is the band presets (`docs/schema.md:76-99`). The
  Forever Hunter's 5–8 DEAD band exists only on Forever. The Warrior's 5–8 CLOSE after a melee rule
  band exists on both (Retail Warrior; Forever Warrior). The Forever Rogue's 5–8 CLOSE exists only on
  Forever.
- **What differs:** no identity, currency or warband data is drawn. The placeholder and the sweep are
  identical per client. A chip's reach comes from the client's own `GetSpellInfo`, so each client
  answers for its own rank.
- **Currency:** the test and sim data name **no** game content. The placeholder is a bracket and the
  sweep is a distance. The only ids drawn are the player's own chip list and the anchors, both from
  `defaults/SpellSeeds.lua`, which the seed contract validates (`docs/validate-seeds.md`;
  `docs/seed-research/`). Nothing to check here, and no smoke row is owed for it.

## 1.5 Secret values and combat

- **Secret on Retail in combat:** `LibRangeCheck-3.0`'s bounds, `IsSpellInRange`-style answers,
  usability and spell ranges. Every one is passed through `NS.Compat.IsSecret` in the engine before
  anything compares it (`modules/Range.lua:188,280,286`; `core/Compat.lua:117,130,153,174,187,383`).
  The renderer receives only `state`, numbers that are already plain, and booleans or nil, never a
  secret. So the combat render path is the same one the unknown state uses.
- **Cases with secrets:** `tests/test_range.lua` drives every engine path with `Kit.secret`
  (`:84`, `:209`, `:225`, `:312`, `:675`, `:1042`). The combat-only states are therefore marked `K`,
  not `—`.
- **The combat transition:** Test mode and Sim mode end at `PLAYER_REGEN_DISABLED`
  (`tests/test_modes.lua:63`, `:570`; MODES-4) and refuse in combat (`:49`; MODES-3). The sweep plays
  no simulated combat edge, and could not, since the sim is refused in combat. Afterwards the displays
  read the live range (`:570` asserts `20–25` again).
- **Restriction model:** none. The addon sends nothing.

## 1.7 Baseline

Run on 2026-12-09 through `~/.claude/dev-copilot/bin/ka0s-bounded`. The output went to the session
scratchpad.

| Check | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 121 files |
| `lua tests/run.lua` (Retail profile) | 920 passed, 0 failed, 1 skipped (921) |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 920 passed, 0 failed, 1 skipped (921) |
| `python3 -m pytest -q -p no:cacheprovider tools/seeds` | 23 passed |

The baseline is green, so Phase 2 does not wait on it.
