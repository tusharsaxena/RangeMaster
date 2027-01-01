# 01 — Current state: Ka0s Range Master

- **Audited at:** `f39227e6fa57f89a6539febffece600a86c97578` on the current branch, clean tree, 2026-12-31.
- **Standard:** Ka0s WoW Addon Standard **v2.154.0** (2026-12-31). Source: network fetch of `AUDIT.md`,
  `STANDARDS.md` and the 33 section files it lists. The sibling checkout was clean at `e0d5927b`, equal to the
  remote `master`, and `diff -rq` against the fetched copy was empty.
- **Kind:** addon. Roster row: Clients `Retail · Forever`; launcher entries *Enabled*, *Locked*, *Test mode*,
  *Sim mode*.
- **Previous audit:** `docs/audits/2026-12-30/`, at `e205230`, standard v2.153.1. Since then: its six fixes, twenty
  debug lines, four settings, and re-vendors up to LibKa0s v1.152.0.
- **How the standard was read.** `AUDIT.md` whole, the v2.153.1 to v2.154.0 diff whole, and the sections the
  changed code touches. The other sections were checked by search, not re-read end to end.

## By area

| Area | State |
|---|---|
| Layout, TOC | 59 authored Lua files load, in annotated order. `## Interface: 120107, 16001`. `LibKa0s.xml` is listed once. No file is over 1500 lines; four are on notice (03, E3) |
| Libraries | LibKa0s v1.152.0, whole apart from the icons, sounds and Forever data `CLAUDE.md` declares left out. `tests/_kit` equals the tag's `testkit` |
| Shared subsystems | Console, options, slash, perf, launcher, lifecycle and test kit all come from LibKa0s, each with a descriptor and a library-absent stub |
| Settings | One schema, written through `NS.SetByPath`. The selected container's and band set's rows end in the registry writers. One hand-built list writes without the log line (RM-31) |
| Save boxes (options-ui-§36, new) | No window of the addon's own holds a text box, apart from the band set dialogs, which have their own commit button. Nothing is owed |
| Disabled state | One latch, holds `disabled` and `perf`. Measured again here, by census and by breaking it (03, E5) |
| Slash, launcher | 27 verbs in the hub's register; the reserved verbs answer while disabled. Menu entries match the roster |
| Clients | Every client read is in `core/Compat.lua`; both quirks files carry the v2.154.0 block |
| Docs | Tier 1, the triggered Tier 2 and the four map tables are complete. The hub's summary of the settings rows is behind the code (RM-32) |
| Art | No file under `media/` is a copy of one the library ships. No drawn control uses a word, a glyph or an atlas where the catalog has a mark |
| Tests | Green on both clients (03, E1) |

## The last audit's deviations

All six are closed, each read again at its own lines.

| ID | Closed by | Now |
|---|---|---|
| RM-26 | `a8b0224` | `core/SkinSetup.lua:370` answers `nil, "standdown"` and the library is not asked |
| RM-03 | `b63714d` | `tests/test_disabled.lua:610` lists *Open skin selector* with the grayed entries; `:618` clicks it |
| RM-27 | `a2392f4` | `docs/settings-panel.md:288` is `## Fixed by design`, sixteen rows, every *Where* resolves |
| RM-28 | `172c2eb` | One suite split; the other three watch-list rows name the ID and an owner |
| RM-29 | `0b243a7` | Taint Notes names the three hooks |
| RM-30, RM-30a | `ed7b47e` | `core/Constants.lua:36` holds `BRAND_SHORT`; the titles read it; smoke row PANEL-7 added |
