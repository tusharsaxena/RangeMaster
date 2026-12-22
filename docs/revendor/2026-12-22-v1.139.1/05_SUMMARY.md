# Summary: LibKa0s v1.139.0 -> v1.139.1

- **Tag:** v1.139.0 -> v1.139.1 (local tag, commit `b3686ebf`), base from the CLAUDE.md provenance line;
  kit revision 81 unchanged. One file moved: WidgetsSearchBox 1 -> 2. No cross-major skew, no span
  bundle, no base correction.
- **Declarations:** `LibKa0s icons:` (15 names) and `LibKa0s forever: no.` kept. The prune cut `media/icons` back to the 15 declared names, removed the 7 Forever-only files (forever no) and emptied `media/sounds` (no sounds line), as at v1.139.0; nothing tracked moved but `WidgetsSearchBox.lua`. No README credit change, no dead stub mirror.
- **Delivered free (class A):** the search box's re-fire loop is gone (FU-LK-SBLOOP). Range Master draws no search box, so the fix changes nothing on its screens; the copy keeps it on the tag the collection carries.
- **Blockers:** none (3g).
- **Adopted / declined:** none; no issue filed.
- **Gate:** Retail and Forever: `ka0s-bounded lua tests/run.lua` 1005 passed, 0 failed, 1 skipped (1006) on the default client and the same with `KA0S_KIT_CLIENT=forever`; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 127 files; `ka0s-bounded lua tests/perf.lua` exit 0 on both clients (55 budget checks, 0 over); the 1500-line cap holds (largest `tests/test_settings_containers.lua`, 1407).
