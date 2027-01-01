# 05 — Execution plan: Ka0s Range Master

Each item is one commit whose subject starts with its ID, on a green gate. RM-26 is the only row that blocks a
release (releasing-§2.B17); the rest are warnings there (W6).

## Sprint 1 — code

- [ ] **RM-26** (Medium, MUST, slash-commands-§7): the stood-down branch calls nothing; the new step-6 case is
      red before the change and green after. Files: `core/SkinSetup.lua`, `tests/test_disabled.lua`.

## Sprint 2 — tests

- [ ] **RM-03** (Low, MUST, slash-commands-§7): *Open skin selector* in the step 8 case.
- [ ] **RM-30**, with **RM-30a** (Low, MUST and SHOULD, standalone-windows): `BRAND_SHORT`, three title cases,
      one smoke row.

## Sprint 3 — documents

- [ ] **RM-27** (Low, MUST, options-ui-§27): the `## Fixed by design` section.
- [ ] **RM-28** (Low, MUST, automated-tests-§4): split `tests/test_settings_containers.lua`, point the other three
      rows at RM-28.
- [ ] **RM-29** (Low, MUST, documentation-§5): Taint Notes names every hook.

RM-26 and RM-03 edit the same suite, so they go in that order. The rest are independent.

## Upstream

LibKa0s: `O.SkinNotice`'s `recordOnly` write (02, *Upstream*). RM-26 does not wait for it.

## Owner

The five blank smoke results: INSTALL-5, INSTALL-7, INSTALL-8, INSTALL-9, FADE-13.
