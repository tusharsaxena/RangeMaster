# Test and sim mode re-look, 2026-12-16: fix list

Three rows, ranked by priority. Each closes cells in 02_COVERAGE.md and applies to both clients (the
fader, the strip and the stand-in are client-neutral). In Phase 2 the test named on each row is written
first; where the fix is additive it must fail before the fix lands (testing's characterization and
cannot-fail sections). Every new smoke row starts with a blank `Result:`.

All three rows are on the window and display fade (FF-2, 8be9d79), the one feature the release adds
since `2.0.0-release` that no re-look has seen. The 2026-12-14 rows on RM-10 and RM-14 all landed and
still hold (02_COVERAGE.md). The whole-addon walk found no gap on an older, unchanged feature.

## Owner approval

The owner's instruction for this run, given in the Ka0sAddonsCommonTasks conversation that started it
(2026-12-16): *"update test/sim mode data (we'll be releasing changes soon) for all addons that support
it"*. Under it, the run lead approved:

- every P1 row;
- every P2 or P3 row that closes a gap on a feature changed since `2.0.0-release`, whatever its fix
  kind: test-mode data, a held state word, a scenario or step, a characterization case, a smoke row or
  a doc line;
- every row only about an older, unchanged feature is DEFERRED for the owner (there are none).

| ID | Priority | Feature | Decision |
|---|---|---|---|
| TS-1 | P1 | FF-2 fade: the strip during a preview's fade-out | **APPROVED** |
| TS-2 | P1 | FF-2 fade: the All nameplates stand-in | **APPROVED** |
| TS-3 | P3 | FF-2 fade: live-mode cases and a smoke row for the preview toggles | **APPROVED** |

The open decisions were made by the run lead and are recorded at the end of this file.

## P1: wrong or unsafe

### TS-1: A preview's displays fade out with no marker

- **Evidence:** `modules/Container.lua:761-785` (`showStrips`) hides every strip as soon as `preview`
  is nil. Ending Test mode or a sweep then redraws each instance (`restage` → `redraw` → `Render` →
  `present` → `setShown(false)`), and the root fades out over the General > Window fade-out duration
  (0.2 s default, up to 1 s), still drawing the placeholder `20–25` or the sweep's last step, with
  **no strip**. A scratch probe under `W.FadeMode("live")` measured it: `FadeIsFading == "out"`, alpha
  0.5 after 0.1 s, the number `20–25`, `strips.test:IsShown() == false` (01_INVENTORY.md 1.1).
  - Matrix: D2 `T✗`, D3 `S✗`.
  - Standards: preview-mode, *A test mode MUST say so on the display* (the marker in every state that
    shows placeholder data) and *Where the strip sits*; standalone-windows, *Fading in and out* (the
    display fades as one unit). The strip is built as a child of the root (`KW.TestStrip(inst.frame,
    …)`, `:746`), so left shown it fades with the display and goes with its real Hide.
- **Fix kind:** a standard finding, fixed in the renderer's strip path (no data change).
- **Fix:** when the preview ends, an instance whose root is fading out keeps the strip of the preview
  that just ended until the root's real Hide.
  - `showStrips` takes the kind that ended (`SetPreview` remembers the previous `preview`) and, for an
    instance with `inst.fader` and `fader:IsFading() == "out"`, leaves that kind's strip shown.
  - Any later show of the root while no preview runs (a reversal by a live show mid-fade, the unit
    arriving) hides it at once: `setShown(inst, true)` with `preview == nil` calls `showStrips`.
  - A root parked mid-fade (`Instance:Hide`) hides its strips.
  - The *THE FADE* and *THE PREVIEW MODES* header paragraphs of `modules/Container.lua` say that the
    strip rides a preview's fade-out.
