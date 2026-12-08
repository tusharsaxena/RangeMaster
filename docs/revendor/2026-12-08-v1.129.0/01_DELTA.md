Delta: LibKa0s v1.124.1 -> v1.129.0

The 2026-12-08 collection sweep's re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, milestone M6,
item RV-RangeMaster, settling RNG-17). The payload is `git -C ../LibKa0s archive v1.129.0 LibKa0s testkit tools`
(tag object a47890cf, commit 1e8cca11, pushed: `git -C ../LibKa0s ls-remote --tags origin v1.129.0` prints it).
This file was written before the copy.

## Step 0 pre-flight (this addon)

The newest single-tag bundle, `docs/revendor/2026-12-02-v1.124.1/`, states base v1.124.0. The provenance line
before its re-vendor commit `9be6bae` names v1.124.0 (`git show 9be6bae^:CLAUDE.md`). Result: ok, so no base
correction is owed.

## 3a Claimed version and base

- `grep -n '[Bb]undles' CLAUDE.md` prints `39:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` gives `9be6bae RV1241-RM: Re-vendor LibKa0s v1.124.1`, and the
  line as that commit left it names v1.124.1. The two answers agree.
- `diff -rq --strip-trailing-cr` of the v1.124.1 extract against `libs/LibKa0s` and `tests/_kit` shows only
  `Only in <extract>` lines (215: the undeclared icons and `media/sounds/callout`), so the payload is v1.124.1 as
  claimed.
- Base: **v1.124.1**. `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` lists 69 commits, across the tags
  v1.125.0, v1.126.0, v1.127.0, v1.128.0 and v1.129.0, none of which this addon vendored.
  `git -C ../LibKa0s diff --stat v1.124.1 v1.129.0 -- LibKa0s testkit` reports 56 files changed: 48 under
  `LibKa0s/`, 8 under `testkit/`.

## 3b/3c Per-file minors that moved (old = this addon before the copy, new = v1.129.0)

Command: the skill's 3c loop over `git -C ../LibKa0s show v1.129.0:LibKa0s/LibKa0s.xml`. Only changed rows are shown.
An empty Old cell is a file new in this range. No file was removed.

