# Summary: LibKa0s v1.129.0 to v1.130.0 (the 2026-12-09 addon polish, LG follow-up)

- **Delta.** The base is v1.129.0. The CLAUDE.md provenance line names it and the payload matched it. The new tag
  is v1.130.0 (commit b59690cd, pushed). Eleven files moved a minor (`01_DELTA.md` 3c): Options 41,
  OptionsWidgets 48, OptionsFlow 4, OptionsHeader 2, OptionsCompose 22, OptionsComposeMaster 2, Sim 8,
  SimPanel 13, SimPanelRender 6, Callout 8 and WaypointArrow 4. The kit moves from revision 72 to 73. No file was
  added or removed, and no `NEEDS_*` floor rose. Neither a base correction nor a span bundle was needed.
- **What arrived for free.** The composed Test mode row's `default = false` (OptionsComposeMaster 2), so Reset all
  settings and General's Defaults now end test mode. Also the Compose 22 wording, OptionsFlow 4's stray-row reports
  (a probe over every tab found none here), and the kit's US-English gate skipping `docs/test-sim/`,
  `docs/settings-rework/` and `docs/seed-research/`.
- **Copied.** Both payloads came whole from `git -C ../LibKa0s archive v1.130.0`. The tag's `prune-icons.lua` kept
  the 15 declared icon files and removed the rest, along with `media/sounds/` (there is no sounds line). The
  provenance line rolls to v1.130.0. The `LibKa0s icons:` line under it and the README credits are unchanged. The
  working tree is CRLF, as `.gitattributes` declares.
- **Re-pins.** No suite pins a moved minor or the kit revision. The prose pins in `DEPENDENCIES.md`,
  `docs/ARCHITECTURE.md` and `docs/testing.md` move to v1.130.0 / kit 73.
- **Blockers.** One, found at the gate. The Options library-absent stub owed `RefuseInCombat`
  (`tests/test_surface_parity.lua`). The re-vendor commit `ac6e95e` exempted it, because the member had no caller
  yet. B1 added the inert mirror and dropped the exemption.
- **Adopted.** In order:
  - B1 (`eb38b9d`): `O.RefuseInCombat` at the four settings-page confirmations. Each accepted a Yes mid-pull before
    (options-ui-§2, anti-pattern #132, G-37). The slash verbs and the first-run window keep their own rule.
  - B2 (`754550e`): the *Reset all settings ends test mode* case (G-11).
  - B6 (`4c56a54`): the Documentation map names `docs/settings-rework/`, and the dead seed-research prose waiver
    goes (G-23, settling side finding TS-S-1).
  - B5 (`b7e8ff4`): the kit's secret simulator is read off `Kit.expose`, and `installSecretType` makes the form
    guard's case able to fail (G-22).
  - B3 (`f64924b`): the Band sets header is drawn in `O.PageHeader`'s own Flow group, retiring the hand-built
    bridge (G-36).
  - B4 (`cc6c4f3`): Sim `close = "session"`. The idle step panel gets its close mark and Escape back (G-21).
- **Declined.**
  - B7, composer `needs`: not now. It is side-findings row `RV130-1` in Ka0sAddonsCommonTasks
    `docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/RangeMaster.md`, because the run makes no GitHub writes.
  - B8, `Section{parent}`: never, since there is no bespoke editor container here.
  - C1, Callout `tag`, and C2, WaypointArrow `sampleStrip`: never, since neither library is wired.
- **Gate.** Run after each commit, in the foreground:
  - `ka0s-bounded luacheck .`: 0 warnings / 0 errors in 122 files.
  - `ka0s-bounded lua tests/run.lua`: green under both the Retail profile and `KA0S_KIT_CLIENT=forever`. The count
    went 927 at the re-vendor, 932 after B1, 933 after B2 and 934 after B3. The final run under both profiles was
    934 passed, 0 failed, 1 skipped, 935 total.
  - `pytest tools/seeds`: 23 passed.
  - Every authored file is under the 1500-line cap. The largest is `tests/test_range.lua`, at 1343 lines.
- **Smoke owed (Results blank).** COMBAT-2, a confirmation's Yes in combat (new). BANDS-18, amended for the
  library's header group. MODES-9, rewritten for the session pin; its earlier pass was of the idle pin it
  replaces. MODES-12 is worth a re-run too, because the idle panel's Escape now unticks the Sim mode box.
