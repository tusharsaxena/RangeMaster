Delta: LibKa0s v1.132.0 -> v1.133.0

Recorded before the copy. The payload is `git -C ../LibKa0s archive v1.133.0 LibKa0s testkit tools` (tag
object 3607ab4c, commit 07813e50), never the sibling tree. The tag is **local only** and is pushed at the
run's finalize. Run under Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`, item
RV133-RM (branch `feat/2026-12-13-issue-batch`), following `/dev-copilot:wow-revendor-libka0s` 2.30.0 with
no owner interview: the run's brief decides adoption (none here), and the run makes no GitHub writes.

## Step 0 pre-flight (this addon)

Newest single-tag bundle `2026-12-13-v1.132.0`, line 1 base v1.131.1; the provenance line at the parent of
`50414ad` (RV-RM, the commit that vendored v1.132.0) names v1.131.1: `ok`. No base correction is owed.

## 3a Claimed version and base

- `grep -n '[Bb]undles' CLAUDE.md` printed `39:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.132.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` gives `50414ad`, whose line names v1.132.0. The two
  answers agree.
- Before the copy, `diff -rq --strip-trailing-cr <v1.133.0>/testkit tests/_kit` was empty and the same
  against `libs/LibKa0s` listed only `DebugLogWindow.lua` and the undeclared icons and voice packs.
- Base: **v1.132.0**. `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0`: `183b1cdf` LK-139
  characterization, `cd765532` LK-139 the fold (DebugLogWindow minor 6), `39231f1e` LK-139 v1.133.0,
  `07813e50` the release record. `git -C ../LibKa0s diff --stat v1.132.0 v1.133.0 -- LibKa0s testkit`:
  one file, `LibKa0s/DebugLogWindow.lua`, 93 insertions, 10 deletions.

## 3b/3c Per-file minors

| File | Old | New |
|---|---|---|
| `DebugLogWindow.lua` | `WINDOW_MINOR = 5` | 6 |

`LibKa0s-DebugLog-1.0` key 24.17.2.6. Every other file at its v1.132.0 minor; no file added or removed, no
new major, no `NEEDS_*` floor rises, no cross-major skew.

## 3d Diffs

After the whole-folder copy and before the prune, all four diffs (content and bytes, both payloads) were
empty.

## 3e Consumption

DebugLog is looked up at `core/DebugLogSetup.lua:14`; every other major is as in the v1.132.0 bundle.

## 3f Kit revision

`Kit.VERSION = 75` on both sides; the whole-folder copy keeps the pairing.

## 3g Contract delta

**DebugLogWindow 5 -> 6 (LK-139):** the console's title bar passes `HeaderButtons` the stock
`spec.minimize`, so it reads Copy, Clear, minimize, settings, close, and one `W.Fold` folds the window to
its title bar for the session (`f.fold`, `f.minimizeButton`). Nothing to adopt.

### Blocker: the mark's art comes from this addon's pruned copy

`WidgetsHeader.lua`'s minimize mark sets the art `minimise` (expanded) or `expand` (folded) through
`Media.Icon(owner, ...)`, out of the host's copy. The tag's `docs/releasing.md` table *Library-drawn icons
are the host's to declare* does not list the pair yet, and a pruned icon still answers a path, so the mark
would draw blank. Fixed in the re-vendor commit: the `LibKa0s icons:` line gains `expand` and `minimise`,
`tests/test_mediasetup.lua`'s draw-set list (which pins the line both ways) gains both, and
`tests/prose_waivers.lua` waives `minimis` in `CLAUDE.md` and `tests/test_mediasetup.lua` only, since
`minimise` is the library's catalog key. The table gap is an upstream note for LibKa0s (already carried by
the sibling RV133 items).

`grep -rn '__Attach[A-Za-z]*' core modules settings --include='*.lua'`: no site.

## 3h Unrecorded tags

None: v1.132.0 has its bundle (`../2026-12-13-v1.132.0/`).

## 3i Icons

`LibKa0s icons:` at `CLAUDE.md:40`, directly under the provenance line, now 15 names: chevron-down,
chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, segment, settings,
volume-high. Both new names are Open Iconic marks, so no new credit set. No `LibKa0s sounds:` line; no
provenance split owed.

## 3j Whole-folder icon tests

Unchanged from the v1.132.0 bundle: none.

## Re-pins

`grep -rnE 'MODULES\.DebugLog|WINDOW_MINOR|titleBarOffsets|KIT_VERSION|DebugLogWindow' tests/*.lua`
finds nothing, so none of the re-pins the v1.133.0 `CHANGELOG.md` names for Bank Ledger, Panel Master or
Loot History applies here. Prose pins moved with the tag: `DEPENDENCIES.md` (the LibKa0s row and the
verify line), `docs/ARCHITECTURE.md:49`, `docs/testing.md:79`.
