# Candidates: LibKa0s v1.141.0 -> v1.142.0

Sources: `CHANGELOG.md` v1.142.0 block ("settings coverage", LibKa0s#164); the API documents it links:
`docs/api/Callout/version-9.1.1.8-docs.md`, `docs/api/WaypointArrow/version-6.4.1-docs.md`,
`docs/api/Toast/version-6-docs.md`, `docs/api/Feed/version-6.10.9.3.4.4-docs.md`.

- **Class A (delivered):** nothing visible. Every new setting defaults to the old literal, and this
  addon loads none of the four moved majors.
- **Class B:** none. Each new field (call-out `alpha`/`tagScale`/`fade`, waypoint arrow `alpha`, toast
  `alpha`/`channel` and `SetAlpha`, feed `layout.alpha`) sits on a major RangeMaster does not consume.
- **Class C (whole-module, unconsumed):** Callout, WaypointArrow, Toast, Feed. Not offered in this
  payload-only run. Their v1.142.0 opacity, sound-channel and tag-size settings matter only if the
  addon ever adopts one of these modules; **deferred to RangeMaster's next settings coverage pass**
  (`/dev-copilot:wow-settings-coverage`). No GitHub issue filed.

Recommendation: nothing to adopt now.
