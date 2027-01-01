# Per-spec ranges (RangeMaster#25)

**The problem.** On Retail a Devourer read in range to 30 yd while its spells stop at 25. One spell list
served every spec of a class and asked the longest spell first, and a character's band set never moved
after its first load (R4-RM-01).

**What the data showed.** All 40 Retail specs were walked from 1 to 60 yd through the real code, on
build 12.1.7.71586's tables (wago.tools). Wrong always: Devourer (30, not 25), Survival (50, not 40),
Holy Paladin (30, not 40). Wrong with a talent: Death Knights with Death's Reach (40, not 30), Devourer
with Champion of the Glaive, Augmentation with Arcane Reach (30, not 25). Labels for a spell the spec
does not have: Outlaw (STEP), Balance and Restoration Druid (BASH).

**What changes** (the owner said yes to all four, 2027-01-01):

1. A spec can have its own list for a role (`specs` in `defaults/SpellSeeds.lua`). The reading changes,
   not stored data, so shipped sets already in a profile are corrected and edits stay.
2. Devourer, Outlaw and Caster Druid get band sets of their own (`SPEC_PRESETS`).
3. A shipped set nobody edited or chose follows the spec. This replaces R4-RM-01's "not on a respec".
   **Use for this character**, and a delete that moves the assignment, hold it (`bandSetHeld`).
4. `tests/test_spec_reach.lua` walks all 40 specs in the suite, on data `tools/seeds/spec_reach.py`
   reads off a build.

**Approaches not taken.** Shortest spell first for every class: a talent that lengthens the main spell
would then be missed. A preset per spec for all 40: 32 of them would repeat their class's. Writing new
yards into stored sets: it could overwrite a player's edit, and the spell decides the edge anyway.

**Not covered.** The data says what the client reports for a base spell. Whether it reports talented
ranges the same way for every spec is for RANGE-22 to RANGE-25 in `docs/smoke-tests.md`.