| File | Old | New |
|---|---|---|
| `Core.lua` | `MINOR` 20 | 21 |
| `CorePixel.lua` | `PIXEL_MINOR` 2 | 3 |
| `TooltipBlock.lua` | `MINOR` 1 | 2 |
| `Lifecycle.lua` | `MINOR` 3 | 4 |
| `Bus.lua` | `MINOR` 2 | 3 |
| `Schema.lua` | `MINOR` 3 | 4 |
| `ForeverDB.lua` | `MINOR` 4 | 6 |
| `Recipes.lua` | | `MINOR` 2 (new major `LibKa0s-Recipes-1.0`) |
| `RecipesForever.lua` | | `DATA_MINOR` 1 |
| `GatherNodes.lua` | | `GATHER_MINOR` 1 |
| `Verdict.lua` | `MINOR` 3 | 4 |
| `VerdictSettings.lua` | `SETTINGS_MINOR` 2 | 3 |
| `Toast.lua` | `MINOR` 4 | 5 |
| `Feed.lua` | `MINOR` 4 | 5 |
| `FeedModel.lua` | `MODEL_MINOR` 6 | 8 |
| `FeedRow.lua` | `ROW_MINOR` 5 | 8 |
| `FeedRowFit.lua` | `FIT_MINOR` 2 | 3 |
| `FeedPreview.lua` | `PREVIEW_MINOR` 2 | 3 |
| `CalloutSettings.lua` | `SETTINGS_MINOR` 6 | 7 |
| `Charts.lua` | `MINOR` 3 | 4 |
| `Skin.lua` | `MINOR` 18 | 19 |
| `SkinAce.lua` | `ACE_MINOR` 9 | 10 |
| `Widgets.lua` | `MINOR` 31 | 32 |
| `WidgetsDragHandle.lua` | `DRAG_MINOR` 18 | 19 |
| `WidgetsCopyWindow.lua` | `COPY_MINOR` 7 | 8 |
| `WidgetsHeader.lua` | `HEADER_MINOR` 3 | 4 |
| `WidgetsDragPlace.lua` | `PLACE_MINOR` 2 | 3 |
| `Export.lua` | | `MINOR` 1 (new major `LibKa0s-Export-1.0`) |
| `ExportWindow.lua` | | `WINDOW_MINOR` 1 |
| `DebugLog.lua` | `MINOR` 23 | 24 |
| `DebugLogDiagnostics.lua` | `DIAG_MINOR` 15 | 17 |
| `DebugLogGates.lua` | `GATES_MINOR` 1 | 2 |
| `Slash.lua` | `MINOR` 23 | 24 |
| `Launcher.lua` | `MINOR` 11 | 12 |
| `Options.lua` | `MINOR` 39 | 40 |
| `OptionsWidgets.lua` | `WIDGETS_MINOR` 46 | 47 |
| `OptionsAppearance.lua` | `APPEARANCE_MINOR` 7 | 8 |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR` 1 | 2 |
| `OptionsMedia.lua` | `MEDIA_MINOR` 4 | 5 |
| `OptionsIconChooser.lua` | `CHOOSER_MINOR` 1 | 2 |
| `IconBrowser.lua` | `BROWSER_MINOR` 3 | 4 |
| `IconBrowserLease.lua` | | `LEASE_MINOR` 1 (new file of `LibKa0s-IconBrowser-1.0`) |
| `Perf.lua` | `MINOR` 16 | 17 |
| `Sim.lua` | `MINOR` 6 | 7 |
| `SimPanel.lua` | `SIM_PANEL_MINOR` 11 | 12 |
| `SimPanelRender.lua` | `RENDER_MINOR` 4 | 5 |

The tag's CHANGELOG names the version keys (v1.129.0 block, *Versions in this block*), among them Core 21.3,
Widgets 32.4.7.19.3.8.8.8.4.2.3, Options 40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2, Slash 24.2,
Sim 7.3.12.5, DebugLog 24.17.2.5 and Perf 17.1.1.14. No `NEEDS_*` floor rises in the range. The 3b grep of the
addon's own copy matches the claimed v1.124.1. The addon is not behind on any file it carries, so there is no
cross-major skew.

## 3d Diffs before the copy

- `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s`: the 41 existing files above, `LibKa0s.xml` and
  `media/fonts/FONTS.md` differ in content; `Only in <extract>` for the six new files (`Export.lua`,
  `ExportWindow.lua`, `GatherNodes.lua`, `IconBrowserLease.lua`, `Recipes.lua`, `RecipesForever.lua`), for
  `media/sounds/callout` and for the 214 undeclared icons. There is no `Only in libs/LibKa0s` line, so no upstream
  removal is owed.
- The byte diff gives nothing beyond that: the working tree is CRLF by `.gitattributes` (`eol=crlf`) and the
  blobs are LF on both sides, which is the expected line-ending reading, not a fork.
- `diff -rq --strip-trailing-cr <extract>/testkit tests/_kit`: `README.md`, `framework.lua`, `mock_base.lua`,
  `mock_foreverdb.lua`, `mock_paint.lua` and `mock_record.lua` differ; `flush_notes.lua` and `mock_recipes.lua` are
  new.

## 3e Consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' --exclude-dir=libs --exclude-dir=tests`:
the addon's own code looks up Bus, Compat, Core (3 sites), DebugLog, Env, Launcher, Lifecycle, Media, Options,
Perf, Pool, Schema, Sim, Skin (2), Slash (2), Tooltip (2) and Widgets (6). Of the moved majors it consumes Core,
Lifecycle, Bus, Schema, Skin, Widgets, DebugLog, Slash, Launcher, Options, Perf and Sim. It does not look up
TooltipBlock, ForeverDB, Recipes, Verdict, Toast, Feed, Callout, Charts, Export or IconBrowser (each loads with
the payload and stays unwired). (RNG-17's evidence already said it consumes neither Feed nor ForeverDB.)

## 3f Kit revision

`grep -n 'Kit.VERSION'`: `Kit.VERSION = 72` in the extract, `68` in `tests/_kit/framework.lua`. Revisions 69 to 72
add `mock_foreverdb.lua` rows, `mock_recipes.lua`, the per-suite `afterSuite` hook (71), and at 72 the receiver
renames, `M.__fire` walking only the fired event's registrations, `M.__hooks()` / `M.__fireHooks()` and
`Kit.flushNotes`. The two payloads move together, as the pairing rule requires.

## 3g Contract delta

I read the v1.125.0 to v1.129.0 CHANGELOG blocks and the new API document of each moved major this addon
consumes (`docs/api/Core/version-21.3-docs.md`, `Widgets/version-32.4.7.19.3.8.8.8.4.2.3-docs.md`,
`Options/version-40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2-docs.md`, `Slash/version-24.2-docs.md`,
`Sim/version-7.3.12.5-docs.md`, `DebugLog/version-24.17.2.5-docs.md`, and the LKA-7 documents for Lifecycle, Bus,
Schema, Skin, Launcher and Perf), each against the *Supersedes* row of its header.

- LKA-7 (all twelve): unread receivers named `_` (`function lib.New(_, d)`); "No member, argument, return value,
  string or floor moves", and colon calls land as before.
- Every v1.129.0 addition under these majors is opt-in and says *What a consumer owes: nothing unless it opts in*:
  `Core.PixelStop` / `RefreshPixels` (with no stop registered "the walk is byte-for-byte the old one"),
  `Footer{pixelStopAt}`, `place.width` ("Without `width`, plain geometry is unchanged"), `TextRow{gapBelow}`,
  `Section{gapAbove}`, function tooltips, `CreateMediaPicker`, `SkinNoticeArm`, the Slash descriptor's
  `isPerfHeld`, Sim's `panel.onShown` and `panel.close`, DebugLog's `unchangedSuffix`.
- Two behavior changes reach the addon unasked, neither a host obligation: LKA-25's secret-first readers in
  `Core.positive` (`MakeResizable`) and `WidgetsDragHandle`'s `dhNumber` (a secret now takes the fallback where it
  raised), and `OptionsAppearance` 8's spacer after the Skin tab's skin note (8 px, a library page).
