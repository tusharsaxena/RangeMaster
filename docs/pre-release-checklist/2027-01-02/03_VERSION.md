# RangeMaster: version proposal, 2027-01-02

Carried from the record of 2027-01-01: nothing but documents changed since.

- Base: 2.2.0
- Level: minor
- Proposed: **2.3.0** (the owner confirms it)

Set by 4cb9103 (band sets for Devourer, Outlaw and Caster Druid, and a shipped set that follows the spec) and by the new settings:
b055031 (Tool window scale), c72dce1 (Sound delay and Sound interval), c4d83bd (Spacing) and e893a94 (Simulation step delay). The
helper ranked the last three as patch from their subjects; the version step raised them because each adds a settings row. It
lowered 2c22f1a from minor to patch: that commit re-pins perf budgets.

No breaking change found: `proposal.flags` is empty, the schema did not change, and no setting or slash verb was removed.

| Commit | Subject | Level | Reason |
|---|---|---|---|
| 0f487e9 | Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| fe93cfd | Smoke tests: the open release checks passed, the owner's word 2027-01-01 | none | touches only paths .pkgmeta ignores |
| aecba22 | Smoke tests: RANGE-23 to 25, BANDS-48 and 49 passed, the owner's word 2027-01-01 | none | touches only paths .pkgmeta ignores |
| e3129f1 | Smoke tests: RANGE-22 and BANDS-47 passed, the owner's word 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 2590671 | Pre-release: the owner waives the in-game capture for this release, 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 53000cc | Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 527b44e | Record automated tests 20270101-154915 for 2.3.0 | none | touches only paths .pkgmeta ignores |
| fe471e4 | docs: sync after DC-1 to DC-3: the report says whether a band set follows the spec | none | touches only paths .pkgmeta ignores |
| 2246a67 | docs: test and sim re-look after DC-1 to DC-3: nothing to fix | none | touches only paths .pkgmeta ignores |
| 8ac431f | docs: the debug check of 2027-01-01 is closed, all three rows built | none | touches only paths .pkgmeta ignores |
| 4d65070 | DC-1 + DC-2 + DC-3: say why a band set stays through a spec change | patch | adds log and report text, nothing for play |
| e94345d | Pre-release: the owner's answers on the debug check, 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 4402ae1 | Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| ab6a0f3 | docs: sync after RangeMaster#25: spec spell lists, and a band set that follows the spec | none | touches only paths .pkgmeta ignores |
| f43ef1d | TS6-1 + TS6-2 + TS6-3: test and sim re-look 2027-01-01: the modes on a spec's own ranges | patch | changes the README Tests badge only, nothing for a player |
| a065c4e | docs: debug coverage check after RangeMaster#25: three rows for the owner | none | touches only paths .pkgmeta ignores |
| 511b679 | Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 962f1e8 | Record automated tests 20270101-144458 for 2.3.0 | none | touches only paths .pkgmeta ignores |
| 546299d | Perf: raise bandSetDialogCopy's byte ceiling, 103700 to 106500 | none | touches only paths .pkgmeta ignores |
| 4cb9103 | Ranges: each spec reads its own, and a shipped set follows the spec (#25) | minor | adds three band sets, and a shipped set that follows the spec |
| 4cbc4be | Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 1f22c48 | Record automated tests 20270101-022123 for 2.3.0 | none | touches only paths .pkgmeta ignores |
| 20e2f47 | docs: sync with the code: the module map names General's Skin tab too | none | touches only paths .pkgmeta ignores |
| c613024 | RM-32: the architecture page names every settings row and General tab | none | touches only paths .pkgmeta ignores |
| 5ac1a07 | Docs: the dynamic-bands plan names options-ui-§11 for its refresh rule | none | touches only paths .pkgmeta ignores |
| 32594a7 | Pre-release: the owner's answers to the last list, 2026-12-31 | none | touches only paths .pkgmeta ignores |
| 6fbcaf1 | docs: sync with the code: DIAG-14 awaits sign-off, and who loads the settings harness | none | touches only paths .pkgmeta ignores |
| 5594aeb | docs: test and sim re-look again on 2026-12-31: nothing to fix | none | touches only paths .pkgmeta ignores |
| a905af5 | docs: close the debug coverage check of 2026-12-31, and check again: nothing to fix | none | touches only paths .pkgmeta ignores |
| 0bff3eb | DC-1 + DC-2: log the spell list edited on the page, and what a page turns down | patch | player files changed, nothing new named |
| e985e13 | docs: settings review against standard v2.154.0, nothing to rule | none | touches only paths .pkgmeta ignores |
| 58711aa | docs(audit): 2026-12-31 bundle against standard v2.154.0, one question saved | none | touches only paths .pkgmeta ignores |
| f39227e | Docs: quirks catalogs restamped to standard v2.154.0 | none | touches only paths .pkgmeta ignores |
| f32b39f | Pre-release: the owner's answers to the second list, 2026-12-31 | none | touches only paths .pkgmeta ignores |
| b87cbcd | SB-SET: Take the save box off the settings pages, with LibKa0s v1.152.0 | patch | player files changed, nothing new named |
| 8ebbe24 | README: Tool window scale, and the band set a Devourer starts on | patch | player files changed, nothing new named |
| 0129199 | docs: sync with the code: line numbers, report size, load order, five comments | patch | player files changed, nothing new named |
| 35fc522 | TS5-1 + TS5-2: test and sim re-look 2026-12-31: a sweep's sounds at any pace | patch | player files changed, nothing new named |
| 9503af2 | docs: the debug coverage check of 2026-12-31, awaiting two rulings | none | touches only paths .pkgmeta ignores |
| c7aff28 | DC-5: split the taking out of a band set from BandSets.Delete | patch | player files changed, nothing new named |
| cd51e71 | DC-9 + DC-19: ask the modes nothing while logging is off, and close the first bundle | patch | player files changed, nothing new named |
| 03067c7 | DC-11 + DC-12: put the displays and the band sets in the report | patch | player files changed, nothing new named |
| 07e325e | DC-13 + DC-14 + DC-16 + DC-17 + DC-19 + DC-20: log what did not happen, and an act once | patch | player files changed, nothing new named |
| a64ef9d | DC-7 + DC-8 + DC-9 + DC-10: say where a display sits, and what a fight held | patch | player files changed, nothing new named |
| 74c88e9 | DC-5 + DC-15 + DC-18: one line for each edit, and one for each bulk act | patch | player files changed, nothing new named |
| a73627f | DC-3 + DC-4 + DC-6: hold the login's lines until logging starts | patch | player files changed, nothing new named |
| 2fea34f | DC-1 + DC-2: log which band a display shows and why it hides | patch | player files changed, nothing new named |
| 87f3b1a | Seeds (forever): Distract stays the rogue's last ranged anchor (owner, 2026-12-31) | none | touches only paths .pkgmeta ignores |
| b98a2e7 | docs: close the settings review of 2026-12-30 and write the one after it | none | touches only paths .pkgmeta ignores |
| d0b9d89 | SETTINGS:gap:docs/settings-panel.md:fixed-by-design: record the sixteen fixed values | none | touches only paths .pkgmeta ignores |
| 2c22f1a | SETTINGS: hold the perf budgets after the new rows | patch | re-pins perf budgets, nothing new for a player (lowered from minor) |
| b4c5660 | SETTINGS:words:bandsets: name the header's acts whole, and say the defaults | patch | player files changed, nothing new named |
| 13c4677 | SETTINGS:gap:step-delay: mark the answer applied | none | touches only paths .pkgmeta ignores |
| e893a94 | SETTINGS:gap:step-delay: set the simulation's pace | minor | adds a setting, Simulation step delay (raised from patch) |
| c72dce1 | SETTINGS:gap:sound-timing: set when band sounds play, per container | minor | adds two settings, Sound delay and Sound interval (raised from patch) |
| c4d83bd | SETTINGS:gap:chip-spacing: set the gap between spell chips | minor | adds a setting, Spacing (raised from patch) |
| dd67cf9 | SETTINGS:words:containers: say every default, and gray the rows under an off switch | patch | player files changed, nothing new named |
| 03d23a2 | SETTINGS:move:general: draw the Window tab the right way up and Presets with six headings | patch | player files changed, nothing new named |
| c7ca00d | DEAD:core/LifecycleSetup.lua:NS.IsDisabled: remove an unused function | patch | player files changed, nothing new named |
| 33f9b89 | DEAD:settings/Containers.lua:NS.__containerRail: remove an unread test hook | patch | player files changed, nothing new named |
| 3753316 | DEAD:settings/Presets.lua:NS.PresetPickerHolding: remove an unused function | patch | player files changed, nothing new named |
| 3506627 | DEAD:modules/BandSets.lua:NS.BandSets.Normalize: remove an unused function | patch | player files changed, nothing new named |
| 25f0f94 | DEAD:modules/Anchors_Nameplate.lua:NS.Plates.ForEachHostile: remove an unused function | patch | player files changed, nothing new named |
| 172c2eb | RM-28: the long Containers-page suite is split, and three files are tracked by ID | none | touches only paths .pkgmeta ignores |
| 0b243a7 | RM-29: Taint Notes names all three of the addon's hooks | none | touches only paths .pkgmeta ignores |
| a2392f4 | RM-27: docs/settings-panel.md has its Fixed by design section | none | touches only paths .pkgmeta ignores |
| ed7b47e | RM-30: every window title tested and read from one constant | patch | player files changed, nothing new named |
| b63714d | RM-03: the disabled-state test also checks Open skin selector | none | touches only paths .pkgmeta ignores |
| a8b0224 | RM-26: a disabled Range Master no longer records the skin notice | patch | player files changed, nothing new named |
| 0376272 | Re-vendor LibKa0s v1.151.0: text boxes show whether their text is saved | patch | reads as a fix, re-vendor or wording change |
| f0c45bb | Pre-release: LibKa0s findings filed upstream | none | touches only paths .pkgmeta ignores |
| 94b64a4 | Pre-release: the owner's answers of 2026-12-31 | none | touches only paths .pkgmeta ignores |
| 72ac65b | Record release checklist 2026-12-31 | none | touches only paths .pkgmeta ignores |
| e4fff3e | README: when applying a preset asks first, and a two-paragraph description | patch | player files changed, nothing new named |
| 01f7344 | docs: sync with the code: the preset picker's waits and close, the login order, the debug tags | none | touches only paths .pkgmeta ignores |
| e4ed8bd | TS4-1 + TS4-2: test and sim re-look 2026-12-30: the sweep is held to every shipped band set | patch | player files changed, nothing new named |
| 332bd64 | docs: the debug coverage check of 2026-12-30, awaiting rulings | none | touches only paths .pkgmeta ignores |
| 50fdc50 | Seeds: save the Distract question, drop four that belong to Bank Ledger | none | touches only paths .pkgmeta ignores |
| f98964b | Seeds (forever): re-validated against 1.60.1.71619 (2026-12-30) | patch | player files changed, nothing new named |
| ca3c27f | Seeds (retail): re-validated against 12.1.7.71586 (2026-12-30) | patch | player files changed, nothing new named |
| 86ca95e | docs: a heading in the settings review the sample-name rule refused | none | touches only paths .pkgmeta ignores |
| 088186f | docs: the settings review of 2026-12-30, awaiting rulings | none | touches only paths .pkgmeta ignores |
| 0fd8bca | Audit 2026-12-30 against standard v2.153.1: 6 deviations, 1 blocks the release | none | touches only paths .pkgmeta ignores |
| e205230 | Re-vendor LibKa0s v1.150.0: kit revision 84, no change in game | none | touches only paths .pkgmeta ignores |
| f4c8179 | Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call | none | touches only paths .pkgmeta ignores |
| 19cfdcf | R2-RM: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows | patch | reads as a fix, re-vendor or wording change |
| afd3041 | RM-24: the skin picker's suite marks the preset picker seen itself, so it passes at every shard count | none | touches only paths .pkgmeta ignores |
| ee266a5 | Smoke: the owner passed the 2 checks of the 2026-12-28 issue batch | none | touches only paths .pkgmeta ignores |
| fd6e4e8 | RV-RM-F: the Color from rows say their default | patch | player files changed, nothing new named |
| b055031 | RV-RM: re-vendor LibKa0s v1.148.0 and add Tool window scale | minor | reads as something new a player can use |
| e479992 | Link the README's License, Standard and Tests badges (LibKa0s#174) | patch | player files changed, nothing new named |
| 3b18f9b | Re-vendor LibKa0s v1.145.0: no change in game | patch | reads as a fix, re-vendor or wording change |
| b559413 | Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game | none | touches only paths .pkgmeta ignores |
| ab1a201 | Showcase: publish to CurseForge | patch | player files changed, nothing new named |
| 91be8ba | Showcase: render the deck | none | touches only paths .pkgmeta ignores |
| 3323b3c | Re-vendor LibKa0s v1.143.0: no visible change | patch | reads as a fix, re-vendor or wording change |

## Release notes

- Fixed on Retail: some specs were shown in range at the wrong distance. Devourer now stops at 25 yards instead of 30, Survival at 40 instead of 50, and Holy Paladin reaches 40 instead of 30. Death Knights with Death's Reach and Augmentation with Arcane Reach are corrected too<br>- On Retail, Devourer, Outlaw, and Balance and Restoration Druid have band sets of their own. When you change spec, a shipped set you have not edited or chosen yourself changes with it. A set you picked with Use for this character before this version may change once; pick it again to keep it<br>- Added two sliders for each display's band sounds: how long a unit must stay in a band before its sound plays, and the shortest time between two sounds<br>- Added a Spacing slider for the gap between spell chips, and a Simulator tab under General that sets how fast Sim mode steps through your bands<br>- Added Tool window scale under General → Window. It resizes the skin picker, the debug window and the Sim mode panel, and leaves your displays alone

Drafted by the chain's version step, not by the owner. They are unchanged since the earlier records of the day, and were read for
AI-writing patterns then. 4d65070, the last change to player code, adds log and report text and needs no highlight.

No perf sentence: the perf suite ran and passed in battery 20270101-154915.
