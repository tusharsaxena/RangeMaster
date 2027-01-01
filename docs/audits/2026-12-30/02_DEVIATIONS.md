# 02 — Deviations: Ka0s Range Master

Audited against Ka0s WoW Addon Standard **v2.153.1**. Prefix `RM-`. Grades follow `AUDIT.md` step 5: impact,
not rule strength; each row names the rule's strength beside its grade.

**Verdict: minor deviations.** One of them, RM-26, is a Medium MUST, which releasing-§2.B17 blocks on.

## Tally

| Basis | High | Medium | Low | Info | Total |
|---|---|---|---|---|---|
| **Headline: root deviations only** | 0 | 1 | 5 | 0 | **6** |
| Total, including `derived from` dependents | 0 | 1 | 6 | 0 | **7** |

MUST failures: **6** roots, 6 including dependents. SHOULD failures: 1 (RM-30a, a dependent).

## Deviations

| ID | Section | Grade | Strength | Description | Fix direction |
|---|---|---|---|---|---|
| **RM-26** | slash-commands-§7 (*No SavedVariables write originates from a game event*) | **Medium** | MUST | A disabled Range Master can still write `db.global.skinNotice` a few seconds after login. `OnEnable` queues the first-run job in either state (`core/RangeMaster.lua:85`); its idle moment follows `PLAYER_ENTERING_WORLD`, and `NS.MaybeShowSkinNotice`'s stood-down branch (`core/SkinSetup.lua:348`) calls `O.SkinNotice(nil, noticeStore, true)`, which records the version when another Ka0s addon has claimed the notice. Reproduced: 0 writes before, 1 after (E3). `tests/test_disabled.lua` forgets the queued job in its baseline, so no case sees it. | Return from the stood-down branch without calling the library, and pin it with a case. |
| **RM-03** | slash-commands-§7 (step 8), testing-§12 | Low | MUST | *Recurs, narrowed.* Step 8 asserts Locked, Test mode and Sim mode grayed (`tests/test_disabled.lua:576`), never the fourth gated entry, *Open skin selector*, which the descriptor turns on (`core/LauncherSetup.lua:141`). The entry itself is gated by the library, so only the proof is missing. | Assert that entry grayed, and click it. |
| **RM-27** | options-ui-§27, documentation-§3 | Low | MUST | `docs/settings-panel.md` ends at `## The launcher` (`:263`). The `## Fixed by design` register, required in every addon since v2.138.0, is absent. | Add the section with its six-column table. |
| **RM-28** | automated-tests-§4, performance-§10, anti-pattern #53 | Low | MUST | All four watch-list files are past the three-release-run limit on an accepted row. `modules/Container.lua`, `tests/test_range.lua` and `tests/test_settings_containers.lua` (`docs/automated-tests/RESULTS.md:178`, `:180`, `:181`) have been accepted in five release runs, and each row says it is owed a fix or a tracked ID, "none filed yet". `tests/test_modes.lua` (`:179`) reached its third at 2.2.0 (2.1.0, 2.1.1, 2.2.0). | Split `tests/test_settings_containers.lua` (1407 of 1500 lines); point the other three rows at this ID. |
| **RM-29** | documentation-§5 (docs in sync with code) | Low | MUST | `docs/ARCHITECTURE.md:184` says "The addon's one hook is a `HookScript` on a nameplate cast bar". The band set dialogs also hook Blizzard's `SettingsPanel` (`settings/BandSetDialogs.lua:155`), and the renderer hooks its own root (`modules/Container.lua:1119`). The hooks are safe; the taint record is incomplete. | Name all three hooks in Taint Notes. |
| **RM-30** | standalone-windows (*Title text*, Verification) | Low | MUST | Every title reads correctly, but only the debug console's (`tests/test_debuglog.lua:192`) and the band set dialogs' are asserted. No case asserts the performance panel's (`core/PerfSetup.lua:43`), the sim panel's (`modules/Sim.lua:255`) or the preset picker's title, and the smoke row that opens the windows (PANEL-6, `docs/smoke-tests.md:159`) judges how a title fits, not what it says. | Add the three cases and one smoke row. |
| RM-30a | standalone-windows (*One constant for each spelling*) | Low | SHOULD | *derived from RM-30.* `core/Constants.lua:32` has `BRAND` and no `BRAND_SHORT`; the plain name is retyped at `core/DebugLogSetup.lua:181` and `core/PerfSetup.lua:43`. | Add `BRAND_SHORT` and point the titles at it. |

**Why RM-26 is Medium.** It is not Low: the table keeps Low for what is not reachable in the current code, and
this path is. It is not High: the value written is the correct one, no stored choice is lost and nothing
appears on screen. It needs the addon to be disabled at login, no record of its own yet, and another Ka0s
addon that has the notice, which is the table's "real defect gated behind an uncommon action". slash-commands-§7
names this very branch as one that "can still write `db.global.skinNotice`".

## Recorded deviations (accepted; not counted)

| Register row | Rule | Decided | State |
|---|---|---|---|
| Containers keep their own looks | `skinning-§9` | 2026-11-23 | Trigger not fired |
| Band sets origin line under the picker row | `options-ui-§14` | 2026-11-25 | Trigger not fired |

## Upstream (not this addon's to fix; not counted)

`O.SkinNotice`'s `recordOnly` argument (LibKa0s, `libs/LibKa0s/OptionsSkinPicker.lua:1361`) exists for a
stood-down host and still writes when the notice was claimed, so any addon calling it that way carries RM-26.
LibKa0s should make `recordOnly` write nothing, or slash-commands-§7 should allow the record.

## Not findings, stated

- **Coverage and words reviews have not run** (no `docs/settings/<date>/` bundle). Uncovered elements and
  existing labels are review items for `/dev-copilot:wow-settings`, never #141 or #145 to #147 here.
- **Issue #25** (open, `severity:high`, untriaged): the band sets do not match each Retail spec's real range.
  It is a product defect no rule of the standard measures, so it is not a row; it matters to a release.
- **`lock` / `unlock`** and the fourth launcher surface are as the roster declares them.
