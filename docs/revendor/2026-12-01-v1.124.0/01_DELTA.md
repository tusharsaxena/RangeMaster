Delta: LibKa0s v1.113.0 -> v1.124.0

Recorded before the copy. The payload comes from the tag and never from the sibling tree:
`git -C ../LibKa0s archive v1.124.0 LibKa0s testkit tools` (tag commit d77d4858, pushed). This bundle
belongs to Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, item RV124-RM (milestone M1).
The item covers the copy, the provenance roll, the owed blockers and this delta. The run decided its
candidates and adoptions upfront (`00_PLAN.md`, *Owner rulings*), and milestone M2 lands them with
`02_CANDIDATES.md` to `04_EXECUTION_PLAN.md`. No interview is held here and no issue is filed.

## Step 0 pre-flight

Command: the skill's Step 0 loop, run for this addon.

```
RangeMaster  2026-11-20-v1.108.0  base v1.107.0  vendored-before v1.107.0@e05fb6a  ok
```

The newest single-tag bundle states the right base, so no correction is owed.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` gives `38:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.113.0 (MIT).`
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` gives 1e64840 ("FB2-RM-02: Re-vendor the re-cut LibKa0s
  v1.113.0"), and the CLAUDE.md it left names v1.113.0. The two agree.
- The payload before the copy equalled the library at v1.113.0. `diff -rq` of `libs/LibKa0s` against a v1.113.0
  extract printed only the pruned media (`Only in <extract>/media/sounds: callout` and the undeclared icons),
  and `diff -rq` of `tests/_kit` printed nothing.
- `git -C ../LibKa0s log --oneline v1.113.0..v1.124.0` lists 93 commits.
  `git -C ../LibKa0s diff --stat v1.113.0 v1.124.0` reports 319 files changed, 477441 insertions and
  657 deletions. Most of the insertions are ForeverDB fixtures and docs/api documents.

## 3b/3c Per-file minors that moved (old = this addon before the copy, new = v1.124.0)

The minor constants this addon carried were v1.113.0's, so the provenance line and the bytes agreed.
Command: the skill's 3c loop over `git -C ../LibKa0s show v1.124.0:LibKa0s/LibKa0s.xml`, which lists 107 files.
Only the changed rows are shown.

```
CorePixel.lua              PIXEL_MINOR 1 -> 2
Tooltip.lua                Tooltip 1 -> 2
TooltipBlock.lua           (new) TooltipBlock 1
ForeverDB.lua              (new) ForeverDB 4
Verdict.lua                (new) Verdict 3
VerdictConstants.lua       (new) 1
VerdictClassData.lua       (new) 1
VerdictTierTokens.lua      (new) 1
VerdictEvaluate.lua        (new) 1
VerdictReads.lua           (new) 1
VerdictCollect.lua         (new) 1
VerdictFacts.lua           (new) 1
VerdictScore.lua           (new) 1
VerdictGear.lua            (new) 2
VerdictSettings.lua        (new) 2
Feed.lua                   (new) Feed 3
FeedModel.lua              (new) 5
FeedRow.lua                (new) 4
FeedRowFit.lua             (new) 1
FeedInput.lua              (new) 2
FeedPreview.lua            (new) 1
Media.lua                  Media 13 -> 14
Widgets.lua                Widgets 30 -> 31
WidgetsDragHandle.lua      DRAG_MINOR 17 -> 18
WidgetsHeader.lua          HEADER_MINOR 2 -> 3
WidgetsDragPlace.lua       (new) PLACE_MINOR 1
DebugLogDiagnostics.lua    DIAG_MINOR 11 -> 15
Options.lua                Options 38 -> 39
OptionsTabs.lua            TABS_MINOR 17 -> 18
OptionsSwitch.lua          SWITCH_MINOR 1 -> 2
OptionsIconChooser.lua     (new) CHOOSER_MINOR 1
IconBrowser.lua            BROWSER_MINOR 2 -> 3
Sim.lua                    Sim 5 -> 6
```

No file was behind its claimed tag, so there is no cross-major skew.

## 3d Diffs before the copy

`diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` reports a `differ` line for every file
above whose minor moved. It also reports `Only in <extract>` for the 21 new files, the undeclared icons
and `media/sounds/callout`. The addon has no `Only in libs/LibKa0s` line, so no upstream removal is owed.
`diff -rq --strip-trailing-cr <extract>/testkit tests/_kit` shows differences in README.md, bindings_xml.lua,
client_globals_forever.lua, framework.lua, inventory.lua, run-automated-tests.sh and vendor_sync.lua. It
also reports `Only in <extract>` for mock_foreverdb.lua, test_toc_paths.lua and toc_paths.lua.

## 3e Consumption map

Command: `grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua'`, with libs/ and
tests/ excluded.

These are the majors this addon looks up: Env, Media, Launcher, Compat, DebugLog, Lifecycle, Bus, Pool,
Perf, Core, Skin (all under core/), Widgets (modules/Anchors_Screen.lua:43, modules/Elements_Indicator.lua:32,
modules/Container.lua:138, settings/BandSetDialogs.lua:45, settings/Containers_Display.lua:400,
settings/Presets.lua:171), Sim (modules/Sim.lua:47), Tooltip (settings/Containers_Display.lua:481),
Options (settings/OptionsSetup.lua:37), Schema (settings/Schema.lua:327) and Slash (settings/Slash.lua:21).

The moved minors that intersect this list are Core (CorePixel 2), Tooltip 2, Media 14, Widgets 31
(DragHandle 18, Header 3, DragPlace 1), DebugLog (Diagnostics 15), Options 39 (Tabs 18, Switch 2,
IconChooser 1, IconBrowser 3) and Sim 6. The new majors TooltipBlock, ForeverDB, Verdict and Feed have no
lookup here (see discovery's notApplicable list).

## 3f Kit revision

`grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua` gives 68 (new) and 60 (old).
Both payloads are copied whole in the same commit, so the pairing rule holds by construction.

## 3g Contract delta, and the Blockers

`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` returns nothing,
so this addon supplies no host member through an attach seam. The library's *Re-vendor notes (REL-01)*
in CHANGELOG v1.123.0 say every change in the range is additive and no `NEEDS_*` floor rises. Two things
are still owed in the re-vendor commit:

### Blockers

1. **Kit revision 68's suite entry.** Kit `inventory.lua` registers `test_toc_paths` (gate rule
   `toc-file-§5`), so the inventory fails until the host declares it. CHANGELOG v1.123.0 *Kit revision 68*
   says so, and so does `docs/api/testkit/version-68-docs.md`. The fix is
   `{ name = "test_toc_paths", dir = "tests/_kit/" }` in `tests/run.lua`'s suites, beside the other kit entries.
2. **Options 39's five new instance members.** OptionsIconChooser minor 1 attaches `O.IconChooserLease`,
   `O.IconChooserStandDown`, `O.IconChooserStandUp`, `O.IconChooserIsStoodDown` and `O.IconChooser` to every
   Options instance (`LibKa0s/OptionsIconChooser.lua:215,221,226,231,448` at v1.124.0). The parity case in
   `tests/test_surface_parity.lua` ("the Options stub carries every helper...") compares the degraded stub
   in `settings/OptionsSetup.lua` against the live instance. The search
   `grep -rn IconChooser core modules settings` finds nothing, so the five names join that case's ignore
   list under its no-caller rule, as `Drawer` did.

Not blockers, checked: every `core\`, `modules\` and `settings\` path in a `RangeMaster.toc` comment resolves
(the new kit suite passes as is). Library files load through `Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml")`,
so the new span files arrive without a host list. No test pins an exact library minor.

Provenance drift that travels with the roll: `DEPENDENCIES.md:38,98` and `docs/ARCHITECTURE.md:49` name
v1.113.0, and they are rolled in the same commit.

## 3h Unrecorded vendored tags

The skill's 3h walk, run from the store horizon 2026-11-20, gives these results.

```
vendored:   v1.108.0 v1.109.0 v1.111.0 v1.112.0 v1.113.0
recorded:   v1.108.0
unrecorded: v1.109.0 v1.111.0 v1.112.0 v1.113.0
```

The consolidated span bundle `docs/revendor/2026-12-01-v1.109.0-v1.113.0/` is written in this same commit.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` gives
`39:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, segment, settings, volume-high.`
It is the next non-blank line under the provenance line, and it is kept unchanged. The run plan decides it
(M1: "keeps the icon declaration"), so it is not re-asked. Hand lists have drifted before (KickCD
`tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`), so the owner's in-client smoke
is the backstop. CLAUDE.md has no `LibKa0s sounds:` line, which means none, so `media/sounds/` stays empty.
The README credits do not change, because the icon set that ships is the same one.

## 3j Tests that assume the whole icon folder

Command: `grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua'`, with _kit excluded.
It finds `tests/test_mediasetup.lua:116,144`, which already narrow to declared names, and
`tests/test_optionssetup.lua:433`, which tests `info`, a declared icon. Nothing is owed.

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds nothing, so
there is no dead stub mirror.
