# Capture — 20261210-121945

What the client printed, copied out of the debug console after `/rm perf finish`. The report, the run
log and the dump line are unedited, with the client's own `HH:MM:SS | [Tag]` prefixes. The JSON record
the summary was built from is beside it in [`dump.json`](dump.json).

## The report

```
12:19:45 | [Perf] capture: 2026-12-10 12:17  (RangeMaster, schema 2, v0.1.0)
12:19:45 | [Perf] who:       Traxex-, level 48 Hunter Hunter
12:19:45 | [Perf] where:     Desolace
12:19:45 | [Perf] group:     solo
12:19:45 | [Perf] active:       37.2s    7138 frames   191.7 fps    5.22 ms/frame
12:19:45 | [Perf] suspended:    40.7s    4979 frames   122.3 fps    8.18 ms/frame
12:19:45 | [Perf] delta:                                                   -2.96 ms/frame
12:19:45 | [Perf]
12:19:45 | [Perf] bucket            calls   total ms       ms/s    max ms
12:19:45 | [Perf] combatEdge            1       0.08      0.002     0.085
12:19:45 | [Perf] ticker.tick         712     236.18      6.344     0.944
12:19:45 | [Perf]   range.get        2865      49.02      1.317     0.167
12:19:45 | [Perf]   container.render       38       5.83      0.157     0.321
12:19:45 | [Perf] (buckets nest: range.get observed inside ticker.tick and at top level, container.render observed inside ticker.tick and at top level — do not sum)
```

## The run log

The capture's provenance (`performance-§7`): both arms combat-gated, arm B genuinely suspended, no
`/reload` between them. Every line of the run, from `run started` to `perf run FINISHED`.

```
12:17:34 | [Perf] run started — 2026-12-10 12:17
12:17:34 | [Perf] who:       Traxex-, level 48 Hunter Hunter
12:17:34 | [Perf] where:     Desolace
12:17:34 | [Perf] group:     solo
12:17:34 | [Perf] perf run STARTED — 2026-12-10 12:17
12:17:34 | [Perf] experiment A armed (addon active) — waiting for combat
12:17:37 | [Perf] Experiment A RECORDING — combat started
12:18:15 | [Perf] Experiment A ENDED — 37.2s, 7138 frames, 191.7 fps
12:18:30 | [Perf] addon SUSPENDED — inert
12:18:30 | [Perf] experiment B armed (addon SUSPENDED) — waiting for combat
12:18:35 | [Perf] Experiment B RECORDING — combat started
12:19:16 | [Perf] Experiment B ENDED — 40.7s, 4979 frames, 122.3 fps
12:19:41 | [Perf] run finished — A 37.2s / 7138 frames, B 40.7s / 4979 frames
12:19:41 | [Perf] addon RESUMED — events and frames restored
12:19:41 | [Perf] perf run FINISHED — saved; `Report` or `Dump` in the panel to read it, `/reload` to flush it to SavedVariables
```

## The dump line

```
12:19:45 | [Perf] {"addon":"RangeMaster","buckets":{"combatEdge":{"calls":1,"maxMs":0.0849,"totalMs":0.0849},"container.render":{"calls":38,"maxMs":0.3214,"observedMixed":true,"observedSecond":false,"observedWithin":"ticker.tick","totalMs":5.8272,"within":"ticker.tick"},"range.get":{"calls":2865,"maxMs":0.1669,"observedMixed":true,"observedSecond":false,"observedWithin":"ticker.tick","totalMs":49.0193,"within":"ticker.tick"},"ticker.tick":{"calls":712,"maxMs":0.9445,"totalMs":236.1813}},"context":{"character":"Traxex","class":"Hunter","group":"solo","level":48,"realm":"","spec":"Hunter","subZone":"","zone":"Desolace"},"fps":{"active":{"avgFps":191.7374,"frames":7138,"msPerFrame":5.2155,"seconds":37.2280},"deltaMsPerFrame":-2.9623,"suspended":{"avgFps":122.2831,"frames":4979,"msPerFrame":8.1777,"seconds":40.7170}},"interface":16001,"label":"2026-12-10 12:17","schema":2,"source":"ingame","timestamp":1796885385,"version":"0.1.0"}
```
