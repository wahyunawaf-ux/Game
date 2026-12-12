# Frostbound 3D v5.4 — Stability & Thermal Audit (Wave 6)

**Date:** 2026-12-12
**Honest verification scope:** VM headless + rendered checks; **no physical-device thermal claims; no 30-min / 2-h / 5-h playthrough; no battery/thermal sensor data; no frame-time percentiles on real hardware.** Physical Android background return, sustained thermal, RAM pressure on 4 GB phone, crash testing on Android, renderer-specific (Vulkan/GLES3) behavior: **NOT VERIFIED.**
**Related:** `docs/V54_PERFORMANCE_REPORT.md`, `docs/V54_LOADING_REPORT.md`, `docs/V54_BASELINE_AUDIT.md`, `docs/QA_MATRIX.md`, `docs/V53_*`, rollback `git` + `/data/tmp/opencode/v54-backup/v53-main-backup.tar.gz` + pristine `Frostbound3D-source-v5.3.zip`.

## Changes in v5.4 (stability-relevant; no feature removals)
- **Memory/temp-entity cleanup** `_reset_run()`: removes `dynamic` obstacles; frees `dyn_footprints`, `tracers`, `snowballs`, `dyn_footprints`, `producers`, stale zones/reset inventory/state per baseline; `producers.clear()`; temporary `_spawn_footprint`, `_spawn_ice_crack`, `_spawn_tracer`, `ping_markers`, loot `snowballs`, `remote_avatar` reset; `hud_cache`, `minimap`, `audio_cache`, `hotbar`, `equipment`, `blueprints`, `achievements`, `codex`, `inventory`, `item_born`, `producers`, `saved_home`, `respawn`, `waypoint`, `ping_markers`, `farm`, `chest`, `run` restore. `_set_quality`, `_apply_veg_chunk_range`, `_optimize_shadows`, `_apply_render_scale` reusable. `_position_center_boxes` purges invalid `Control`s; freed-object cast crash fixed.
- **Render/memory reduction:** terrain 16 chunks shared material; pine merged + MultiMesh chunks; `rings=0`; reduced per-tree draws; `visibility_range`; shadow atlas per profile; particle caps per profile; adaptive `render_scale` hysteresis + `perf_index`; no blanket fidelity cuts; `_apply_render_scale`. 
- **Quality profiles:** `settings/quality` persists; `_set_quality(low|medium|high, reset_scale=true)`; `_save_settings`/`_load_settings`; fresh Android `low`, PC `medium`; saved `high` not silently overwritten; auto-perf bounded (`render_scale` `0.5..profile_cap`, `perf_good_windows`); `_reset_run` doesn't reset saved quality. 
- **Scene switches / restarts:** `_reset_run`, `_menu_new_survival`, `_menu_continue`, `_back_to_main_menu`, `_enter_main_menu`, `_enter_gameplay`, `_start_cutscene`, `_end_cutscene`, `_respawn_at_glade`, `_sleep_at_bed`, `_show_end`, `_mp_stop`, `_mp_host`, `_mp_join`, `_mp_stop`, save/load. No stale remote, no stale `producers`, no temporary built items per run beyond designed persistent `dynamic` builds per `_reset_run`, no stale `obstacles`. 
- **Save/load:** `save_game`, `load_game`, `save_game(silent=true)`, autosave `set_autosave_enabled`, `autosave_timer`, `_notification(NOTIFICATION_APPLICATION_PAUSED)` saves if playing + `pause_game`, `NOTIFICATION_EXIT_TREE` saves if playing. `_save_settings`, `_load_settings`. 
- **Android background return (implemented + VM-simulated):** `_notification` handlers:
  - `NOTIFICATION_APPLICATION_PAUSED`: `save_game(true)` if `game_state=="playing"` and not `photo_mode`; `pause_game()` if playing.
  - `NOTIFICATION_APPLICATION_RESUMED`: `_apply_safe_area`, `_layout_hud`, `_apply_render_scale`, `_update_hud(force=true)`.
  - `NOTIFICATION_APPLICATION_FOCUS_IN`: `_apply_safe_area`, `_layout_hud`.
  - `NOTIFICATION_EXIT_TREE`: `save_game(true)` if playing.
  - `pause_game`, `resume_game`. No async work incorrectly continued while paused? Game pauses `game_state="paused"`; `_process` blocks game updates when paused; multiplayer `_update_multiplayer` runs if `mp_mode != off` (multiplayer continues, correct); loading continues if `loading_active`. 
- **Crash safety:** no empty meshes (wave-1 bug fixed); no unchecked `.queue_free`, no freed-object `as Control`; `_is_instance_valid` checks; no dictionary stale `remote_avatar`, no huge retained PNGs in repo; no infinite reconnect without bound? client `mp_reconnect_tries`, reconnect timer; `loading_abort`; no force-kill requirements. 

