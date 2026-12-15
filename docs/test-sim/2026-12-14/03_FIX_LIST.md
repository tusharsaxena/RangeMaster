# Test and sim mode re-look, 2026-12-14: fix list

There are four rows, ranked by priority. Each closes cells in 02_COVERAGE.md and applies to both
clients unless it says otherwise. In Phase 2 the test named on each row is written first. Where the
fix is additive, that test must fail before the fix lands (testing-§12, testing-§13). Every new smoke
row starts with a blank `Result:`.

All four rows are on the focus features (RM-10, RM-14). The re-look found no gap on an older feature:
the 2026-12-09 bundle's six rows all landed, and nothing was deferred then.

## Owner approval

The owner's instruction for this run, given in the Ka0sAddonsCommonTasks conversation that started it
(2026-12-14): *"add test mode/sim mode data for all the new features you added - e.g. in
AbsorbTracker, add sim mode data for the new heal absorbs"*. Under it, the run lead approved:

- every P1 row (there are none);
- every P2 or P3 row that closes a gap on a 2026-12-13 batch feature (the ElvUI and Shadowed Unit
  Frames providers; the spell chip list editor, one list per class), whatever its fix kind: test-mode
  data, a held state word, a scenario or step, a characterization case, a smoke row or a doc line;
- every row about an older feature is DEFERRED for the owner to choose later (there are none).

| ID | Priority | Feature | Decision |
|---|---|---|---|
| TS-1 | P2 | RM-14 spell chips | **APPROVED** |
| TS-2 | P3 | RM-14 spell chips | **APPROVED** |
| TS-3 | P3 | RM-10 providers | **APPROVED** |
| TS-4 | P3 | RM-14 spell chips | **APPROVED** |

The open decisions were made by the run lead and are recorded at the end of this file.

## P1: wrong or unsafe

None. No missing marker, no send, no SavedVariables write, no missing refusal and no currency error on
a focus feature (02_COVERAGE.md, the standards check).

## P2: player-visible gaps

### TS-1: Test mode and the sweep light a chip that never lights live

- **Evidence:** live, a chip has no answer, and so draws in the unknown color, when the client cannot
  name its ID or the character does not know the spell. `chipRead` (`modules/Range.lua:228-235`)
  returns nil before asking the range. RM-14 made both cases a player's everyday state: a list now
  takes any ID, a link or a name, so another class's spell or an unlearned rank is one entry away.
  CONT-19 is the smoke row for the live look. The previews disagree:
  - Test mode's `InSpell` answers `true` for **every** ID (`modules/Preview.lua:36`). The question-mark
    chip (C7) and an unknown spell (C8) both draw in range, in green.
  - The sweep's `inSpell` (`modules/Sim.lua:74-80`) answers nil for an ID with no name. It never asks
    whether the character knows the spell, though, so an unknown spell (C8) lights and dims with the
    distance.
  - Matrix: C7 `T✗`, C8 `T✗` and `S✗`. Standards: preview-mode's same-render-path SHOULD and
    *Kept current at every release*, Fidelity.
