# 04 — Technical design: Ka0s Range Master

Keyed to `02_DEVIATIONS.md`. Nothing here was applied: the audit is read-only on the addon.

## Code

### RM-26 — no write from the idle job while stood down

`core/SkinSetup.lua`, `NS.MaybeShowSkinNotice`.

- **Before:** the stood-down branch calls `O.SkinNotice(nil, noticeStore, true)`, then returns
  `nil, "standdown"`.
- **After:** the branch returns `nil, "standdown"` and calls nothing. A later session with the addon enabled
  gets the library's own "claimed" answer and records then, so no player sees a second notice.
- What is lost: a stood-down addon that already holds the record no longer silences the others that session
  (the comment's SG-L3 case). An enabled addon holding the record still does.
- The queue in `OnEnable` stays: it writes nothing by itself, and the preset picker already refuses.
- **Test:** a step-6 case in `tests/test_disabled.lua` that disables, sets `__noticeClaimed`, clears the
  record, runs `OnEnable`, runs the idle job with `Stepper.RunIdle(NS.FIRST_RUN_IDLE_KEY)` and asserts zero
  writes, prints and shows. `-- red under:` the library call back in the branch.

### RM-30 / RM-30a — titles pinned, one constant

- **Before:** `"Range Master"` typed in two setup files; three titles without a case.
- **After:** `C.BRAND_SHORT = "Range Master"` beside `BRAND`; the console and perf descriptors read it, and the
  sim title is built from it or keeps its locale key. One case each for the perf panel, the sim panel and the
  preset picker, failing on `Ka0s`. One smoke row opens each window and reads its title, `Result:` blank.

## Tests

### RM-03 — the fourth grayed entry

- **Before:** three entries asserted.
- **After:** the library's *Open skin selector* entry asserted grayed too, then clicked, with zero writes and
  no picker shown. `-- red under:` that row drawn ungated.

## Documentation

### RM-27 — the register

- **Before:** no `## Fixed by design` section.
- **After:** the section, last in `docs/settings-panel.md`, with the columns Element, Where, Fixed value, Why,
  Re-open when, Ruled. Rows only for what the owner has already ruled fixed; the next coverage review fills the
  rest. No row may rest on taste.

### RM-28 — the watch list

- **Before:** four accepted rows, three through five release runs and one through three, with no ID.
- **After:** `tests/test_settings_containers.lua` split by tab into a sibling suite, both under 1000 lines; the
  `modules/Container.lua`, `tests/test_range.lua` and `tests/test_modes.lua` cells read "tracked as RM-28, owner Tushar" with the split
  each needs before 1500. Only the authored cell changes; the figures belong to the runner.

### RM-29 — Taint Notes

- **Before:** "The addon's one hook is ...".
- **After:** three hooks named, each with what its body touches: the cast bar, `SettingsPanel`'s `OnHide`
  (hides the addon's own dialog) and the pooled container root's `OnHide`.