## Automated tests executed
- `tests/smoke_test.gd` **217/217 PASS** (repeatedly; incl. `_reset_run`, save/load silent, restart scene, dynamic obstacles, `producers`, `tracers`, `snowballs`, `dyn_footprints`, `_rpc_chest`, `_mp_stop`, `_apply_accessibility`, `_position_center_boxes`, `_apply_language_live`, `_set_quality`, `_save_settings`, `_load_settings`, cutscene, paused/end, `_notification`? smoke doesn't call OS-level; separate VM check did).
- `tests/module_evidence_check.py` **200/200 PASS**.
- `tests/fidelity_check.py` **86/100 PASS**.
- **Parser** Godot `--editor --quit`, no script errors.
- **2-minute VM stability run** `docs/V54_EVIDENCE/v54-stability-vm-2min.txt`. Synthetic repeated `_update_hud`, `_update_minimap`, `_cycle_language`, `_set_quality`, `save_game`, `_reset_run`, scene restarts; sampled `Performance.MEMORY_STATIC`, `MEMORY_STATIC_MAX`, `OBJECT_COUNT`, `OBJECT_NODE_COUNT`, FPS, `TIME_PROCESS`. Findings:
  - `MEMORY_STATIC` ~**79.9 → 79.9 MB** across samples; `MEMORY_STATIC_MAX` ~91.4; `OBJECT_COUNT` ~4074 constant; `NODE_COUNT` ~1158 constant; **no accumulation across samples**; scene restarts 5x end **4076 objs / 1158 nodes** vs ~4074/1158 during run; **not a 5-hour leak test**; **no conclusion on physical RAM pressure**; **no rendered frame timing** (headless rendering `RENDER_TOTAL_*` unavailable/0); **no FPS percentiles**; FPS printed is VM `Engine.get_frames_per_second()`, not physical.
- **Save/load stress** 10 repeated `save_game` → `_reset_run` → `load_game`, inventory + health restored; no duplicated resources; output `SAVELOAD k saved=true loaded=true`. 
- **Background return VM simulation**: `NOTIFICATION_APPLICATION_PAUSED` saved `run.inventory.wood=7`, `game_state=paused`, `frostbound3d.cfg`; `NOTIFICATION_APPLICATION_RESUMED` re-layout; **actual Android lifecycle NOT VERIFIED.**
- **Layout stability:** `_layout_hud`, `_position_center_boxes`, `_apply_safe_area`, viewport `size_changed`, repeated size changes at 4:3/16:9/20:9 + portrait, **no freed cast; no rect overflow at checked sizes; no crash**. 
- **LAN** loopback reconnect/disconnect/host-exit checks `docs/V54_LAN_REPORT.md`; **physical reconnect** NOT VERIFIED. 

## Long-session audit checklist + results
| Item | Result |
|---|---|
| Frame time / stutter hitch logs | `LOAD_FRAME`, per-step `LOAD_STEP`, adaptive perf; rendered VM sample only; **device frame-time percentiles NOT VERIFIED** |
| Memory growth | VM no accumulation in 2-min; **long session NOT VERIFIED** |
| CPU vs render bound | VM headless can't separate; rendered llvmpipe relative only; **device NOT VERIFIED** |
| RAM | VM `MEMORY_STATIC`, physical RSS not measured; **4 GB phone NOT VERIFIED** |
| Thermal throttling | **NOT VERIFIED; cannot claim thermal PASS without hardware.** No thermal sensor reads; no `throttled` checks. Sustained rendering profiles verified structurally (`LOW` reduces shadows/particles/render scale/vegetation, `MEDIUM`, `HIGH`, adaptive perf downshift) but not physical temperature. Recommend user test 30 min `LOW`, `MEDIUM`, `HIGH`, adaptive on phone recording skin temp/battery/FPS/frame-time + `LOAD_FRAME`. |
| Crash (engine script) | parser + repeated runs + restarts + scene switch + `_reset_run`, no script errors in final checks; **Android crash test NOT VERIFIED** |
| Save/load | repeated PASS; **physical Android persistence NOT VERIFIED** |
| Scene switch | `_reset_run`, menu/gameplay, restarts PASS VM; **physical NOT VERIFIED** |
| Background return | implemented `_notification`, VM simulated PASS; **physical Android background return NOT VERIFIED** |
| Battery drain / power | NOT VERIFIED |
| No v5.3 regression | **full smoke re-run + module + fidelity + benchmarks**, no feature removal; **physical full campaign not verified** |

## Honest status
- **Automated stability checks: PASS (VM).**
- **Thermal: NOT VERIFIED.** No fabricated PASS.
- **5-hour playthrough: NOT DONE.** No claim.
- **Physical Android background return / notch / 4 GB phone / sustained FPS/RAM/thermal: NOT VERIFIED.**
