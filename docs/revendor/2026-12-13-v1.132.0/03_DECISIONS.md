# 03 Decisions: LibKa0s v1.131.1 -> v1.132.0

The decision-maker is the executor agent for item RV-RM of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`,
acting on the owner's behalf with no interview (the run's rule). The run pre-decides two things: adopt
LibKa0s#138 wherever test or sim draws the player (owner ruling 2026-12-13: real class and spec, sample name
and realm), and fix this repo's open LibKa0s#135 rows. Declines are recorded here and not filed (the run
makes no GitHub writes).

- **A1-A3:** delivered on the copy; nothing to decide.
- **B1, the sample "you": adopt, as a guard only.** A grep for `UnitName("player")`, `UnitFullName`,
  `GetRealmName`, `GetNormalizedRealmName`, `CharacterKey`, `RealmKey` and `"Testchar"` over `core/`,
  `modules/`, `settings/` and `tests/` finds no read. Nothing in Test mode, an unlock or Sim mode draws the
  player: the sim is a distance (`modules/Sim.lua:104`, `Target at %d yd`), the placeholder a range
  (`20–25`), and the nameplate stand-in is labeled by its unit row (`modules/Anchors_Mockplate.lua:98-103`,
  `Nameplate (Target)`). `modules/BandSetChoice.lua:80` reads the AceDB profile name, which can be
  `Name - Realm`, but only as a storage key; it is never drawn in either mode. So there is no
  `SampleYou` / `SampleYouAs` call to add and no label to swap. One case in `tests/test_modes.lua`
  (`test_no_real_name`) wraps Test mode, an unlock and a whole sim sweep in `T.assertNoRealName(M, fn)`, so a
  later change that draws the player's name in either mode goes red.
- **B2, `W.FramePick`: not now.** It replaces owned code, and its left-click pick is the confirm this
  addon's picker deliberately avoids (a click also reaches the frame under the overlay). Revisit if the
  library offers a keyboard confirm. Would-be issue (not filed): `state:triaged`, `severity:low`, "Adopt
  LibKa0s W.FramePick once it can confirm from the keyboard (v1.132.0)".
- **B3, minimize mark / `W.Fold`: never for the band set dialogs** (a modal has nothing to fold). The HUD
  rollout is the run's own follow-up issue, not this addon's decline.
- **B4, muted tab: never** (no tab here has its own on/off switch).
- **B5, SkinEUI keys: never** (no `S.Checkbox` here passes them).

## LibKa0s#135 rows naming RangeMaster

- **RangeMaster S-1** (General Defaults clears `skin.pickerSeen`): open at `e80c447`
  (`settings/Schema.lua:402` exempted only the minimap row). Fixed in this run: `skin.pickerSeen` joins
  `resetExempt`, pinned by a new `tests/test_skin_picker.lua` case that presses the page's parked Defaults
  handler (red without the exemption, checked on a scratch worktree of `e80c447`).
- The issue's other RangeMaster rows (GT-1, RV130-1, RD-1) are under *Reviewed, not needed*: nothing to do.
  Rows tagged `RM-…` under other repos (CharacterLedger RM-SF-1, RM-SF-2; CombatTrail RM-1; LootHistory
  RM-1; MultiMeters MM-RM-1, MM-RM-2; PGFE PGFE-RM-1) are finding ids of those repos, not this addon.

No candidate is unreached.
