# Range Master: owed before the release, 2026-12-26

## The owner, a decision

- Confirm the version: 2.1.1 proposed (patch), see 03_VERSION.md.
- Read the warnings: W1 (18 older smoke checks not cleared, listed in 01_CHECKLIST.md), W2 (2 open enhancements:
  #11, #9), W3 (screenshots from 2026-12-13, older than 7cbf533f and 4a1c043c).

## The lead or the owner, a smoke row

- c102b25 changes behavior (a preset picker opened over the skin picker's preview leaves Test mode off at its close)
  and carries a headless test but no smoke row: a blank row would have blocked B8. A row (a PRESET-8 candidate) is owed
  in docs/smoke-tests.md, with its Result for the owner.

## A command

- W3 (optional): `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B4 (the four-suite battery), B12 (the version named everywhere) and B15 (the test and sim re-look):
  `/dev-copilot:bump-version 2.1.1`.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` once the bump commit is on master and pushed
  (releasing-§4 step 6), then a re-run of this check.
