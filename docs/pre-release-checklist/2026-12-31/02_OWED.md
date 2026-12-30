# RangeMaster: owed before the release, 2026-12-31

## The owner, in game

- **REL-LOAD-1** (B7, docs/smoke-tests.md:1471, result at :1475): log in and `/reload` on Retail and on WoW Forever with Lua
  errors on. Its passes are dated 2026-12-25, before the last tag. Run it on the final build.
- **PRESET-8** (B8, docs/smoke-tests.md:1103), blank, new since the tag: the preset picker opened over the skin picker.
- **FADE-13** (B8, docs/smoke-tests.md:1396), blank, new since the tag: the Tool window scale tooltip names this addon's windows.

## The owner, a decision

- **Issue #25** (B9, https://github.com/tusharsaxena/RangeMaster/issues/25): bug, severity:high, untriaged. The band sets do not match
  each Retail spec's real range. It blocks while it is open with that label, and no question in the attempt file covers its fix.
- **The version**: confirm 2.3.0.

### Questions that block the release (10)

- **`RM-26`** (core/SkinSetup.lua:348): Fix RM-26 (05_EXECUTION_PLAN.md Sprint 1; slash-commands-§7, a MUST graded Medium): shall a disabled Range Master stop recording the skin notice in saved data a few seconds after login? *Recommended:* Yes: a two-line change with a test, and the only finding that blocks the release.
- **`DEBUG:missing:modules/Container.lua:resolveBand`** (modules/Container.lua:735): DC-1: Shall the log say which band a display shows, at what range, and which spell decided it, written only when the band changes? *Recommended:* Yes. This is what the addon is for, and the line is held to a change of band, once a second at most, so it cannot flood the log.
- **`DEBUG:missing:modules/Container.lua:present`** (modules/Container.lua:809): DC-2: Shall the log say when a display hides or shows, and which rule hid it? *Recommended:* Yes. A display that vanished is the most likely report for this addon, and each hide has one clear reason.
- **`DEBUG:missing:modules/Range.lua:rebuildNow`** (modules/Range.lua:580): DC-3: Shall the log say which spells the range bands ask, whenever that choice changes? *Recommended:* Yes. A wrong band is most often a wrong spell, as in the open bug #25.
- **`DEBUG:missing:core/Database.lua:climbLadder`** (core/Database.lua:452): DC-4: Shall the login's upgrade and first-time setup lines wait until logging is turned on, so that they can be read? *Recommended:* Yes. Without it, settings changed by an update cannot be told from settings the player changed.
- **`DEBUG:missing:modules/BandSets.lua:announce`** (modules/BandSets.lua:90): DC-5: Shall every edit of a band set, and its deletion, leave a line in the log? *Recommended:* Yes. Deleting a set moves displays to another one, which looks like a bug when nothing records it.
- **`DEBUG:missing:modules/BandSetChoice.lua:EnsureAssigned`** (modules/BandSetChoice.lua:292): DC-6: Shall the log say when a character has no band set yet because its spec is not known? *Recommended:* Yes. It is one of the open questions of bug #25: why that Devourer had the class set.
- **`DEBUG:missing:modules/Anchors_Nameplate.lua:placeOn`** (modules/Anchors_Nameplate.lua:159): DC-7: Shall the log say when a display cannot sit on its nameplate, and why? *Recommended:* Yes. It is the same line the unit frames have, and plates coming and going stay out of the log.
- **`DEBUG:missing:modules/Anchors_Screen.lua:disable`** (modules/Anchors_Screen.lua:158): DC-8: Shall switching a display off with the close mark on its drag strip leave a line in the log? *Recommended:* Yes. A display that is gone after a stray click is an easy thing to report and a hard one to explain.
- **`DEBUG:unsafe:core/RangeMaster.lua:setMode`** (core/RangeMaster.lua:351): DC-9: Shall the log's small preparations stop while logging is off? *Recommended:* Yes. Nobody would notice the cost, but the rule has no smaller size, and the lines stay the same.

### Other questions that change files (45)

The verdict stays blocked while one of these is open. "Leave" closes one for this release.

