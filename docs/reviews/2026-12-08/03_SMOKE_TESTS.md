# RangeMaster v0.1.0: in-client smoke tests (2026-12-08)

These are the checks only the game client can verify, run after the changes in `02_PROPOSED_CHANGES.md`
land. Everything headless has already run (`01_FINDINGS.md`, *Measurement run*).

## Pre-flight

1. Headless, once, from the repo root:
   - `lua tests/run.lua`
   - `KA0S_KIT_CLIENT=forever lua tests/run.lua`
   - `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`
   - `python3 -m pytest -q -p no:cacheprovider tools/seeds`

   All four must be green before logging in.
2. Clients: Retail (Interface 120105) **and** WoW Forever (16001). Run every section on Retail, and the
   sections marked *both* on Forever too.
3. In game: `/console scriptErrors 1`, then `/reload`. Keep the debug console available (`/rm debug`).
4. A character with a target dummy in reach (any capital's training dummies) and at least one hostile
   mob for a real combat edge.

## Per-change tests

### L-1: switched off in combat and back on after it (F-001), *both*

- **Setup:** two containers on `target`: A with **Visibility → Combat: In combat only**, and B with
  **Out of combat only** and **Out-of-combat opacity** 50%. `/rm lock`.
- **Steps:**
  1. Target the dummy out of combat. B shows at half opacity; A is hidden.
  2. Attack the dummy. A shows; B hides.
  3. In combat, type `/rm disable`. Both hide (stood down).
  4. Leave combat (walk away until the combat icon clears).
  5. Type `/rm enable`.
  6. Type `/rm unlock`, then `/rm lock`.
- **Expected:**
  - After step 5, B shows at 50% and A is hidden, with no combat edge needed.
  - In step 6, unlock shows both containers with drag strips, and lock returns them to their rules.
- **Pass/Fail:** pass when B is shown and A hidden immediately after step 5, and unlock shows both.
- **Variant (perf hold):** run `/rm perf` and follow its workflow so the suspended arm starts in combat
  and ends after leaving combat. When it ends, expect the same as step 5.

### L-2, L-3: renderer split (F-002), *both*

- **Setup:** apply the **Expert** preset (`/rm preset expert`), then add one container with a caption at
  each position: Top, Bottom, Left, Right, Outside top, Outside bottom. Use one fixed-size container
  (Layout → Sizing: Fixed).
- **Steps:**
  1. `/rm test on`. Look at every container.
  2. `/rm unlock`. Drag one container near the screen top.
  3. `/rm test off`, `/rm lock`.
  4. Target the dummy and walk from 5 to 45 yd.
- **Expected:**
  - In step 1, each caption sits on its side, and the outside ones sit beyond the border. The TEST strip
    clears an outside-top caption, and the fixed box keeps its size with the content centered.
  - In step 2, the strip flips under the display at the top edge.
  - In step 4, the band color, number, text and indicator change at each band edge, with no Lua error.
- **Pass/Fail:** pass when the layout matches the pre-change build screenshot for screenshot, and no
  Lua error appears.

### L-4: test suite split (F-004)

Headless only; nothing to do in client.

### L-5: `docs/performance.md` (F-005)

Documentation only; nothing to do in client.

### L-6: `/rm pick` wording (F-006)

- **Steps:** `/rm help`; then `/rm select 1`, `/rm pick`.
- **Expected:** the `pick` line says to point and press Enter. The pick prompt says the same, Enter
  attaches, and a mouse click does not.
- **Pass/Fail:** pass when the help line and behavior agree.

### L-7: steady-path placeholder guard (F-008)

- **Setup:** one `target` container with **Sounds** on and a sound on each band, and one `mouseover`
  container. Clear your target. `/rm unlock`.
- **Steps:** hover units for 10 s (so the ticker runs), then target the dummy and step across one band
  edge.
- **Expected:** no sound while untargeted. Exactly one sound on the band edge after the target settles,
  and none on acquiring the target.
- **Pass/Fail:** pass when no sound plays before the first real band change.

### L-8: tidy-ups (F-007, F-010, F-011)

- **Steps:**
  1. `/rm pick`, then (while picking) `/rm disable`, then `/rm enable`, then `/rm pick` again and press
     Escape.
- **Expected:** no Lua error, and the second pick cancels cleanly. F-007 and F-010 have no in-client
  surface (lint, and a failure path with no known trigger).

### L-9: Sim panel pin after the re-vendor (F-003, U-1), *both*

- **Setup:** after the LibKa0s re-vendor that accepts `close = false`.
- **Steps:**
  1. `/rm sim on`.
  2. Press Escape.
  3. Look at the panel's title band.
  4. Click its Stop row.
- **Expected:** the panel stays on Escape and has no close mark. Stop ends the session, and the panel
  closes normally after it.
- **Pass/Fail:** pass when the panel is pinned while running and unpinned after.

## Cross-addon (F-009, plus the standing check)

- Load RangeMaster together with LootHistory and TradeCraft (and any other roster addons on hand).
- Type `/rm` and `/rangemaster`; each reaches Range Master. Type each other loaded addon's root, and
  confirm it reaches its own addon.
- Open Settings → AddOns: each addon appears exactly once, and each multi-page addon's pages appear once
  each.
- After U-2's re-vendor, nothing new to see; the check is the class-2 line in the next review.

## Regression suite, *both*

1. `/reload`: no Lua error. A first login on a fresh profile shows the preset picker, then the skin
   picker.
2. `/rm config` opens the panel. Toggle every Master controls checkbox once and change one row on every
   Containers rail page.
3. Enter and leave combat with every display visible. Containers on a unit frame (Blizzard target frame)
   keep their place, and a frame change made in combat lands on leaving it.
4. A nameplates container in a pull of three or more mobs: every hostile plate carries one, and
   **Cast bar while casting** moves with a caster's cast bar.
5. Profile switch (`/rm profile <name>`), copy and reset from the Profiles page: the displays redraw for
   the new profile, with no stale selection.
6. `/rm disable`: every display hides. `/rm config` and `/rm` still answer. `/rm enable` restores them.

## Taint check, *both*

- In combat, with a container anchored to the Blizzard target frame and one on nameplates, click an
  action bar slot and open and close a bag. No `Interface action failed because of an AddOn` line
  appears, and `/etrace` shows no `ADDON_ACTION_BLOCKED` for RangeMaster.

## Performance spot-check (only if L-2/L-3 are suspected)

- Run `/rm perf` with the standard's two-arm protocol: the clean arm first, then the suspend arm,
  windows opened on the combat state, no `/reload` between arms.
- Read the `container.render` and `ticker.tick` **bucket** figures, not the frame-time delta.
- Record the capture with `/dev-copilot:wow-perf-analysis` as a frozen `docs/perf-analysis/<stamp>/`
  bundle.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| L-1 | | | |
| L-2 | | | |
| L-3 | | | |
| L-4 | | | headless |
| L-5 | | | docs |
| L-6 | | | |
| L-7 | | | |
| L-8 | | | |
| L-9 | | | after U-1 |
| U-2 | | | re-vendor |
