# 03 Decisions: LibKa0s v1.130.1 -> v1.131.0

The decision-maker for this run is the orchestrating agent acting on the owner's behalf (item PF-RV-RM of
Ka0sAddonsCommonTasks `docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`), not an interactive owner interview. That
run pre-decides the adoptions: take the PF-LK-01/02/04 delta, adopt nothing beyond what the run needs, and
record every other candidate as declined.

- **A1, A2:** delivered on the copy (class A); nothing to decide. A2's close default is pinned by a host test
  in the re-vendor commit.
- **B1, TooltipBlock `perfParent`: never.** This addon builds no TooltipBlock, so the field has nothing to
  attach to. Would-be issue (not filed: this run makes no GitHub writes): `state:will-not-do`,
  `severity:low`, "TooltipBlock perfParent (LibKa0s v1.131.0) does not apply: no TooltipBlock in this addon".

No candidate is unreached.
