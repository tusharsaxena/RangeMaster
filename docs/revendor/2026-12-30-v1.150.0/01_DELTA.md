Delta: LibKa0s v1.149.0 -> v1.150.0

The pre-release chain's library step, 2026-12-30. The tag is on origin:
`git -C ../LibKa0s ls-remote --tags origin v1.150.0` prints `6ffb5b41...`.

## Base

`grep -n 'Bundles' CLAUDE.md` named v1.149.0, and so did the line at the last commit that touched either payload
(`git log -1 --format=%h -- libs/LibKa0s tests/_kit` prints `19cfdcf`). `diff -rq` of the v1.149.0 tag against both
payloads showed only pruned files missing here, so nothing had forked. The newest earlier bundle, `2026-12-29-v1.149.0`,
states the base the history shows, so there is no correction. Every tag vendored since the store's first bundle is
recorded, so no span bundle is owed.

`git -C ../LibKa0s log --oneline v1.149.0..v1.150.0` prints `a3048753`, `a2a180c8`, `9f8a9d9c` and `42b43b94`.

## Per-file minors

`git -C ../LibKa0s diff --stat v1.149.0 v1.150.0 -- LibKa0s testkit` lists three files.

| File | Old | New | Here |
|---|---|---|---|
| `LibKa0s/ForeverDBCreatures.lua` | 5 | 6 | Pruned under `LibKa0s forever: no.` |
| `testkit/framework.lua` | kit 83 | kit 84 | Copied |
| `testkit/degradation.lua` | none | none | Copied |

Every library file this addon keeps is the same, byte for byte.

## After the copy

`diff -r --strip-trailing-cr` and plain `diff -r` of the whole copy against the tag were both empty for both payloads,
before the prune.

## Contract changes

None reaches this addon. The one major that moved, ForeverDB, is not looked up here:
`grep -rnE 'ForeverDB|Recipes|GatherNodes'` outside `libs/` and `tests/_kit/` finds only the scheduler frame name in
`tests/test_disabled.lua:140` and `:145`. No suite pins `KIT_VERSION` 83.

## Blockers

None.

## Declarations

- **Icons:** the 15 names are kept. The addon's own calls use `chevron-down`, `close`, `confirm`, `info`, `segment` and
  `settings`. The library draws `chevron-up`, `clear`, `copy`, `expand`, `eye`, `minimise`, `move`, `reset` and
  `volume-high` (the tag's `docs/releasing.md`, and `OptionsSkinPicker.lua:966` for `eye`).
- **Forever:** `no.` is kept. The prune removed its ten files, and no TOC line names `LibKa0sForever.xml`.
- **Sounds:** no line, so the voice packs were pruned.
- **Whole-folder tests:** none. `tests/test_mediasetup.lua` and `tests/test_optionssetup.lua:437` open declared icons only.
