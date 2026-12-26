# Range Master: owed before the release, 2026-12-26

No blocker is open: every blocker is pass or n/a.

## The owner, a decision

- The tag: `2.2.0-release` on master's head, only on the owner's ask (releasing-§4 step 8), after this record commit
  is pushed on the owner's ask.
- Read the warnings: W1 (18 older smoke checks not cleared, listed in 01_CHECKLIST.md), W2 (3 open enhancements:
  #23, #11, #9), W3 (screenshots from 2026-12-13, older than 7cbf533f and 4a1c043c).

## The lead or the owner, a smoke row

- c102b25 changes behavior (a preset picker opened over the skin picker's preview leaves Test mode as found at its
  close) and carries a headless test but no smoke row. A row (a PRESET-8 candidate) is still owed in
  docs/smoke-tests.md, with its Result for the owner. It is not a B8 blocker, because no such row exists yet.

## A command

- W3 (optional): `/dev-copilot:wow-screenshot-showcase`.
