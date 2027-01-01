# Analysis — seed validation, 2026-12-30 (forever, wowf 1.60.1.71619)

Hand-written. The second run of `docs/validate-seeds.md` on the `forever` flavor, inside the
`/dev-copilot:wow-pre-release` chain. The build is the newest live, non-bgdl `wowf` build the builds API
listed on 2026-12-30. The run before it is `docs/seed-research/2026-11-25-forever/` (1.60.1.71091).

## What was checked

`defaults/SpellSeeds.lua`'s `forever` block: 9 classes, 104 ids across their chips, ladder and anchor
lists. That is 11 more than the 93 the first run left: the tier lists (RangeMaster#20), which had been
checked only by a replay of the first bundle's tables. Each class's role ranges were compared with its
own class preset, where the first run read the generic ones.

## What the build says

- **Nothing moved between 1.60.1.71091 and 1.60.1.71619.** All 93 entries both runs checked have the
  same name, rank text, range row, min, max and class verdict.
- **Every id exists, is its class's and is rank 1 or has no rank** (104 of 104 `ok`, no `rank` flag), and
  the comments' names agree with the build.
- **The 11 tier anchors reach exactly their tier's yards,** and the two with a min range (Charge 100 and
  Intercept 20252, 8-25) fit their band's near edge.
- **The hunter's dead zone still fits:** no `gap-fit` flag.
- **One flag, where the first run had 11.** The class presets removed eight `band-reach` flags, and the
  removal of Throw 2764 from two ladders removed the two `ladder-min` flags.

## Rulings

No new ruling. The one flag, `band-reach` MAGE.friendly 1459 (Arcane Intellect, 30 yd under Healer's FAR
30-40), is already ruled **keep** in `tools/seeds/forever_rulings.json`, on the owner's ruling of 2026-11-19.

## Judgment calls applied

None. The run changed no shipped data, so it adds no smoke check. Only the header comment of
`defaults/SpellSeeds.lua` was rolled to this build.

## Needs owner review

- **Distract 1725 as the Forever rogue's last ranged anchor**, carried over from the first run. It is
  0-30 yd on this build too. It is cast with a targeting circle (game knowledge; these tables do not
  show targeting), so a unit range check may never answer it. The collection's smoke sheet records its
  "Decide" row as passed on 2026-11-25 without saying keep or remove, so the question is asked again as
  `SEED:forever:shipped:no-range:ROGUE.ranged:1725`. The data is unchanged.

The first run's other review item, whether the Forever presets' yards should match a 30 yd world, was
settled by the class presets of RangeMaster#20.