- **Files:** `modules/Container.lua`, `tests/test_modes.lua`, `docs/data-flow.md` (the preview's end),
  `docs/smoke-tests.md`.
- **Characterization test:** `modes: test_preview_end_keeps_the_strip_through_the_fade_out — ending
  Test mode or a sweep leaves the display's strip on until its fade-out ends, and a live show mid-fade
  takes it off`. With no target and a target container, under `W.FadeMode("live")`, it asserts:
  - After `NS.SetTestMode(false)`, `W.FadeIsFading(f) == "out"` and `inst.strips.test:IsShown()`.
  - After `W.FadeStep(0.5)`, the root is hidden.
  - The same for a sweep's stop with `inst.strips.sim`.
  - Test mode off again, then the target appears mid-fade: the fade reverses and the strip is hidden
    at once (live data, no marker).
  - **Red under today's code:** the strip is hidden on the fade-out's first frame.
- **Test churn:** `tests/test_modes.lua:236` asserts the strip hidden after Test mode off. Under the
  kit's instant fade the root is hidden at once, so the strip goes with it and the case holds; its
  message is reworded to say so.
- **Smoke:** a new **MODES-17**, *The marker leaves with the display*. Set both fade durations to 1.0.
  With no target, tick **Test mode**, then untick it: each container fades out still wearing the amber
  strip, and both go together. `/rm sim`, let it walk, then stop it: the same with the cyan strip. Tick
  Test mode, untick it and select a target while a display fades: it climbs back with no strip. Put
  the durations back. **Fail:** a display fading out bare, or a strip left on a live display.
  Clients: both.

### TS-2: The All nameplates stand-in blinks out when a preview or the unlock ends

- **Evidence:** an All nameplates container gets one screen stand-in in the main pool while every
  container shows (`wanted`, `modules/Container.lua:988-990`). It fades in like any root. When the
  preview or the unlock ends, `restage` runs `releaseStale(pool, wanted)` (`:1096`), and the park
  (`Instance:Hide`, `:175-178`) finishes any fade and hides at once. A scratch probe measured
  `FadeIsFading == nil`, `IsShown() == false` and `Container.Get(id) == nil` on the call that ended
  Test mode, while every other container faded out beside it.
  - Matrix: D6 `T✗`, `U✗`, `S✗`.
  - Standards: preview-mode, *A display fades in and out* (MUST from the v1.134.0 re-vendor: a test
    or sim mode and an unlock are named as starters); anti-pattern #134. FADE-2's *a container you
    disable or delete goes at once* covers a player's delete, not a preview ending.
- **Fix kind:** a standard finding, fixed in the renderer's release path (no data change).
- **Fix:** when `restage` finds a stand-in no longer wanted while its root shows, it fades it out
  through `setShown(inst, false)` and parks it at the root's real Hide.
  - The park is a one-time `OnHide` hook on the pooled root that releases the keyed instance if it is
    still marked leaving. The fader has no completion callback; see *Upstream items*.
  - A preview or unlock that starts again during that fade-out finds the leaving instance active,
    clears the mark and reverses the fade: no second instance, no pop.
  - Disable, delete and the stand-down still park at once, as FF-2 decided.
  - The *THE FADE* header names the stand-in.
- **Files:** `modules/Container.lua`, `tests/test_fade.lua`, `docs/smoke-tests.md`.
- **Characterization test:** `fade: an All nameplates stand-in fades out when the preview or the
  unlock ends, and a restart mid-fade brings the same one back`. Under `W.FadeMode("live")`, it asserts:
  - After `NS.SetTestMode(false)`, the stand-in's root is still shown with `W.FadeIsFading(f) == "out"`,
    and with its amber strip (with TS-1).
  - After `W.FadeStep(0.5)`, `Container.Get(id) == nil` and the root is hidden with no fade running.
  - Test mode on again mid-fade: `Container.Get(id).frame == f` and `W.FadeIsFading(f) == "in"`.
  - The same for the unlock's re-lock.
  - **Red under today's code:** the stand-in is gone on the call that ends the mode.
- **Test churn:** `tests/test_fade.lua:181` (*a container released mid-fade finishes its fade before
  it is parked*) still holds: a release parks at once. Its title gains *(disable, delete,
  stand-down)* so that the two cases do not read as contradicting each other.
- **Smoke:** folded into **MODES-17**: with an **All nameplates** container enabled and the durations at
  1.0, untick Test mode, and also lock after `/rm unlock`. Its stand-in fades out with the others
  instead of vanishing. **Fail:** the stand-in vanishing at once, or popping back.
  Clients: both.

## P3: depth

### TS-3: No live-mode case or smoke row reverses a preview toggle mid-fade

- **Evidence:** standalone-windows, *Fading in and out*, *Testing*: each toggle the addon routes
  SHOULD carry one `W.FadeMode("live")` case pressed twice inside a fade-out. `tests/test_fade.lua:137`
  does this for the visibility rule only. Test mode, a sweep (stop, then start) and the unlock (lock,
  then unlock) each fade every container, and none has a live-mode case. FADE-3 checks Test mode twice
  quickly in game. No row checks a sweep or the unlock reversed, or the unlock's fades at all.
  - Matrix: D1, D4 and D5 (the sweep and the unlock).
- **Fix kind:** suite-only cases and a smoke row.
- **Fix:** none in code. The cases pin today's reversal: `restage` → `present` → `setShown(true)` →
  `fd:SetShown(true)`.
- **Files:** `tests/test_fade.lua`, `docs/smoke-tests.md`.
- **Characterization test:** `fade: Test mode, a sweep and the unlock each reverse a container's
  fade-out from its alpha when pressed again mid-fade`. For each of the three toggles, with no target,
  under `W.FadeMode("live")`, it turns the mode on and finishes the fade-in. It then turns the mode off
  and steps 0.1 s, so `FadeIsFading == "out"` and the alpha is between 0 and 1. It turns the mode on
  again and asserts:
  - `FadeIsFading == "in"`.
  - The root is never hidden.
  - The same instance is drawn (`Container.Get(id).frame == f`).
  - The root ends at its resting alpha.
  - **Red under:** a preview path that re-acquires or parks the instance on a mode edge, or one that
    shows the root with a bare `Show` (the fade would restart from 0 or blink).
  - It pins existing behavior, so it is expected to pass before any change. That is why the row sits
    at P3.
- **Smoke:** a new **FADE-10**, *Previews reversed mid-fade*. Set both durations to 1.0, with no target.
  - `/rm sim`, then stop it and start it again while the containers fade: they climb back with the cyan
    strip, never vanishing.
  - `/rm unlock`: every container fades in with its drag strip. `/rm lock`, then `/rm unlock` while
    they fade: the same.
  - Put the durations back.
  - **Fail:** a display hiding and popping back, or restarting from nothing.
  - Clients: both.

## Phase 2 housekeeping (not fix rows)

- The case count moves by three (TS-1, TS-2, TS-3 each add one). Regenerate `docs/test-cases.md` and
  the README Tests badge (testing).
- Add MODES-17 and FADE-10 to the Index ranges (`docs/smoke-tests.md:32` for FADE, `:19` for MODES) and
  to `## Pending sign-off`, with blank Results.
- `docs/test-sim/` is already in `docs/ARCHITECTURE.md`'s Documentation map; nothing to add.

## Trade-offs

- **One data set against many states.** No data set changes and no state word is added: both P1 rows
  are about what the existing placeholder and sweep look like as they leave, not about what they draw.
- **Overflow without noise.** n/a: the fade does not change what a display holds.
- **Determinism.** Unchanged. The fade's timing is the player's setting. The cases step the fader with
  `W.FadeStep`, and the smoke rows set 1.0 s so the eye can follow.
- **A scenario against a suite case.** No new scenario or step. The fade runs on the preview's own
  start and stop, which the sweep already makes, so a step would add nothing to watch. The gaps are in
  the renderer (TS-1, TS-2) and in what nothing pins (TS-3).
- **Per-client scenarios.** The sweep stays on both clients; nothing here is client-gated.
- **Test churn.** `tests/test_modes.lua:236` (message only) and `tests/test_fade.lua:181` (title only).
  No pinned step count or data row moves.

## Side findings (reported, left alone)

- **S-1:** `docs/smoke-tests.md`'s ANCHOR results table leaves ANCHOR-17, -18 and -19 blank in both
  client columns (`:1195-1197`), while each check's own line reads *Result: pass (owner-marked
  2026-12-16)* (73c50e1). `## Pending sign-off` (`:1273` on) still lists rows the owner marked passed,
  such as FADE-1..9 at `:1326`. This is record drift from R9-SMOKE, not a test/sim gap. A smoke-record
  pass owns it. Low.
