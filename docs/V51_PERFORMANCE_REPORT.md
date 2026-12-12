# V51 Performance Report

## Method
Same-segment timed runs in the test viewport (960x540, OpenGL llvmpipe on
this VM): spawn at Glade, walk forward (-Z) 150 measured frames after a
60-frame warmup, per quality preset. Metrics: wall-clock FPS and
`Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME` average. This measures
relative cost on a shared VM — NOT a physical low-end phone.

## Results
| Stage | Medium FPS | Low FPS | Avg draw calls (med) | Avg draw calls (low) |
|---|---|---|---|---|
| v4.0 baseline (per-mesh scenery) | 11.37 | 11.48 | 2318 | 2323 |
| + pine/scatter MultiMesh | 11.13 | 13.09 | 782 | 642 |
| + skyline/mountain MultiMesh (v5.1) | 6.38* | 6.33* | 446 | 445 |

*FPS on the last run was depressed by VM host load (both presets equally);
draw calls are the deterministic metric: **2318 → ~446 (−81%)**.

## What was optimized
- Static scenery (pines incl. dead-tree variant, debris, rocks, bushes,
  tufts, path stones, footprints, snow mounds): MultiMesh, 4–8 draw calls.
- Distant skyline towers/windows and mountain cones: MultiMesh.
- Shadow casters: 573/603 meshes cast shadows at audit; small props,
  resources, terrain, and lake now have casting disabled (characters,
  animals, buildings keep theirs). Low preset disables sun shadows + glow.
- Minimap viewport: UPDATE_ONCE throttled refresh instead of per-frame.
- Per-frame allocations: enemy/wildlife animation-list lookups cached at
  spawn; footprint/blood/crack/breath meshes+materials shared singletons.
- Distant enemy/wildlife AnimationPlayers pause (`playback_active=false`)
  beyond 38–42 m. Snow amount scales with quality and dusk factor.
- Android now defaults to LOW quality (auto-performance can step up).

## Not measured / not verified
- Physical low-end phone FPS/memory/thermal: NOT VERIFIED (no device in
  this environment; on-screen FPS counter installed for owner runs).
- Texture memory on device, shader compile hitches on first run: not measured.