- **Fix kind:** data (the fake source's chip answer).
- **Fix:** add one predicate, `NS.Range.ChipAsks(id) -> boolean`, which answers whether the live engine
  would ask the client about this chip at all. It is true when `NS.Compat.GetSpellInfo(id)` gives a name
  and `NS.Compat.IsSpellKnown(id)` is true. `chipRead` keeps its own `known` cache and is not changed.
  Test mode's `InSpell` becomes `ChipAsks(id) or nil`. The sweep's `inSpell` returns nil first when
  `not ChipAsks(id)`, and its name-and-range read is otherwise unchanged. `IsSpellUsable` is
  deliberately not asked; see the calls below. The headers of `modules/Preview.lua:12-16` and
  `modules/Sim.lua` (*a spell chip reads in range while …*) say so.
- **Files:** `modules/Range.lua`, `modules/Preview.lua`, `modules/Sim.lua`, `tests/test_modes.lua`,
  `docs/data-flow.md` (the preview's chip answer), `docs/smoke-tests.md`.
- **Characterization test:** `modes: test_preview_chip_matches_live — Test mode and the sweep draw a
  question-mark chip and a spell the character does not know in the unknown color, a known spell lit`.
  The case sets the MAGE list to `{ 116, 999999, <a named spell the mock marks unknown> }` with no
  target. It asserts the following:
  - In Test mode, `InSpellRange(116)` is true and the other two are nil, and the drawn chips' edges
    are `sem.good`, `sem.unknown`, `sem.unknown`.
  - On the sweep's 0 yd step, the same three answers hold.
  - It goes red under today's code: Test mode answers true for all three, and the sweep answers true
    for the unknown spell at 0 yd.
- **Test churn:** `tests/test_modes.lua:510` asserts `InSpellRange(1, "target") == true` for an ID
  no client names. It moves to a seeded, known ID. Any other `test_modes` case that reads a chip answer
  under a preview with an ID the kit's mocks do not mark known is moved the same way. The band-rule
  cases (`:838`, `:862`, `:890`, `:914`) read `InRole`, which is unchanged.
- **Smoke:** a new **MODES-16**, *A chip that never lights live stays dark in Test and Sim mode*. With no
  target, `/rm set container.elements.spells.list 999999,116` (Forever: `999999,133`), then add a
  spell of another class by ID. Tick **Test mode**: the question mark and the other class's chip draw
  the unknown color, and the known spell draws in range. Untick it and `/rm sim`: the known chip lights
  and dims with the distance, and the other two stay the unknown color through the whole sweep.
  Clients: both.

## P3: depth

### TS-2: Nothing pins the chip row a preview draws for a stored list, an edit or a full row

- **Evidence:** Test mode draws `NS.CM.SpellChips(c)` through the same Style call as live
  (`modules/Elements_Spells.lua:70`). The player uses this to see the chips with no target while
  editing the Spell list. No case or smoke row checks it:
  - `tests/test_settings_containers.lua:1226` asserts only that `CM.SpellChips` follows a drag, which is
    the data.
  - No case renders a full row of 12 chips.
  - CONT-17 and CONT-20 run live, on a target.
  - Matrix: C2, C9 and C12.
- **Fix kind:** a suite-only case and a smoke row. No data changes: the player's own list is the
  sample, as preview-mode allows for player-authored content.
- **Fix:** none in code. The case and the row pin today's behavior.
- **Files:** `tests/test_modes.lua`, `docs/smoke-tests.md`.
- **Characterization test:** `modes: test_test_mode_draws_the_class_list — Test mode draws the
  logged-in class's stored list, re-styles on an editor write, and a full list draws 12 chips in one
  row`. The case runs as a MAGE with no target and Test mode on. It asserts the following:
  - The drawn chip count equals the seeds.
  - After `CM.SetField(id, "elements.spells.list.MAGE", <12 IDs>)`, `#el.chips == 12` and
    `el.w == 12 * 20 + 11 * 2` (262).
  - A PRIEST list stored beside it leaves the mage's drawn row unchanged.
  - An empty write returns the row to the seeds.
  - It goes red under a Style that cached the list at create, read the seeds over a stored list, or
    read another class's list.

  This pins existing behavior, so it is expected to pass before any change. That is the reason it
  sits at P3 and not P2.
- **Smoke:** a new **CONT-21**, *The Spell list in Test mode*. With no target and **Test mode** ticked,
  open Display → Spell chips. Drag, remove and add a spell: the chips on screen follow each edit at
  once, with the amber strip on the display. Add spells to 12: one row of 12 chips at the default
  20 px, each readable, with the strip spanning the display. Press **Use class defaults**: the seeds
  return. Clients: both.

### TS-3: No case or smoke row runs a preview on an ElvUI or Shadowed Unit Frames container

- **Evidence:** a container on either provider draws in Test mode and in the sweep through the
  generic `showsAll` path. If the frame is present it draws on the frame; if it is missing it draws at
  its screen point (`modules/Container.lua:390-396`). Each case wears its strip.
  - `tests/test_modes.lua:220` checks the missing-frame path only with `provider = "custom"`.
  - `tests/test_anchors_frame.lua:136-160` checks the two providers live only.
  - ANCHOR-17 and ANCHOR-18 have no Test mode step. Placing a container on ElvUI's or SUF's target
    frame with no target is exactly what Test mode is for.
  - Matrix: F1, F2 and F3.
- **Fix kind:** a suite-only case and a smoke row.
- **Fix:** none in code.
- **Files:** `tests/test_modes.lua` (or `tests/test_anchors_frame.lua`, beside its provider cases),
  `docs/smoke-tests.md`.
- **Characterization test:** `frames: test_preview_on_elvui_and_suf — Test mode draws an ElvUI
  container on ElvUF_Target and a Shadowed Unit Frames container whose frame is missing at its screen
  point, each with the amber strip, and the frame arriving moves it on`. The case starts with no
  target and `ElvUF_Target` present, an `elvui` target container and a `suf` focus container with
  `SUFUnitfocus` absent, and turns Test mode on. It asserts the following:
  - The ElvUI instance's `anchorTarget` is `ElvUF_Target`, it is shown, and it reads `20–25` with a
    shown `test` strip.
  - The SUF instance is shown at its stored screen point on UIParent, with the strip.
  - After `SUFUnitfocus` appears and `ADDON_LOADED` fires, `anchorTarget` is the SUF frame and the
    strip still shows.
  - Turning Test mode off hides both while there is no unit.
  - It goes red under a provider whose missing frame hid the container in a preview, or a retry that
    dropped the strip.
- **Smoke:** a new **ANCHOR-19**, *Test mode on ElvUI and Shadowed Unit Frames frames*. With no target
  and no focus, put a target container on ElvUI and a focus container on Shadowed Unit Frames, then
  tick **Test mode**. Each shows on its addon's frame position with the amber strip and `20–25`. Turn
  the provider's addon off and `/reload` with Test mode ticked again: the container shows at its
  screen point with the strip. `/rm sim`: the same containers carry the cyan strip and walk the bands.
  On WoW Forever, run it only where a build of the addon loads; otherwise write *no ElvUI / SUF on this
  client*. Clients: both (Forever conditional, as ANCHOR-17 and ANCHOR-18).

### TS-4: The Spell chips tab does not name the sweep, the one source of the out-of-range look

- **Evidence:** preview-mode, *Kept current at every release*, Coverage. Where only a scenario draws a
  display state, the setting's row or section note SHOULD name that scenario. Test mode draws every
  known chip in range. After TS-1 it also draws the unknown color for a chip that never lights. Only
  `/rm sim` draws a chip out of range (C5) and a chip lit, then dimmed. The Spell chips tab's notes
  (`locales/enUS.lua:521-522`) name the class list and never the sweep.
- **Fix kind:** a doc line (a settings note, through the locale table).
- **Fix:** one note under the Spell chips tab's Style and Size rows, above the Spell list. The
  wording is *Test mode shows each chip as it reads in range; /rm sim walks a target out and back,
  so you see each one lit, dimmed and with no answer.* It is a new `L` key in the file's key order.
  `docs/settings-panel.md`'s Spell chips cell names it.
- **Files:** `settings/Containers_SpellChips.lua` (or `settings/Containers_Display.lua`, where the tab's
  rows are declared), `locales/enUS.lua`, `tests/test_settings_containers.lua`,
  `docs/settings-panel.md`.
- **Characterization test:** `settings: test_spell_chips_tab_names_the_sweep — the Spell chips tab
  draws a note naming /rm sim`. It asserts that a drawn label's text contains `/rm sim`, and goes red
  under today's tab.
- **Smoke:** folded into **CONT-21** (TS-2): a closing step reads the note on the tab. No row of its
  own.

## Phase 2 housekeeping (not fix rows)

- The case count moves by four (TS-1 to TS-4 each add one). Regenerate `docs/test-cases.md` and the
  README badge (testing-§5). Name any new case file in `docs/testing.md`'s suite rows (none expected).
- Add MODES-16, CONT-21 and ANCHOR-19 to the Index ranges (`docs/smoke-tests.md:19`, `:26`, `:29`), to
  the ANCHOR results table (`:1149-1168`) and to `## Pending sign-off`.
- `docs/test-sim/` is already in `docs/ARCHITECTURE.md`'s Documentation map (`:225`); nothing to add.

## Trade-offs

- **One data set against many states.** Test mode keeps its one placeholder. A full row (C9) is the
  player's own list, which the editor builds in seconds. A held `/rm test chips` state word that
  injected 12 sample chips was considered and rejected for three reasons:
  - It would draw spells the player never chose, which is the made-up content preview-mode tells a
    player-authored surface not to ship.
  - It would add slash grammar the box and the launcher cannot reach.
  - It would need sample spell IDs per client, a currency burden.
- **Overflow without noise.** n/a: the cap refuses a 13th chip, and nothing truncates. TS-2's 12-chip
  check is tuned to the default 20 px size.
- **Determinism.** Unchanged. The placeholder is fixed and the sweep's 25 steps are fixed. TS-1 makes a
  chip's preview answer depend on the character, through `IsSpellKnown`, as its live answer already
  does. That is the point of the fix, and a smoke row names the spells to use.
- **A scenario against a suite case.** No new scenario or step. The sweep already walks every
  distance a chip can light or dim at, and its unknown step draws the no-answer look. The gaps are
  in what the fake source answers (TS-1) and in what nothing pins (TS-2, TS-3). A new step would add
  nothing the player cannot already watch.
- **Per-client scenarios.** The sweep stays on both clients. TS-1's predicate reads Compat members
  that both clients answer.
- **Test churn.** `tests/test_modes.lua:510` changes (TS-1). No other case's pinned sequence moves:
  the sweep's steps, bands and sounds are unchanged.

## Side findings (reported, left alone)

- **S-1:** `modules/Anchors_Frame.lua:58` prints *… hidden until it appears* when a frame is missing.
  While a preview runs, the same call places the container at its screen point and shows it
  (`modules/Container.lua:390-396`), so the debug line says the opposite of what is on screen. It is
  debug-console only. Low.

## Upstream items

None. The focus features use no library surface this re-look found lacking.

## Deferred carry-overs

None. The 2026-12-09 bundle's six rows all landed (its `04_PLAN.md` ledger), and the last release
answer (`docs/automated-tests/20261211-001128/ANALYSIS.md`) was *Refreshed* on them.

## Open decisions, made by the run lead

No one was available to answer. Each call below is the recommendation the command would have
offered, and the owner can reverse it at review.

| ID | Question | Call |
|---|---|---|
| D1 | Which rows to take now? | All four. Each closes a gap on a focus feature, so each is approved under the owner's instruction. |
| D2 | TS-1: should a preview also ask `IsSpellUsable`, as `chipRead` does? | **No.** A spell is unusable for transient reasons, such as a missing resource, form or stance. Copying that read would make the preview flicker with the character's state. Known-ness is fixed for the session and is what CONT-19 checks. |
| D3 | TS-1: where does the predicate live? | `NS.Range.ChipAsks`, beside `chipRead`, so both previews and any later caller share the live rule's name test and known test. |
| D4 | TS-2: a held state word (`/rm test chips`) or the player's own list? | The player's own list. The reasons are in *Trade-offs*. |
| D5 | New smoke IDs | MODES-16 (TS-1), CONT-21 (TS-2, with TS-4's step), ANCHOR-19 (TS-3). These are the next free numbers in each section. |
| D6 | TS-4's wording | *Test mode shows each chip as it reads in range; /rm sim walks a target out and back, so you see each one lit, dimmed and with no answer.* |
| D7 | Scenario names and state words | None new. The one scenario stays `sweep`, and Test mode takes no state word. |
