# Test and sim mode re-look, 2026-12-14: coverage

Rows are 01_INVENTORY.md's 1.1, narrowed to the 2026-12-13 batch features (RM-10, RM-14). Marks follow
the command's table: `T` Test mode draws it, `U` the unlock preview draws it, `S:sweep#<step>` the one
scenario drives it, `P` a one-shot preview, `K:<file>:<case>` only a headless case covers it, `M:<ID>`
a smoke row checks it in game, `—` not covered, `n/a` cannot apply. **`T✗` / `S✗` marks a source that
draws the state, but draws it wrong** (it differs from the live look the player will meet); each is a
fix-list row.

The addon is `retail+forever`. Every source below draws the same on both clients unless the
**Clients** column says otherwise, so the Retail and WoW Forever columns are folded into one cell
with the difference named.

## The spell chips (RM-14)

| Row | State | Test mode | Unlock | Sweep | Suites | Smoke | Clients |
|---|---|---|---|---|---|---|---|
| C1 | The class's seeds | T (every chip in range) | U (no unit: unknown color) | S:sweep#0..50 | K:test_container_render:859 (live render), test_container_manager (data) | M:CONT-17 (live) | Forever draws its own seeds (C13) |
| C2 | The class's own stored list | T (same read as live) | U | S:sweep | K:test_container_manager (data only, no render under a preview) | M:CONT-17, -18 (live) | both |
| C3 | An alt draws its own list or seeds | T after a login as the alt | U | S:sweep | K:test_container_manager `…by_class` | M:CONT-18 (live) | both |
| C4 | A chip in range | T | — (no unit) | S:sweep, any step inside the spell's range | K:test_modes:510 | M:MODES-6 | both |
| C5 | A chip out of range | — | — | S:sweep, any step past the spell's range | K | M:MODES-6 | both |
| C6 | A chip with no answer | — | U (no unit) | S:sweep#unknown | K:test_modes `test_sim_shows_unknown` | M:MODES-14 | both |
| C7 | A question-mark chip (an ID the client cannot name) | **T✗ in range** (`Preview.lua:36` answers true for every ID) | U | S:sweep (unknown color: `inSpell` sees no name) | K:test_container_render `test_unknown_chip_spell` (live only) | M:CONT-19 (live) | both |
| C8 | A spell the character does not know | **T✗ in range** | U | **S✗ lit and dimmed by distance** (`Sim.lua:74-80` never asks `IsSpellKnown`) | K:test_range (live only) | M:CONT-19 (live) | both; Forever more often (unlearned ranks) |
| C9 | Full: 12 chips | T, once the player stores 12 (the player's own list) | U | S:sweep | — (no case renders 12 chips) | M:CONT-20 (live, on a target) | both |
| C10 | An emptied list back on the seeds | T after the write | U | S:sweep | K:test_container_manager `…by_class` | M:CONT-18 | both |
| C11 | Chip style `chip` and `icon` | T | U | S:sweep | K:test_container_render | M:CONT (older rows) | both |
| C12 | An editor write re-styles every drawn container at once | T (generic re-apply) | U | n/a (a sweep is not the place to edit) | — (test_settings_containers:1226 asserts `CM.SpellChips` follows the drag, the data; no case checks a drawn chip row after an editor write, under a preview or live) | M:CONT-17 says "the chips on screen swap at once", but on a target, not in Test mode | both |
| C13 | Forever seeds and rank IDs | T | U | S:sweep | K:test_container_manager `…forever` | M:CONT-17, -18 (Forever IDs named) | Forever only |
| C14 | A chip's answer in Retail combat, secret | n/a (refused in combat) | n/a | n/a (refused in combat) | K:test_range:225 (`T.secret`) | M:CONT-19 (Retail, in combat) | Retail only |
| C15 | The Spell list editor's rows | n/a (the settings canvas is not a display, preview-mode) | n/a | n/a | K:test_settings_containers | M:CONT-17..20 | both |

## The ElvUI and Shadowed Unit Frames providers (RM-10)

| Row | State | Test mode | Unlock | Sweep | Suites | Smoke | Clients |
|---|---|---|---|---|---|---|---|
| F1 | On ElvUI's frame | T (the real anchor, the frame present) | U | S:sweep | K:test_anchors_frame (live only) | M:ANCHOR-17 (live; no Test mode step) | Retail; Forever unverified (F8) |
| F2 | On SUF's frame | T | U | S:sweep | K:test_anchors_frame (live only) | M:ANCHOR-18 (live; no Test mode step) | same |
| F3 | The provider's addon off: frame missing | T at the screen point, with the strip | U | S:sweep at the screen point | K:test_modes:220 with `provider = "custom"` only | M:ANCHOR-17, -18 (live: hidden, one line) | both |
| F4 | SUF's frame built after login | n/a (another addon's frame: no preview can build it) | n/a | n/a (`docs/known-limitations.md`: *a late unit frame re-anchoring*) | K:test_anchors_frame `…found on ADDON_LOADED` | M:ANCHOR-18 | both |
| F5 | Mouseover on either provider: follows the cursor | T (a cursor container's placeholder) | U | S:sweep | K:test_anchors_frame (NameFor nil) | — | both |
| F6 | A forbidden or non-frame global | n/a (a game-state case, no preview can stage it) | n/a | n/a | K:test_anchors_frame:89 | — | both |
| F7 | An anchor write in combat, held | n/a (refused in combat) | n/a | n/a | K:test_anchors_frame (generic deferral) | M:ANCHOR-17 (no `ADDON_ACTION_BLOCKED`) | both |
| F8 | Both providers on WoW Forever | T (client-neutral code) | U | S:sweep | K (both kit profiles) | M:ANCHOR-17, -18 Forever column (if a build loads) | Forever |
| F9 | The *Unit frames from* dropdown | n/a (settings canvas) | n/a | n/a | K:test_anchors_frame:80 | M:ANCHOR-17, -18 | both |

## Totals

Forty rows' worth of cells collapse to 24 feature rows (15 chips, 9 providers), the same on both
clients except C13 (Forever only), C14 (Retail only) and F8 (Forever, unverified).

| Count | Rows |
|---|---|
| Drawn correctly by Test mode, the unlock or the sweep (`T`/`U`/`S`) | 16: C1–C6, C9–C11, C13, F1–F3, F5, F8 |
| Drawn, but wrong in a preview (`T✗`/`S✗`) | 2: C7 (Test mode), C8 (Test mode and the sweep) |
| `K` only | 0 |
| A gap the player can meet: drawn only through generic code that no case or smoke row checks under a preview | 3: C12 (an editor write re-styling a drawn container), F1–F3 under Test mode (no case or row with an `elvui`/`suf` container while a preview runs), C9 (no case renders a full row) |
| `n/a` in every preview column | 6: C14, C15, F4, F6, F7, F9 |

F1–F3 count once in the gap row and once as drawn: the sources draw them, and nothing pins it.

## Event-driven features with no scenario step

| Feature | Step that would exercise it, or why not |
|---|---|
| SUF building a frame after login (F4) | Why not: it waits on another addon's frame; the sweep plays one distance and builds no frame. Already listed in `docs/known-limitations.md` (*a late unit frame re-anchoring*), which covers RM-10's providers as it did EllesmereUI's. |
| An alt of another class logging in (C3) | Why not: the class is the logged-in character's, read at style time; no step can change it. Test mode on the alt draws its list. |
| An editor write (C12) | Not event-driven in the game's sense (a settings write); Test mode is the surface for it, not a step. |

Nothing new is owed to the scenario list's "or why not" (preview-mode, *Kept current at every
release*, Coverage): both reasons are already on record, and the third is not a game event.

