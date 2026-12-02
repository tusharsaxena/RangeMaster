Delta: LibKa0s v1.124.0 -> v1.124.1

A hotfix re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`, item RV1241-RM). The payload
is `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit tools` (tag commit 2189d2e0, pushed: `git -C ../LibKa0s
ls-remote --tags origin v1.124.1` prints it). This file was written before the copy.

## Step 0 pre-flight (this addon)

The newest single-tag bundle, `docs/revendor/2026-12-01-v1.124.0/`, states base v1.113.0. The provenance line
before its re-vendor commit `006802f` names v1.113.0 (`git show 006802f^:CLAUDE.md`). Result: ok, so no base
correction is owed.

## 3a Claimed version and base

- `grep -n '[Bb]undles' CLAUDE.md` prints `38:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` gives `006802f RV124-RM: Re-vendor LibKa0s v1.124.0`, and the
  line as that commit left it names v1.124.0. The two answers agree.
- `diff -rq` of the v1.124.0 extract against `libs/LibKa0s` and `tests/_kit` shows only the pruned media (the
  undeclared icons and `media/sounds/callout`), so the payload is v1.124.0 as claimed.
- Base: **v1.124.0**. `git -C ../LibKa0s log --oneline v1.124.0..v1.124.1` lists 6 commits (two merges, the
  WidgetsDragPlace fix, the payload-wide reader fix, its review fixes, and v1.124.0's sync-docs commit).
  `git -C ../LibKa0s diff --stat v1.124.0 v1.124.1` reports 29 files changed. Of these, 8 are payload files under
  `LibKa0s/`. None is under `testkit/`.

## 3b/3c Per-file minors that moved (old = this addon before the copy, new = v1.124.1)

Command: the skill's 3c loop over `git -C ../LibKa0s show v1.124.1:LibKa0s/LibKa0s.xml`. Only changed rows are shown.
No file was added or removed.

| File | Old | New |
|---|---|---|
| `Feed.lua` | `MINOR` 3 | 4 |
| `FeedModel.lua` | `MODEL_MINOR` 5 | 6 |
| `FeedRow.lua` | `ROW_MINOR` 4 | 5 |
| `FeedRowFit.lua` | `FIT_MINOR` 1 | 2 |
| `FeedInput.lua` | `INPUT_MINOR` 2 | 3 |
| `FeedPreview.lua` | `PREVIEW_MINOR` 1 | 2 |
| `Callout.lua` | `MINOR` 6 | 7 |
| `WidgetsDragPlace.lua` | `PLACE_MINOR` 1 | 2 |

The version keys are Widgets 31.4.7.18.3.8.8.7.3.2.2, Feed 4.6.5.2.3.2 and Callout 7.1.1.6. The 3b grep of the
addon's own copy matches the claimed v1.124.0. The addon is not behind on any file, so there is no cross-major skew.

## 3d Diffs before the copy

- `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s`: the 8 files above differ in content. The other
  lines are `Only in <extract>` lines: 214 undeclared icons and `media/sounds/callout`. There is no
  `Only in libs/LibKa0s` line, so no upstream removal is owed.
- The byte diff gives the same 8 files and nothing else, so there is no line-ending drift.
- `diff -rq <extract>/testkit tests/_kit` is clean.

## 3e Consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua'` (excluding libs and tests): the addon
looks up Widgets (30 sites), Feed (5) and Callout (3), so it consumes all three moved majors.

## 3f Kit revision

`Kit.VERSION = 68` in both the extract and `tests/_kit/framework.lua`. The kit does not move. The two payloads are
still copied together.

## 3g Contract delta

I diffed each moved major's API document, from the v1.124.0 tag's document to the v1.124.1 tag's:
`docs/api/Widgets/version-31.4.7.18.3.8.8.7.3.2.1-docs.md` to `-31.4.7.18.3.8.8.7.3.2.2-docs.md`,
`docs/api/Feed/version-3.5.4.1.2.1-docs.md` to `-4.6.5.2.3.2-docs.md`, and
`docs/api/Callout/version-6.1.1.6-docs.md` to `-7.1.1.6-docs.md`. In every file, each private `finite` reader now
asks `issecretvalue` before it compares a value. No member, field or default changes, and each new document says
*What a consumer owes at its re-vendor: nothing*. The addon passes no `__Attach*` members
(`grep -rn '__Attach[A-Za-z]*'` finds nothing outside libs and the kit).

**Blockers:** none.

RangeMaster is one of the six place-spec hosts that the Widgets 31.4.7.18.3.8.8.7.3.2.2 document names. Its owner
re-runs the unlock smoke checks: ANCHOR-14..16 in `docs/smoke-tests.md` are still owed from v1.124.0.

## 3h Unrecorded vendored tags

The skill's 3h listing (vendored vs recorded since the store's horizon) prints nothing, so no span bundle is needed.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` prints line 39, the next non-blank line under the provenance line:
`chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, segment, settings, volume-high.`
It is kept unchanged, as the hotfix plan decides. There is no `LibKa0s sounds:` line, so no sounds ship.

## 3j Whole-icon-folder tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua'` (excluding the kit) finds
`tests/test_mediasetup.lua:116,144` and `tests/test_optionssetup.lua:433`. All of them were already narrowed to
declared names at earlier re-vendors, and every name they open is declared. None is a blocker.
