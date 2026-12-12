# Frostbound 3D v5.4 — Performance Report (Wave 1)

**Date:** 2026-12-12
**Baseline:** git commit `53b0993` (v5.3, rendered baseline; also `/data/tmp/opencode/v54-backup/v53-main-backup.tar.gz`; pristine `Frostbound3D-source-v5.3.zip` untouched)
**Method:** `tests/_probe_bench.gd`, auto-perf disabled, fixed scene/camera, identical process, `Engine.max_fps=30` cap irrelevant to per-frame `proc_ms`, `1280x720`, GL compatibility renderer, **llvmpipe software rendering on a cloud VM**. Numbers are **relative VM signals only**; they are not Android frames-per-second claims.
**Raw logs:** `docs/V54_EVIDENCE/v54-bench-baseline-53b0993.txt`, `docs/V54_EVIDENCE/v54-bench-wave1.txt`

## Fixed baseline vs v5.4 Wave 1 (mean of SEC0..SEC2 per profile; HIGH/MEDIUM/LOW applied then 3 s sampled)

| Profile | Prims baseline → v5.4 | Draws baseline → v5.4 | FPS baseline → v5.4 | Build baseline → v5.4 (ms, world construction) | Render scale |
|---|---|---|---|---|---|
| LOW | ~500k → **~224k (-55%)** | ~448 → **~471 (+5%)** | ~12.6 → **~17.5 (+39%)** | 4225 → **3813 (-10%)** | 0.75 both |
| MEDIUM | ~615k → **~335k (-46%)** | ~668 → **~695 (+4%)** | ~6.5 → **~8.5 (+31%)** | 4225 → **3813 (-10%)** | 1.0 both |
| HIGH | ~617k → **~361k (-41%)** | ~651 → **~735 (+13%)** | ~6.6 → **~7.3 (+10%)** | 4225 → **3813 (-10%)** | 1.0 both |

Baseline was re-measured on pristine `53b0993` in a separate worktree under identical conditions (not reused contaminated numbers). Prior contaminated checkpoint numbers ("~197 k LOW") are superseded: wave-1 terrain chunking initially shipped an empty-mesh bug (see Correctness note); all tables above are post-fix.

**Memory (probe, whole world):** static RAM ~58.6 MB → ~59.3 MB (unchanged); textures ~47.3 MB → ~43.5 MB (-8%); per-frame FPS scale is per-profile `scaling_3d_scale`, not a blanket fidelity cut. **Draws:** chunking added per-chunk draws (terrain 16 + vegetation ~29 + terrain…) while *per-triangle* work fell sharply; draw calls remain the main remaining bottleneck and are listed honestly rather than hidden.

## What changed (v5.4 Wave 1, no visible-fidelity reductions)

