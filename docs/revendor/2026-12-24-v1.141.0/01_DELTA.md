Delta: LibKa0s v1.140.1 -> v1.141.0

Item PRR-LK of the pre-release remediation run (branch `feat/2026-12-24-pre-release-remediation`).
A non-interactive run: the owner pre-approved taking this command's own recommendations; no adoption
interview, no GitHub issue filed by this run (declines, if any, are listed for the lead to file).

## Step 0: the newest bundle's base

`docs/revendor/2026-12-23-v1.140.1/01_DELTA.md` line 1 states `v1.140.0 -> v1.140.1`; the provenance
line at the parent of the v1.140.1 re-vendor commit (`5631dc6`) named v1.140.0. Result: `ok`. No base
correction. (Run for this addon only; the other roster addons are outside this run's scope.)

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 39:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.1 (MIT).
    git log -1 --format=%H -- libs/LibKa0s tests/_kit   -> 5631dc6 (line there: v1.140.1)

Before the copy, `diff -rq` of both payloads against `git archive v1.140.1 LibKa0s testkit` showed only
`Only in <extract>` lines for the Forever-pruned files and the undeclared icons (payload-matches).
Base: **v1.140.1**.

    git -C ../LibKa0s log --oneline v1.140.1..v1.141.0
    -> 93ce128f LK-TOY-REC: v1.141.0's release record (...)
       e26471e9 LK-TOY-REL: v1.141.0
       efb3c099 LK-TOY-1: ForeverDB.IsToy (ForeverDB 11), with the world-to-map peel (ForeverDBSpots 1, key 11.4.3.1)
       df4c0da9 Merge branch 'feat/2026-12-23-load-notices' (v1.140.0, v1.140.1)
    git -C ../LibKa0s diff --stat v1.140.1 v1.141.0 -- LibKa0s testkit
    -> LibKa0s/ForeverDB.lua (313 +-), LibKa0s/ForeverDBSpots.lua (new, 324 +), LibKa0s/LibKa0sForever.xml (1 +)

`git ls-remote --tags origin v1.141.0` -> `10822a12... refs/tags/v1.141.0` (pushed).

## 3b. Actual version

Every `local ... MINOR` in `libs/LibKa0s/*.lua` matches v1.140.1's files. Line and bytes agree.

## 3c. Per-file minor delta

Loop over the tag's `LibKa0s/LibKa0s.xml` (every file this addon loads): **every file `same`**, no
file moved a minor. The only moved files are Forever-only, listed by `LibKa0sForever.xml`:
`ForeverDB.lua` (ForeverDB 10 -> 11) and the new `ForeverDBSpots.lua` (minor 1). Under
`LibKa0s forever: no.` neither ships here. No cross-major skew.

## 3d. Diffs

    diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s | grep -v media/icons
    -> Only in <extract>: ForeverDB.lua, ForeverDBCreatures.lua, ForeverDBLoad.lua, ForeverDBSpots.lua,
       GatherNodes.lua, LibKa0sForever.xml, Recipes.lua, RecipesForever.lua   (the Forever prune)
       Only in <extract>/media/sounds: callout                                (no sounds line: none)
    diff -rq <extract>/testkit tests/_kit   -> empty

No fork. No `Only in libs/LibKa0s` line.

## 3e. Consumption map

    grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -vE '^(\./)?(libs|tests)/'
    -> Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim,
       Skin, Slash, Stepper, Tooltip, Widgets

ForeverDB is not looked up by addon code.

## 3f. Kit revision

    grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua   -> 81 / 81

Unchanged; both payloads still move together (pairing rule satisfied by construction).

## 3g. Contract delta

No consumed major moved a minor, so there is nothing to read. `grep -rn '__Attach' --exclude-dir=libs
--exclude-dir=_kit` -> no host-supplied members. **Blockers: none.**

## 3h. Unrecorded vendored tags

Audit walk since the store's horizon (2026-11-20): empty. No span bundle.

## 3i. Icon declaration

Kept as is (next non-blank line under the provenance line):
`LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, segment, settings, volume-high.`
Nothing in this range adds a library-drawn icon. Hand lists have drifted before (KickCD, WhatGroup
`tests/test_mediasetup.lua`); the owner's in-client smoke is the backstop.

## 3j. Tests that assume the whole icon folder

`tests/test_optionssetup.lua:437` opens `info.tga` (declared); `tests/test_mediasetup.lua:118-146`
checks declared names only. No blocker.

## 3k. Forever declaration

    forever: no      (CLAUDE.md `LibKa0s forever: no.`)
    LibKa0sForever.xml lists: ForeverDB.lua ForeverDBCreatures.lua ForeverDBLoad.lua ForeverDBSpots.lua
                              Recipes.lua RecipesForever.lua GatherNodes.lua   (none also in LibKa0s.xml)
    grep -rnE 'ForeverDB|Recipes|GatherNodes' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit
    -> tests/test_disabled.lua:140,145 only (a guarded idle-frame check), no addon reader.
    grep -n 'LibKa0s' *.toc  -> RangeMaster.toc:29 libs\LibKa0s\LibKa0s.xml; no LibKa0sForever.xml line.

Value stays `no`; the TOC needs no change. The tag's `tools/prune-icons.lua` reads the forever line,
so its run performs the Forever prune (now including the new `ForeverDBSpots.lua`).