- **`RM-03`** (tests/test_disabled.lua:576): Fix RM-03 (05_EXECUTION_PLAN.md Sprint 2; slash-commands-§7 step 8, a MUST graded Low): shall the disabled-state test also check the launcher menu's Open skin selector entry? *Recommended:* Yes: test only, no change in game.
- **`RM-27`** (docs/settings-panel.md:263): Fix RM-27 (05_EXECUTION_PLAN.md Sprint 3; options-ui-§27, a MUST graded Low): shall docs/settings-panel.md gain its Fixed by design section? *Recommended:* Yes: document only.
- **`RM-28`** (docs/automated-tests/RESULTS.md:181): Fix RM-28 (05_EXECUTION_PLAN.md Sprint 3; automated-tests-§4, a MUST graded Low): shall the four large files on the watch list get a fix or a tracked ID? *Recommended:* Yes: split the one file near the cap and track the other three.
- **`RM-29`** (docs/ARCHITECTURE.md:184): Fix RM-29 (05_EXECUTION_PLAN.md Sprint 3; documentation-§5, a MUST graded Low): shall Taint Notes name all three of the addon's hooks? *Recommended:* Yes: document only.
- **`RM-30`** (core/PerfSetup.lua:43): Fix RM-30 with its dependent RM-30a (05_EXECUTION_PLAN.md Sprint 2; standalone-windows, Title text: a MUST and a SHOULD, both graded Low): shall every window title be tested and read from one constant? *Recommended:* Yes: no visible change.
- **`SETTINGS:move:general/window`** (settings/Schema.lua:479): D-5: Shall the General > Window tab be put the right way up? *Recommended:* Yes: it is a defect, and the documentation already describes the right order.
- **`SETTINGS:move:general/presets`** (settings/Presets.lua:128): D-6: Shall the General > Presets tab lose its Undo heading and the plus signs in two card texts? *Recommended:* Yes: small, and nothing moves.
- **`SETTINGS:gap:modules/Elements_Spells.lua:chip-spacing`** (modules/Elements_Spells.lua:27): D-1: Shall the gap between two spell chips become a setting? *Recommended:* Yes: a small row beside Size (px).
- **`SETTINGS:gap:modules/Sounds.lua:sound-timing`** (modules/Sounds.lua:34): D-2: Shall the timing of band sounds become two settings? *Recommended:* Yes: sounds behave as today until a slider is moved.
- **`SETTINGS:gap:modules/Sim.lua:step-delay`** (modules/Sim.lua:49): D-3: Shall the speed of the simulation become a setting? *Recommended:* Yes: the standard names this row and three sibling addons have it. The cost is a tab with one row.
- **`SETTINGS:gap:docs/settings-panel.md:fixed-by-design`** (docs/settings-panel.md:263): D-4: Shall sixteen values stay fixed, each with its reason written down? *Recommended:* Yes: name any row you would rather have as a setting.
- **`SETTINGS:words:containers/general`** (settings/Containers.lua:220): D-7: Shall the words on Containers > General > General be brought to the standard? *Recommended:* Yes.
- **`SETTINGS:words:containers/position`** (settings/Containers.lua:307): D-8: Shall the words on Containers > General > Position be brought to the standard? *Recommended:* Yes.
- **`SETTINGS:words:containers_display/layout`** (settings/Containers_Display.lua:345): D-9: Shall the words on Containers > Display > Layout be brought to the standard? *Recommended:* Yes: the order /rm set takes does not change.
- **`SETTINGS:words:containers_display/frame`** (settings/Containers_Display.lua:194): D-10: Shall the words on Containers > Display > Frame be brought to the standard? *Recommended:* Yes.
- **`SETTINGS:words:containers_display/number`** (settings/Containers_Display.lua:223): D-11: Shall the words on Containers > Display > Number be brought to the standard? *Recommended:* Yes.
- **`SETTINGS:words:containers_display/text`** (settings/Containers_Display.lua:272): D-12: Shall the words on Containers > Display > Text be brought to the standard? *Recommended:* Yes.
- **`SETTINGS:words:containers_display/dot`** (settings/Containers_Display.lua:314): D-13: Shall the words on Containers > Display > Dot be brought to the standard? *Recommended:* Yes: the size tooltip is wrong today.
- **`SETTINGS:words:containers_display/spell-chips`** (settings/Containers_Display.lua:332): D-14: Shall the words on Containers > Display > Spell chips be brought to the standard? *Recommended:* Yes.
- **`SETTINGS:words:bandsets/general`** (settings/BandSets.lua:429): D-15: Shall three tooltips on Band sets > General and Bands be brought to the standard? *Recommended:* Yes.
- **`SETTINGS:words:bandsets/header`** (settings/BandSets.lua:795): D-16: Shall the Band sets header buttons name what they act on? *Recommended:* Yes, or keep: then the mockup is written down as the reason.
- **`SEED:forever:shipped:no-range:ROGUE.ranged:1725`** (defaults/SpellSeeds.lua:112): On WoW Forever, shall Distract stay as the rogue's last ranged anchor, the spell asked when neither Throw nor a Shoot spell can answer? *Recommended:* Accept (keep): when Distract gives no answer the band already falls back to its yards, so it costs nothing. Resembles the ladder ruling of 2026-11-25, which left Distract out of the rogue's ladder for the same reason.
- **`DEBUG:missing:modules/ContainerManager.lua:FlushPending`** (modules/ContainerManager.lua:97): DC-10: Shall the log say when the changes combat held back were made? *Recommended:* Yes. It closes a line that is there already.
- **`DEBUG:missing:diagnostics:displays`** (modules/Diagnostics.lua:128): DC-11: Shall the diagnostics report list every display, with its range, band and the reason it is hidden? *Recommended:* Yes. It answers most reports at once without a log.
- **`DEBUG:missing:diagnostics:bandsets`** (modules/Diagnostics.lua:128): DC-12: Shall the diagnostics report show the character's class, spec, band sets and the spells the bands ask? *Recommended:* Yes. With it, that bug report would have carried its own cause.
- **`DEBUG:missing:settings/Presets.lua:MaybeShowPresetPicker`** (settings/Presets.lua:675): DC-13: Shall the log say when a first-run window waits, and what it waits for? *Recommended:* Yes. It is cheap, and it only happens on a new profile.
- **`DEBUG:missing:settings/Slash.lua:runNew`** (settings/Slash.lua:178): DC-14: Shall commands the addon itself turns down leave a line, as the library's refusals do? *Recommended:* Yes. It makes the refusals even.
- **`DEBUG:missing:core/RangeMaster.lua:NS.OnProfileDeleted`** (core/RangeMaster.lua:474): DC-15: Shall deleting a profile leave a line in the log? *Recommended:* Yes. It is one line.
- **`DEBUG:missing:settings/BandSetDialogs.lua:buttons`** (settings/BandSetDialogs.lua:274): DC-16: Shall errors caught on the Band sets page and its dialogs also go to the log? *Recommended:* Yes. The copied log then holds the error.
- **`DEBUG:missing:modules/Sounds.lua:play`** (modules/Sounds.lua:74): DC-17: Shall the log say when a band's sound cannot be played? *Recommended:* Yes. It is written once per sound. A sound that plays stays unlogged.
- **`DEBUG:noise:modules/ContainerManager.lua:Create`** (modules/ContainerManager.lua:287): DC-18: Shall a preset, a position reset and a new profile write one line each instead of one per display? *Recommended:* Yes. The one line already holds the count.
- **`DEBUG:noise:modules/Preview.lua:Preview.Refresh`** (modules/Preview.lua:70): DC-19: Shall the second line about the same mode or lock change go? *Recommended:* Yes. The lines that say more stay.
- **`DEBUG:missing:modules/Ticker.lua:Ticker.SetCombat`** (docs/debug.md:36): DC-20: Shall the five flows that are better left out of the log be written down as left out on purpose? *Recommended:* Yes. It costs only words, and the next check will not raise them again.
- **`DOCS:tests/test_debuglog.lua:core/DebugLogSetup.lua`** (tests/test_debuglog.lua:265): Shall this test comment point at the console's setup without a line number? *Recommended:* Yes: comment only; a line number would drift again.
- **`DOCS:tests/test_surface_parity.lua:core/DebugLogSetup.lua`** (tests/test_surface_parity.lua:73): Shall this second comment with the same wrong line lose its line number too? *Recommended:* Yes: comment only.
- **`DOCS:tests/test_envsetup.lua:tests/_kit/mock_base.lua`** (tests/test_envsetup.lua:19): Shall this test comment cite the test kit's note without a line number? *Recommended:* Yes: comment only; the kit moves at every re-vendor.
- **`DOCS:tests/test_coresetup.lua:libs/LibKa0s/PerfPanel.lua`** (tests/test_coresetup.lua:60): Shall this test comment cite the library's close button without line numbers? *Recommended:* Yes: comment only.
- **`DOCS:settings/Presets.lua:turns test mode off`** (settings/Presets.lua:171): Shall two comments in the preset picker say what closing it does to Test mode today? *Recommended:* Yes: comment only. docs/settings-panel.md had the same mistake and is fixed in this sync.
- **`DEAD:modules/Anchors_Nameplate.lua:NS.Plates.ForEachHostile`** (modules/Anchors_Nameplate.lua:220): Shall NS.Plates.ForEachHostile, which the addon never calls, be removed? *Recommended:* Yes: unused code, no change in game.
- **`DEAD:modules/BandSets.lua:NS.BandSets.Normalize`** (modules/BandSets.lua:528): Shall NS.BandSets.Normalize, which the addon never calls, be removed? *Recommended:* Yes: unused code, no change in game.
- **`DEAD:settings/Presets.lua:NS.PresetPickerHolding`** (settings/Presets.lua:777): Shall NS.PresetPickerHolding, which the addon never calls, be removed? *Recommended:* Yes: its comment misleads, and nothing in game changes.
- **`DEAD:settings/Containers.lua:NS.__containerRail`** (settings/Containers.lua:162): Shall the test hook NS.__containerRail, which nothing reads, be removed? *Recommended:* Yes: one unused line.
- **`DEAD:core/LifecycleSetup.lua:NS.IsDisabled`** (core/LifecycleSetup.lua:138): Shall NS.IsDisabled, which the addon never calls, be removed? *Recommended:* Yes: unused code, no change in game.
- **`README:Tool window scale`** (README.md:136): Shall the README mention the Tool window scale setting, which is new since 2.2.0? *Recommended:* Yes: it is new in this release, and the section stays within its word limit.
- **`README:Devourer band set`** (README.md:168): Shall the FAQ say that a Devourer Demon Hunter starts on the Caster 40 band set, not the Demon Hunter one? *Recommended:* Yes if #25 is not fixed in this release; otherwise leave it, because the fix will change the answer.

