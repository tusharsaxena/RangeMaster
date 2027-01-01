# Range Master: debug coverage, fix list, 2026-12-31

2 rows, 1 of them blocking. Both are for both clients. Neither is in the newest audit (`docs/audits/2026-12-30`). The earlier
bundle missed both: it read the settings pages' rows, which all go through the seam that writes `[Set]`, and not the two
lists and dialogs that write or refuse on their own. The example values are illustrations.

## Blocks a release

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-1 | `DEBUG:missing:settings/Containers_SpellChips.lua:writeList` | F9 | `settings/Containers_SpellChips.lua:76` | debug-logging-§10 |

| Row | Before | After, with an example | Fires | Test |
|---|---|---|---|---|
| DC-1 | Nothing. A spell added, removed or dragged on a container's Spell chips list, and **Use class defaults**, are stored with no line. The same list written with `/rm set` has its `[Set]` line | `[Containers] 1 spell chips (HUNTER) = 75, 185358`, and `[Containers] 1 spell chips (HUNTER) = class defaults` | one per edit the player makes; nothing with logging off | an add, a remove, a move and the defaults write one line each; `/rm set` still writes its one `[Set]` line alone; logging off joins no list |

## Does not block

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-2 | `DEBUG:missing:settings/BandSetDialogs.lua:copyBands` | F7, F9 | `settings/BandSetDialogs.lua:516`, `:519`, `:549`, `:616`, `:631`, `settings/BandSets.lua:181`, `:431`, `settings/Containers_SpellChips.lua:115`, `:120` | debug-logging-§8 |

| Row | Before | After, with an example | Fires | Test |
|---|---|---|---|---|
| DC-2 | Chat only, when a settings page or a band set dialog turns the player down: a copy or a restore whose set is gone, deleting the last band set, spell IDs that are not numbers, a spell that is already listed, a list that is full | `[BandSets] copy into 2 refused: the set or its source is gone`, `[BandSets] restore 2 refused: no preset to restore`, `[BandSets] delete 1 refused: the last set`, `[BandSets] set 2 band 1: spell IDs refused: not whole numbers`, `[Containers] 1 spell chips: 75 refused: already listed` | one per refusal | each refusal writes one line; the same act accepted writes none of these |

## What the fixes would add

DC-1 adds 2 lines to the measured session. DC-2 adds none, because the session has no such refusal. The steady state stays at 0.

## For LibKa0s

- **L-1** `DEBUG:unsafe:LibKa0s/Schema.lua:ResetCounted` is still in v1.151.0. The owner answered it on 2026-12-31 and it was
  filed upstream. It does not block this addon. Nothing new was found.

## Side findings

- Building the first list took `BandSets.Delete` to a complexity of 16, over the limit of 15. It was split in this run.