- **S-2 (carried from 2026-12-14):** `modules/Anchors_Frame.lua:58`'s debug line still says *hidden
  until it appears* while a preview shows the container at its screen point. It is debug-console only.
  Low.

## Upstream items

- **LibKa0s (enhancement, not a defect):** the fader (`WidgetsFade.lua` minor 1) has no completion
  callback, such as an `onHidden` in `spec` or a `fader:OnHidden(fn)`. A pooled display that must fade
  out before it goes back to its pool has to hook its own root's `OnHide` (TS-2's local route).
  standalone-windows, *What does not fade*, already tells a pooled frame to `Finish()` before its pool.
  A callback would give the other direction, *fade, then park*, one shape across the collection. TS-2
  does not wait on it.
- **WowAddonStandards (wording):** preview-mode, *A display fades in and out*, could say in words that
  a display's marker (strip, tagged handle or in-text tag) stays on it through the fade-out that ends
  a test or sim mode. The marker rule's *every state that shows placeholder data* already binds it
  (TS-1), but a host that hides its strips on the mode edge, as this one did, meets the fade rule and
  misses the marker one. File it for the next harvest.

## Deferred carry-overs

None. The 2026-12-09 bundle's six rows and the 2026-12-14 bundle's four rows all landed (their
`04_PLAN.md` ledgers). The last release answer (`docs/automated-tests/20261211-001128/ANALYSIS.md`)
was *Refreshed*.

