# Test and sim mode re-look, 2026-12-09: fix list

There are six rows, ranked by priority. Each one closes cells in 02_COVERAGE.md. The test named on a
row gets written first in Phase 2, and must fail without the fix where the fix is additive
(testing-§12, testing-§13). Every new smoke row starts with a blank `Result:`. Every row applies to
both clients unless it says otherwise.

## P1: wrong or unsafe

### TS-1: A sim starts over Test mode instead of being refused

- **Evidence:** preview-mode, *The in-game simulator*: "MUST refuse to start, on every surface alike …
  while test mode is on". The Sim document's H5 agrees ("`refusal` covers stood-down, test mode …").
  `core/RangeMaster.lua:290-301` (`startRefusal`) refuses Test mode beside a sim and never the
  reverse. `modules/Sim.lua:126-129` (`refusal`) reads combat alone, so the typed
  `/rm sim start sweep` route, which never passes through `setMode`, is not refused either.
  `modules/Preview.lua:46-50` then lets the sim win. `tests/test_modes.lua:552` pins that behavior.
  Matrix: 02_COVERAGE.md, standards check, the test-mode refusal row.
- **Fix kind:** standard finding.
- **Fix:** add one refusal, *Cannot start Sim mode while Test mode is on.* (a new `L` key in its
  file's key order). It goes in a shared `NS.Sim.Refusal()` that both `startRefusal("sim")` and the
  descriptor's `refusal` call, so the box, the launcher, `/rm sim`, `/rm sim start sweep` and the
  panel's Start all refuse alike. A refused box tick stays unticked. `Preview.Kind`'s "sim wins"
  ordering becomes unreachable and stays as a harmless tie-break. The header comments in
  `modules/Preview.lua:19-22` and `core/RangeMaster.lua:284-286` change to match.
- **Files:** `core/RangeMaster.lua`, `modules/Sim.lua`, `modules/Preview.lua` (comment),
  `locales/enUS.lua`, `tests/test_modes.lua`, `README.md:125`, `docs/data-flow.md:425-427`,
  `docs/smoke-tests.md`.
- **Characterization test:** `modes: test_sim_refused_in_test_mode — every start route refuses a sim
  while Test mode is on, with one line`. It asserts that `NS.SetSimMode(true)` answers false,
  `NS.Sim.IsRunning()` is false, `NS.Preview.Kind() == "test"`, one printed line, and that
  `NS.Slash:OnSlash("sim start sweep")` starts no session. It goes red under today's code because the
  sim starts and `Kind` answers `"sim"`.
- **Test churn:** `tests/test_modes.lua:552` ("Sim mode wins over Test mode …") is rewritten to keep
  only its second half (Test mode refused while a sim runs). `:570` turns Sim on with Test mode off
  and is unaffected.
- **Smoke:** a new **MODES-10**, *Sim refused while Test mode is on* (with Test mode ticked, try `/rm sim`,
  the box, the launcher entry and `/rm sim start sweep`; each gives one gray line and nothing starts).
  **MODES-4** needs new steps, because "Test mode, then Sim mode" can no longer both be on: start
  Test mode and enter combat, then start Sim mode and enter combat. Changing its steps clears its
  Result, and it owes a new sign-off.

### TS-2: A sim is not refused in an instance or a group

- **Evidence:** preview-mode, *The in-game simulator*: "MUST refuse to start … in combat, in an
  instance, or in a group". The host supplies every one of these through its descriptor's `refusal`.
  `modules/Sim.lua:126-129` refuses combat only. No `IsInInstance` or `IsInGroup` read exists in
  `core/`, `modules/` or `settings/`. Matrix: the standards check, the world-rule refusal row.
- **Fix kind:** standard finding.
- **Fix:** add `NS.Compat.IsInInstance()` and `NS.Compat.IsInGroup()` as members read at call time
  (clients-§3; both client APIs exist on Retail and Forever, `tests/_kit/client_globals_live.lua:627`).
  Read them in `NS.Sim.Refusal()`, which runs inside `seam:Live` on the library route. Add two lines,
  *Cannot start Sim mode in an instance.* and *Cannot start Sim mode in a group.*, as `L` keys. Test
  mode is not affected: the standard asks the instance and group refusals of the simulator only.
- **Files:** `core/Compat.lua`, `modules/Sim.lua`, `core/RangeMaster.lua`, `locales/enUS.lua`,
  `tests/test_modes.lua` (or `tests/test_compat.lua` for the members), `docs/compat-layer.md`,
  `docs/slash-dispatch.md:31`, `README.md:125`, `docs/smoke-tests.md`.
- **Characterization test:** `modes: test_sim_refused_in_instance_or_group — a sim start in an
  instance or a group is refused on every route, Test mode still starts`. Set the kit's
  `M.__context.inInstance` and then `M.__context.inGroup` (`tests/_kit/mock_base.lua:367-369`). Assert
  that `SetSimMode(true)` answers false, no session runs, one line is printed, and `SetTestMode(true)`
  answers true. It goes red under today's code because the sim starts.
- **Smoke:** a new **MODES-11**, *Sim refused in a group and in an instance* (in a party, try `/rm sim`
  for one gray line; inside a dungeon entrance, the same). Clients: both.
- **Open decision D1:** conform as above, or ratify a deviation in `## Documented deviations`. A
  deviation could argue that the sweep sends nothing and touches no other player, so practicing in a
  group is harmless. **Recommendation: conform.** The MUST is explicit, and this repo's `CLAUDE.md`
  treats conformance as the default. The Sim document's looser "which apply to it" wording is filed as
  a library gap (`plan-data/gaps/RangeMaster.md`). The fix does not depend on that gap.

### TS-3: The Sim mode box and the launcher entry stay unticked while the idle panel shows

- **Evidence:** options-ui-§15, *Sim mode belongs here*, "It shows the live state: ticked while the
  sim window is shown or a session is running, unticked when neither (v2.100.0)". The host's
  `isSimMode()` returns `sim:IsPanelShown() or sim:IsActive()`, and the box and the launcher are
  re-read on every show and hide of the window. Here the accessor is `NS.IsSimMode()`, which is
  `State.simMode` (`core/RangeMaster.lua:331`) and true only during a session. Both the Master
  controls row (`settings/General.lua:52`) and the launcher (`core/LauncherSetup.lua:158`) read it.
  `/rm sim panel` shows the idle panel with the box unticked, and unticking cannot hide it.
  `d.panel.onShown` (Sim minor 7, LibKa0s v1.129.0, already vendored) is not passed. Matrix: R29.
- **Fix kind:** standard finding (adopting a surface that is already vendored).
- **Fix:** one accessor, `NS.SimShown()`, returning `NS.IsSimMode() or session:IsPanelShown()`, read by
  the row and by the launcher. `toggleSim`, which is `NS.ToggleSimMode`, branches on it: while a
  session runs it turns Sim mode off, which already hides the panel. While only the idle panel shows
  it calls `HidePanel`. Otherwise it does what the bare `/rm sim` does today, which is to start the
  sweep. A host may choose what a bare start does, and this one starts. Pass
  `panel.onShown = function() NS.RefreshOptionsPanel(); <launcher refresh> end` in the descriptor.
  `State.simMode` stays the mode's own state for the refusals and `MODE_CHANGED`.
- **Files:** `modules/Sim.lua`, `core/RangeMaster.lua`, `settings/General.lua`,
  `core/LauncherSetup.lua`, `tests/test_modes.lua`, `docs/settings-panel.md:38`, `docs/data-flow.md`.
- **Characterization test:** `modes: test_sim_box_ticks_for_idle_panel — /rm sim panel ticks the Sim
  mode box and the launcher entry, and unticking hides the panel`. It asserts that the row's get and
  the launcher's `isSimMode()` answer true after `NS.Sim.RunVerb("panel")` with no session, that the
  row's set(false) leaves `IsPanelShown()` false, and that a refresh ran on the show. It goes red under
  today's code because the get answers false.
- **Smoke:** a new **MODES-12**, *The Sim mode box follows the idle panel* (`/rm sim panel` ticks the box
  on an open settings panel and the launcher entry; unticking the box closes the panel). Clients:
  both. MODES-9 is unsigned and keeps its text.

## P2: player-visible gaps

### TS-4: The sweep never draws a 5–8 band that follows a melee rule band

- **Evidence:** the sweep steps every 5 yd (`modules/Sim.lua:44,95-101`). At 5 yd the melee rule
  answers true (`inRole`, `:72-77`), and at 10 yd the next band answers. So the Forever Hunter's
  DEAD, the Warrior's CLOSE (both clients) and the Forever Rogue's CLOSE (`docs/schema.md:79,87,90`)
  never appear. The experiment and `tests/test_modes.lua:631`'s pinned sequence `"1,1,3,…"` are in
  02_COVERAGE.md. Matrix: R7.
- **Fix kind:** step.
- **Fix:** add a 7 yd step on the way out (between 5 and 10) and on the way back (between 10 and 5).
  This is a fixed `Sim.EXTRA_YD = { 7 }` merged into the timeline in order, labeled with the same
  "Target at %d yd" key, so no new locale key is needed. The sweep becomes 23 distance steps.
  Rejected alternative: deriving the steps from each tracked set's band edges. It would draw every
  band of every set, but it ties the timeline to the selected container and makes the step list
  differ per character, which breaks the determinism trade-off below.
- **Files:** `modules/Sim.lua`, `tests/test_modes.lua`, `docs/data-flow.md:416-418`,
  `docs/module-map.md:66`.
- **Characterization test:** `modes: test_sim_draws_the_dead_zone — the shipped sweep draws a 5–8
  band after a melee rule (the Forever Hunter's DEAD, the Warrior's CLOSE)`. It uses RULE_BANDS
  (`tests/test_modes.lua:613-618`) under the hunter anchors at the shipped `STEP_YD`, and asserts band 2
  appears both out and back. It goes red under today's code (the `1,1,3` sequence).
- **Test churn:** `:502` "test_sim_sweeps_bands" asserts `#steps == 22`, `steps[11].yd == 50` and
  `steps[21].yd == 0`. These move to 24, 12 and 23. Its band sequence on `melee_ranged` is unchanged,
  because 7 yd reads CLOSE as 10 yd does, and so is its sound count. `:631`'s expected sequence gains
  band 2 twice.
- **Smoke:** a new **MODES-13**, *The sweep shows the 5–8 band* (WoW Forever, Hunter: `/rm sim` on the
  Hunter preset draws DEAD on the way out and back; any client, Warrior: CLOSE). MODES-6 keeps its
  text ("about 20 s" still reads true at 24 s) and its sign-off.

### TS-5: Neither mode can show the unknown state, or a chip with no answer

- **Evidence:** `NS.Preview.PLACEHOLDER` is always `known` (`modules/Preview.lua:30-37`), and
  `Sim.Source.Get` is always `known` (`modules/Sim.lua:57-60`). The gray `?`, the set's unknown label
  and color (editable on the Band sets page) and the chips' `none` token (`modules/Elements_Spells.lua:31,93`)
  are reachable only by `tests/test_container_render.lua:266` and live (DRAW-2). It is the state a
  Retail player meets on every secret answer. Matrix: R3, R12.
- **Fix kind:** step (see D2 for the state-word alternative).
- **Fix:** one `unknown` step after the last distance step and before `end`, labeled *Range unknown*
  (a new `L` key). While it holds, `Sim.Source.Get` answers `"unknown"` and `InSpell` and `InRole`
  answer nil, so every element draws the set's unknown look and every chip reads no answer through the
  live renderer. The stop resets it with the distance.
- **Files:** `modules/Sim.lua`, `locales/enUS.lua`, `tests/test_modes.lua`, `docs/data-flow.md`,
  `README.md:72` (the sweep's one-line description).
- **Characterization test:** `modes: test_sim_shows_unknown — the sweep's last step draws the set's
  unknown label and color, and every chip reads no answer`. It asserts that at that step
  `inst.bandIndex == "unknown"`, that the number reads the set's `unknown.label`, and that
  `NS.Range.InSpellRange(id, "target") == nil`. It goes red under today's code because no such step
  exists.
- **Test churn:** `:502` gains one step (`#steps` 25 with TS-4), and its band list gains a trailing
  `unknown`. Sounds: the unknown band carries no sound, so the count stays 8. The case asserts it.
- **Smoke:** a new **MODES-14**, *The sweep ends on unknown* (the last step before the end draws every
  container's gray `?` and dims every chip; then the live range returns).
- **Open decision D2:** a sim step (recommended) or a held Test mode state word, `/rm test unknown`. The
  state word would let a player style the unknown look on demand, but it adds slash grammar, a usage
  line and a held state to Test mode's single placeholder, which the box and the launcher cannot pick.
  The step is player-visible, needs no grammar, and puts the state where the sweep already walks the
  bands. **Open decision D4:** where the step goes. At the end (recommended): the least test churn, and
  the walk out and back stays unbroken. Or at the far end after `50+`: closer to where the live state
  usually occurs, but it re-enters OOR afterwards, which replays the out-of-range chime and changes the
  sound count.

## P3: depth

### TS-6: The scenario list does not say why the other event-driven features have no step

- **Evidence:** preview-mode, *Kept current at every release*, Coverage: "is in a scenario step, or the
  scenario list says why it is not". Five event-driven features have no step: target change,
  nameplates appearing, talent, rank or form changes, combat, and a late unit frame. Their reasons
  are in 02_COVERAGE.md, but only reaction, class and existence are on record
  (`docs/known-limitations.md:45-46`). Matrix: the event-driven table.
- **Fix kind:** doc.
- **Fix:** extend `docs/known-limitations.md`'s sweep bullet, and the scenario comment in
  `modules/Sim.lua:85-106`, with one line per feature saying why no step exists.
- **Files:** `docs/known-limitations.md`, `modules/Sim.lua` (comment only).
- **Characterization test:** none (doc only).
- **Smoke:** none.

## Phase 2 housekeeping (not fix rows)

- Register `docs/test-sim/` once in `docs/ARCHITECTURE.md`'s `## Documentation map`, beside the other
  frozen stores (`:222-225`), named as a directory (documentation-§3).
- Update `docs/testing.md`'s suite rows if a case file is added. Regenerate `docs/test-cases.md` and the
  README badge when the case count moves (testing-§5). TS-1 to TS-5 add five cases.
- Add the new smoke rows MODES-10 to MODES-14 to the Index range (`docs/smoke-tests.md:19`) and to
  `## Pending sign-off`.

## Trade-offs

- **One data set against many states.** Test mode keeps its single `20–25` placeholder, which is what
  a player positions and styles against. The two missing states go to the sweep (TS-4, TS-5) rather
  than to state words, because the box and the launcher drive Test mode and cannot pick a state.
- **Overflow without noise.** n/a: no surface truncates. Per-plate instances grow with the plates.
- **Determinism.** Fixed steps (`EXTRA_YD`, one `unknown` step) keep the sweep identical on every run,
  client and character, so MODES-6 and MODES-13/14 can be signed off. That rules out edge-derived
  steps.
- **A scenario against a suite case.** Spent on the two states a player meets live and would want to
  see: the dead zone or close band, and unknown. Combat-only and engine paths stay as cases (R33-R35).
- **Per-client scenarios.** The sweep stays on both clients. TS-4's 7 yd step is harmless on a set
  with no 5–8 band, because it reads the same band as 5 or 10.
- **Test churn.** `tests/test_modes.lua:502`, `:552` and `:631` change, as listed on each row.
  MODES-4's Result is cleared. MODES-6 keeps its sign-off.

## Side findings (reported, left alone)

- **S-1:** `docs/settings-rework/` (written today by the settings rework) is not named among the frozen
  stores in `docs/ARCHITECTURE.md`'s `## Documentation map` (`:222-225`). documentation-§3 names each
  frozen store once. This is a doc-map miss, not a preview surface. Low.

## Upstream items

- **LibKa0s, the Sim document (v1.129.0, `version-7.3.12.5-docs.md`):** H5 and the enforcement table let a
  host's `refusal` cover only "the world rules that apply to it", and H7/C.11 still say slash-only with
  no launcher entry. Both contradict preview-mode (v2.99.0, and the refusal list). Recorded as a
  library gap in `Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/gaps/RangeMaster.md`.
  No local patch.

## Deferred carry-overs

None. This is the first `docs/test-sim/` bundle, and the last release answer (2026-11-18) was
*Current*.

## Open decisions

| ID | Question | Recommendation |
|---|---|---|
| D1 | TS-2: conform (refuse in an instance and in a group) or ratify a deviation? | Conform |
| D2 | TS-5: a sweep step or a `/rm test unknown` state word? | A sweep step |
| D3 | Which rows to take now? | All six: TS-1 to TS-3 are MUST findings, TS-4 and TS-5 are cheap additions to one file, TS-6 is two doc lines |
| D4 | TS-5: where does the unknown step go? | At the end, before `end` |

Calls made without asking: the 7 yd value (it sits inside every shipped 5–8 band), the label
*Range unknown*, the refusal wording, the new smoke IDs MODES-10 to MODES-14, and keeping MODES-6's
sign-off.
