Delta: LibKa0s v1.141.0 -> v1.142.0

Item PRR2-LK of the pre-release remediation round 2 (branch `feat/2026-12-25-pre-release-remediation-2`).
A non-interactive run: payload only. The owner pre-approved the pre-release check's remediations; no
adoption interview, no new surface adopted, no GitHub issue filed by this run.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-24-v1.141.0/01_DELTA.md` line 1 states `v1.140.1 -> v1.141.0`; the provenance
line at the parent of the v1.141.0 re-vendor commit (`dd70ec3`) named v1.140.1. Result: `ok`. No base
correction. (Run for this addon only.)

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 39:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.141.0 (MIT).
    git log -1 --format=%H -- libs/LibKa0s tests/_kit   -> dd70ec3 (line there: v1.141.0)

Before the copy, `diff -rq --strip-trailing-cr` of both payloads against
`git archive v1.141.0 LibKa0s testkit` showed only `Only in <extract>` lines for the Forever-pruned
files, the undeclared icons and `media/sounds/callout` (payload-matches). Base: **v1.141.0**.

    git -C ../LibKa0s log --oneline v1.141.0..v1.142.0
    -> 19 commits, c92eb69c "PIL-BLD-LK: release v1.142.0 (settings coverage)" and its builds
       (592718af call-out, db0f4b4c waypoint arrow, 25bbd0c8 toast, 9b62f339 feed), review fixes
       f238286e, release records to 5c3c73b7.
    git -C ../LibKa0s diff --stat v1.141.0 v1.142.0 -- LibKa0s testkit
    -> Callout.lua 53, CalloutSettings.lua 22, Feed.lua 8, FeedInput.lua 12, FeedModel.lua 7,
       Toast.lua 59, WaypointArrow.lua 25, WaypointArrowSettings.lua 17
       (8 files, 177 insertions, 26 deletions; testkit unchanged)

`git ls-remote --tags origin v1.142.0` -> `fbbd6953... refs/tags/v1.142.0` (pushed).

## 3b. Actual version

Every `local ... MINOR` in `libs/LibKa0s/*.lua` matched v1.141.0's files before the copy. Line and
bytes agree.

## 3c. Per-file minor delta

Loop over the tag's `LibKa0s/LibKa0s.xml`; files not listed are `same`:

| File | old | new |
|---|---|---|
| Callout.lua | Callout 8 | 9 |
| CalloutSettings.lua | SETTINGS_MINOR 7 | 8 |
| WaypointArrow.lua | WaypointArrow 5 | 6 |
| WaypointArrowSettings.lua | SETTINGS_MINOR 3 | 4 |
| Toast.lua | Toast 5 | 6 |
| Feed.lua | Feed 5 | 6 |
| FeedModel.lua | MODEL_MINOR 9 | 10 |
| FeedInput.lua | INPUT_MINOR 3 | 4 |

No cross-major skew: both payloads copied whole.

## 3d. Diffs

After the copy, before the prune: `diff -r --strip-trailing-cr` and `diff -rq` of both payloads
against the extract were empty (content and bytes). After the prune the only differences are the
`Only in <extract>` lines for the undeclared icons, `media/sounds/callout` (no sounds line) and the
Forever files listed in 3k. No `Only in libs/LibKa0s` line.

## 3e. Consumption map

    grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -vE '^(\./)?(libs|tests)/'
    -> Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim,
       Skin, Slash, Stepper, Tooltip, Widgets

None of the four moved majors (Callout, WaypointArrow, Toast, Feed) is looked up by addon code.

## 3f. Kit revision

    grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua   -> 81 / 81

Unchanged; both payloads still move together (pairing rule satisfied by construction).

## 3g. Contract delta

The moved majors and the consumed majors do not intersect (3c x 3e), so there is no contract to read.
`grep -rn '__Attach' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` -> nothing.
**Blockers: none.**

## 3h. Unrecorded vendored tags

Every tag vendored since the store's horizon has a bundle (the v1.141.0 bundle is the newest). No span
bundle.

## 3i. Icon declaration

Kept as is (next non-blank line under the provenance line):
`LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, segment, settings, volume-high.`
Nothing in this range adds a library-drawn icon. Hand lists have drifted before (KickCD, WhatGroup
`tests/test_mediasetup.lua`); the owner's in-client smoke is the backstop.

## 3j. Tests that assume the whole icon folder

Unchanged since v1.141.0: `tests/test_optionssetup.lua` opens `info.tga` (declared);
`tests/test_mediasetup.lua` checks declared names only. No blocker.

## 3k. Forever declaration

    forever: no      (CLAUDE.md `LibKa0s forever: no.`)
    LibKa0sForever.xml lists: ForeverDB.lua ForeverDBCreatures.lua ForeverDBLoad.lua ForeverDBSpots.lua
                              Recipes.lua RecipesForever.lua GatherNodes.lua   (none also in LibKa0s.xml)
    grep -n 'LibKa0s' *.toc  -> RangeMaster.toc: libs\LibKa0s\LibKa0s.xml; no LibKa0sForever.xml line.

Value stays `no`; the TOC needs no change. The tag's `tools/prune-icons.lua` reads the forever line and
performed the Forever prune.
