# 02 Candidates: LibKa0s v1.131.1 -> v1.132.0

Sources: the CHANGELOG v1.132.0 block (`git -C ../LibKa0s show v1.132.0:CHANGELOG.md`, lines 13-75) and the
new documents under `docs/api/` for each moved major.

## A. Delivered on the copy (no host change)

- **A1, Perf minor 19:** `/rm perf` captures record `client` and print a `client:` line; on WoW Forever the
  `who:` line names the whole character. CHANGELOG v1.132.0, *A perf capture names its client* (line 34).
- **A2, Test kit revision 75:** `T.assertNoRealName`, `T.guardRealName` and `T.REAL_NAME` are available to
  this addon's suites. `docs/api/testkit/version-75-docs.md`.
- **A3, WidgetsFramePick keyboard hand-on and the other LK-REV fixes:** reach this addon only if it adopts
  the picker (B2); nothing to do.

## B. Host change required

- **B1, the sample "you" (Sim minor 9, LibKa0s#138):** draw `Sim.SampleYouAs(nil, classFile, spec)` where test
  or sim data names the player, and wrap the fixture in `T.assertNoRealName`. Evidence:
  `docs/api/Sim/version-9.3.13.7-docs.md:20-41`. Files: none to change in code (see 03); one guard case in
  `tests/test_modes.lua`. Additive. Recommendation: adopt the guard; there is no drawn name to swap.
- **B2, `W.FramePick` (WidgetsFramePick minor 1):** replace `modules/FramePicker.lua` (208 lines) with the
  library's picker. Evidence: CHANGELOG v1.132.0 line 52; `docs/api/Widgets/version-32.4.7.19.3.8.8.8.5.2.3.1-docs.md`.
  Files: `modules/FramePicker.lua`, `settings/Containers_*` (the Pick button), its tests. Replaces owned
  code. This addon's picker confirms with **Enter** because a click would also reach the frame under the
  cursor (`modules/FramePicker.lua:14-18`: picking PlayerFrame would target the player, an action button
  would cast); the library's picks on a **left-click**. Recommendation: not now.
- **B3, the minimize mark and `W.Fold` (WidgetsHeader minor 5):** this addon's only header strip is the band
  set dialogs' close mark, a modal that has nothing to fold. Recommendation: never for those dialogs; the
  per-addon HUD rollout is a separate follow-up issue in the run's M4.
- **B4, a muted tab (OptionsTabs minor 19):** no tab here stands for a section with its own on/off switch.
  Recommendation: never.
- **B5, SkinEUI `borderInset` / `hover`:** this addon passes neither to `S.Checkbox`. Recommendation: never.

## C. Whole-module adoption

None: every major in the payload that this addon could use is already looked up (3e), and no major is new.
