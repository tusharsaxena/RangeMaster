# Test and sim mode re-look, 2026-12-14: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data`, run on branch `feat/2026-12-14-test-sim` at 19c0f9e
(the merge of `feat/2026-12-13-issue-batch`). Read-only on addon code.

**Focus.** The features the 2026-12-13 issue batch added (merged 2026-12-14):

- **RM-10** (83fedd4, RangeMaster#10): unit-frame providers for ElvUI (`elvui`) and Shadowed Unit
  Frames (`suf`) on a `frame` container.
- **RM-14** (4c5146f, RangeMaster#14) and its review follow-up RM-REV (2532557): the spell chip list
  editor, one stored list per class (`elements.spells.list[CLASS]`, at most 12 IDs, else the class's
  seeds).

The rows below are narrowed to those two features (the command's focus rule). The inventory of test
and sim data (groups A to H) covers the whole addon, because every gap found lands in shared data
(`modules/Preview.lua`, `modules/Sim.lua`).

**Inputs read.**

- The standard, fetched from raw GitHub: `STANDARDS.md` **v2.132.0 (2026-12-14)**, with
  `preview-mode.md`, `testing.md`, `client-quirks.md` and `anti-patterns.md` read in full for this
  re-look.
- The Sim document at the vendored tag: LibKa0s v1.133.0 (root `CLAUDE.md:39`), `Sim.lua` minor 9,
  `SimTimeline.lua` 3, `SimPanel.lua` 13, `SimPanelRender.lua` 7, so
  `docs/api/Sim/version-9.3.13.7-docs.md` (`git -C ../LibKa0s show v1.133.0:…`).
- `docs/ARCHITECTURE.md` → `## Documented deviations` (`:275`): two rows (skinning-§9, options-ui-§14),
  neither on a preview or sim surface.
- The last release answer: `docs/automated-tests/20261211-001128/ANALYSIS.md:64`, *Refreshed* by the
  2026-12-09 bundle. The last deep re-look: `docs/test-sim/2026-12-09/` (six rows, all landed:
  `04_PLAN.md`'s ledger). Nothing carried over as Deferred.
- Clients: `roster_clients.py RangeMaster` answers **`retail+forever`**, so every source has a Retail
  and a WoW Forever column.

## 1.1 What the focus features draw

### The spell chips (RM-14)

The chips are one element of every container with *Show spell chips* on
(`modules/Elements_Spells.lua`). RM-14 changed what list they draw, not how a chip is drawn.

| Row | Feature or state | Source |
|---|---|---|
| C1 | The logged-in class's seeds, while no list is stored (the per-client seed table) | `modules/ContainerManager.lua:203-232`, `defaults/SpellSeeds.lua` |
| C2 | The logged-in class's own stored list | `CM.StoredSpellChips`, `:211-218` |
| C3 | An alt of another class on the same profile draws its own list or its seeds, never the first class's | `CM.SpellChips`, `:220-232` |
| C4 | A chip in range (`sem.good`) | `Elements_Spells.lua:31-33,88-104` |
| C5 | A chip out of range (`sem.bad`) | same |
| C6 | A chip with no answer: the range is unknown, no unit (`sem.unknown`) | same |
| C7 | A listed ID this client cannot name: the question-mark icon, drawn in the unknown color (CONT-19) | `Elements_Spells.lua:28,59-61`; `modules/Range.lua:228-235` |
| C8 | A listed spell the character does not know (another class's, an unlearned rank): the unknown color, never in or out of range (CONT-19) | `Range.lua:228-235` (`chipRead`: `IsSpellKnown`, `IsSpellUsable`) |
| C9 | Full: 12 chips, the cap (`CM.MAX_SPELL_CHIPS`), 262 px wide at the default 20 px | `ContainerManager.lua:193`, `Elements_Spells.lua:70-84` |
| C10 | An emptied list: stored as none, the class back on its seeds | `ContainerManager.lua:344` |
| C11 | Chip style `chip` (edge colored) and `icon` (icon tinted) | `Elements_Spells.lua:68,93-100` |
| C12 | An editor write (add, remove, drag, *Use class defaults*, the CLI row) re-styles every drawn container at once | `settings/Containers_SpellChips.lua`, `NS.CM.SetField` |
| C13 | WoW Forever's seeds and rank IDs (the editor's rank pick list) | `defaults/SpellSeeds.lua:97-123` |
| C14 | A chip's answer in Retail combat, secret | `Range.lua:260-265`, `core/Compat.lua:140-143` |
| C15 | The Spell list editor's own rows (handle, icon, name, gray ID, *Unknown spell*) | `settings/Containers_SpellChips.lua` |

Amount: no class seeds an empty row (every class in both client tables carries three chips), and an
empty stored list falls back to them (C10), so a chip row is never empty while the element is on.
Overflow does not apply: the editor refuses a 13th spell, and the row grows sideways with no
truncation. Values: a long name appears only in the editor (C15), never on a chip.

### The ElvUI and Shadowed Unit Frames providers (RM-10)

| Row | Feature or state | Source |
|---|---|---|
| F1 | A target, focus or pet container on ElvUI's frame (`ElvUF_Target`, `_Focus`, `_Pet`) | `modules/FrameProviders.lua:50-56`, `modules/Anchors_Frame.lua:65-82` |
| F2 | The same on Shadowed Unit Frames' frame (`SUFUnittarget`, `focus`, `pet`) | same |
| F3 | The provider's addon off or its unit disabled: the frame is missing, the container hidden (live) or at its screen point (a preview) | `Anchors_Frame.lua:49-62`; `modules/Container.lua:390-396` |
| F4 | SUF building a frame after login: found on `ADDON_LOADED` or `PLAYER_ENTERING_WORLD` | `Anchors_Frame.lua:91-108` |
| F5 | A mouseover container on either provider: no frame, it follows the cursor | `FrameProviders.lua:67-75`, `Anchors_Frame.lua:37-41` |
| F6 | A forbidden frame, or a global that is not a frame, read as missing | `FrameProviders.lua:89-104` |
| F7 | An anchor write that lands in combat, held to the leave edge | `Anchors_Frame.lua:43-47,110-123` |
| F8 | Both providers on WoW Forever (unverified: neither addon is installed in the owner's Forever client) | commit 83fedd4; `docs/known-limitations.md` |
| F9 | The *Unit frames from* dropdown's order and labels | `settings/Containers.lua` |

## 1.2 The inventory of test and sim data

Discovery by name and by code (the command's two greps, outside `libs/`, `tests/_kit/` and `docs/`)
found the same files as the 2026-12-09 bundle. RM-10 and RM-14 added no test or sim data.

### A. Test mode

- **Switch and handler:** `NS.SetTestMode` (`core/RangeMaster.lua`), driven by `/rm test`, the Master
  controls *Test mode* row (`settings/General.lua`), the launcher's *Test mode* entry
  (`core/LauncherSetup.lua`) and the skin picker's eye (`core/SkinSetup.lua`). Ended by combat start,
  its own switch, *Reset all settings* and a stand-down; refused in combat and while a sweep runs.
- **The one data set:** `NS.Preview.PLACEHOLDER = { "known", 20, 25 }` (`modules/Preview.lua:31`),
  fixed and deterministic, session-only. The read path is `NS.Range.SetSource` (`Range.lua:536`).
  - `Get` answers the placeholder bracket for every token.
  - **`InSpell` answers `true` for every spell ID** (`Preview.lua:36`), whatever the ID. Every chip is
    drawn in range, a question-mark chip (C7) and a spell the character does not know (C8) included.
  - `InRole` answers nil, so a band rule reads its fallback yards.
- **What it fills:** every enabled container. A container whose frame or plate is missing draws at
  its stored screen point (`Container.lua:390-396`); an all-nameplates container gets its stand-in.
  Each wears the amber TestStrip.
- **State words:** none. `/rm test` takes `on` and `off` only.
- **Chips:** the list drawn is `NS.CM.SpellChips(c)` read at style time (`Elements_Spells.lua:70`), the
  same call as live. So test mode draws the logged-in class's stored list, or its seeds (C1, C2).

### B. The unlock preview

`/rm unlock` shows every container out of combat with the drag strip; a container with no unit draws
the placeholder triple (`Container.lua:105-112,767-775`) and keeps state `none`. It draws the same
chip list as Test mode, but asks no fake source, so the chips read the live answers (no unit: no
answer, the unknown color).

### C. The simulator

- **Setup:** `modules/Sim.lua`, on LibKa0s-Sim-1.0. The seam wraps an empty table (nothing it plays reads
  the client through the seam). The descriptor: `refusal = Sim.Refusal` (combat, Test mode, an
  instance, a group), `prepare`, `play`, `deliver` (sends nothing), `stepDelay` 1 s, `stopText`,
  `panel = { title, check, close = "session", onShown }`.
- **The one scenario, `sweep`** (*A target walking out to 50 yd and back*), on both clients: 25 steps,
  `distance` 0, 5, 7, 10 … 50 and back to 0 (`Sim.EXTRA_YD = { 7 }`), then `unknown` (*Range unknown*),
  then `end` (*Sweep complete*). `Sim.lua:127-137`.
- **The fake chip answer, `inSpell`** (`Sim.lua:74-80`): nil on the unknown step; nil when
  `NS.Compat.GetSpellInfo(id)` gives no name (so a question-mark chip, C7, reads the unknown color, as
  live); otherwise the distance against the spell's own min and max range. **It never asks whether the
  character knows the spell**, so a spell of another class or an unlearned rank (C8) lights and dims
  with the distance, where live it stays the unknown color.
- **Frame containers:** a sweep draws every container through the same `showsAll` path as Test mode,
  so an ElvUI or SUF container draws on its frame, or at its screen point while the frame is missing.

### D. One-shot previews and showcases

The skin picker's preview (`core/SkinSetup.lua`) is Test mode itself (its eye drives the same
handler). The nameplate stand-in (`modules/Anchors_Mockplate.lua`) draws for an own-plate container
while unlocked. Neither carries focus-feature data of its own.

### E. Sample people

None of the focus features draws a person. Test mode and the sweep draw ranges and band labels; the
nameplate stand-in reads `Nameplate (Target)`. `tests/test_sample_names.lua` and MODES-15 cover the
no-name rule. No `Sample…`/`Mock…` literal exists outside `tests/`.

### F. Suites (focus-relevant cases)

| Case | What it asserts | Would it go red if the data stopped reaching the renderer? |
|---|---|---|
| `tests/test_modes.lua:220` `test_test_mode_placeholders_all_containers` | every enabled container shows `20–25` with the strip; a `frame` container on a missing **custom** frame sits on UIParent at its stored point | Yes, for the number. It exercises the missing-frame path with `provider = "custom"` only, not `elvui` or `suf` |
| `tests/test_modes.lua:510` | Test mode keeps the ticker reading the placeholder; `InSpellRange(1, "target") == true` | It pins today's every-ID-in-range answer, for an ID (1) no client names |
| `tests/test_modes.lua:581` `test_sim_shows_unknown` | on the unknown step every chip reads no answer | Yes |
| `tests/test_anchors_frame.lua:47-160` | NameFor per provider, Resolve live / missing / forbidden, the dropdown order, anchoring on ElvUF_Target and SUFUnitfocus, a SUF frame found on ADDON_LOADED | Live only: no case turns Test mode or the sweep on with an `elvui` or `suf` container |
| `tests/test_container_manager.lua` (RM-14 cases) | SetField stores a class's list, an empty one returns to the seeds, the Forever seeds, the legacy move | Data only: no render, no preview |
| `tests/test_container_render.lua` `test_unknown_chip_spell` | a listed ID the client cannot name draws the question mark in `sem.unknown` | Live only (no source set) |
| `tests/test_settings_containers.lua` (RM-14 cases) | the editor's rows, add, remove, drag, the cap, Use class defaults | Settings canvas only; no case checks a drawn container re-styles on an editor write |
| `tests/test_range.lua:225` | `InSpellRange` answers nil for a secret answer, an error, a missing unit | Yes, with `T.secret` (C14) |

No case asserts what Test mode or the sweep draws for a question-mark chip, an unknown spell, or a
stored per-class list.

### G. Smoke rows

| ID | What | Clients | Signed off |
|---|---|---|---|
| MODES-1, -5, -6, -14, -15 | Test mode placeholders, the sweep, the unknown step, no real name | both | -1, -5, -6, -14 yes; -15 no |
| CONT-17 | the Spell list: rows, drag, remove, add by ID and by name, the duplicate refusal | both | no |
| CONT-18 | per class on a shared profile, *Use class defaults*, the CLI row | both | no |
| CONT-19 | an unknown ID and an unknown spell draw the unknown color, live on a target | both | no |
| CONT-20 | the cap of 12 | both | no |
| ANCHOR-17 | ElvUI frames, live; missing frame hides the container | both (Forever: only if a build loads) | no |
| ANCHOR-18 | SUF frames, live; the late frame | both (same) | no |

No smoke row turns Test mode or the sweep on with a focus feature: CONT-17..20 and ANCHOR-17/18 all
run live, on a target.

### H. Docs

- `README.md:103-106` (Test mode and Sim mode, one paragraph), `:82` (the Spell chips tab).
- `modules/Preview.lua:12-16` header: "Every spell chip reads in range".
- `docs/scope.md:16-18`, `docs/data-flow.md` (the sweep), `docs/known-limitations.md:53-66` (why some
  event-driven features have no step; *a late unit frame re-anchoring* already listed).
- `docs/settings-panel.md` (the Spell chips tab), `docs/smoke-tests.md` (above).

## 1.4 The client split

| Source | Retail | WoW Forever |
|---|---|---|
| Test mode placeholder | the same triple and the same every-ID-in-range answer | the same |
| The sweep | the same 25 steps | the same 25 steps |
| Chip seeds (C1, C13) | `NS.SpellSeeds.retail` | `NS.SpellSeeds.forever`, rank IDs; Forever Hunter's `75` Auto Shot, Mage `133` Fireball |
| ElvUI / SUF frames (F1–F4) | the frame names read from each addon's source | the code is client-neutral; neither addon is verified on Forever (F8) |

**Currency.** The focus features add no game-content id to any test or sim data: the chips draw the
player's own list or the seeds, which `/dev-copilot:validate-seeds` owns (`docs/validate-seeds.md`).
The frame names are another addon's globals, not game content. Nothing to check per client here.

## 1.5 Secret values and combat

- **Chips (C14).** On Retail in combat, `C_Spell.IsSpellInRange` and `IsSpellUsable` may answer
  secret. `Compat.SpellInRange` and `Range.InSpellRange` read them under the secret guard;
  `tests/test_range.lua:225-232` drives that path with `T.secret(true)` and asserts nil. RM-14 changed
  no read on that path. Covered `K`; CONT-19 checks it in game (Retail, in combat, no Lua error).
- **Frame anchors (F7).** An `ElvUF_*` or `SUFUnit*` frame is secure: an anchor write in combat is
  held (`Anchors_Frame.lua:43-47`). Covered `K` by the generic frame cases; ANCHOR-17 checks no
  `ADDON_ACTION_BLOCKED` in game.
- **The transition.** Test mode ends on combat and both modes refuse in it (`tests/test_modes.lua:49,63`;
  MODES-3, MODES-4). Nothing new for the focus features.

## 1.7 The baseline

At 19c0f9e, through `~/.claude/dev-copilot/bin/ka0s-bounded`:

| Gate | Retail | WoW Forever (`KA0S_KIT_CLIENT=forever`) |
|---|---|---|
| `luacheck .` | 0 warnings / 0 errors in 124 files | (one run) |
| `lua tests/run.lua` | 968 passed, 0 failed, 1 skipped (969) | 968 passed, 0 failed, 1 skipped (969) |

Green: Phase 2 may run on it.
