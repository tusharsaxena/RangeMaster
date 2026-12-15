Delta: LibKa0s v1.134.0 -> v1.135.0

Recorded before the copy. The payload is `git -C ../LibKa0s archive v1.135.0 LibKa0s testkit tools` (tag
object 9a7e646f, commit ec4c6d03), never the sibling tree. The tag is **local only** and is pushed at the
run's finalize. Run under Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/` (round 8b, item
R8B-RV1, branch `feat/2026-12-16-owner-feedback-r8b`), following `/dev-copilot:wow-revendor-libka0s`
2.31.2 with no owner interview: the run's grip brief (`plan-data/grip-brief.md`) decides adoption, and
the run makes no GitHub writes.

## Step 0 pre-flight (this addon)

Newest single-tag bundle `2026-12-15-v1.134.0`, line 1 base v1.133.0; the provenance line before the
commit that vendored v1.134.0 (FF-1, `a3864a0`) names v1.133.0: `ok`. No base correction is owed.

## 3a Claimed version and base

- `grep -n '[Bb]undles' CLAUDE.md` printed `39:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.134.0 (MIT).`
- The last payload commit (`a3864a0`, FF-1) left the line at v1.134.0. The two answers agree.
- Before the copy, `diff -rq --strip-trailing-cr <v1.134.0>/testkit tests/_kit` was empty, and the same
  against `libs/LibKa0s` listed only the undeclared icons and the pruned voice packs: `payload-matches`.
- Base: **v1.134.0**. `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0`: `c6f27cd2` R8B-LK1 (a locked
  window hides its resize grip), `07386942` R8B-LK2 v1.135.0, `ec4c6d03` the release record, plus the
  fade/fold merge. `git -C ../LibKa0s diff --stat v1.134.0 v1.135.0 -- LibKa0s testkit`: 4 files, 103
  insertions, 41 deletions.

## 3b/3c Per-file minors

| File | Old | New |
|---|---|---|
| `Core.lua` | `MINOR = 21` | 22 |
| `Widgets.lua` | `MINOR = 32` | 33 |
| `WidgetsHeader.lua` | `HEADER_MINOR = 6` | 7 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 3` | 4 |

Every other file at its v1.134.0 minor. No file added or removed, no major new, no `NEEDS_*` floor
rises, no cross-major skew.

## 3d Diffs

After the whole-folder copy and before the prune, all four diffs (content and bytes, both payloads) were
empty. The prune kept the 15 declared icons and removed `media/sounds/` (362 files), as before.

## 3e Consumption

Unchanged from the v1.134.0 bundle. Core, Widgets and Options are consumed and all three moved. The addon
builds no resizable window of its own: no `MakeResizable`, `resizeGrip`, `StartSizing`, `SetResizable`,
`gripShown`, `SetGrip` or `opts.resize` outside `libs/` and `tests/_kit/`. The preset picker's
`KW.Footer(f, { owner = addonName })` (`settings/Presets.lua:489`) has no `opts.resize`. The screen
containers size to their content and are moved, never resized, by the player.

## 3f Kit revision

Unchanged at 76. No suite pins `KIT_VERSION`.

## 3g Contract delta (releasing.md step 8 duties for v1.135.0)

- **Re-pinned minors:** none. `grep -rnE "MODULES\.|_MINOR|KIT_VERSION" tests/*.lua` finds no pin of
  Core 21, Widgets 32, WidgetsHeader 6 or OptionsComposeMaster 3.
- **The tooltip sentence:** the General page's *Lock frame* row comes from `H.MasterControls`
  (`settings/General.lua`) with no `lockIsPreview`, so its tooltip now reads "Stop the frame being
  dragged or resized." No suite, doc or locale here quotes the old sentence (`grep -rn "Stop the frame"
  tests docs README.md locales` finds nothing outside frozen bundles). The new wording is true of this
  addon too: a locked container is neither dragged nor resized.
- **CoreSetup stubs:** `core/CoreSetup.lua`'s fallback fills `NS` members, not a stub of the Core
  library table, and `tests/test_surface_parity.lua`'s Core case compares it with the live `NS`
  publications only, so it gains no `SyncResizeGrips`.
- **Footer inset:** the preset picker's footer has no grip, so the inset change does not reach it.

`grep -rn '__Attach[A-Za-z]*' core modules settings --include='*.lua'`: no site. No blocker.

## 3h Unrecorded tags

None: v1.134.0 has its bundle (`../2026-12-15-v1.134.0/`).

## 3i Icons

`LibKa0s icons:` at `CLAUDE.md:40`, kept unchanged. v1.135.0 adds no library-drawn icon. No
`LibKa0s sounds:` line; no provenance split owed.

## 3j Whole-folder icon tests

Unchanged: none.

## Prose pins

Moved with the tag: `DEPENDENCIES.md` (the LibKa0s row and the verify line), `docs/ARCHITECTURE.md:49`,
`docs/testing.md:87`. `docs/ARCHITECTURE.md:195` names the release the fader arrived in and stays.
