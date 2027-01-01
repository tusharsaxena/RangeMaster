Delta: LibKa0s v1.150.0 -> v1.151.0

The pre-release chain's library step, 2026-12-31. The tag is local: `git -C ../LibKa0s ls-remote --tags origin v1.151.0`
printed nothing. `git -C ../LibKa0s rev-parse 'v1.151.0^{commit}'` prints `ac03634a01ec197c50ef0867b25bd862698e7ca4`.

## Base

`grep -n 'Bundles' CLAUDE.md` named v1.150.0, and so did the line at the last commit that touched either payload
(`git log -1 --format=%h -- libs/LibKa0s tests/_kit` prints `e205230`). `diff -rq` of the v1.150.0 tag against both payloads
showed only pruned files missing here, so nothing had forked. The newest earlier bundle, `2026-12-30-v1.150.0`, states the
base the history shows, so there is no correction. Every tag vendored since the store's first bundle is recorded, so no
span bundle is owed.

`git -C ../LibKa0s log --oneline v1.150.0..v1.151.0` prints `ac03634a`, `11489f1b`, `7249b227` and `0c3626c3`.

## Per-file minors

`git -C ../LibKa0s diff --stat v1.150.0 v1.151.0 -- LibKa0s testkit` lists five files, one of them `LibKa0s.xml`.

| File | Old | New | Here |
|---|---|---|---|
| `LibKa0s/Options.lua` | 43 | 44 | Copied |
| `LibKa0s/OptionsWidgets.lua` | 49 | 50 | Copied |
| `LibKa0s/OptionsSaveBox.lua` | none | 1 | New |
| `LibKa0s/WidgetsSaveBox.lua` | none | 1 | New |

The test kit is the same, at revision 84.

## After the copy

`diff -r --strip-trailing-cr` and plain `diff -r` of the whole copy against the tag were both empty for both payloads,
before the prune.

## Contract changes

Read in `docs/api/Options/version-44.5.50.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2.1-docs.md`, *What changed at this
version*, against the v1.150.0 document.

- **Every `dialogControl = "EditBox"` row is a save box.** Seven are drawn here: a container's Name, Frame name and Caption
  text, a band set's Name and Unknown label, and a band's Label and Spell IDs. The Skin tab's Font and Texture rows, the
  element order and the spell list are `skipRender`.
- **A row's `set` now answers whether it stored.** `NS.SetByPath` already answers true or false. The band rows' setters
  answered nothing, so a list of Spell IDs written another way (`3044 14281` for `3044, 14281`) would have read as refused.
- **`d.get` has to answer a row's parent path with the table itself.** `NS.GetSetting("container")` and
  `NS.GetSetting("bandSet")` answer nil, because those prefixes name a selection and no stored table.

## Blockers

Three, each with one right fix, all fixed in the re-vendor's commit:

1. **The profile handler owes `O.DropSaveDrafts()`** (`CHANGELOG.md` v1.151.0, *What a consumer owes*).
   `core/RangeMaster.lua` `adoptProfile` calls it for a change, a copy and a reset. The library-absent stub answers it, inert.
2. **The band rows have no path that names their band.** `settings/BandSets.lua` gives Label and Spell IDs a `draftKey`.
   The band's place cannot be the key, because it moves when a band is added or removed. Neither can its table, because every
   edge edit replaces it (`modules/BandSets.lua` `sanitizeBand`). The key is `NS.BandSets.BandKey(band)`, a session name that
   the repair carries over. Both setters now answer.
3. **The `container.*` and `bandSet.*` rows** get a `draftKey` too, the item selected (`settings/Schema.lua`
   `NS.StampSelectionRows`). Without it the unsaved text of the rows directly under either prefix went at the next redraw.

## Declarations

- **Icons:** the 15 names are kept. The save box's check mark is `confirm`, already declared.
- **Forever:** `no.` is kept. The prune removed its files, and no TOC line names `LibKa0sForever.xml`.
- **Sounds:** no line, so the voice packs were pruned.
- **Whole-folder tests:** none. No suite pins an Options or Widgets minor, and the harness reads `LibKa0s.xml` for its files.
