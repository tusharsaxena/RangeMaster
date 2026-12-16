# Test and sim mode re-look, 2026-12-16: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.31.2), run on branch
`feat/2026-12-16-pre-release` at ce6ac10 (the merge of `feat/2026-12-16-owner-feedback-r9`). Read-only on
addon code.

**Why now.** The owner asked, on 2026-12-16: *"update test/sim mode data (we'll be releasing changes
soon) for all addons that support it"*. The release carries everything on `master` since the tag
`2.0.0-release`.

**What the release adds** (`git log 2.0.0-release..HEAD`, read with the feature commits' diffs):

| Commit | Change | Player-visible? | Earlier re-look |
|---|---|---|---|
| 83fedd4 RM-10 | Unit frames from ElvUI and Shadowed Unit Frames | yes | 2026-12-14 (TS-3, landed 186ccf8) |
| 4c5146f RM-14, 2532557 RM-REV | The spell chip list editor, one list per class | yes | 2026-12-14 (TS-1, TS-2, TS-4, landed 48a5e31, 3e5c040, 0a3f2a5/8d1e7c8) |
| 50414ad RV-RM | LibKa0s v1.132.0; `skin.pickerSeen` survives General's Defaults (PANEL-5); the no-real-name wrap (MODES-15) | yes (PANEL-5) | not a test/sim surface |
| 6a209a3 RV133-RM | LibKa0s v1.133.0: the debug console's minimize mark and fold (DIAG-7) | yes, library-drawn | not a test/sim surface |
| a3864a0 FF-1, **8be9d79 FF-2**, 3a3c692 FF-3, 8c459f9 FF-REV | LibKa0s v1.134.0 and **the window and display fade**: General > Window, every screen container's show and hide through the fader (visibility, Test mode, Sim mode, the unlock), the preset picker and the band set dialog fading, the library's windows (console, copy window, sim step panel) fading at the addon's config | **yes** | **none: this is the focus** |
| b17e811 R8B-RV1 | LibKa0s v1.135.0 (the Lock frame row's tooltip, library-drawn); quirks blocks restamped | marginal | not a test/sim surface |
| 73c50e1 R9-SMOKE | the owner marked every check since 2.0.0-release passed | no | n/a |

So RM-10 and RM-14 were re-looked two days ago and every row landed. **The one feature the release adds
that no re-look has seen is the fade (FF-2)**, and it changes how every preview display arrives and
leaves. The rows below are that feature's, plus a re-check that the 2026-12-14 rows still hold. The
inventory of test and sim data (groups A to H) covers the whole addon.

**Inputs read.**

- The standard, fetched from raw GitHub (`standards/STANDARDS.md` and its Sections list):
  **v2.134.0 (2026-12-16)**. Read whole: `preview-mode`, `standalone-windows` (*Fading in and out*),
  `options-ui` (§15, §24), `anti-patterns` (#97, #112, #118, #126, #128, #134), `testing`,
  `client-quirks`; the other neighbors the command names were fetched and grepped for the fade and the
  preview.
- The Sim document at the vendored tag: LibKa0s **v1.135.0** (root `CLAUDE.md:39`); `Sim.lua` minor 9,
  `SimTimeline.lua` 3, `SimPanel.lua` 13, `SimPanelRender.lua` 8, so
  `git -C ../LibKa0s show v1.135.0:docs/api/Sim/version-9.3.13.8-docs.md`. Its one change at 9.3.13.8
  is that the step panel fades (*What changed at this version: the step panel fades*), which the host
  owes nothing for.
- `docs/ARCHITECTURE.md` → `## Documented deviations`: two rows (skinning-§9, options-ui-§14), neither on
  a preview, sim or fade surface.
- The last release answer: `docs/automated-tests/20261211-001128/ANALYSIS.md:64`, *Refreshed*. The
  last deep re-looks: `docs/test-sim/2026-12-09/` (six rows, all landed) and `docs/test-sim/2026-12-14/`
  (four rows, all landed: its `04_PLAN.md` ledger). Nothing was deferred by either.
- Clients: `roster_clients.py RangeMaster` answers **`retail+forever`**.

## 1.1 What the fade changes on the preview displays

Source: `modules/Container.lua` (*THE FADE* header `:127-135`, `setShown` `:271-284`, `present`
`:788-802`, `showStrips` `:761-785`, `restage` `:1094-1108`, `releaseStale` `:999-1011`), the fader
`libs/LibKa0s/WidgetsFade.lua` (minor 1), `tests/test_fade.lua`, smoke FADE-1..9.

| Row | Feature or state | Source |
|---|---|---|
| D1 | A container fades in when Test mode starts, the amber strip on it from the first frame (the strip is a child of the root, `KW.TestStrip(inst.frame, …)`, so it fades with it) | `present` (`:788-802`) → `setShown(true)`; `showStrips` |
| D2 | A container that its rules now hide **fades out when Test mode ends**, still drawing `20–25` until the fade's real Hide | `restage` → `redraw` → `Render` → `present` → `setShown(false)` |
| D3 | The same two edges for a sweep: fading in with the cyan strip at `/rm sim`, fading out at its stop | `Preview.Refresh` → `Container.SetPreview` (`modules/Preview.lua:62-70`) |
| D4 | The unlock: every container fades in with its drag strip; re-lock fades out the ones whose rules hide them, the placeholder triple on the ones with no unit | `RefreshLock` → `restage`; `placeholderTriple` |
| D5 | A second press inside a fade-out (Test mode off then on, a sweep stopped then started, unlock then lock) reverses the fade from the current alpha, never hiding the display | the fader's REVERSAL; `inst.shown` is the logical state |
| D6 | An **All nameplates** container's screen **stand-in** (one instance in the main pool, `wanted` `:988-990`) fades in when a preview or the unlock starts, and **is parked when it ends** | `restage` → `releaseStale(pool, wanted)` → `releaseKeyed` → `Instance:Hide` (`:175-178`: `fader:Finish()` then park) |
| D7 | The per-plate instances: not routed, at once (C8) | `faderOf` `:262-268` |
| D8 | A preview draws at the resting alpha (Master opacity times the layout's), never flashing to full | `present` → `setAlpha(inst, 1)` then `setShown`; `restingAlpha` |
| D9 | *Fade windows and displays* off, or a 0 s duration: a preview shows and hides at once | `W.RegisterFade` (`core/RangeMaster.lua:28-35`) |
| D10 | Combat starting ends Test mode; the fader finishes every running fade-out at once | WidgetsFade's SECURE paragraph; `NS.EndModes` |
| D11 | The preset picker turns Test mode on and off (`settings/Presets.lua:270-303`) and fades itself | `testMode(on)` |
| D12 | The sim step panel, the debug console (with its fold, DIAG-7) and the copy window fade at the addon's config | library-drawn; `W.RegisterFade` |
| D13 | General > Window's three rows | `settings/General.lua` (`H.FadeRows`) |

**States walked per surface.** Amount, values and variety are unchanged by the fade (it animates
alpha only). Time is the new axis: start, mid and end of a fade-in and a fade-out, and a reversal. Mode:
Test mode, a sweep and the unlock each start and end a fade. Client: the fader is client-neutral.
Combat: a fade-out finishes at once when combat starts.

**Two measured departures.** A scratch copy of the tree (`git archive HEAD`, never the repo) ran two
probe cases under `W.FadeMode("live")`:

1. **D2/D3:** Test mode off with no target: `FadeIsFading` answers `out`, the root stays on screen at
   0.5 alpha after 0.1 s, the number still reads `20–25`, and **`inst.strips.test:IsShown()` is false
   from the first frame of the fade-out**. `showStrips` (`:761-785`) hides every strip the moment
   `preview` is nil, while the display it marks keeps fading for 0.2 s (default) to 1 s (the slider's
   top). The sweep's stop takes the same path (`Container.SetPreview(nil)`) and so drops the cyan strip.
2. **D6:** Test mode off with an All nameplates container: the stand-in is gone at once
   (`FadeIsFading` nil, `IsShown` false, `Container.Get(id)` nil). Every other container fades out
   beside it. The unlock's re-lock parks it the same way (`releaseStale` runs in every `restage`).

## 1.2 The inventory of test and sim data

Discovery by name and by code (the command's two greps over tracked files outside `libs/`,
`tests/_kit/` and `docs/`) found the same files as the 2026-12-14 bundle: `modules/Preview.lua`,
`modules/Sim.lua`, `modules/Anchors_Mockplate.lua`, `core/SkinSetup.lua`, `settings/Presets.lua`,
`modules/Elements_Number.lua` (`SAMPLE`, the width reserve, not drawn), and the suites below. The fade
added no data set; it changed how each one's display arrives and leaves.

### A. Test mode

- **Switch and handler:** `NS.SetTestMode` (`core/RangeMaster.lua:337`), driven by `/rm test`
  (`settings/Slash.lua:185-190`), the Master controls *Test mode* row (`settings/General.lua:109`), the
  launcher's entry (`core/LauncherSetup.lua:156-157`), the skin picker's eye (`core/SkinSetup.lua:213`)
  and the preset picker (`settings/Presets.lua:270`). Ended by combat start, its own switch, *Reset
  all settings* and the stand-down; refused in combat and while a sweep runs.
- **The one data set:** `NS.Preview.PLACEHOLDER = { "known", 20, 25 }` (`modules/Preview.lua:33`),
  fixed, session-only, read through `NS.Range.SetSource`. Chips answer through `NS.Range.ChipAsks`
  since the 2026-12-14 TS-1.
- **What it fills:** every enabled container, a missing frame or plate at its screen point, an All
  nameplates container through its stand-in (D6), each with the amber strip.
- **State words:** none (`on`, `off`).
- **New since the last re-look:** every show and hide it makes goes through the fader (D1, D2).

### B. The unlock preview

`/rm unlock` (or the Lock frame row) shows every container out of combat with its drag strip; one with
no unit draws the placeholder triple (`Container.lua:812-820`) and wears no TestStrip (the unlock is the
preview-mode exception; the drag strip is edit chrome). Since FF-2 the shows and the re-lock's hides
fade (D4), and the stand-in is parked at once on re-lock (D6).

### C. The simulator

Unchanged since 2026-12-14 apart from TS-1's chip predicate: `modules/Sim.lua`, on LibKa0s-Sim-1.0
minor 9. The seam wraps an empty table; `refusal = Sim.Refusal` (combat, Test mode, an instance, a
group); `deliver` sends nothing; `stepDelay` 1 s; `panel.close = "session"` (`:258`). **One scenario,
`sweep`**, on both clients: 25 steps (`distance` 0 … 50 … 0, `unknown`, `end`). Its start and stop now
fade every container in and out (D3); its step panel fades by the library (D12).

### D. One-shot previews and showcases

The skin picker's preview is Test mode itself. The nameplate stand-in (`modules/Anchors_Mockplate.lua`)
draws beside an own-plate container while unlocked and is not routed through the fader (FADE-9, by
design: an anchoring aid). `media/screenshots/showcase.json` is project-page art, never loaded.

### E. Sample people

None drawn. Test mode and the sweep draw ranges and band labels; `tests/test_sample_names.lua` and
MODES-15 hold the no-name rule. No `Sample…`/`Mock…` literal outside `tests/`.

### F. Suites (fade-relevant cases)

| Case | What it asserts | Red if a preview's fade broke? |
|---|---|---|
| `tests/test_fade.lua:119` | a container shows and hides through the fader at its resting opacity (visibility rule) | Live visibility only; no preview |
| `tests/test_fade.lua:137` | a fade-out over time, reversed by a show mid-fade (visibility rule) | Same |
| `tests/test_fade.lua:162` | fade off / 0 s: at once | Same |
| `tests/test_fade.lua:181` | a container released mid-fade finishes its fade before it is parked | Pins the release-at-once that D6 is about |
| `tests/test_fade.lua:202` | a per-plate instance has no fader | D7 |
| `tests/test_fade.lua:229-326` | the preset picker (Test mode on at its open, `:251`) and the band set dialog | D11 |
| `tests/test_modes.lua:236` `test_test_mode_placeholders_all_containers` | every container shows `20–25` with its strip; after Test mode off each is hidden and its strip hidden | Under the kit's instant fade only: it asserts the end state, never the fade-out in between |
| `tests/test_modes.lua` (the sweep cases), `tests/test_sim_start_panel.lua` | the sweep's steps, the panel on every start route | Instant fade; no fade case |

**No case runs Test mode, a sweep or the unlock under `W.FadeMode("live")`.** So D2, D3, D5 and D6 are
pinned by nothing, and the two departures in 1.1 pass the suite.

### G. Smoke rows

| ID | What | Clients | Signed off |
|---|---|---|---|
| FADE-2 | a container fades in and out; `/rm test` fades every container in, `/rm test` again fades the hidden ones out | both | owner-marked 2026-12-16 |
| FADE-3 | reversed mid-fade; `/rm test` twice quickly | both | owner-marked |
| FADE-6 | the sim step panel fades | both | owner-marked |
| FADE-9 | per-plate instances and the preview nameplate do not fade; combat ends a fade-out | both | owner-marked |
| MODES-1, -5, -6, -14, -15, -16, CONT-21, ANCHOR-19 | Test mode and the sweep (earlier re-looks) | both | yes |

No row looks at the strip during a preview's fade-out, at the All nameplates stand-in leaving, or at a
sweep or unlock reversed mid-fade.

### H. Docs

`README.md` (Test mode and Sim mode paragraph; General > Window), `modules/Container.lua` headers
*THE PREVIEW MODES* and *THE FADE*, `modules/Preview.lua:1-20`, `docs/scope.md`, `docs/data-flow.md`,
`docs/settings-panel.md` (Window tab), `docs/known-limitations.md`, `docs/smoke-tests.md` (above). None
says what the strip or the stand-in does while a preview's displays fade out.

## 1.4 The client split

The fader, the strip and the stand-in are client-neutral; Test mode and the sweep are listed on both
clients. Every row has the same answer in the Retail and WoW Forever columns. **Currency:** the fade
adds no game-content id to any data set; nothing to check per client.

## 1.5 Secret values and combat

- The fade animates alpha only and reads its config through `FadeConfig`, which treats a secret field
  as missing. No render value reaches it.
- **The transition.** Test mode ends when combat starts and both modes refuse in it
  (`tests/test_modes.lua:49,63`; MODES-3, MODES-4). Since FF-2 the hides that ending makes are
  finished at once by the fader's combat edge (WidgetsFade, SECURE paragraph): no fade-out runs into
  combat, so the strip departure in 1.1 cannot reach combat. FADE-9 checks it in game.
- The chip reads in Retail combat are unchanged since 2026-12-14 (`tests/test_range.lua`, `T.secret`).

## 1.7 The baseline

At ce6ac10, through `~/.claude/dev-copilot/bin/ka0s-bounded`:

| Gate | Retail | WoW Forever (`KA0S_KIT_CLIENT=forever`) |
|---|---|---|
| `luacheck .` | 0 warnings / 0 errors in 125 files | (one run) |
| `lua tests/run.lua` | 987 passed, 0 failed, 1 skipped (988) | 987 passed, 0 failed, 1 skipped (988) |

Green: Phase 2 may run on it.