- New instance members a by-name stub may have to mirror: `Sl:PerfHeldLine()` (Slash 24) and `O.SkinNoticeArm`
  (Options 40). `tests/test_surface_parity.lua` is the gate that says whether this addon's stubs owe them.
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds nothing: the addon
  hands the library no attach-time members.

**Blockers:** none.

## 3h Unrecorded vendored tags

The skill's 3h listing (horizon 2026-11-20): vendored `v1.108.0 v1.109.0 v1.111.0 v1.112.0 v1.113.0 v1.124.0
v1.124.1`, recorded the same seven. Nothing is unrecorded, so no span bundle is owed.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` prints line 40, the next non-blank line under the provenance line:
`chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, segment, settings, volume-high.`
It is kept unchanged (decided by the sweep's plan: re-vendor, the declaration kept). The tag's `docs/releasing.md`
section *Library-drawn icons are the host's to declare* is unchanged from v1.124.1
(`diff` of the two sections is empty), so no library-drawn name joins the closed set. There is no
`LibKa0s sounds:` line, so `media/sounds/` prunes to none. Hand lists have drifted before, and the owner's in-client
smoke stays the backstop: a pruned icon still resolves to a path and draws blank.

## 3j Whole-icon-folder tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua'` (excluding the kit) finds
`tests/test_mediasetup.lua:116,144` and `tests/test_optionssetup.lua:433`. All were narrowed to declared names at
earlier re-vendors, and every name they open is declared. None is a blocker.

## Pins

`grep -rnE 'KIT_VERSION|Kit.VERSION|MODULES|MINOR' tests --include='*.lua'` (excluding the kit) finds no exact
LibKa0s minor or kit revision pinned (`tests/test_loadorder.lua:192`'s `39` is LibRangeCheck-3.0's MINOR). The
loaders read `libs/LibKa0s/LibKa0s.xml`, so no hand-typed file list owes `IconBrowserLease.lua`, `Export.lua` or
`ExportWindow.lua`. The prose pins that name v1.124.1 or kit 68 are `DEPENDENCIES.md` (the dependency row and the
`rev-parse` verify line), `docs/ARCHITECTURE.md` and `docs/testing.md`.

## After the copy: three stubs owed a new member (fixed in the re-vendor commit)

The first gate after the copy was red in three cases of `tests/test_surface_parity.lua`, the check 3g named:
the Options stub lacked `SkinNoticeArm`, the Slash stub `PerfHeldLine`, and the degraded Skin facade `Escape`
(Skin minor 19, `LIB-TC-35`, a facade member the CHANGELOG lists under Skin rather than as an instance member).
Each is a library-absent stub, so each gains an inert mirror in the same commit as the payload:
`settings/OptionsSetup.lua` (`Helpers.SkinNoticeArm`, a handle that asks and arms nothing),
`settings/Slash.lua` (`stub.PerfHeldLine`, the collection's wording) and `core/SkinSetup.lua` (`S.Escape`, the
text unchanged with no skin to color it). No live path changes.
