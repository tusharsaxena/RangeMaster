# RangeMaster: version, 2027-01-02

- Base: 2.2.0
- Released as: **2.3.0** (minor), in 936cb956. The owner confirmed it on 2027-01-02.
- Set by:
  - 4cb9103 Ranges: each spec reads its own, and a shipped set follows the spec (#25)
  - b055031 RV-RM: re-vendor LibKa0s v1.148.0 and add Tool window scale
  - c72dce1 SETTINGS:gap:sound-timing: set when band sounds play, per container
  - c4d83bd SETTINGS:gap:chip-spacing: set the gap between spell chips
  - e893a94 SETTINGS:gap:step-delay: set the simulation's pace

The whole proposal is in the ready record: `git show 936cb956^:docs/pre-release-checklist/2027-01-02/03_VERSION.md`.

## Release notes, as they stand in the README

- Fixed on Retail: some specs were shown in range at the wrong distance. Devourer now stops at 25 yards instead of 30, Survival at 40 instead of 50, and Holy Paladin reaches 40 instead of 30. Death Knights with Death's Reach and Augmentation with Arcane Reach are corrected too
- On Retail, Devourer, Outlaw, and Balance and Restoration Druid have band sets of their own. When you change spec, a shipped set you have not edited or chosen yourself changes with it. A set you picked with Use for this character before this version may change once; pick it again to keep it
- Added two sliders for each display's band sounds: how long a unit must stay in a band before its sound plays, and the shortest time between two sounds
- Added a Spacing slider for the gap between spell chips, and a Simulator tab under General that sets how fast Sim mode steps through your bands
- Added Tool window scale under General → Window. It resizes the skin picker, the debug window and the Sim mode panel, and leaves your displays alone
