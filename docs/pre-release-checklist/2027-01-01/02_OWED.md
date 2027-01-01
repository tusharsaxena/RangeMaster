# RangeMaster: owed before the release, 2027-01-01

## A command

- **B4**: the commit gate at HEAD (CLAUDE.md, *Green gate before every commit*), which this run did not run. Clear it with
  `/dev-copilot:wow-release-checklist commit`, its suites allowed. The battery does not have to run again.
- Optional, for W3: `/dev-copilot:wow-screenshot-showcase`.

## The owner, a decision

- **The version**: confirm 2.3.0 and its notes (03_VERSION.md).

Settled since the earlier record: the load check and all 26 open release rows are passed on the owner's word, issue #25 is closed,
and the capture (B11) is waived for this release. The next release asks for it again. All 64 questions in the attempt file are
answered and applied. None is open.

### Warnings to read

- W1: 18 older smoke checks, not cleared and not blocking (INSTALL-5, INSTALL-7, INSTALL-8, INSTALL-9, RANGE-6, BANDS-26, BANDS-27, BANDS-28, BANDS-29, BANDS-30, ANCHOR-10, ANCHOR-13, ANCHOR-14, ANCHOR-15, ANCHOR-16, ANCHOR-17, ANCHOR-18, ANCHOR-19).
- W2: 3 open enhancements (#23, #11, #9).
- W3: the settings pages changed after the screenshots.
- W6: RM-31 and RM-31a, already fixed and open in form only.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once this check reads ready.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then `/dev-copilot:wow-release-checklist after-bump`.
