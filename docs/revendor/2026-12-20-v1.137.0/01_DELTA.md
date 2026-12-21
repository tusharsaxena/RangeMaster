Delta: LibKa0s v1.135.0 -> v1.137.0

Recorded before the copy. The payload is `git -C ../LibKa0s archive v1.137.0 LibKa0s testkit tools` (tag
object, commit 3a37d229), never the sibling tree. The tag is **local only** (`git ls-remote --tags origin
v1.137.0` prints nothing) and is pushed at the run's finalize. Run under Ka0sAddonsCommonTasks
`docs/2026-12-19-PERF_LOADS_WINDOWS/` (item PL-RV-RangeMaster, branch `feat/2026-12-19-perf-loads-windows`),
following `/dev-copilot:wow-revendor-libka0s` 2.31.2 with no owner interview: adoption of the v1.137.0
surfaces is the same run's PL-R-RangeMaster, and the run makes no GitHub writes.

## Step 0 pre-flight (this addon)

Newest single-tag bundle `2026-12-16-v1.135.0`, line 1 base v1.134.0; the provenance line before the
commit that vendored v1.135.0 (R8B-RV1, `b17e811`) names v1.134.0: `ok`. No base correction is owed.

## 3a Claimed version and base

- `grep -n '[Bb]undles' CLAUDE.md` printed `39:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.135.0 (MIT).`
- The last payload commit (`git log -1 -- libs/LibKa0s tests/_kit`: `b17e811`, R8B-RV1) left the line at
  v1.135.0. The two answers agree.
- Before the copy, `diff -rq --strip-trailing-cr <v1.135.0>/testkit tests/_kit` was empty, and the same
  against `libs/LibKa0s` listed only the undeclared icons and the pruned voice packs
  (`media/sounds/callout`): `payload-matches`.
- Base: **v1.135.0**. v1.136.0 (the NPC Search release) was never vendored here; the range covers it.
  `git -C ../LibKa0s log --oneline v1.135.0..v1.137.0`: 41 commits (NS-LK-01..NS-FIX-11 for v1.136.0;
  PL-LK-146..152, PL-LK-KIT, PL-LK-REL, PL-LK-R, PL-LK-X1..X13, PL-LK-REL2 and PL-LK-R2 for v1.137.0).
  `git -C ../LibKa0s diff --stat v1.135.0 v1.137.0 -- LibKa0s testkit`: 33 files changed, 5520
  insertions, 417 deletions.

## 3b/3c Per-file minors

The 3c loop over the tag's `LibKa0s/LibKa0s.xml`, changed rows only:

| File | Old | New |
|---|---|---|
| `Stepper.lua` | (new) | `MINOR = 1`, new major `LibKa0s-Stepper-1.0` |
| `ForeverDB.lua` | `MINOR = 6` | 8 |
| `ForeverDBCreatures.lua` | (new) | `CREATURES_MINOR = 2` |
| `ForeverDBLoad.lua` | (new) | `LOAD_MINOR = 1` |
| `VerdictScore.lua` | `SCORE_MINOR = 1` | 3 |
| `VerdictGear.lua` | `GEAR_MINOR = 2` | 4 |
| `FeedPreview.lua` | `PREVIEW_MINOR = 3` | 4 |
| `Skin.lua` | `MINOR = 19` | 20 |
| `Widgets.lua` | `MINOR = 33` | 34 |
| `WidgetsSearchBox.lua` | (new) | `SEARCH_MINOR = 1` |
| `WidgetsLoading.lua` | (new) | `LOADING_MINOR = 1` |
| `WidgetsVirtualList.lua` | (new) | `VLIST_MINOR = 1` |
| `DebugLog.lua` | `MINOR = 25` | 26 |
| `DebugLogDiagnostics.lua` | `DIAG_MINOR = 17` | 18 |
| `DebugLogTiming.lua` | (new) | `TIMING_MINOR = 1` |
| `Options.lua` | `MINOR = 41` | 42 |
| `OptionsTabbed.lua` | `TABBED_MINOR = 3` | 4 |
| `OptionsScroll.lua` | `SCROLL_MINOR = 13` | 14 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 14` | 15 |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR = 3` | 4 |
| `OptionsMedia.lua` | `MEDIA_MINOR = 5` | 6 |
| `IconBrowserSources.lua` | `MINOR = 1` | 2 |
| `IconBrowser.lua` | `BROWSER_MINOR = 5` | 6 |

