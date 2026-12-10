# 02 Candidates: LibKa0s v1.130.1 -> v1.131.0

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` (eight commits, 01 3a), the
CHANGELOG `## v1.131.0 — 2026-12-10` block, and the documents of every major whose minor moved:
`docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md`,
`docs/api/Perf/version-18.1.1.14-docs.md` and `docs/api/TooltipBlock/version-3-docs.md`, each against the
version before it.

## Class A: delivered on the re-vendor alone

- **A1. An empty perf report says so (PF-LK-01, Perf minor 18).** CHANGELOG v1.131.0, *An empty bucket table
  says so*; `docs/api/Perf/version-18.1.1.14-docs.md`, header *Supersedes* row. `P.FormatReport` prints
  `(no bucket fired)` under an empty bucket table. This addon's `/rm perf` report (`core/PerfSetup.lua`) takes
  it on the copy. Nothing to wire.
- **A2. A skin picker closed with no choice leaves the client's default skin (PF-LK-04, OptionsSkinPicker
  minor 13, OptionsSkinPickerQueue minor 3).** CHANGELOG v1.131.0, *A skin picker closed with no choice leaves
  the client's default skin*; the Options document's *What changed at this version*. For this addon the
  settle is a no-op by construction: `NS.SkinChoice` (`core/SkinSetup.lua:119-121`) answers
  `NS.DEFAULT_SKIN` (`Skin:DefaultSkin()`, `core/SkinSetup.lua:88`) for a profile with no stored skin, and
  `defaults/Profile.lua:35` seeds every new profile with it, so a new profile's close already wore and stored
  WoW Forever on Forever and Ka0s Default on Retail. The run pins that in `tests/test_skin_picker.lua`
  ("a new profile's picker closed with no choice leaves the client's default skin"), on both kit clients.
  Recorded as delivered, not offered. The preset half of the owner's ruling is this addon's own and landed
  as PF-PR-RM (`3fb8eb6`).

## Class B: host change required

- **B1. TooltipBlock `perfParent` (PF-LK-02, TooltipBlock minor 3).** `docs/api/TooltipBlock/version-3-docs.md`.
  A new optional `NewBlock` field. Not applicable: this addon builds no TooltipBlock (01 3e: no
  `LibKa0s-TooltipBlock-1.0` lookup). Recommendation: decline (never), blast radius none. Listed only so the
  record is whole.

## Class C: whole-module adoption

None new. No major is added in this range (`LibKa0s.xml` lists no new file). The unwired majors in the payload
carry no change here that moves an earlier premise; TooltipBlock is B1's.

**Candidates offered: 1 (B1), declined by the run.**
