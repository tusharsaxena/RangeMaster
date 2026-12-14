Delta: LibKa0s v1.131.1 -> v1.131.1 (span: v1.131.1)

A consolidated span bundle, written with the v1.132.0 re-vendor (Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/`, item RV-RM). The 2026-12-12 hotfix sweep carried v1.131.1 into this addon
(`ff97580 RV-1311: re-vendor LibKa0s v1.131.1`) and wrote no `docs/revendor/` bundle for it. The span holds
one tag, so its first and last tags are the same.

## Listing commands (the skill's Step 3h, run before the v1.132.0 copy)

Vendored since the store horizon (2026-11-20): the payload walk plus the `CLAUDE.md` commits that roll the
provenance line.

```
v1.108.0 v1.109.0 v1.111.0 v1.112.0 v1.113.0 v1.124.0 v1.124.1 v1.129.0 v1.130.0 v1.130.1 v1.131.0 v1.131.1
```

Recorded in `docs/revendor/`:

```
v1.108.0 v1.109.0 v1.111.0 v1.112.0 v1.113.0 v1.124.0 v1.124.1 v1.129.0 v1.130.0 v1.130.1 v1.131.0
```

Vendored, in scope and unrecorded:

```
v1.131.1
```

The commit that rolled it:

```
ff97580 RV-1311: re-vendor LibKa0s v1.131.1   [v1.131.0 -> v1.131.1]
```

That commit changed `libs/LibKa0s/SimPanelRender.lua` (SimPanelRender minor 7: the session pin's unpin
gives the step panel's close mark its header slot back) and the `CLAUDE.md` provenance line, nothing else.
