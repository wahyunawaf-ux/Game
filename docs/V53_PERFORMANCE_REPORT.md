# Frostbound 3D v5.3 — Performance Report

No claim in this file is a phone measurement. The only real device data we have
is the user's recording (4-5 FPS at LOW on a 4 GB phone) and the previous
reports. Everything below is VM-side work plus the mechanism it relies on.

## What the recording showed

- `FPS 4 LOW` while walking in the glade.
- `content_scale_factor` at 0.72 was shrinking the 2D canvas only, so the 3D
  scene still rendered at full device resolution.

## Changes

| Change | Effect |
|---|---|
| Removed `content_scale_factor` from `_set_quality()` | UI no longer scales inconsistently with 3D; canvas coordinates are honest |
| `Viewport.scaling_3d_scale` = 0.75 at LOW, 1.0 at MEDIUM | 3D renders at 56% of the pixels at LOW |
| Adaptive scale 0.5-0.85 | drops 0.1 per measurement window under 24 FPS, raises 0.05 above 28.5 |
| Quality applied before `_build_world_steps()` | loading no longer builds/renders with sun shadows and glow |
| `Resolusi 3D` row in Settings | manual override without a restart |
| FPS readout shows the scale (`FPS 7 LOW 50%`) | visible evidence on device |
| `LOAD_STEP <phase> <ms>` logging | identifies the slow phase from a phone log |

Already in place before v5.3 and unchanged: LOW disables sun shadows and glow,
camera far plane 150 m, MultiMesh scenery, minimap viewport not rendering every
frame, `Engine.max_fps = 30`, `physics_ticks_per_second = 30`.

## VM measurements (not device)

Renderer `gl_compatibility` on llvmpipe, 960x540 window, gameplay in the glade:

- ~5-14 FPS depending on frame; software rendering makes this meaningless as a
  phone prediction.
- Scene: 1077 nodes, 194 materials, ~660k triangles.
  Top contributors: pine cone MultiMesh 139k, pine snow MultiMesh 132k, terrain
  39k, snow mounds 32k, scatter 27k, trunks 18k, player 11k.

World build CPU time per phase on this VM:

```
terrain            511 ms
scenery             32 ms
zones               18 ms
world events         2 ms
resources            9 ms
enemies             84 ms
wildlife            19 ms
player             340 ms
dog                341 ms
snowfall             0 ms
UI                 117 ms
safe area            0 ms
post layers         18 ms
audio player         0 ms
music              135 ms
mp signals           0 ms
shadows              3 ms
```

Total ≈ 1.6 s. The phone needs ~40x that to explain the 63 s cold start, so CPU
work alone does not explain it; GPU pipeline compilation during the first
rendered frames is the likely remainder. That is a hypothesis, not a measurement.

## Loading time

`ENGINE` splash and PCK load are outside our control. The remaining lever is that
LOW quality is now active before the build, and each phase is timed in the log.
Cold start on hardware is NOT VERIFIED.

## Next candidates (not implemented)

- Chunk the single-node scenery MultiMeshes so frustum culling can drop the
  forest behind the camera (currently one AABB for the whole map).
- Reduce pine geometry at LOW (1266 cones + 1104 snow caps at full detail).
- Preload `res://models/*.glb` on a worker thread during the splash.