## Open decisions, made by the run lead

No one was available to answer. Each call below is the recommendation the command would have offered,
and the owner can reverse it at review.

| ID | Question | Call |
|---|---|---|
| D1 | Which rows to take now? | All three. Each closes a gap on the fade, a feature changed since `2.0.0-release`, so each is approved under the owner's instruction. |
| D2 | TS-1 and TS-2: P1 or P2? | P1. Each is a MUST on a preview surface: the marker, and the display fade bound at the v1.134.0 re-vendor. The command's P1 class names a missing marker and a MUST finding on a preview surface. |
| D3 | TS-1: hide the strip at once and fade nothing, or keep it through the fade-out? | Keep it. The strip is a child of the root, so it fades with it as one unit, which is what standalone-windows asks. Hiding the display at once on a preview edge instead would break the fade rule. |
| D4 | TS-2: wait for a LibKa0s completion callback, or hook `OnHide` locally? | Hook `OnHide` locally. The defect is the host's release path, not the library's. The callback is filed as an enhancement, and TS-2 can move to it later in one place. |
| D5 | TS-2: should disable and delete fade too? | No. FF-2 decided that a container the player disables or deletes goes at once (FADE-2), and the stand-down parks everything at once. Only a preview's or the unlock's end fades the stand-in out. |
| D6 | New smoke IDs | MODES-17 (TS-1, with TS-2's step) and FADE-10 (TS-3), the next free numbers in each section. |
| D7 | Scenario names and state words | None new. The one scenario stays `sweep`, and Test mode takes no state word. |
