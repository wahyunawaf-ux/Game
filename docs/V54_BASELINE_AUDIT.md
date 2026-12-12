# Frostbound 3D v5.4 — Baseline Audit

Date: 2026-12-12
Baseline: `Frostbound3D-source-v5.3.zip`
(30,289,291 bytes, SHA-256 `53941b62b8eef5cd15b90eb14020ee6ff427b0a23960d410f88b7274a1cde0c4`)

This file records what v5.4 starts from. It contains no new claims about phone
performance. Physical-device results remain NOT VERIFIED until a real phone
report exists.

## 1. Source identity and rollback

| Item | Value |
|---|---|
| Source files in ZIP | 231 |
| `main.gd` | 9,225 lines, ~438 KB, single script drives the whole game |
| `project.godot` | 960x540 viewport, `canvas_items`, `aspect="expand"`, mobile renderer |
| `export_presets.cfg` | versionCode 88, versionName "5.3", Android + Android AAB |
| APK shipped for v5.3 | `Frostbound3D-v88-debug-signed.apk`, SHA-256 `2b8539c44801a9ca5fca2b92512115b68615cf4560d37109dbb75a364727329f` |
| Release | `frostbound3d-v5.3` on `wahyunawaf-ux/Game` |

Rollback points created before any v5.4 edit:

- `git init` + commit `53b0993 "v5.3 baseline"` in the project directory
  (the project had no VCS before; this is the first commit).
- `/data/tmp/opencode/v54-backup/v53-main-backup.tar.gz` (main.gd,
  project.godot, export_presets.cfg, tests, docs, screenshots-v53, README).
- `/data/workspace/Frostbound3D-source-v5.3.zip` and the matching APK remain
  untouched.

## 2. Architecture as inherited

- One `Node3D` scene (`main.tscn` → `main.gd`). World built at startup in
  `_build_world_steps()`, 17 steps, `await process_frame` between steps.
- Player: three.js Soldier + Quaternius Husky companion. Enemies: Wolf,
  Knight, Spider (CC0 packs). World 176 m square (WORLD_HALF 88).
- Scenery is baked into a handful of `MultiMeshInstance3D` nodes: pines
  (trunk/cone/snow), snow mounds, scatter boxes/cylinders/spheres, rocks.
  Each MultiMesh spans the whole map, so its AABB is the whole map.
- HUD is viewport-relative since v5.3 (`_layout_hud()`), with touch clusters
  hidden on PC builds.
- Settings persisted to `user://settings.cfg`; language `id`/`en` switches
  known labels but v5.3 does not re-localize every live view.
- Multiplayer: ENet, host-authoritative snapshots, lobby with IP join;
  `INTERNET` and `ACCESS_NETWORK_STATE` in both export presets.

## 3. Metrics measured on this VM (baseline for v5.4 deltas)

Tool: `tests/_probe_bench.gd`, 1280x720, `gl_compatibility` on llvmpipe,
gameplay in the glade, 5 windows x 45 frames.

```
BUILD_MS=5188 frames=17
NODES total=873  MeshInstance3D=582  MultiMeshInstance3D=11
MEM static=58.6 MB  tex=47.3 MB
QUALITY=medium scale3d=1.0
SEC0..4 fps=8.5..14.4  proc_ms=80..150  draws=455..564  prims=495k..552k
FINAL mem=58.7 MB
```

Software rasterisation makes FPS here meaningless as a phone prediction. The
stable relative metrics are: draw calls ~455, primitives ~495k, 873 nodes,
58.6 MB static memory, world build 5.2 s.

v5.3 phase timings (from the same probe family, 960x540):

```
terrain 511 ms | scenery 32 | zones 18 | world events 2 | resources 9
enemies 84 | wildlife 19 | player 340 | dog 341 | snowfall 0 | UI 117
safe area 0 | post layers 18 | audio 0 | music 135 | mp signals 0 | shadows 3
```

Loader bar: each of the 17 steps is weighted equally (`i/17`), and `_reset_run()`,
settings, audio buses and menu setup run **after** the bar reaches 100%. That is
the v5.3 loading behavior v5.4 must fix: progress must reflect real work.

## 4. v5.3 behaviors that are now baseline (must not regress)

1. `aspect="expand"` and viewport-relative HUD layout at 16:9, 20:9, 4:3.
2. Compass, action buttons, panels and hints placed from `get_visible_rect()`.
3. `scaling_3d_scale` used for resolution (not `content_scale_factor`).
4. LAN host/join returns success, localized failures, IP join, host address
   shown in lobby, host failure stays in lobby.
5. `INTERNET` + `ACCESS_NETWORK_STATE` permissions in both presets.
6. Camera pitch clamped to `[-0.12, 0.80]`.
7. Hint text has a backing panel; panels fit their content; no duplicate Close.
8. ID/EN for all labels that were localized in v5.3 (181 keys, 168 used, 0
   missing at the time of the v5.3 check).
9. Single-node MultiMesh scenery, 30 FPS cap, 30 Hz physics, no sun shadows or
   glow at LOW.

## 5. Gaps confirmed at baseline

| Area | Gap | v5.4 plan |
|---|---|---|
| Performance | One MultiMesh per part = whole-map AABB, no real culling; Android hard-coded to LOW; no distance LOD for pines; AI runs full logic for every enemy/wildlife every frame; adaptive step only changes render scale | Chunk scenery spatially, distance LOD per quality, throttle distant AI, shadow profiles, particle ratio, real LOW/MEDIUM/HIGH |
| Loading | Equal step weights, 100% before menu setup, no engine/first-frame timing; 63 s device cold start unexplained | Weighted honest progress, phase log with real costs, preload models, first-frame timing, no 100% before playable |
| LAN | Only loopback two-process join tested; position/rotation/animation/inventory/chest/revive/disconnect not covered by probe | Extend loopback probe and document each sync channel; two physical phones NOT VERIFIED |
| Localization | Journal, skills, merchant/chest strings, `[undiscovered]`, `[near ...]`, achievements, item descriptions, notifications, some dialog; language switch does not re-localize open views or subtitles | Full ID/EN pass, instant switch, subtitle language, no clipping |
| Visual | HUD icons/compass/tracker/hotbar/survival bars are functional but flat; lobby and loading are plain | Icon set + layout polish, loading/lobby/menu refresh, before/after captures |
| Stability | No long-session, background-return, save/load stress on hardware; memory release on run reset unclear | VM-side soak + background simulation, document hardware NOT VERIFIED |
| Release | AAB blocked by disk (~0.5 GB free) | Attempt after cleanup; if it fails, report PARTIAL with the exact error |

## 6. Risks and rules for v5.4

- Do not replace the project or rewrite `main.gd` wholesale.
- Every quality change must be tied to a measurable mechanism (draw calls,
  primitives, node count, memory, phase ms), not to a feeling.
- No phone FPS, thermal, RAM or two-phone LAN result may be claimed from this
  VM.
- Any new icon/audio asset needs source + license recorded, CC0 only.
- Fidelity score is not raised unless `tests/fidelity_check.py` output changes
  for a real reason.

## 7. Acceptance for v5.4

- Smoke test >= 217/217, module audit 200/200, fidelity >= 86/100.
- Same or better draw calls/primitives at the same camera at MEDIUM.
- Loading bar reaches 100% only when the world is playable, phase log present.
- ID and EN complete for the screens listed in the v5.4 brief; language switch
  applies without restart.
- Loopback LAN still passes; two-device LAN explicitly NOT VERIFIED.
- APK + source ZIP + SHA-256; AAB only if disk allows.
