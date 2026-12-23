Delta: LibKa0s v1.139.1 -> v1.140.0

Item LN-RV-RangeMaster of Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`: a re-vendor only. The
load-time announcer is adopted by four named addons in that run, and Range Master is not one of them. A
non-interactive run: no interview, no issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-22-v1.139.1/01_DELTA.md` line 1 states `v1.139.0 -> v1.139.1`; the provenance
line at the parent of the v1.139.1 re-vendor (`4d34940^`) named v1.139.0. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 39:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.139.1 (MIT).

The last payload commit is `4d34940` (FU-RV2-RangeMaster: re-vendor LibKa0s v1.139.1), and its CLAUDE.md
names v1.139.1. Before the copy `diff -rq --strip-trailing-cr` against `git archive v1.139.1 LibKa0s testkit`
was clean apart from what the declarations prune. Base: **v1.139.1**.

    git -C ../LibKa0s log --oneline v1.139.1..v1.140.0
    -> 2aebed8f LN-LK-REC: v1.140.0's release record (...)
       afe69995 LN-LK-REL: v1.140.0
       2025ef26 LN-LK-01: the load-time announcer (Stepper 2, ForeverDBLoad 3, ForeverDBCreatures 4, Recipes 4)
       72fe34e7 Merge branch 'feat/2026-12-22-ir-followups' (...)
       d82d0b14 SD-FU: sync docs with the IR follow-ups (...)
    git -C ../LibKa0s diff --stat v1.139.1 v1.140.0 -- LibKa0s testkit tools
    -> LibKa0s/ForeverDBCreatures.lua, LibKa0s/ForeverDBLoad.lua, LibKa0s/Recipes.lua, LibKa0s/Stepper.lua

The tag is local only (`v1.140.0`, commit `2aebed8f`; not pushed).

## 3b. Actual version

The vendored minors before the copy were v1.139.1's (Stepper 1). Line and bytes agreed.

## 3c. Per-file minor delta

| File | old | new |
|---|---|---|
| `Stepper.lua` | `MINOR = 1` | `MINOR = 2` |
| `ForeverDBLoad.lua` | `LOAD_MINOR = 2` | `LOAD_MINOR = 3` |
| `ForeverDBCreatures.lua` | `CREATURES_MINOR = 3` | `CREATURES_MINOR = 4` |
| `Recipes.lua` | `MINOR = 3` | `MINOR = 4` |

Every other file is byte-identical. The three Forever data files are pruned here (`LibKa0s forever: no.`),
so only `Stepper.lua` moves in the tracked tree. No cross-major skew.

## 3d. Diffs

After the copy and before the prune, `diff -rq --strip-trailing-cr` of both payloads against the extract:
empty. The prune (`lua <extract>/tools/prune-icons.lua .`) cut `media/icons` back to the 15 declared names
and removed the 7 Forever-only files (forever no), as at v1.139.1.

## 3e. Consumption

Range Master looks up `LibKa0s-Stepper-1.0` (its first-run idle queue, `core/RangeMaster.lua`). It does not
use the Recipes or ForeverDB load/creature surfaces that moved.

## 3f. Kit revision

81 at both tags; the payloads move together.

## 3g. Contract delta

Stepper API `docs/api/Stepper/version-2-docs.md`, *What changed at this version*: one new member table,
`Announce` (`Host`, `Unhost`, `Active`, `Begin`, `End`, `Drop`), plus `ANNOUNCE_LINGER`, `ANNOUNCE_JOBS`
and `ANNOUNCE_STRINGS`. The idle queue Range Master calls is unchanged. **Blockers: none.**

## 3h. Unrecorded tags

None: every tag the addon vendored has a bundle.

## 3i / 3j. Declarations and whole-folder tests

`LibKa0s icons:` (15 names) and `LibKa0s forever: no.` kept. No suite pins Stepper minor 1 or a Stepper
surface list (the suite ran green on the copy with no re-pin). `tests/test_optionssetup.lua:437` opens
`info.tga`, a declared name.
