Delta: LibKa0s v1.109.0 -> v1.113.0 (span: v1.109.0 v1.111.0 v1.112.0 v1.113.0)

A consolidated span bundle, written with the v1.124.0 re-vendor (Ka0sAddonsCommonTasks
`docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, item RV124-RM). Earlier cross-repo sweeps carried these tags into
this addon, and none of them wrote a `docs/revendor/` bundle.

## Listing commands (the skill's Step 3h, run before the v1.124.0 copy)

Vendored since the store horizon (2026-11-20). This is the payload walk plus the CLAUDE.md commits that
roll the provenance line:

```
v1.108.0
v1.109.0
v1.111.0
v1.112.0
v1.113.0
```

Recorded in `docs/revendor/`:

```
v1.108.0
```

Vendored, in scope and unrecorded:

```
v1.109.0
v1.111.0
v1.112.0
v1.113.0
```

The commits that rolled each tag:

```
5089e9c FU-RV-RM: Re-vendor LibKa0s v1.109.0 (kit revision 59) and standard v2.117.0   [v1.108.0 -> v1.109.0]
fc3eed6 SRC-RM-01: Re-vendor LibKa0s v1.111.0 (kit revision 60) and drop the screen strip's redundant onRightClick   [v1.109.0 -> v1.111.0]
96fd6b0 FB-RM-01: Re-vendor LibKa0s v1.112.0 (kit revision 60)   [v1.111.0 -> v1.112.0]
dc0c8de FB2-RM-01: Re-vendor LibKa0s v1.113.0 (kit revision 60)   [v1.112.0 -> v1.113.0]
```
