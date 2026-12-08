# RangeMaster v0.1.0: proposed changes (2026-12-08)

**Standard:** Ka0s WoW Addon Standard **v2.127.0** (2026-12-07), read from the sibling checkout
`../WowAddonStandards` at `969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f`. The checkout is clean and equals
`origin/master`. Finding IDs refer to `01_FINDINGS.md`.

## HLD

### Theme A: A stand-up rebuilds every combat mirror from the client (F-001)

The addon keeps two copies of "in combat": the ticker's and the visibility rules'. Only the ticker's is
re-read on stand-up. The fix gives `NS.Visibility` the same stand-up step the ticker has, so the latch's
way back up never trusts a flag written before the way down.

- **Rationale:** slash-commands-§7 makes the stand-down total. A handler that cannot hear an edge while
  stood down must not carry that edge's state across it. performance-§6: stand up from current state,
  never a snapshot.
- **Alternatives rejected:**
  - Keeping `PLAYER_REGEN_*` registered while disabled. That breaks slash-commands-§7, because a
    stood-down addon owns no registration (anti-pattern #85's other face).
  - Dropping the mirror and reading `InCombatLockdown()` alone. `PLAYER_REGEN_DISABLED` fires before
    lockdown begins, so the entry edge's own `RefreshVisibility` would read "not in combat" and the
    combat-only displays would show one edge late.
- **Trade-off:** one more `UP_STEPS` row and one `DOWN_STEPS` row, through the same `runSteps` seam.

### Theme B: Bring the renderer back under the release gate (F-002, F-004)

Split `Instance:Layout`, `Instance:Paint` and `Instance:Render` along the decisions they already make,
`paintTile` along its shape and color halves, and `Range.Near` along its two proofs. Split the render
suite by topic. Each extraction is pinned by characterization cases written first.

- **Rationale:** automated-tests-§3's release gate (zero functions above CCN 15). layout-§1's on-notice
  band.
- **Alternatives rejected:**
  - A commit-time complexity gate. That is the documented anti-pattern; the release is the checkpoint
    (automated-tests-§3, CLAUDE.md *two checkpoints*).
  - Moving the bodies into `part2`-style helpers. Anti-pattern #52: CCN moves, decisions do not.
  - A dispatch table built inside `Layout`. That is a per-call allocation on the render path (Theme B
    adds none).
- **Trade-off:** a larger diff in `modules/Container.lua` with no behavior change. The perf scenarios
  `render.quiet`, `container.render`, `render.plates*` are the guard that no allocation crept in.

### Theme C: Wording and evidence that match the code (F-005, F-006, F-007, F-010)

Correct the `/rm pick` help and README line, the migration-failure line, the two stale `.luacheckrc`
globals, and the two ratios in `docs/performance.md`, using today's figures and naming both clients.

### Theme D: Small correctness tidy-ups (F-008, F-011)

Put the render path's placeholder guard on the steady path too, and clear the picker's callbacks on
`Stop`.

### Theme E: Library and collection (F-003, F-009): upstream, not in this repo's files

See the upstream change-set. Nothing in this document targets `libs/` or `tests/_kit/`.

## Upstream change-set

### U-1 (F-003): LibKa0s-Sim-1.0 accepts a pinned panel

- **Owning repo:** LibKa0s.
- **Files:** `LibKa0s/Sim.lua`, where descriptor validation raises today on `descriptor.panel.close`
  (vendored here at `libs/LibKa0s/Sim.lua:664`), and `LibKa0s/SimPanelRender.lua`, the unconditional
  `table.insert(UISpecialFrames, d.name)` (vendored here at `:357`).
- **Fix:** add `close` to the accepted panel fields (boolean, default true) and pass it to the
  StepPanel, which already honors `d.close == false` (`SimPanelRender.lua:199`). When it is false, also
  skip the `UISpecialFrames` insert, so the pinned panel is not closed by Escape. Document it in the Sim
  docs page.
- **Minor bump:** Sim (6 → 7) and SimPanel (11 → 12). The library's own suite gets a case for
  `close = false` (no close mark, not on `UISpecialFrames`).
- **Consumer re-vendor:** RangeMaster and KickCD, each as its own commit, then the local follow-up L-9.
- **Re-check:** v1.128.0 (`../LibKa0s` HEAD tag) still raises at the same check, so this is not yet
  fixed upstream.

### U-2 (F-009): finish the sweep's re-vendor into RangeMaster

- **Owning repo:** LibKa0s (the tag) and RangeMaster (the copy).
- **Fix:** none in the library. RangeMaster re-vendors the whole `libs/LibKa0s/` and `tests/_kit/` at
  the sweep's tag via `/dev-copilot:wow-revendor-libka0s`, bumping the CLAUDE.md provenance line in the
  same commit (`tests/test_vendor_sync.lua` reads it).
- **Re-vendor commit:** `RV-RM: Re-vendor LibKa0s <tag>`. Exit: class 2 prints one line across the
  roster.

## LLD

### L-1 (F-001): Visibility stands up from the client

- **Files:** `modules/Visibility.lua`, `core/LifecycleSetup.lua`, `tests/test_disabled.lua`.
- **Change:**

  ```lua
  -- modules/Visibility.lua
  --- The stand-down: forget the edge, so nothing read while stood down trusts it.
  function Visibility.StandDown() inCombat = false end
  --- The stand-up: the edge as the client has it now (the leave edge was never heard while down).
  function Visibility.StandUp() inCombat = InCombatLockdown() and true or false end
  ```

  ```lua
  -- core/LifecycleSetup.lua
  local DOWN_STEPS = { …, { "Visibility", "StandDown" }, … }  -- after Container
  local UP_STEPS = {
      -- First: the renderer's Sync (CM.StandUp, next frame) and the unlock rule read it.
      { "Visibility", "StandUp" },
      { "Ticker", "StandUp" }, { "Plates", "StandUp" }, { "CM", "StandUp" },
  }
  ```

- **Test (new, `tests/test_disabled.lua`):** "disabled 11: a hold taken in combat and released after it
  stands up out of combat". Fire `PLAYER_REGEN_DISABLED`, take the `disabled` hold, set
  `InCombatLockdown` to false, release the hold, then assert `NS.Visibility.InCombat() == false`, that
  an `out` container shows, and that an `in` container hides. Run it once more with the `perf` hold.
  Comment: `-- red under: UP_STEPS without the Visibility row`.
- **Risk:** low. `runSteps` skips a missing module, so the degraded loads are unaffected.
- **Inventory:** +2 cases. `docs/test-cases.md` and the README `[tests]` badge (900 → 902) move in the
  same change (testing-§5).

### L-2 (F-002): `Instance:Layout` split along its decisions

- **File:** `modules/Container.lua`.
- **Change:** the body becomes a sequence of named file-local functions, each owning one decision.
  `placeCells(self, cells, n, row, gap)` returns `bw, bh`. `captionBox`, already extracted, stays.
  `fixedBox(lay, w, h)` returns `dx, dy, w, h`. `pinCells(self, cells, n, dx, dy)` and
  `pinCaption(self, cap, pad, dx, dy)` do the pinning. `refreshReach(self, cap, resized)` handles the
  lift/drop, the strips and the mockplate relay. `Layout` keeps only the order of calls. No table is
  built per call: the helpers take the instance's existing `layout`/`seen` tables.
- **Characterization first:** before the split, a case per caption position (inside top, bottom, left,
  right; outside top, bottom), times fit and fixed sizing, times row and column. Each asserts the cell
  points, the caption point and the root size the mock records today. These go in a new
  `tests/test_container_layout.lua` (L-4).
- **Expected movement:** `Instance.Layout` from CCN 37 to under 15, with no helper above 15. For the
  next release's regeneration to confirm; not run as a gate here.

### L-3 (F-002): `Paint`, `Render`, `paintTile`, `Range.Near`

- `Instance:Paint` → `paintFrame(self, c, ctx)` (border, fill) and `paintCaption(self, c, ctx)` (color,
  re-measure); the element loop stays.
- `Instance:Render` → `placeholderTriple(self, state, lo, hi)`, which returns the triple and `stand`.
  Lifting the sound report into `reportBand(self, c, stand)` also hosts L-7's guard.
- `paintTile` (`settings/Containers_Display.lua:696`) → `tileShape(tile, key, shape)` and
  `tileColor(tile, picked, off, r, g, b)`.
- `Range.Near` (`modules/Range.lua:505`) → `bracketProvesNear(a, state, maxYd, minYd)` and
  `duelProvesNear(unit)`. The contract comment moves with the function, and the owner's 2026-11-24
  ruling stays beside the branch it explains.
- `tests/wow_mock.lua:14`, the anonymous mock factory: split its client branches into named locals.
  This is a test file, but the gate counts it.
- **Tests:** `tests/test_range.lua` already pins `Near`'s cases, and `tests/test_container_render.lua`
  pins Paint/Render. Add characterization cases wherever a branch has none before moving it.

### L-4 (F-004): split `tests/test_container_render.lua`

- **Files:** `tests/test_container_render.lua` (1495 lines) → `tests/test_container_render.lua` (core
  render), `tests/test_container_plates.lua` (per-plate instances), `tests/test_container_layout.lua`
  (layout and caption, plus L-2's new cases).
- **Load list:** `tests/run.lua` discovers suites through the kit. Confirm the new files register, and
  that no case is lost: the inventory total is unchanged by the split itself.
- **Inventory:** the per-file rows of `docs/test-cases.md` move in the same change, regenerated by
  `lua tests/run.lua --list`, never hand-edited.

### L-5 (F-005): `docs/performance.md`, *What it cannot resolve*

- Replace "about three times" and "allocates what the same band swap costs on a yard set" with the
  measured within-run ratios, per client, naming the run date and command:
  - Retail: time 2.0x, moving allocation 4.0x.
  - Forever: time 1.26x, allocation equal.
- Keep "orientation only".

### L-6 (F-006): `/rm pick` wording

- `settings/Slash.lua:75` and `locales/enUS.lua:229`: replace the key with
  `L["Attach the selected range display to a frame: point at it and press Enter"]`.
- `README.md:146`: "or any frame you point at".
- `tests/test_surface_parity.lua` / `tests/test_locale.lua` will read the new key. No case-count change
  expected.

### L-7 (F-008): steady-path placeholder guard

- `modules/Container.lua` `onSteady`: report only when the instance is not drawing the placeholder,
  i.e. `inst.shown and not (unlockShow and not preview and (inst.state == nil or inst.state == "none"))`.
  Better, store `inst.stand` in `Render` and read it here, so the two paths share one predicate.
- **Test:** unlocked, sounds on, no target, mouseover live. Tick until settle, and assert
  `inst.sound == nil`. Comment: `-- red under: onSteady without the stand guard`. That is +1 case; the
  inventory and badge move in the same change.

### L-8 (F-007, F-010, F-011): tidy-ups

- `.luacheckrc:34`, `:38`: drop `IsMouseButtonDown` and `HIGHLIGHT_FONT_COLOR`. `luacheck .` stays 0/0.
- `core/Database.lua:409` and `locales/enUS.lua:31`: reword to
  "Settings upgrade stopped at v%s -> v%s; it will try again at the next login." That is true whatever a
  step had written.
- `modules/FramePicker.lua` `FP.Stop`: also `onPick, onCancel = nil, nil`.

### L-9 (F-003, after U-1 lands): drop the host-side pin

- `modules/Sim.lua`: delete `pinPanel` and `PANEL_NAME`, and pass `close = false` in the Sim
  descriptor's `panel`. This goes in the commit after the re-vendor, never before.

## Standards conformance

| Change | Conformance |
|---|---|
| L-1 | slash-commands-§7 (total stand-down, no new registration while disabled) and performance-§6 (stand up from current state). It adds a step to the one latch's existing step lists and opens no second teardown path (anti-pattern #85). |
| L-2, L-3 | automated-tests-§3 release gate. Named helpers, not anti-pattern #52. No dispatch table built per call. Characterization before refactor. No commit gate added. |
| L-4 | layout-§1 cap with `tests/` in scope. testing-§5: the inventory moves with the change. testing-§9: the suites are discovered, and no hand list is added. |
| L-5 | performance-§9: offline numbers are orientation only, compared within one run. |
| L-6, L-8 | localization: user strings through `L[]`, US English. lint: no blanket suppression, entries removed rather than added. |
| L-7 | No new state outside the instance. testing-§12: the new case carries a `-- red under:` line. |
| L-9, U-1, U-2 | library-stack: no edit under `libs/`. The fix is additive upstream, and the re-vendor is a whole-folder copy as its own commit. |

## Expected movement for the next release's regeneration

- Complexity warnings 6 → 0. Max CCN 37 → 15 or less.
- Tests 900 → 903 passed (+2 from L-1, +1 from L-7), plus however many characterization cases L-2/L-3
  add. Every move carries `docs/test-cases.md` and the badge in the same commit.
- Perf: no allocation change expected in `render.*`. Re-run `tests/perf.lua` after L-2/L-3 and compare
  within the run.
