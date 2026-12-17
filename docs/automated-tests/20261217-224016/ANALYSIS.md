# Analysis — 20261217-224016

- **Addon:** RangeMaster 2.0.0 → 2.1.0 (release run, `release` = `2.1.0` in [`manifest.json`](manifest.json))
- **Verdict:** green
- **Commit:** 33bf921 (feat/2026-12-17-release-2.1.0)
- **Previous run:** 20261211-001128 (the 2.0.0 release run)

## Headline

Green on both client profiles, and the 2.1.0 release gate passes: all four suites pass, 0 functions are above CCN 15, and complexity is sighted (0 blind, 0 crashed). Lint is 0/0 over 125 files. The headless suite passes 990 of 991 cases with 1 skip on Retail (this bundle), and 990 of 991 with 1 skip and 0 failed under `KA0S_KIT_CLIENT=forever`. Perf ran 15 scenarios and passed. Since the previous run, 57 commits later, the suite grew by 37 cases, `tests/test_modes.lua` newly crossed into the 1000–1500 band, and the three band files carried from 2.0.0 have now been Accepted across three release runs by the 2.0.0 record's own count, so they are owed a fix or a tracked deviation ID.

The first release gate run on 2026-12-17 (20261217-214810 at b380995, not kept in this repo) was refused: `showStrips` in `modules/Container.lua` measured CCN 16. Its record is in Ka0sAddonsCommonTasks `docs/2026-12-17-RELEASE_2_1_0/inputs/gate-run-1-refused/RangeMaster/`. One commit cleared it: 33bf921 (REL-FIX: split CCN>15 function (showStrips) for the 2.1.0 gate), which moved the per-kind body to `showStrip()` and the docked placement to `placeStrip()`, with the same builds, `SetShown` and `Place` calls in the same order. This run measured that commit.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261211-001128 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 125 files | [`lint.txt`](lint.txt) | 123 → 125 files, still 0/0 |
| tests | pass | 990 passed, 1 skipped, 0 failed, 991 total (Retail); Forever 990 passed, 1 skipped, 0 failed, 991 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 954 → 991 cases |
| perf | pass | 15 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same 15 scenarios; no bytes/iter moved |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC 29053 → 30413, functions 4306 → 4511; avg CCN and Max CCN unchanged |

Figures are from [`manifest.json`](manifest.json). The Forever row comes from `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`, run over this commit plus the version edits, as the release gate requires for a Retail and Forever addon (`clients-§6`). It writes no artifact, so its figures are the console's.

| Metric | Value |
|---|---|
| Total NLOC | 30413 |
| Functions | 4511 |
| Avg NLOC / function | 6.4 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 54.1 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 4 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The complexity run is sighted (`blindFiles` 0, `crashedFiles` 0).

**tests — 1 skip.** The same diagnostics-contract opt-out case every earlier run carried: this addon keeps the default (`Kit.diagnostics.enablesLogging` is not false). It is pre-existing and by design, and it is counted in neither passed nor failed.

## What moved

