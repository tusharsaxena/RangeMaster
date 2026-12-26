# Range Master: version proposal, 2026-12-26

- Base: 2.1.0 (RangeMaster.toc `## Version:` at 2.1.0-release)
- Proposed: **2.2.0**, by the owner's ruling. The owner confirmed it, and the bump (4706b22) wrote it.

## The owner's ruling

The owner ruled on 2026-12-26, after the day's releases were pushed and synced: "for all of the addons, make them a
minor version increase - so they should all be on 2.2.0 now". Every roster addon ships as 2.2.0, Range Master with
them. The release made earlier today as 2.1.1 (2bf0a34) was never tagged; 4706b22 re-versioned it to 2.2.0 with no
code change of its own, and the same Version History row now heads 2.2.0 (README.md:213).

## What releasing-§3 alone reads (for the record)

The helper proposed minor (2.2.0), set by one commit:

| Commit | Helper's level | Reason | Read from the diff |
|---|---|---|---|
| 7047cde | minor | "reads as something new a player can use" | **lowered to none/patch**: README.md only, the Usage section restructured into sub-sections. It adds no feature, setting or verb. |

The rest are patch or none. The commits that set patch include 7fd905d (TS3-1 + TS3-2 + TS3-3: the preset picker
refused under a running sweep, the first-run showing waits for its stop, Test mode kept as found; fixes, with one
refusal message in locales/enUS.lua), e5766adb (first-run pickers wait for the idle moment), 0b5a523b (open timers),
7cbf533f (icon crop 0.08), 4a1c043c (element order and spell list on the pooled list), 91d1142b (a review fix),
c102b25 (the preset picker no longer turns Test mode on at its close over the skin picker) and the LibKa0s re-vendors
v1.137.0 to v1.142.0. 9791d93 (README names `/rm config`) and 663aafd (Documentation map) are docs only. 2bf0a34 and
4706b22 are the version itself, 7fe3166 the 2.1.1 row's wording.

Checked against the diffs: no change under `defaults/` (`proposal.flags` empty) and no slash verb added or removed.
The settings changes are degraded-stub helpers (settings/OptionsSetup.lua), the pooled lists and the preset picker's
Sim-mode refusal, so a player sees no new row.

By releasing-§3 alone the level is **patch** (2.1.1): nothing in the range is new for a player to use, and nothing
breaks. The owner's ruling sets 2.2.0 instead, a minor step: the proposal is the owner's to confirm (releasing-§4
step 3), and the owner named 2.2.0.
