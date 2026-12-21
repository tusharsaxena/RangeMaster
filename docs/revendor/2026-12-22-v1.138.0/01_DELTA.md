Delta: LibKa0s v1.137.0 -> v1.138.0

Recorded before the copy. The payload is `git -C ../LibKa0s archive v1.138.0 LibKa0s testkit tools` (tag
commit 7ad5fbc1), never the sibling tree. The tag is **local only** (`git -C ../LibKa0s ls-remote --tags
origin v1.138.0` prints nothing) and is pushed at the run's finalize. Run under Ka0sAddonsCommonTasks
`docs/2026-12-21-IS_REDESIGN_LK140/`, item IR-RV-RangeMaster (non-interactive: no interview, no issues).

## Step 0 (this addon)

Newest single-tag bundle `2026-12-20-v1.137.0` states base v1.135.0; the re-vendor commit `edba879`
(`PL-RV-RangeMaster: re-vendor LibKa0s v1.137.0`) has a parent whose provenance line names v1.135.0
(`git show edba879^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'`). **ok.**

## 3a. Claimed version and base

`grep -n '[Bb]undles' CLAUDE.md` -> `CLAUDE.md:39: Bundles [LibKa0s](...) v1.137.0 (MIT).`
Last payload commit (`git log -1 --format=%H -- libs/LibKa0s tests/_kit`) is `edba879`, whose line names
v1.137.0: agree. Payload check: `diff -rq <v1.137.0>/testkit tests/_kit` clean; `diff -rq
<v1.137.0>/LibKa0s libs/LibKa0s` shows only the pruned icons and `Only in .../media/sounds: callout`
(no `LibKa0s sounds:` line, so no packs: the declaration working). **Base v1.137.0.**

Range: `git -C ../LibKa0s log --oneline v1.137.0..v1.138.0` = 22 commits (IR-LK-ICON, IR-LK-140..162,
IR-LK-REV, IR-LK-REL). `git -C ../LibKa0s diff --stat v1.137.0 v1.138.0`: 188 files changed.

## 3b. Actual version

Vendored minors match the v1.137.0 tag file for file (payload diff above clean). No skew.

## 3c. Per-file minor delta (files whose minor moved; the loop over both tag XMLs)

| File | old | new |
|---|---|---|
| CoreIcon.lua | (new) | ICON_MINOR 1 |
| TooltipBlock.lua | 3 | 4 |
| TooltipBlockRoles.lua | (new) | ROLES_MINOR 1 |
| FeedModel.lua | 8 | 9 |
| FeedRow.lua | 8 | 9 |
| WaypointArrowProvider.lua | (new) | PROVIDER_MINOR 1 |
| SkinPaintExtras.lua | 19 | 20 |
| SkinPaintTitle.lua | (new) | TITLE_MINOR 1 |
| SkinPaintControls.lua | 21 | 22 |
| SkinEUI.lua | 5 | 6 |
| Widgets.lua | 34 | 35 |
| WidgetsReorder.lua | 7 | 8 |
| WidgetsAutocomplete.lua | 8 | 9 |
| WidgetsHeader.lua | 7 | 8 |
| WidgetsReorderPool.lua | (new) | POOL_MINOR 1 |
| WidgetsVirtualBand.lua | (new) | BAND_MINOR 1 |
| Export.lua | 1 | 2 |
| ExportWindow.lua | 2 | 3 |
| DebugLog.lua | 26 | 27 |
| DebugLogDiagnostics.lua | 18 | 19 |
| Options.lua | 42 | 43 |
| OptionsFlow.lua | 4 | 5 |
| OptionsIdSuggest.lua | 2 | 3 |
| OptionsIdList.lua | 9 | 10 |
| OptionsTabbed.lua | 4 | 5 |
| OptionsScroll.lua | 14 | 15 |
| OptionsNav.lua | 7 | 8 |
| OptionsIconChooser.lua | 2 | 3 |
| IconBrowserWindow.lua | 3 | 4 |
| ForeverDB.lua | 8 | 10 (moves to LibKa0sForever.xml; pruned here) |
| ForeverDBCreatures.lua | 2 | 3 (pruned) |
| ForeverDBLoad.lua | 1 | 2 (pruned) |
| Recipes.lua | 2 | 3 (pruned) |
| RecipesForever.lua | 1 | 2 (pruned) |
| GatherNodes.lua | — | — (pruned) |

Core.lua stays at 22 (the icon API is the new secondary `CoreIcon.lua`).

## 3d. Diffs

Pre-copy content diff is the 188-file tag delta; checked again after the copy (Step 4).

## 3e. Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v /libs/ | grep -v /tests/`:
Core, Widgets, Skin, Options, Compat, Tooltip, Media, Verdict, Pool, Stepper, Callout, Bus, Feed, DebugLog,
Perf, Sim, IconBrowser, Item, Slash, Schema, Lifecycle, Charts, Env, Export, Launcher, Role. The only
ForeverDB/Recipes reference outside `libs/` is `tests/test_disabled.lua:145` (the idle-frame list); no
addon code looks up ForeverDB, Recipes or GatherNodes, so `LibKa0s forever: no.` is correct.

## 3f. Kit revision

`Kit.VERSION` 78 -> 81 (framework.lua:20). Both payloads move together in one commit (pairing rule).

## 3g. Contract delta (moved majors this addon consumes)

Read against the tag's CHANGELOG "What a consumer owes" lines (v1.138.0 block, lines 29-112):
- Core icon: re-pin a 0.07 crop / `W.IconText` `64:64:5:59:5:59` pin; Core stub parity adds five members.
- Options 43 (#160): a suite reading every row of a first visit in the same call drains frames first.
- Export 2: suites clicking Export over >1000 rows drain first.
- DebugLog 27: suites pinning 26 re-pin.
- Widgets reorder 8 / ReorderPool / VirtualBand: nothing in code.
- `__Attach*` sites: none outside libs (`grep -rn '__Attach' --exclude-dir=libs --exclude-dir=_kit`).
**Blockers needing a decision: none.** Any suite the copy turns red is fixed in the copy commit and
listed in 05_SUMMARY.md.

## 3h. Span

Every vendored tag since the horizon has a bundle; nothing unrecorded (v1.136.0 was never vendored and is
covered by the v1.137.0 bundle's range). No span bundle.

## 3i. Declarations

`LibKa0s icons:` kept unchanged (15 names, CLAUDE.md:40). No `LibKa0s sounds:` line (no packs).
New: `LibKa0s forever: no.` directly under the icons line (bundle-decided: TradeCraft and ItemSearch
`yes`, every other addon `no`; 04_EXECUTION_PLAN.md M3). The prune removes the six files the tag's
`LibKa0sForever.xml` lists plus that XML; `RangeMaster.toc` does not list `LibKa0sForever.xml`
(`grep -n Forever RangeMaster.toc` prints nothing).

## 3j. Tests assuming the whole icon folder

`tests/test_mediasetup.lua:118` iterates `lib.ICONS` only to validate declared names and
`:146` opens declared names only; `tests/test_optionssetup.lua:437` opens `info.tga`, which is declared.
No blocker.
