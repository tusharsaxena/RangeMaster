# Candidates: LibKa0s v1.129.0 -> v1.130.0

Sources: `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0` (26 commits), the CHANGELOG v1.130.0 block (LG-01 to
LG-13, LG-REL), and the `Since` markers of the two consumed majors that moved, read in
`docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` (below, "Options 41 doc")
and `docs/api/Sim/version-8.3.13.6-docs.md` ("Sim 8 doc"), each against the page it supersedes, plus
`docs/api/testkit/version-73-docs.md` ("kit 73 doc"). The addon polish's `GAPS.md` (Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/`) names RangeMaster in the consumer lists of G-02, G-11, G-21, G-22, G-23 and G-36;
the run lead's ruling adopts every one of those, and anything else whose value clearly beats its cost.

The Options 41 instance member that put the parity gate red is a blocker, resolved in the re-vendor commit
(`01_DELTA.md` 3g), and is not offered here as optional. Its use at this addon's confirmations is B1, which the
standard makes a MUST from this re-vendor (options-ui-§2, *A host confirmation is refused in combat too*;
anti-pattern #132).

## Class A: reached the addon on the re-vendor alone (delivered, not offered)

- **OptionsComposeMaster 2** (G-11): the composed *Test mode* row declares `default = false`, so *Reset all
  settings* and the General page's *Defaults* end test mode (Options 41 doc `:87-92`). The bound writer is
  value-based (`core/RangeMaster.lua:312`). The test the consumer list asks for is B2.
- **OptionsCompose 22** wording (G-47, LG-05): the skin tooltips on the three composed Font blocks name "the General
  page > Skin" (CHANGELOG v1.130.0, LG-05). No quote to move.
- **OptionsFlow 4** (G-39, LG-09): the stray-row report. The 01 probe drew every tab and found no stray row.
- **The Sim document's host contract** (G-02, LG-01): docs only. The consumer list asks RangeMaster to re-check that
  its refusal covers combat, an instance and a group. It does (`modules/Sim.lua:171-174`, TS-2), so nothing is owed.
- **Kit 73 `SKIPPED_DIRS`** (G-23, LG-13): the prose gate now skips `docs/seed-research/`, `docs/test-sim/` and
  `docs/settings-rework/`. The host half (naming the store in the Documentation map) is B6.

## Class B: host change required

| # | Surface | Evidence | Files here | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | `O.RefuseInCombat(kind, subject[, subject2])` (Options 41, LG-07, G-37) | Options 41 doc `:40-46`, `:2752`; options-ui-§2; anti-pattern #132 | `settings/BandSets.lua` (Delete band set, and its header acts' private `H.__combatRefused` reach at `:809-812`), `settings/Containers.lua` (Delete container `:391-416`), `settings/General.lua` (Reset all settings `:69`, `:179-195`), `settings/Presets.lua` (Apply preset from the Presets tab `:52-82`, `:112`), `settings/OptionsSetup.lua` (the stub's inert mirror), `tests/test_surface_parity.lua` (the exemption leaves) | replaces host code (the private reach) and adds a refusal at four confirmations that accept mid-pull today | **adopt** (live defect; a MUST from this re-vendor). The slash verbs (`/rm delete`, `/rm preset`, `/rm resetall`) and the first-run preset window keep the addon's own rules |
| B2 | A *Reset all settings ends test mode* case (G-11's consumer list) | Options 41 doc `:92`; CHANGELOG v1.130.0, LG-03, *What a consumer owes* | `tests/test_modes.lua` | test only | **adopt** (closes the recorded gap; it proves the class A delivery here) |
| B3 | `O.PageHeader{ layout = "Flow" }` (OptionsHeader 2, LG-06, G-36) | Options 41 doc `:52-57`, `:2783`; `GAPS.md` G-36 consumer list ("RangeMaster (settings/BandSets.lua:886-905 SimpleGroup block)") | `settings/BandSets.lua` (`fitHeader`, `buildHeader`, `drawHeader`, `:866-914`) | replaces host code: the hand-built `SimpleGroup`, its sizing, its `OnSizeChanged` re-flow and its release | **adopt**: the library takes the bridge, including the explicit `Show` and the one-render-late release |
| B4 | Sim `d.panel.close = "session"` (Sim 8, SimPanel 13, SimPanelRender 6, LG-02, G-21) | Sim 8 doc `:20-46`; CHANGELOG v1.130.0, LG-02 ("BankLedger and RangeMaster MAY switch from `close = false`"); preview-mode, *The in-game simulator* (v2.129.0) | `modules/Sim.lua` (`:33-38`, `:252-256`), `tests/test_modes.lua`, smoke MODES-9 | changes behavior on the idle panel only: its close mark and Escape come back; a running session stays pinned exactly as now | **adopt**: RNG-3 accepted an idle pin only because `false` was the one pin on offer (the hand pin it replaced unpinned on the stop); `"session"` gives back what the player had before RNG-3 |
| B5 | Kit 73 `Kit.expose` carries the secret simulator; `Kit.installSecretType(env)` (LG-12, G-22) | kit 73 doc `:14`, `:22-23`, `:53-63`; `GAPS.md` G-22 ("Optional cleanup at next re-vendor ... RangeMaster") | `tests/run.lua:68-70`, `tests/test_compat.lua:48-58`, `:189-208` | test only | **adopt**: drop the hand threading, make the guard case unconditional, and shadow `type` where `core/Compat.lua:175`'s `IsSecret` guard could not be shown to matter (the simulator's `type` answers `table`, so the `type(v) ~= "number"` test hid it) |
| B6 | Name `docs/settings-rework/<date>/` in the Documentation map (G-23's consumer list) | documentation-§3 (v2.129.0), `## Documentation map`; CHANGELOG v1.130.0, LG-13; side finding TS-S-1 | `docs/ARCHITECTURE.md:222-225`, `tests/prose_waivers.lua:13-14` | docs and a test waiver | **adopt**: the map's frozen-store sentence names `docs/test-sim/` but not `docs/settings-rework/`; and the kit now skips `docs/seed-research/`, so the waiver on its `DIFF.md` suppresses nothing |
| B7 | `spec.needs` on the composers (OptionsCompose 22, LG-04, G-29) | Options 41 doc `:61-69`, `:4342`; options-ui-§21 *Dependent rows* (SHOULD) | `settings/Containers_Display.lua` (the Background and Dot `ColorPair`s, the three Font blocks) | additive wording on composed rows only | **decline, not now.** Every composed group on Display sits under a switch (*Show background*, *Show dot*, *Show number*, *Show band label*, *Show caption*), but so do the hand rows beside them (*Format*, *Shape*, *Size (px)*, the Caption rows), and none carries the tail except *Number and text on one line*. Tailing the composed half alone would leave each tab half done; the right change is one sweep of both halves with localized labels. G-29 does not name RangeMaster |
| B8 | `O.Section(ctx, label, { parent })` (OptionsWidgets 48, LG-08, G-38) | Options 41 doc `:32` | none | additive | **decline, never (as things stand).** Every `H.Section` here draws into the page scroll (`settings/BandSets.lua:498`, `settings/Containers.lua:451`, `settings/Presets.lua:103,120`, `settings/Containers_Display.lua:597`); there is no bespoke editor container to draw a heading into |

## Class C: whole-module adoption

| # | Major | Recommendation |
|---|---|---|
| C1 | `LibKa0s-Callout-1.0` minor 8, the call-out's `tag` line (LG-10, G-16) | decline, settled: this addon draws no call-out (the major is unwired, `01_DELTA.md` 3e), so a tag for one has no host |
| C2 | `LibKa0s-WaypointArrow-1.0` minor 4, `sampleStrip` (LG-11, G-20) | decline, settled: no waypoint arrow here |

The other unwired majors (TooltipBlock, ForeverDB, Recipes, Verdict, Toast, Feed, Charts, Export, IconBrowser) did
not move in this range, so they are not re-offered.