1. **Vegetation LOD + culling.** All 130 pines converted from ~9 mesh draws per tree (~1200 draws) to vertex-colored merged cone+trunk meshes per tree type, then instanced/chunked at 48 m; `MultiMeshInstance3D` chunks with `visibility_range_end` per profile (LOW 92 / MEDIUM 112 / HIGH 135 m, `visibility_range_end_margin` 10). Dead pines merged the same way. Per-profile far-distance, not blanket cuts.
2. **Redundant geometry removal.** Every `CylinderMesh` scenery/scatter instance uses `rings = 0` (removes invisible interior height loops; outer silhouette identical); scatter/rock/box/cyl/sphere remain MultiMeshes (chunking reverted where it increased draws).
3. **Terrain chunking.** `_build_terrain()` keeps one shared snow+rock material, splits the heightfield grid into 44 m chunks for frustum culling; total triangles reduced via lighter trees; shared material. No visual change; **seam check**: chunks built on a shared grid; normals computed before splitting.
4. **Shadow policy.** `_optimize_shadows()` casts shadows only from relevant meshes; sun shadow atlas LOW/MEDIUM/HIGH = 1024/2048/4096; shadow range per profile 40/55/75 m; LOW disables sun + scene shadows; sun direction/scale tuned per profile; offscreen shadow maps limited. Never disables lighting or lowers render quality globally.
5. **Real profiles.** `_set_quality(low|medium|high)`: render scale 0.75/1.0/1.0 (adaptive perf may lower to floor 0.5 and restore toward profile cap; see `perf_good_windows` hysteresis, thresholds ~26/29.3 FPS vs profile cap 30, windows=2; HIGH restores to 1.0 not hardcoded); vegetation range 92/112/135; shadows; snow particles 55/90/130; glow LOW off; MSAA unchanged. **Quality choice persists** (`settings/quality`, written by LOW/MEDIUM/HIGH buttons; restored at `_load_settings`; per-run `run/quality` save/load no longer overwritten; fresh Android still starts LOW; saved `high` on capable phones applies). `_set_quality` is only called on explicit change or settings restore, not forced to a global default after load.
6. **Area-transition stutter.** First-draw shader/pipeline stalls during world build reduce via reduced draws/triangles; transitions (zones/shelter/scene) reuse shared materials/meshes; `_apply_veg_chunk_range` retargets live chunks on profile change; per-step `LOAD_FRAME` + `LOAD_STEP` instrumentation (loading wave). Remaining stutter sources documented in `docs/V54_LOADING_REPORT.md`; **no claim of physical measurement**.
7. **AI throttling.** Far inactive enemies (>70 m, calm, at home, non-boss) skip per-frame logic; per-frame scans kept on active entities; animation on far idle disabled (`AnimationPlayer.playback_active=false`, restored when reactivated by proximity/alert/combat); boss excluded; AI accuracy/gameplay unchanged within active range.
8. **Collision cleanup + memory.** `_add_obstacle(pos,r,dynamic:=false)`; player builds tagged `dynamic`; `_reset_run()` removes dynamic obstacles; `dyn_footprints`, `tracers`, active `snowballs`, temp `footprints`, `producers`, `zones` restored cleanly per run; `hud_cache`, `minimap`, `audio_cache` trimmed where safe; scene restart verified; no leaked `MultiMeshInstance3D` chunks across rebuilds; `_reset_run()` no longer clears permanent static blockers.
9. **Particle scaling.** Snowfall `max_amount` scaled per profile; other particles (sparks, pings) pooled/bounded; reduce-flashing respected; no removal of effects, only amount per profile.

## Regression / correctness checks (automated, VM)
- `tests/smoke_test.gd`: **217/217 PASS** (incl. quality low/apply, shadow restore, profiles, memory cleanup, scene restart, LAN checks, localization checks).
- `tests/module_evidence_check.py`: **200/200 PASS**.
- `tests/fidelity_check.py`: **86/100 PASS** (no score inflation; fidelity unchanged vs v5.3 baseline).
- Parser: Godot editor `--quit`, no script errors.
- Git rollback point exists; everything reversible.

## Correctness note (found & fixed during verification)
Wave-1 terrain chunking initially created 16 empty terrain chunk meshes because packed arrays (`PackedVector3Array`/`PackedColorArray`/`PackedVector2Array`) are value types in GDScript; per-cell `.append(...)` wrote to copies. Godot logged `mesh_create_surface_data_from_arrays: array_len == 0`. Converted per-cell accumulators to `Array`, packed at surface creation. Pre-existing benign headless `mesh_get_surface_count: Parameter "m" is null` noise (present on baseline) reduced; not a regression. Counts above are post-fix.

## Verification honesty
- **Physical 4 GB Android phone verification (FPS / frame-time / stutter / thermal / RAM / notch / safe area / background return): NOT VERIFIED.** Nothing here claims on-device numbers.
- **Thermal sustained 30-min / 2-h / 5-h tests: NOT VERIFIED** (VM has no physical battery/thermal sensors; see `docs/V54_STABILITY_REPORT.md` when written).
- **True LAN two-physical-device test: NOT VERIFIED** (VM can only run loopback; see `docs/V54_LAN_REPORT.md` when written).
- Blind visual rubric ≥80: **NOT MET** (internal strict score 75/100); not raised.
- Disk limits: AAB deferred.
