Delta: LibKa0s v1.138.0 -> v1.139.0

Recorded before the copy. The payload is `git -C ../LibKa0s archive v1.139.0 LibKa0s testkit tools` (tag
commit d4f23162), never the sibling tree. The tag is **local only** (`git -C ../LibKa0s ls-remote --tags
origin v1.139.0` prints nothing) and is pushed at the run's finalize. Run under Ka0sAddonsCommonTasks
`docs/2026-12-22-IR_FOLLOWUPS/`, item FU-RV-RangeMaster (non-interactive: no interview, no issues).

## Step 0 (this addon)

Newest single-tag bundle `2026-12-22-v1.138.0` states base v1.137.0; the re-vendor commit `44b179a`
(`IR-RV-RangeMaster: re-vendor LibKa0s v1.138.0`) has a parent whose provenance line names v1.137.0
(`git show 44b179a^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'`). **ok.**

## 3a. Claimed version and base

`grep -n '[Bb]undles' CLAUDE.md` -> `CLAUDE.md:39: Bundles [LibKa0s](...) v1.138.0 (MIT).`
Last payload commit (`git log -1 --format=%H -- libs/LibKa0s tests/_kit`) is `44b179a`, whose line names
v1.138.0: agree. Payload check against `git -C ../LibKa0s archive v1.138.0 LibKa0s testkit`:
`diff -rq <v1.138.0>/testkit tests/_kit` clean; `diff -rq <v1.138.0>/LibKa0s libs/LibKa0s` shows only the
pruned icons and sound packs and the seven `LibKa0s forever: no.` files (`LibKa0sForever.xml`,
`ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `GatherNodes.lua`, `Recipes.lua`,
`RecipesForever.lua`): the declarations working. **Base v1.138.0.**

Range: `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0` = 9 commits (FU-LK-VB, FU-LK-POOL,
FU-LK-KEEP, FU-LK-163, FU-LK-TIPFONT, FU-LK-REV, FU-LK-REL x3). `git -C ../LibKa0s diff --stat v1.138.0
v1.139.0`: 60 files changed.

## 3b. Actual version

Vendored minors match the v1.138.0 tag file for file (payload diff above clean). No skew.

## 3c. Per-file minor delta (the loop over the tag's `LibKa0s.xml`; files whose minor moved)

| File | old | new |
|---|---|---|
| TooltipBlock.lua | 4 | 5 |
| TooltipBlockRoles.lua | ROLES_MINOR 1 | 2 |
| WidgetsReorder.lua | REORDER_MINOR 8 | 9 |
| WidgetsReorderPool.lua | POOL_MINOR 1 | 2 |
| WidgetsVirtualBand.lua | BAND_MINOR 1 | 2 |
| ExportWindow.lua | WINDOW_MINOR 3 | 4 |
| ExportChat.lua | (new) | CHAT_MINOR 1 |
| OptionsTabbed.lua | TABBED_MINOR 5 | 6 |

Every other file at its v1.138.0 minor. One payload file added (`ExportChat.lua`, after
`ExportWindow.lua` in `LibKa0s.xml`); none removed.

## 3d. Diffs

Pre-copy content diff is the tag delta above; checked again after the copy (Step 4).

## 3e. Consumption map

`find . -name '*.lua' -not -path './libs/*' -not -path './tests/*' | xargs grep -ohE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)'`:
Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin,
Slash, Stepper, Tooltip, Widgets. Of the moved majors this addon consumes **Widgets** (the element-order
`W.ReorderPool`, `settings/Containers_Display.lua:572`, minor-1 options only) and **Options**
(`H.RenderTabbedSchema`, `settings/BandSets.lua:945`, `settings/Containers.lua:649`; no `keep`).
**Export** and **TooltipBlock** are not looked up by addon code.

## 3f. Kit revision

`Kit.VERSION` 81 -> 81 (`testkit/framework.lua:20`, both sides): the kit did not move in this range.
Both payloads still move together in one commit (pairing rule).

## 3g. Contract delta (moved majors this addon consumes)

Read against the tag's CHANGELOG v1.139.0 "What a consumer owes" lines:
- Widgets (ReorderPool 2, Reorder 9, VirtualBand 2): re-pin suites pinning the minors or `MODULES`;
  nothing in code. A pool given none of the new options is minor 1's, so the element-order list is
  unchanged.
- Options (OptionsTabbed 6): re-pin; a degraded stub checked by `Kit.assertSurfaceParity` adds
  `KeepOwn` and `KeepDefer` (`tests/test_surface_parity.lua:104` checks `NS2.Helpers` against
  `LibKa0s-Options-1.0`).
- Export 2.4.1, TooltipBlock 5.2: not consumed; nothing owed.
- `__Attach*` sites outside libs: none (`grep -rn '__Attach' --exclude-dir=libs --exclude-dir=_kit`).

**Blockers needing a decision: none.** Any suite the copy turns red is fixed in the copy commit and
listed in 05_SUMMARY.md.

## 3h. Span

Every vendored tag since the horizon has a bundle (v1.138.0 recorded by `2026-12-22-v1.138.0`);
nothing unrecorded. No span bundle.

## 3i. Declarations

`LibKa0s icons:` kept unchanged (15 names, CLAUDE.md:40), as the next non-blank line under the
provenance line. No `LibKa0s sounds:` line (no packs). `LibKa0s forever: no.` kept (CLAUDE.md:41;
bundle-decided, no addon code looks up ForeverDB, Recipes or GatherNodes); `RangeMaster.toc` does not
list `LibKa0sForever.xml` (`grep -n Forever RangeMaster.toc` prints nothing). No provenance split
needed. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup
`tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop for an undeclared name.

## 3j. Tests assuming the whole icon folder

`tests/test_mediasetup.lua:118` iterates `lib.ICONS` only to validate declared names and `:146` opens
declared names only; `tests/test_optionssetup.lua:437` opens `info.tga`, which is declared. No blocker.
