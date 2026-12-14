Delta: LibKa0s v1.131.1 -> v1.132.0

The 2026-12-13 issue batch re-vendor (item RV-RM of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`,
milestone M2), on `feat/2026-12-13-issue-batch`. v1.132.0 is that run's library half (M1): LK-138 (the
sample "you" and the kit's real-name check), LK-136 (a perf capture names its client), LK-137 (a minimize
mark and `W.Fold`), LK-135 (the Lock frame preview sentence), LK-FP (`W.FramePick`), LK-TABS (a muted tab),
LK-EUI (SkinEUI's inset and hover) and LK-REV (the review's two fixes). The payload is
`git -C ../LibKa0s archive v1.132.0 LibKa0s testkit tools` (tag object 438b3a2b, commit 0c70eaf4). The tag is
**local only**: `git -C ../LibKa0s ls-remote --tags origin v1.132.0` prints nothing; it is pushed at the
run's finalize. This is a new tag for this addon, not a refresh. The delta below was read before the copy.

## Step 0 pre-flight (this addon)

Newest single-tag bundle `2026-12-10-v1.131.0`, line 1 base v1.130.1; the provenance line at `364637a^`
(the parent of the commit that vendored v1.131.0) names v1.130.1: `ok`. No base correction is owed.

## 3a Claimed version and base

- `grep -n '[Bb]undles' CLAUDE.md` prints `39:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.131.1 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` gives `ff97580` (*RV-1311: re-vendor LibKa0s v1.131.1*),
  and the line as that commit left it names v1.131.1. The two answers agree.
- `diff -rq` of the v1.131.1 extract against `libs/LibKa0s` shows only `Only in <extract>` lines (the
  undeclared icons and `media/sounds/callout`), and against `tests/_kit` nothing: the payload is v1.131.1 as
  claimed.
- Base: **v1.131.1**. `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0` lists ten commits: `173ca1e1`
  LK-138, `a5e713a3` LK-137, `b517dfd6` LK-136, `3f6c5604` LK-135, `8a432870` LK-FP, `534096c5` LK-TABS,
  `05ef2fc2` LK-EUI, `af5e44a2` LK-REV, `9371f3da` and `0c70eaf4` LK-TAG (release and record).
  `git -C ../LibKa0s diff --stat v1.131.1 v1.132.0 -- LibKa0s testkit`: 11 files, 1047 insertions, 29
  deletions (`LibKa0s.xml`, `OptionsComposeMaster.lua`, `OptionsTabs.lua`, `Perf.lua`, `Sim.lua`,
  `SkinEUI.lua`, `WidgetsFramePick.lua` (new), `WidgetsHeader.lua`; `testkit/README.md`,
  `testkit/framework.lua`, `testkit/real_name.lua` (new)).

## 3b/3c Per-file minors

The skill's 3c loop over `git -C ../LibKa0s show v1.132.0:LibKa0s/LibKa0s.xml`, rows that differ:

| File | Old | New |
|---|---|---|
| `SkinEUI.lua` | `EUI_MINOR = 4` | 5 |
| `WidgetsHeader.lua` | `HEADER_MINOR = 4` | 5 |
| `WidgetsFramePick.lua` | (new) | `FRAMEPICK_MINOR = 1` |
| `OptionsTabs.lua` | `TABS_MINOR = 18` | 19 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 2` | 3 |
| `Perf.lua` | `LibKa0s-Perf-1.0`, 18 | 19 |
| `Sim.lua` | `LibKa0s-Sim-1.0`, 8 | 9 |

Every other file is at its v1.131.1 minor, and no `NEEDS_*` floor rises (CHANGELOG v1.132.0, *Versions in
this block*). The 3b grep of the addon's copy matches v1.131.1, so there is no cross-major skew.

## 3d Diffs

Before the copy, `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` showed the seven files above
(`WidgetsFramePick.lua` as `Only in <extract>`) and the undeclared icons and sounds; no `Only in
libs/LibKa0s` line, so no upstream removal is owed. After the whole-folder copy and before the prune, all
four diffs (content and bytes, both payloads) were empty.

## 3e Consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v
'/tests/'`: the set is unchanged from v1.131.1. Of the moved majors this addon looks up **Options**
(`settings/OptionsSetup.lua:37`), **Widgets** (`modules/Container.lua:142`, `modules/Anchors_Screen.lua:70`,
`modules/Elements_Indicator.lua:32`, `settings/Presets.lua:186`, `settings/BandSetDialogs.lua:45`,
`settings/Containers_Display.lua:425`), **Skin** (`settings/Containers_Display.lua:656`, and through
`core/SkinSetup.lua`), **Sim** (`modules/Sim.lua:54`) and **Perf** (`core/PerfSetup.lua`).

## 3f Kit revision

`grep -n 'Kit.VERSION'`: 75 in the extract, 74 in `tests/_kit/framework.lua`. The kit moves to revision 75
in the same commit as the library, as the pairing rule requires; the whole-folder copy satisfies it.

## 3g Contract delta

Read for the consumed majors whose minor moved, against the CHANGELOG v1.132.0 block and the new
`docs/api/` documents.

- **Options** (OptionsTabs 19, OptionsComposeMaster 3): `muted` is a new optional tab field (additive). The
  Lock frame tooltip sentence changes only for a host passing `lockIsPreview = true`; `grep -rn
  lockIsPreview` over this addon's own code and tests finds nothing, and no suite or smoke row quotes the
  old sentence. No contract change.
- **Widgets** (WidgetsHeader 5, WidgetsFramePick 1): `spec.minimize` on `HeaderButtons` is opt-in;
  `settings/BandSetDialogs.lua:97` passes none, so its strip is unchanged. `W.Fold` and the frame-pick
  members are new. No suite stubs the Widgets table by name. No contract change.
- **Skin** (SkinEUI 5): `borderInset` and `hover` now reach EllesmereUI under the `eui` source; this addon
  passes neither to `S.Checkbox`. No contract change.
- **Sim** (minor 9): three new lib-level members; no session, panel or strip path moves. No suite stubs the
  Sim table by name. No contract change.
- **Perf** (minor 19): the record's `context` gains `client`, and the report and start ack gain a `client:`
  line. No suite here counts context lines or matches a Forever `who:` line (`grep -n 'ContextLines\|who:'
  tests/*.lua` finds nothing). No contract change.
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: no site.

**Blockers:** none.

## 3h Unrecorded tags

The listing finds v1.131.1 vendored (`ff97580`) and unrecorded. The span bundle
`docs/revendor/2026-12-13-v1.131.1-v1.131.1/` records it.

## 3i Icons

`grep -n 'LibKa0s icons:' CLAUDE.md`: line 40, directly under the provenance line, 13 names (Open Iconic):
chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, segment, settings,
volume-high. Kept unchanged: this run adopts nothing that draws a new catalog name (the minimize mark's
`minimise` and `expand` are not wired here). No `LibKa0s sounds:` line, so sounds are none. No provenance
split is owed.

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: only the
declaration-narrowed checks in `tests/test_mediasetup.lua` and the declared `info.tga` in
`tests/test_optionssetup.lua:437`. No blocker.

## Re-pins (m1-adoption-notes.md, "Every addon")

- Library files loaded by name: none. `tests/run.lua`, `tests/perf.lua`, `tests/test_debuglog.lua` and
  `tests/test_launcher.lua` load through `Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml")`, so
  `WidgetsFramePick.lua` arrives in order with no edit.
- Minor or kit pins: `grep -rnE "OptionsTabs|OptionsComposeMaster|WidgetsHeader|SkinEUI|KIT_VERSION|MODULES\.(Sim|Perf)"
  tests` finds no pin (only a comment in `tests/test_modes.lua:129` naming OptionsComposeMaster minor 2 as
  history). Nothing to re-pin.
- Widgets and Sim table stubs by name, Perf context-line counts, the `lockIsPreview` sentence: none here.
- Prose pins moved with the tag: `DEPENDENCIES.md` (the LibKa0s row and the verify line), `docs/ARCHITECTURE.md:49`,
  `docs/testing.md:78-79` (kit revision 75).