Every other file at its v1.135.0 minor. Seven files added (the six the v1.137.0 changelog lists plus
v1.136.0's `ForeverDBCreatures.lua`), none removed, one major new, no `NEEDS_*` floor rises. The 3b grep
over the vendored copy agreed with the v1.135.0 claim: no cross-major skew.

## 3e Consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' --exclude-dir=libs
--exclude-dir=tests`: Bus, Compat, Core (3), DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf,
Pool, Schema, Sim, Skin (2), Slash, Tooltip (4), Widgets (8). Of the majors that moved, **DebugLog,
Options, Skin and Widgets** are consumed. ForeverDB, Verdict, Feed, IconBrowser and the new Stepper are
not looked up (Stepper is an adoption question for PL-R-RangeMaster).

## 3f Kit revision

`Kit.VERSION` 76 -> **78** (`tests/_kit/framework.lua:20`), copied with the library in one commit (the
pairing rule). No suite pins `KIT_VERSION`. Kit 78 adds `test_foreverdb_loads` to the kit's own suites,
which `tests/run.lua`'s inventory must name (the changelog's "What a consumer owes" under PL-LK-KIT).

## 3g Contract delta

Read against the consumed majors (DebugLog, Options, Skin, Widgets), the v1.137.0 changelog's per-item
"What a consumer owes" lines and the host code:

- **`lib.SearchBox` debounces `onChange`** (WidgetsSearchBox 1, PL-LK-X2): `grep -rn "SearchBox"` over
  `core modules settings` finds no host search box. Nothing in this addon types into one. Not reached.
- **`Skin:Repaint` paints only shown frames** (Skin 20, PL-LK-X3): the addon never calls `Repaint`
  itself. Its `OnLooksChanged` listeners (`modules/Container.lua:1236` asks `CM.RequestApply`,
  `modules/FramePicker.lua:177` repaints its strips) restyle through the library; `modules/Style.lua:108`
  measures a HUD string width, on containers that are shown when they draw. Not a blocker; whether a
  hidden container measures stale text after a skin change is a PL-R-RangeMaster check.
- **Kept tabs** (OptionsTabbed 4, Options 42): off by default; `H.RenderTabbedSchema` call sites
  (`settings/BandSets.lua:942`, `settings/Containers.lua:645`, `settings/General.lua:248`) pass no `keep`.
  A degraded Options stub checked with `assertSurfaceParity` gains `ViewSwitch` and `ForgetTabs`
  (`tests/test_surface_parity.lua:104` checks `NS2.Helpers` against `LibKa0s-Options-1.0`).
- **`D:CancelReport`** (DebugLog 26): the console degradation stub gains it (a no-op answering 0);
  `tests/test_surface_parity.lua:79` checks `NS2.DebugLog` against `LibKa0s-DebugLog-1.0`.
- **Font preload idle slot, skin-picker warm, `stepReports`:** all opt-in; nothing at the re-vendor.
- **Re-pins:** `grep -rnE "MODULES\.|_MINOR|KIT_VERSION" tests/*.lua` finds no pin.

`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: no site.

### Blockers

None that needs a decision. The stub-parity and suite-inventory items above are gate fixes carried in the
re-vendor commit; `05_SUMMARY.md` lists what the gate actually asked for.

## 3h Unrecorded tags

The 3h walk from horizon 2026-11-20 printed nothing: every vendored tag has a bundle. No span bundle.

## 3i Icons

`LibKa0s icons:` at `CLAUDE.md:40`, kept unchanged (decided: the run adds no catalog name at the
re-vendor). v1.137.0's new library-drawn mark is the search box's clear mark, `close`
(`LibKa0s/WidgetsSearchBox.lua:201`, `ownedMark(owner, "close")`), already declared. No `LibKa0s sounds:`
line (no line means none); no provenance split owed. Hand lists have drifted before (KickCD
`tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke
is the backstop for a name the host forgot to declare.

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/`:
`tests/test_optionssetup.lua:437` opens `info.tga` (declared) and `tests/test_mediasetup.lua:118-146`
checks declared names only. Unchanged; none.

## 3d Diffs

After the whole-folder copy and before the prune, all four diffs (content and bytes, both payloads) were
empty. The prune (`lua <scratch>/tools/prune-icons.lua .`, the tag's own) kept the 15 declared icons and
removed `media/sounds/` (362 files: no `LibKa0s sounds:` line means none), as before.

## Prose pins

Moved with the tag: `DEPENDENCIES.md` (the LibKa0s row, kit revision 78, and the verify line),
`docs/ARCHITECTURE.md:51`, `docs/testing.md` (the fade paragraph's kit revision, the kit-suite list
gaining `test_foreverdb_loads`, and the revision/tag sentence). `docs/test-cases.md` gains the kit
suite's three cases (Total 990 -> 993) and the README Tests badge follows (993/993).