### Questions that change nothing here (2)

- **`SETTINGS:words:libka0s/class-color-note`** (libs/LibKa0s/OptionsCompose.lua:122): D-17: Shall LibKa0s be asked to fix a color tooltip that names a box this addon does not have? *Recommended:* Yes.
- **`DEBUG:unsafe:LibKa0s/Schema.lua:ResetCounted`** (libs/LibKa0s/Schema.lua:739): L-1: Shall LibKa0s get an issue to count a profile reset's changed settings only while logging is on? *Recommended:* Yes, one issue for all addons: it is small and runs once per reset.

### Warnings to read

- W1: 18 older smoke checks (INSTALL-5, INSTALL-7, INSTALL-8, INSTALL-9, RANGE-6, BANDS-26, BANDS-27, BANDS-28, BANDS-29, BANDS-30, ANCHOR-10, ANCHOR-13, ANCHOR-14, ANCHOR-15, ANCHOR-16, ANCHOR-17, ANCHOR-18, ANCHOR-19).
- W2: 3 open enhancements (#23, #11, #9).
- W3: screenshots older than the General > Window tab as it is now.
- W6: 5 Low audit rows (RM-03, RM-27, RM-28, RM-29, RM-30).
- W7: 11 debug rows that do not block (DC-10 to DC-20).

## A command

Once the questions are answered, `/dev-copilot:wow-pre-release RangeMaster` runs all of these in order:

- B17: `/dev-copilot:wow-apply-fixes` for RM-26, and the Low rows and dead code the owner accepts.
- B18: `/dev-copilot:wow-debug-coverage fix` for DC-1 to DC-9, and the rows of W7 the owner accepts.
- B13: `/dev-copilot:sync-docs` for the comment citations (01_CHECKLIST.md, B13).
- B16: `/dev-copilot:wow-readme apply` for README.md:136 and README.md:168.
- B4 and B15: `/dev-copilot:wow-automated-tests release=2.3.0 commit`, after everything above.

Optional, W3: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once this check reads ready.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then `/dev-copilot:wow-release-checklist after-bump`.