- **lint:** 0/0, now over 125 files. The two new files are `settings/Containers_SpellChips.lua` (the spell chip list editor, RM-14) and `tests/test_fade.lua` (the fade, FF-2).
- **tests:** 954 → 991 cases. `tests/test_fade.lua` carries 17 of the 37; the rest are `test_anchors_frame` +6 (the ElvUI and Shadowed Unit Frames providers, RM-10, and the preview on them, TS-3), `test_settings_containers` +5 (the chip list editor), `test_modes` +4 (the chip answers in Test mode and the sweep, TS-1 and TS-2; the real-name guard, RV-RM; the strip through a fade-out, TS2-1), `test_container_manager` +3, `test_container_render` +1 and `test_skin_picker` +1 (General's Defaults keeps the picker seen). See [`test-cases.md`](test-cases.md).
- **perf:** the same 15 scenarios, and every bytes/iter figure is unchanged (`render.plates.rules` still 7673.0, `combatEdge` 0.0). ms/iter rose in eleven and fell in four, for example `ticker.tick.moving` 0.03101 → 0.03533 and `render.plates` 0.27336 → 0.23409 ([`perf.txt`](perf.txt) and the previous bundle's). No allocation figure moved with them, and these are wall-clock readings on a shared host, so they read as noise.
- **complexity:** NLOC 29053 → 30413 and functions 4306 → 4511, from the chip list editor, the two frame providers, the fade and their suites. Avg NLOC 6.3 → 6.4 and avg tokens 54.0 → 54.1; avg CCN held at 2.2 and Max CCN at 15. Warnings held at 0.
- **file bands:** 3 → 4. Newly crossed: `tests/test_modes.lua` (927 at the 2.0.0 tag, 1129 now). Grew inside the band: `modules/Container.lua` 1133 → 1247 (the fade, the TS2 strip fixes and the REL-FIX split) and `tests/test_settings_containers.lua` 1194 → 1361 (the chip list editor). `tests/test_range.lua` held at 1343. None is over the cap.

## Complexity watch list

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. Zero functions above CCN 15 is what the release gate enforced.

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Container.lua` | 1247 | accepted — the renderer in one file; split the layout block out before 1500. **Accepted ×3** |
| 1000–1500 (on notice) | `tests/test_modes.lua` | 1129 | accepted, **newly crossed**: case count, not tangle (988 NLOC in 132 functions, avg CCN 2.0); split by mode before 1500 |
| 1000–1500 (on notice) | `tests/test_range.lua` | 1343 | accepted — case count, not tangle. **Accepted ×3** |
| 1000–1500 (on notice) | `tests/test_settings_containers.lua` | 1361 | accepted — case count, not tangle; the next Containers-page cases go to a sibling file. **Accepted ×3** |

`tests/test_modes.lua` newly crossed and carries its disposition in `RESULTS.md`. The 2.0.0 record counted the refused 2.0.0 attempt (20261210-234344) and the passing one (20261211-001128) as two release runs carrying the three older entries as Accepted. This run is the third consecutive one, so `modules/Container.lua`, `tests/test_range.lua` and `tests/test_settings_containers.lua` are owed a fix or a tracked deviation ID (anti-pattern #53). Counted by released version instead (2.0.0, 2.1.0), it is the second. Either way none has a deviation ID yet. `RESULTS.md` carries the full dispositions with the flag.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-17, by `/dev-copilot:bump-version` (owner answer given in conversation, for all 21 addons)
- **Files reviewed:** test-mode data: `modules/Preview.lua`, `core/SkinSetup.lua`, `defaults/BandSetPresets.lua`, `defaults/SpellSeeds.lua`, `modules/Elements_Number.lua`; simulator: `modules/Sim.lua`; suites: `tests/test_modes.lua`, `tests/test_sample_names.lua`, `tests/test_skin_picker_preview.lua`, `tests/test_sim_start_panel.lua`. The name heuristic also matched `media/screenshots/showcase/social-preview.png`, a showcase image, which is dropped.
- **Commits since `2.0.0-release` touching them:** 4, against 10 that touched `core/`, `modules/` or `settings/`.
- **Note:** refreshed twice since 2.0.0. The 2026-12-14 pass ([`docs/test-sim/2026-12-14/`](../../test-sim/2026-12-14/)) covered the ElvUI and SUF providers and the chip list: 48a5e31 (TS-1, Test mode and the sweep answer a chip only when live would), 3e5c040 (TS-2), 186ccf8 (TS-3), 8d1e7c8 (TS-4) and 0a3f2a5 (TS-REV). The TS2 pass of the 2026-12-16 pre-release run ([`docs/test-sim/2026-12-16/`](../../test-sim/2026-12-16/), merged 2026-12-17) covered the fade: 417d18a (TS2-0, the re-look), da127a4 (TS2-1, a preview's strip rides the display's fade-out), 3f22ba6 (TS2-2, an All nameplates stand-in fades out when a preview or the unlock ends) and ba9c633 (TS2-3, a preview toggle reverses a fade-out mid-fade). Of these, 50414ad (RV-RM), 48a5e31, 3e5c040 and da127a4 touched the listed files; the others touched `modules/Container.lua`, `tests/test_fade.lua`, settings and docs.

## Showcase

Showcase: captured at 5f91a74 (2026-12-13), 10 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. `modules/Container.lua`, `tests/test_range.lua` and `tests/test_settings_containers.lua`: Accepted across three release runs by the 2.0.0 record's count. Each needs a fix (the layout block out of `Container.lua`, the two suites split by topic) or a tracked deviation ID. New here; no deviation ID or issue exists yet.
