# Range Master: debug coverage, fix list, 2027-01-01

3 rows, 1 of them blocking. All come from `4cb9103` (RangeMaster#25), which is newer than the last check and the newest audit
(`docs/audits/2026-12-31`), so no audit row lists them. The code is the same on both clients, but WoW Forever has no specs: only
DC-2 can show there. The example values are illustrations.

## Blocks a release

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-1 | `DEBUG:missing:modules/BandSetChoice.lua:followSpec` | F16 | `modules/BandSetChoice.lua:321-325` | debug-logging-§8 |

| Row | Before | After, with an example | Fires | Test |
|---|---|---|---|---|
| DC-1 | Nothing. After a spec change the character's band set stays and no line says why. It stays when the player chose it or its first set was deleted, when it was edited, renamed or given a sound, and when it is no set of this class | `[BandSets] spec 1480: band set 1 stays, not devourer: chosen by hand, or its set was deleted`. The other reasons: `edited, renamed or given a sound`, `not a shipped set of this class` | on change (`DebugChanged`), one per spec change that moves nothing; none when the set is already the spec's, and none for 100 more spell events. A set that fits again re-arms the line | each of the reasons writes its line once; 100 more spell events write none; a move writes only the move's line; logging off builds nothing |

`followSpec` is at a complexity of 15, the limit, so the reasons need a small function of their own.

## Does not block

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-2 | `DEBUG:missing:diagnostics:bandsets:held` | F16 | `modules/Diagnostics.lua:128` | debug-logging-§14 |
| DC-3 | `DEBUG:noise:modules/BandSetChoice.lua:followSpec` | F16 | `modules/BandSetChoice.lua:312`, `:330` | debug-logging-§9 |

| Row | Before | After, with an example | Fires | Test |
|---|---|---|---|---|
| DC-2 | `assigned set 1 'Demon Hunter' (from demonhunter, edited=false)`. The report does not say that the player chose the set (`bandSetHeld`), nor that a new name or a sound also keeps it: `edited` reads the bands alone | `assigned set 1 'Demon Hunter' (from demonhunter, edited=false, follows the spec=no: chosen by hand, or its set was deleted)` | in the report, on the line it has now | the report says yes for an untouched shipped set, and no with its reason for a chosen, a renamed and an edited one; it writes nothing to the store |
| DC-3 | Two lines for one move when the profile holds one set: `the one set 1 became the devourer preset, this spec's`, then `spec 1480: band set 1 assigned (devourer), in place of 1`, which says the set took its own place | One: `[BandSets] spec 1480: band set 1 became the devourer preset, this spec's` | one per spec change in such a profile | the move in a profile with one set writes one line, and with two sets its one line as now; the first load of a Devourer keeps its lines |

## What the fixes would change

The first session stays at 171 lines. The second would gain 2 on Retail (DC-1) and lose 2 (DC-3), and so stay at 21. The
steady state stays at 0, and the report at 78 lines.

## For LibKa0s

- **L-1** `DEBUG:unsafe:LibKa0s/Schema.lua:ResetCounted` is still in v1.152.0 (`LibKa0s/Schema.lua:739`). The owner answered it
  on 2026-12-31 and it is filed as LibKa0s#184. It does not block this addon. Nothing new was found.

## Side findings

- **A display with a pick of its own does not follow the spec.** A pick beats the assignment (`modules/BandSetChoice.lua:395`),
  and `followSpec` releases none, where **Use for this character** does (`modules/BandSetChoice.lua:265`). That is right for
  a pick made by hand. But the upgrade to settings version 5 also stored one on every display of the character that loaded
  first, so on a store that old the displays keep the class's set after the spec change. Played headless: the assignment moved to
  set 3 and the display stayed on set 1. The report shows both. The first public release, 2.0.0, already had version 6, so only
  stores from before it are touched. Not fixed here.
