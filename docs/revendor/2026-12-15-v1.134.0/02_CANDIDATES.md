# 02 Candidates: LibKa0s v1.133.0 -> v1.134.0

Source: the CHANGELOG v1.134.0 block (`git -C ../LibKa0s show v1.134.0:CHANGELOG.md`),
`docs/api/Widgets/version-32.4.7.19.3.8.8.9.6.2.3.1.1-docs.md`,
`docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.9.14.3.1.2.5.2-docs.md` and the run's host
brief.

## A. Delivered on the copy

- **A1, the library windows fade:** the debug console, its copy window, the sim step panel and the perf
  panel fade in and out (the icon browser and skin picker fade in only), at the defaults until the
  addon registers its config.

## B. Host change required

- **B1, the fade (LibKa0s#98, C1-C5, C8):** `W.RegisterFade`, `O.FadeRows` on a General > Window tab,
  profile defaults, and the addon's own windows and HUD displays routed through the fader. Touches
  `core/RangeMaster.lua`, `defaults/Profile.lua`, `settings/General.lua`, `settings/OptionsSetup.lua`,
  `modules/Container.lua`, `settings/Presets.lua`, `settings/BandSetDialogs.lua`. Additive.
- **B2, the fold's marker (WidgetsHeader 6, C6):** for a hand-built folded mode word. This addon has no
  `W.Fold` window and no folded mode word (the v1.133.0 bundle's carve-out), so nothing to replace.

## C. Whole-module adoption

None.
