# Test and sim mode re-look, 2026-12-16: coverage

Rows from 01_INVENTORY.md 1.1. Marks as the command defines them: `T` Test mode, `U` the unlock, `S:sweep`
the one scenario, `K:<file>:<case>` a headless case only, `M:<ID>` a smoke row, `—` not covered, `n/a`
with its reason. A `✗` after a mark means the source draws the row **wrongly**: the departure is
measured in 01_INVENTORY.md 1.1. Every row reads the same in the Retail and WoW Forever columns (the
fader, the strip and the stand-in are client-neutral; Test mode and the sweep are on both clients), so
the client pair is collapsed to one column per source.

## The fade on the preview displays (FF-2)

| Row | Feature or state | Test mode | Unlock | Sweep | Suites | Smoke |
|---|---|---|---|---|---|---|
| D1 | Fade-in at the preview's start, strip on from the first frame | `T` | `U` (drag strip) | `S:sweep#1` | — (instant only: `K:test_modes:236` asserts the end state) | `M:FADE-2` (Test mode) |
| D2 | Fade-out at Test mode's end, still drawing `20–25` | `T✗` (the strip goes at once) | n/a (no TestStrip unlocked) | n/a | — | `M:FADE-2` (does not look at the strip) |
| D3 | Fade-out at a sweep's stop, still drawing its step | n/a | n/a | `S:sweep#stop ✗` (the cyan strip goes at once) | — | — |
| D4 | The unlock's fades; the re-lock's fade-out of the placeholder | n/a | `U` | n/a | — | — |
| D5 | A second press inside a fade-out reverses it (Test mode; sweep stop/start; unlock/lock) | `T` | `U` | `S:sweep` | — (`K:test_fade:137` reverses a **visibility** fade only) | `M:FADE-3` (Test mode only) |
| D6 | The All nameplates stand-in leaves when the preview or the unlock ends | `T✗` (parked at once) | `U✗` (parked at once) | `S:sweep ✗` | `K:test_fade:181` pins a release finishing its fade, which is the at-once park | — |
| D7 | Per-plate instances not faded (C8) | n/a (no plate in a preview) | n/a | n/a | `K:test_fade:202` | `M:FADE-9` |
| D8 | A preview at the resting alpha, no flash to full | `T` | `U` | `S:sweep` | `K:test_fade:119` (visibility) | `M:FADE-2` |
| D9 | Fade off or 0 s: at once | `T` | `U` | `S:sweep` | `K:test_fade:162` (visibility) | `M:FADE-7`, `M:FADE-8` |
| D10 | Combat ends Test mode and finishes the fade-out at once | n/a (refused in combat) | n/a | n/a (refused) | `K:test_modes:63` (instant) | `M:FADE-9` |
| D11 | The preset picker turning Test mode on and off, and fading itself | `T` | `U` | n/a | `K:test_fade:229-300` | `M:FADE-4` |
| D12 | The step panel, the console (and its fold) and the copy window fading | n/a (library-drawn) | n/a | `S:sweep` (the panel) | library | `M:FADE-6`, `M:DIAG-7` |
| D13 | General > Window's rows | n/a (settings) | n/a | n/a | `K:test_fade:44-106` | `M:FADE-1` |

## The 2026-12-14 rows, re-checked

RM-10 (F1–F9) and RM-14 (C1–C15) were mapped on 2026-12-14 and all four of that bundle's rows landed
(48a5e31, 3e5c040, 186ccf8, 0a3f2a5 with 8d1e7c8). Re-checked at ce6ac10:

- `NS.Range.ChipAsks` is still read by both fake sources (`modules/Preview.lua`, `modules/Sim.lua`), so
  C7 and C8 are now `T` and `S:sweep`, pinned by `modes: test_preview_chip_matches_live` (MODES-16).
- C2, C9 and C12 are pinned by `modes: test_test_mode_draws_the_class_list` (CONT-21); F1–F3 by
  `frames: test_preview_on_elvui_and_suf` (ANCHOR-19); C5's sweep note by
  `settings: test_spell_chips_tab_names_the_sweep`.
- FF-2 routed these containers' shows and hides through the fader. That changes D1–D6 for them as for
  every container, and adds no row of their own.

No new gap on RM-10 or RM-14.

## Totals

| Count | Rows (both clients alike) |
|---|---|
| Drawn correctly by `T`/`U`/`S` | 8: D1, D4, D5, D8, D9, D11, D12 (sweep panel), and C1–C15 / F1–F9 from 2026-12-14 counted once as covered |
| Drawn, but wrong in a preview (`✗`) | 3: D2 (Test mode), D3 (sweep), D6 (Test mode, unlock, sweep) |
| Drawn, but no case or row pins the preview path | 3: D4 (no row), D5 for the sweep and the unlock (FADE-3 covers Test mode only; no live-mode case for any preview), D1 (no live-mode case) |
| `K` only | 0 |
| `n/a` in every preview column | 3: D7, D10, D13 |

