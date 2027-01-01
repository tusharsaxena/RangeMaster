# Analysis — seed validation, 2026-12-30 (retail, wow 12.1.7.71586)

Hand-written. The second run of `docs/validate-seeds.md` on the `retail` flavor, inside the
`/dev-copilot:wow-pre-release` chain. The build is the newest live, non-bgdl `wow` build the builds API
listed on 2026-12-30. The run before it is `docs/seed-research/2026-11-25-retail/` (12.1.5.70961).

## What was checked

`defaults/SpellSeeds.lua`'s `retail` block: 13 classes, 147 ids across their chips, ladder and anchor
lists. That is 7 more than the 140 the first run left: the tier lists (RangeMaster#20), which had been
checked only by a replay of the first bundle's tables. Each class's role ranges were compared with its
own class preset, where the first run read the generic ones.

## What the build says

- **Nothing moved between 12.1.5 and 12.1.7.** All 140 entries both runs checked have the same name,
  range row, min, max and class verdict.
- **Every id exists and is its class's** (147 of 147 `ok`), and the comments' names agree with the build.
- **The 7 tier anchors reach exactly their tier's yards:** Mind Freeze 47528 and Felblade 232893 at 15,
  Skull Bash 106839 at 13, Hammer of Justice 853 at 10, Shadowstep 36554 and Charge 100 at 25, Wind
  Shear 57994 at 30.
- **One flag, where the first run had 8.** The class presets removed six `band-reach` flags, and the
  removal of Heroic Throw 57755 from the warrior's ladder removed the seventh.

## Rulings

No new ruling. The one flag, `band-reach` EVOKER.friendly 361469 (Living Flame, 25 yd under Healer's FAR
30-40), is already ruled **keep** in `tools/seeds/retail_rulings.json`, on the owner's ruling of 2026-11-19.

## Judgment calls applied

None. The run changed no shipped data, so it adds no smoke check. Only the header comment of
`defaults/SpellSeeds.lua` was rolled to this build.

## What a later run should re-check

- **RangeMaster#25 is outside these checks.** Consume 473662 and Reap 1226019 are still 0-25 yd on
  12.1.7, while the Demon Hunter's `ranged` role is led by Throw Glaive 185123 and Torment 185245 at
  30 yd. The tool compares a role's longest reach with its class preset's band, class by class. It
  passes here and says nothing about a spec whose main spells reach less far.
- Disrupt 183752's range: still 0-5 on this build.
