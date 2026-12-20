# 02 Candidates: LibKa0s v1.135.0 -> v1.137.0

Sources: the v1.136.0 and v1.137.0 `CHANGELOG.md` blocks ("What a consumer owes" and "To adopt" per
item), and Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/01_AUDIT.md` (section 5, this
addon's rows; section 6, cross-cutting X-n/S-n).

## A. Delivered on the copy

- **A1, debounced search boxes (WidgetsSearchBox 1):** no host search box here; nothing visible.
- **A2, shown-only skin repaint (Skin 20):** a skin change paints the shown frames now and a hidden one
  on its next show, with no host change.
- **A3, the skin picker's first open (OptionsSkinPicker 15, OptionsSkinPickerQueue 4):** list rows built
  on the list's first open, faces cached and warmed a step at a time.
- **A4, the name searches keep the best rows (PL-LK-X5)** and **hidden-page refresh stated (Options
  42, PL-LK-X13):** library-internal.
- **A5, v1.136.0's ForeverDB, Verdict and IconBrowser changes:** modules this addon does not consume.

## B. Host change required (adopt: PL-R-RangeMaster)

- **B1, kept tabs** (`opts.keep` on `H.RenderTabbedSchema`, `O.ViewSwitch`, `O.ForgetTabs`; OptionsTabbed
  4): adopt: PL-R-RangeMaster.
- **B2, the font preload in idle time** (`fontPreload = "idle"`, `skinPickerWarm = "idle"`; OptionsScroll
  14, OptionsMedia 6): adopt: PL-R-RangeMaster.
- **B3, the frame stepper and open timer** (`Stepper`, `Stepper.WhenIdle`/`RunIdle`, `D:OpenTimer`,
  `D:WatchLongFrames`, `TimingSection`; Stepper 1, DebugLogTiming 1): adopt: PL-R-RangeMaster.
- **B4, stepped reports** (`stepReports = true`, `D:CancelReport`; DebugLog 26): adopt:
  PL-R-RangeMaster (where a report can run long).
- **B5, the kit's frame-budget helpers** (`tests/_kit/perf_budget.lua`, kit 78): adopt: PL-R-RangeMaster
  (a budget scenario per window in `tests/perf.lua`).
- **B6, hidden-page refresh deletions** (RangeMaster's audit row 3: any "shown pages only" branch around
  the refresh sweeps): adopt: PL-R-RangeMaster.
- **B7, `VirtualList`, `LoadingState`, the search box clear mark:** adopt: PL-R-RangeMaster only where the
  audit's section 5 names a surface; otherwise deferred, out of scope for this run.

## C. Whole-module adoption

- **C1, ForeverDB load scheduler (ForeverDBLoad 1):** this addon reads no ForeverDB. Not applicable.
- **C2, the new Stepper major:** folded into B3.