## The standards check

Against the fetched standard, v2.132.0. Rule text is cited, never copied.

| Rule | Finding |
|---|---|
| preview-mode, *Preview / test mode*: SHOULD feed the preview through the **same render path** as live data | Compliant in shape: the chips read `NS.CM.SpellChips` and `NS.Range.InSpellRange`, as live. **But the fake source's chip answer departs from the live rule** for C7 and C8: live, `chipRead` answers nil for an ID the client cannot name or a spell the character does not know (`Range.lua:228-235`); Test mode answers true for every ID, and the sweep answers by distance for an unknown spell. The player sees a chip lit in a preview that will never light live. Fix-list TS-1. |
| preview-mode, *Kept current at every release*, **Coverage** ("a configurable look for a display state … that neither the placeholder nor any scenario draws counts as uncovered") | The chip's three answer colors are the skin's meaning colors, not a per-display setting, and the sweep draws all three (C4–C6). The chip **style** (`chip`/`icon`) is drawn by both. Compliant. The SHOULD that a setting's section note name the scenario where only a scenario draws its state applies to the out-of-range chip (C5), which only `/rm sim` draws: the Spell chips tab's note does not name it. Fix-list TS-4. |
| preview-mode, *Kept current at every release*, **Fidelity** | Every field the sweep and the placeholder feed is still read. The question-mark and unknown-spell cases (C7, C8) are the fidelity departures above. `tests/test_modes.lua:510` pins `InSpellRange(1, …) == true` for an ID no client names, so the case holds the departure in place. |
| preview-mode, *Kept current at every release*, **Currency** | Nothing to check: the focus features add no game-content id to test or sim data (01_INVENTORY.md 1.4). |
| preview-mode, MUST NOT hand an invented game-content id to the client | Compliant. The placeholder and the sweep name no ID of their own; the chip IDs are the player's list or the seeds. A player's `999999` is the player's, not the addon's, and drawing its question mark is the live behavior. |
| preview-mode, *A test mode MUST say so on the display* and *Where the strip sits* | Compliant for the focus features. An ElvUI or SUF container wears the amber strip in Test mode and the cyan one in a sweep, on its frame or at its screen point (the same `Container` path `tests/test_modes.lua:220` checks for a custom frame). |
| preview-mode, *Placement outranks a visibility rule out of combat* | Compliant: `showsAll()` (`Container.lua:155`) shows every container, a missing-frame one at its screen point. |
| preview-mode, *The in-game simulator* (refusals, no send, no SavedVariables, the step panel on every start, three surfaces on one handler) | Unchanged since the 2026-12-09 re-look, which closed TS-1..TS-3 there; RM-10 and RM-14 touched none of it. Compliant. Host contract H1–H10 of the Sim document at 9.3.13.7: the seam stays empty; `inSpell` reads `NS.Compat.GetSpellInfo` directly for the player's own IDs, as it did before RM-14. |
| preview-mode, *Sample characters* | n/a for the focus features (no person drawn). MODES-15 covers the addon. |
| testing (a test that cannot fail; characterization first) | `tests/test_modes.lua:510` asserts the every-ID answer with ID 1; it would pass whatever the chips draw for a real list. The new cases on TS-1..TS-3 each name the assertion that goes red without the fix. |
| localization | TS-4 adds one string through the locale table. No name is localized. |
| savedvariables | Compliant: neither mode writes; the editor's writes are the player's, outside the preview. |
| client-quirks (secret values) | C14 is driven with `T.secret` (`tests/test_range.lua:225`); RM-14 added no read on that path. |
| documentation | `docs/test-sim/` is already registered in `docs/ARCHITECTURE.md`'s Documentation map (since the 2026-12-09 re-look). |