## Event-driven features with no scenario step

| Feature | Step that would exercise it, or why not |
|---|---|
| A display fading in and out | Not a game event: the fade runs on the preview's own start and stop, which the sweep already makes. No step is owed; the gap is what the start and stop draw (TS-1, TS-2). |
| Combat ending a fade-out (D10) | Why not: the sweep refuses in combat and plays no combat edge (01_INVENTORY.md 1.5); a case and FADE-9 cover it. |

Nothing new is owed to the scenario list's "or why not" (preview-mode, *Kept current at every
release*, Coverage).

## The standards check

Against the fetched standard, **v2.134.0**. Rule text is cited, never copied. The addon vendors
LibKa0s v1.135.0, past the v1.134.0 re-vendor at which the fade rules bind.

| Rule | Finding |
|---|---|
| preview-mode, *A display fades in and out* (MUST from the v1.134.0 re-vendor; anti-pattern #134) | **Not met for the All nameplates stand-in (D6).** It is a screen display with a fader (`faderOf` routes every non-plate root), shown by a test or sim mode or the unlock, and its hide at the preview's end is a park that never fades: `releaseStale` → `releaseKeyed` → `Instance:Hide`, which finishes any fade and hides at once. The rule names "a test or sim mode, an unlock" as starters whose hide goes through the fader. FF-2's *a container you disable or delete goes at once* (FADE-2) is a deliberate carve-out for a player's delete, not for a preview ending. Fix-list TS-2. Every other container is compliant: its preview shows and hides go through `setShown` → `fd:SetShown`. |
| preview-mode, *A test mode MUST say so on the display* and *Where the strip sits*; the marker in every state that shows placeholder data | **Not met during a preview's fade-out (D2, D3).** For the fade-out's 0.2 s default (up to 1 s), the display is on screen drawing `20–25` or a sweep step with no strip, because `showStrips` hides the strip as soon as `preview` is nil. The strip is a child of the root and would fade with it (standalone-windows, *Fading in and out*: the display fades as one unit). The standard does not yet say in words that the marker rides the fade-out; the "every state that shows placeholder data" rule covers it. Fix-list TS-1; standard wording is an upstream item. |
| standalone-windows, *Fading in and out*, *Testing* (each routed toggle SHOULD carry a live-mode case pressed twice inside a fade-out) | **Partly met.** `test_fade.lua:137` covers the visibility rule. Test mode, a sweep and the unlock are routed toggles of the same displays, and none has a live-mode case. Fix-list TS-3. |
| standalone-windows, *A toggle reads the logical state* | Compliant: `setShown` compares `inst.shown`, the logical state, and `present` reads it. |
| standalone-windows, *A display with an opacity setting states its resting alpha* | Compliant: `restingAlpha` feeds the fader; a preview sets `setAlpha(inst, 1)` before showing (D8). |
| standalone-windows, *What does not fade* (C8) | Compliant: per-plate instances are not routed (`faderOf`), pinned by `test_fade.lua:202`. The unlocked preview nameplate (`Anchors_Mockplate`) is an anchoring aid and is left out by FF-2's decision. |
| standalone-windows, *A drag affordance … does not fade with its display* | Compliant: the drag strip shows and hides with the unlock; the re-lock's placeholder fades out without it (D4), which is the edit chrome's own rule. |
| options-ui-§24 (General > Window, registered with the fader) | Compliant: `H.FadeRows{ base = "general" }`, `W.RegisterFade` in `OnInitialize`. |
| preview-mode, *The in-game simulator* (refusals, no send, no SavedVariables, the step panel on every start route, anti-pattern #126; three surfaces on one handler, #112) | Unchanged since 2026-12-14 (`modules/Sim.lua` moved only by TS-1). Compliant. The Sim document at 9.3.13.8 changes only the panel's fade, which the host owes nothing for. |
| preview-mode, *Sample characters* (rules 1–6, anti-pattern #128) | n/a: no person drawn; MODES-15 and `tests/test_sample_names.lua` hold it. |
| preview-mode, *A minimized window keeps a marker* (the fold's own from v1.134.0) | n/a: no window of the addon's folds (FF-3, `docs/settings-panel.md`); the debug console's fold is the library's. |
| preview-mode, *Kept current at every release*: Coverage, Currency, Fidelity | Coverage: the table above. Currency: no game-content id added. Fidelity: every field the placeholder and the sweep feed is still read; no step sets a removed option or drives a vanished control; the sweep plays to its end headless (`tests/test_modes.lua`). The two departures above are marker and fade fidelity, not data. |
| testing (characterization first; a test that cannot fail) | `test_fade.lua:181` pins the at-once park on a release and will need its scope stated when TS-2 lands (a released instance still parks at once; a preview's stand-in fades first). |
| localization, savedvariables | Compliant: no new string or store; the fade's three keys live in the profile (options-ui-§24). |
| documentation | `docs/test-sim/` is registered in `docs/ARCHITECTURE.md`'s Documentation map since 2026-12-09. |
