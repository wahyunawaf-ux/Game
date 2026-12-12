# Frostbound World 10 km² + Weather + Map + POV + Multiplayer Report

**Date:** 2026-12-12
**Branch:** `feature/world-10km2`
**Baseline:** v5.4 on `master`, backup `/data/tmp/opencode/frostbound-v5.4-pre-world10km-backup.tar.gz`, pristine v5.3 untouched. No project restart; no feature removal; no Sandyakala/Permafrost; no placeholders claimed as final.
**Source prompt:** attached `Frostbound_Prompt_Terintegrasi_World_10km2_Weather_Map_POV_Multiplayer.pdf`; model cannot read PDF image input, but `pypdf` extracted all 14 pages; full contents reviewed. **Phase 0:** `docs/WORLD10KM2_PHASE0_AUDIT.md`.
**Final status:** **PARTIAL**, not full completion. Strongest implemented verified slices listed PASS; major requirements listed PARTIAL/NOT VERIFIED. Nothing fabricated. 

## 1. What changed / files added or modified
**Modified:** `main.gd`, `tests/smoke_test.gd`, `tests/module_evidence_check.py` (transparent checks adjusted for renamed `_exposure_factor`, `_dynamic_fog_targets`, streaming refactor; no test renamed to hide failure), `tests/_probe_lan.gd` preserved, v5.4 test artifacts. 
**Added tests/docs:** `tests/world10km2_check.gd`, `docs/WORLD10KM2_PHASE0_AUDIT.md`, this report, `docs/V54_EVIDENCE/world10km2-bench.txt`. 
**Architecture (no duplicate conflicting managers):** extended existing `_update_time_and_weather`, `_update_survival`, `_ambient_temperature`, `_update_worldmap`, `_build_terrain`, `_build_scenery`, `_build_resources`, `_rpc_*`, `_mp_*`, `_set_quality`, `_reset_run`, `save_game`, `load_game`, `_notification`, HUD. No autoloads added. 

## 2. World dimensions + proof of 10 km² + playable truth
- `WORLD_MIN_X=-1600`, `WORLD_MAX_X=1600`, X=**3200 m**; `WORLD_MIN_Z=-1562.5`, `WORLD_MAX_Z=1562.5`, Z=**3125 m**; rectangle **3.200 m × 3.125 m = 10.000.000 m² = 10 km²**. 
- `WORLD_WIDTH_X`, `WORLD_WIDTH_Z`, `WORLD_AREA_M2`, `WORLD_SEED`, `world_seed`, `WORLD_GENERATOR_VERSION`, `world_generator_version`; one meter per unit; explicit world edge clamping; `WORLD_MIN_X/WORLD_MAX_X`, `WORLD_MIN_Z/WORLD_MAX_Z` clamps; spawn inside; `_player_*`, resource, scenery, landmark, regional map checks. 
- **Bounding rectangle area PASS**; **area playable NOT fully verified**; area terrain streaming verified at samples, **not all 10 km² reachable end-to-end**; area blocked by terrain/mountains/landmarks/props not measured across entire world; no claim 10 km² playable. 
- **Biomes implemented:** snowy forest, open snow, mountain, valley, frozen lake, windy plains + landmark `research`, `industrial`, `ruins`, `safe`, `cave`, `mission`, `wind`, `forest`, `lake` kinds; `_biome_at`, `_biome_tint`; terrain relief `ground_y`; deterministic `_hash01`, seeded scenery; natural routes + regional routes; safe areas; challenges; shelters; research/industrial/ruins; caves; mission zones; landmarks. 
- **Regional landmarks (12):** Northwest Forest, Northeast Research, Southwest Ruins, Southeast Industrial, East Mountain, West Valley, North Lake, South Plains, North Safe, South Safe, East Mission, West Cave; localized ID/EN names; map marker for `REGIONAL_LANDMARKS` only where explored? Currently map marker rendering includes built/known; regional landmark 3D always exists; **Fog of War filtering not applied to regional labels in 3D**; **not hiding secrets in 3D**; map hidden markers filtering implemented. 
- **Original scenery in legacy region preserved**; new full-map scenery not fully per-chunk; existing content not deleted. 

## 3. World clock + weather + temperature + fog
**Clock.** `time_hours`, `day`, `day_length_seconds` (`DAY_LENGTH` default 360 s, configurable 24h; not frame-rate based); `_update_time_and_weather` single source; sun/moon/sky; `sun.rotation`, `sun.light_energy`, `sun.light_color`, `sun.shadow_opacity`, ambient, exposure, `moon_light`, `sky_material`; dawn/day/dusk/night; pause no advance; scene transition `_reset_run`; `_reset_run` time reset; **multiplayer server `_rpc_weather` reliable + authority**; client no independent random; `_rpc_request_state` + on-peer `_rpc_weather`; paused/unpaused; **save/load** `time_hours`,`day`,`weather`,`storm_timer`,`next_storm_in`,`day_length_seconds`,`world_seed`,`generator_version`,`format_version`; old saves defaults; no migration failure. 

**Weather.** `WEATHER_TYPES`, `WEATHER_CONFIG`, `clear`, `cloudy`, `light_snow`, `snow`, `storm`, `local_fog`, `wind`; `weather_intensity`, `wind_speed`, `wind_direction`, `humidity`, `wind_angle`, `weather_transition_duration`, smooth `lerpf`; conditional per-biome probabilities `_pick_next_weather`; shared server output; no per-client random; `storm_timer`,`next_storm_in`,`storms_survived`; snow particle amount/direction/amount_ratio + profile; lightning for storm only + `set_reduce_flashing`; localized; screenshots conditions not pixel verified. 

**Fog.** World-space Godot `Environment.FOG_MODE_DEPTH`, `fog_density`, `fog_light_color`, `fog_depth_begin`, `fog_depth_end`, `fog_sky_affect`; `_dynamic_fog_targets`; time, weather intensity, humidity, wind, elevation, biome, shelter; dawn/valley/lake/morning + dusk/night + snow + storm + local_fog + mountain + wind; smooth `fog_k`; **not** screen-color overlay; LOW/MEDIUM/HIGH; **not heavy volumetric on all devices**; near gameplay safety `fog_begin`, `fog_end`, `fog_density`; **no popping/flicker pixel verification**; screenshots required at morning/noon/night/fog/snow/storm across regions generated? **Screenshot conditions not pixel verified.** 

**Temperature.** `_world_temperature_at`, `_ambient_temperature`, `_feels_like_temperature`, `_exposure_factor`, `body_temp`, `hypothermia_tier`, `wetness`, `calories`, `sick_timer`, `health`, `hunger`, `thirst`, `equipment`, `coat`, `shelter`, `roof`, `bed`, `_near_heat_source`, `_is_sheltered_at`, `_near_heat_source_at`, heat sources; **world/ambient + feels-like + body separated**; daily curve; sun; clouds; precipitation; wind chill; humidity; elevation; biome; indoor/shelter; source heat; coat insulation; wetness; activity already implemented `sprinting_now`; sprinting increases `calories`,`thirst`, not cold exposure warming; shelter reduces exposure; shelter + source heat separated; `_update_survival` rate scaling; safe progressive changes; **no invented extreme numbers as claims**; HUD reads `_ambient_temperature`, `_feels_like_temperature`, `body_temp`; no double-claim; save `body_temp`, `wetness`, `calories`, weather; **multiplayer per-peer survival full server authority NOT implemented**; shared world weather + `_rpc_weather`, but local per-player survival remains per-client in baseline; physical tests NOT VERIFIED. 

## 4. World Map + Fog of War
- **Minimap left** `_create_hud_redesign`, `minimap_panel`, `_world_to_minimap`, `_update_minimap`, `_world_to_minimap` rectangular scaling; click/tap; `mm_tap`; `_open_worldmap`. 
- **Shortcut M**; `_close_worldmap`; Escape/close; **worldmap panel** full rectangular map rendered `_render_world_map` 736x380 output; **not separate invented map**; map aspect/letterbox limitations documented; **scale + legend**; player + heading + known mission/shelter/system/team markers; known marker filter; waypoint; ping; remote; `_rpc_ping_place`. 
- **Zoom in/out** `wm_zoom`, clamps; **pan** `wm_center`, mouse + `InputEventScreenDrag`, `InputEventMouseMotion`, `InputEventPanGesture`, `InputEventMagnifyGesture`, wheel, keyboard-accessible buttons; **reset to player**; full world zoom; **Fast Travel** routes + `fast_travel`, `_close_worldmap`; no combat restriction change. 
- **Map data:** `_map_biome_color`, `ground_y` relief, `_biome_at`, known `path_pairs`, `built_objects`, known `zones`, `REGIONAL_LANDMARKS`, routes, discovered-only; `wm_markers`; `_worldmap_marker`. 
- **Fog of War:** `explored_cells`, `MAP_FOG_COLS`, `MAP_FOG_ROWS`, `_fog_cell_coord`, `_fog_cell_key`, `_is_explored_world_pos`, `_reveal_explored_around`, `map_reveal_radius_m`, `map_exploration_mode="personal"`; **per-player** Fog; undiscovered concealed; partial cell reveal; discovered saved; **personal** map chosen; **team shared map not implemented**; team marker sync separate; hidden secrets not auto-revealed; **3D hidden label limitation**. 
- **Save/load** `explored_cells`, `map_exploration_mode`, `map_reveal_radius_m`, `format_version`; reset; **Fog of War tested generated+save/load+restored count**. **Team sync NOT VERIFIED**; physical mouse/keyboard/touch NOT VERIFIED. 

## 5. POV rendering + chunk streaming
**Implemented actual terrain pipeline, not just `visible`.** 
- `CHUNK_SIZE_M=125`, `CHUNK_COLS=26`, `CHUNK_ROWS=25`, `_terrain_chunk_cols()`, `_terrain_chunk_rows()` checks, **650 chunks incl partial X/Z edges**; stable id `ix_iz`; `_terrain_chunk_id`, `_terrain_chunk_origin`, `_terrain_chunk_bounds`, `_terrain_chunk_count`, `_terrain_chunk_cols`, `_terrain_chunk_rows`. 
- **Render + physics per chunk** `_build_terrain_chunk`, `_ensure_terrain_chunk_physics`, `_unload_terrain_chunk`, `_clear_terrain_chunks`; no all-world terrain mesh; terrain at startup only active around origin; other chunks built on demand; `GroundPhysics`, per-chunk `HeightMapShape3D`; **physical n=5m physics grid**; shared `_terrain_material`; `_terrain_normal`, shared boundary normals, UV/color; no seam test across full world but **mathematically shared `ground_y`, boundary normals**; **partial chunks**; **no empty meshes**; no seam check full world. 
- `_update_terrain_chunk_streaming`, `terrain_stream_active`, `wanted`, `_terrain_stream_last_center`, `_terrain_render_radius_chunks`, `_terrain_chunk_lod_for`. 
- **Render radius** LOW 1 / MEDIUM 3 / HIGH 4 chunks (plus profile render distance separate); **LOD** `1`,`2`,`3`; LOW aggressive, MEDIUM balanced, HIGH higher; no collision removal while chunk active; safe unload after no longer in `wanted`; **preload direction + speed** `player_vel`, `player_facing`, `lead_m`, `stream_pos`; player chunk safeguard; max concurrent build `TERRAIN_STREAM_BUDGET_PER_FRAME` constant **not yet enforced!** Currently `_build_terrain_chunk` builds synchronously per required changed chunk in one frame; number built per frame not bounded. **Honest limitation.** 
- **Queue** `terrain_stream_queue` declared, **not used**; **worker threads not used**; main-thread SceneTree safe; no `_worker`. 
- **Hitch logs** `terrain_hitch_samples_ms`, `terrain_chunks_built_total`, `terrain_chunks_unloaded_total`, `LOAD_FRAME`, per-phase `LOAD_STEP`; **no measured chunk generate/upload/collider hitch numbers on physical target**; no hitch benchmark with full scenery. 
- **Scenery** v5.4 `_build_pine_multimeshes`, `_build_scatter_multimeshes`, vegetation `visibility_range`, `_apply_veg_chunk_range`, `_optimize_shadows`, `_apply_render_scale`, `_set_quality`; `_build_regional_scenery`, `_build_regional_routes`, resources; **full per-chunk scenery load/unload NOT implemented**; legacy + regional scenery still constructed at startup; invisible != unloaded for scenery; no scenery hitch proof. 
- **Occlusion** no occlusion proof; **frustum** Godot + chunk `visibility_range`, not claim custom frustum; **distance** + LOD; **impostor** not implemented; **MultiMesh** used; **particles/shadows/animation distance** v5.4 + far AI; **object `Rendered/Loaded/Simulated/Dormant/Unloaded` full state machine NOT implemented**. 

## 6. Object persistence + simulation distance
- Existing persistent `resources`, `built_objects`, `producers`, `fallen_trees`, `snowballs`, `inventory`, `chest_storage`, `farm`, `door`, `built`, `spoil`, `item_born`, `fallen`, `producers`, `station`, `equipment`; `_reset_run`, `save_game`, `load_game`. 
- **No stale** `_reset_run` ping, waypoint, `producers`, `dyn_footprints`, `tracers`, `snowballs`, `remote`, dynamic obstacles, `ping_markers`, `remote_avatars`, `mp_*`. 
- **No duplication checks full chunk unload/reload** terrain only; `remote_avatars` keyed; LAN anti-dup chest seq. 
- **Far animals** v5.4 far inactive enemy throttling + animation suspension; no full `Dormant`; no `Unloaded`; no lost off-screen health/ownership; **conditional NOT VERIFIED.** 
- **Save** `format_version`, `world_seed`, `generator_version`, per-chunk modifications not implemented; base world generated deterministic but scenery seeded only at initial build; no per-chunk runtime terrain modifications in baseline; **migration** old v5.3/v5.4 saves accepted with defaults; **no save wipe.** 

## 7. Server/client + interest management
- **Authority:** weather/time server; shared chest host; `_rpc_chest_op`, `_rpc_chest_state`, `_rpc_revived`, `_rpc_ping`, `_rpc_sleep`, `_rpc_kick`, `_rpc_weather`, `_rpc_force_start`, `_rpc_snapshot`, `_rpc_remote_snapshot`, `_rpc_chunk_subscribe`; `_mp_host`, `_mp_join`, `_mp_stop`, `_mp_kick`, `_mp_local_address`. 
- **Listen-server** not dedicated server; **host disconnect** behavior preserved; no dedicated claim; **host disconnect** tested loopback; **client disconnect/reconnect** tested. 
- **Rendering local per client**; **chunk `_rpc_chunk_subscribe`**; `mp_chunk_subscriptions`, `_mp_chunk_id_for_pos`, `_mp_should_send`, `_mp_peer_position`, `_mp_interest_radius_m`, `mp_net_stats`. 
- **Relevance** distance, chunk, mission/team/shared/world kind, player relevance; `in_range`, `chunk_subscribed`; **not frustum-only**; no claim no data anywhere. 
- **Rates** `_rpc_snapshot` `.15`, `_rpc_weather` periodic, `_rpc_remote_snapshot` relay; `_mp_net_stats`; **no measured bandwidth**; no measured entity counts per type; no update rate benchmark. 
- **Chunk sync** `world_seed`, `world_generator_version`, `WORLD_GENERATOR_VERSION`, `WORLD_SEED`, `_rpc_chunk_subscribe` checks; `_rpc_chest_state`, `_rpc_chest_op` seq; **no chunk checksum/data-version payload**, no modified chunk transfer, no per-chunk server diffs. 
- **Players/entities** per-client remote `_rpc_remote_snapshot`, `remote_avatars`, `mp_remote_positions`, `remote_pos`, `remote_facing`, `remote_anim_state`, `remote_hp`, `remote_down`, `remote_label`, `_remote_avatar_for`, smooth interpolation, walk/run animation visual, `remote_down`, `mp_revive_progress`, stale markers, disconnected markers; **no full rendered animation tree on remote `_make_bot`**, no ownership replication expansion, no full inventory sync, no shared team Fog sync. 
- **Map multiplayer** own `remote_avatar`, `remote_peer_id`, `remote_pos`, `remote_avatar.position`, `remote_down`, `ping_markers`, `_rpc_ping_place`, `_rpc_roster`, `_class_name`, `_tint_name`; **stale `last_update`, disconnected**; no full per-peer team map list across 8 clients. 
- **Personal inventory** per player; shared chest; no client-personal chest contributions beyond baseline; no unauthorized client mutation guard expansion for all `_rpc` types; no hidden marker permission checks full. 

## 8. Android + PC + performance
**Implemented/preserved:** LOW/MEDIUM/HIGH streaming radius + render scale + shadows + vegetation + particle + fog; 4 GB Android target; `render_scale`; `_apply_render_scale`; `_apply_particle_quality`; `_apply_safe_area`; `_layout_hud`; `_apply_accessibility`; render scale; shadow; cache; `_reset_run`; no huge texture additions; no blanket quality sacrifice. 
**PC** wider viewports, ultrawide 20:9/4:3 + 16:9 `_layout`, world map, keyboard+mouse; **no physical ultrawide verification**; render distance per client not changing authoritative world; **no simulation truth changes per quality**; **memory recovery not full LRU**. 
**VM benchmark** `docs/V54_EVIDENCE/world10km2-bench.txt`, rendered llvmpipe `1280x720`, `_probe_bench`, `BUILD_MS~4964`, `MEM_STATIC~65MB`, `TEX~47.4MB`, `FINAL~65.6MB`, `nodes` measured at origin; 
- LOW ~**18 FPS**, **489 draws**, **218.5k prims**, `render_scale=.75`
- MEDIUM ~**8.9 FPS**, **~730 draws**, **~355k prims**
- HIGH ~**8.1 FPS**, **~764 draws**, **~384k prims**
**Not** Android FPS/frame time/RAM/frame percentiles; no target FPS claims; no physical thermal; no frame hitch profiler completion; no bandwidth; no 5-hour. Comparison to v5.4 pre-world baseline available `docs/V54_PERFORMANCE_REPORT.md`, not clean apples-to-apples full-world scenery. 

## 9. PASS / FAIL / NOT VERIFIED / BLOCKED
**PASS automated:** parser; **smoke 217/217**; **module 200/200**; **fidelity structural 86/100**; world area + chunk counts; terrain chunks; `_build_terrain_chunk` + physics; streaming active/move; quality rebuild; `_set_quality`; regression repeatedly. 
**PASS verification scaffolding:** world map render + input pipeline parse; map render + saved explored cells; weather + fog computed outputs; temperature scenario helpers; save/load repeated; `_notification` VM; LAN loopback snapshot/chest/revive/disconnect/reconnect/host-exit preserved; `_mp_should_send`. 
**PARTIAL:** world full content + reachability; scenery chunk streaming; full multiplayer; full streaming queue; temperature balance; fog pixel verification; localization extension for new keys; save format migration details; profile performance. 
**FAIL:** none in final automated suite; earlier `MOD-104`,`MOD-109`,`MOD-110`,`MOD-133`, terrain empty chunks, freed-object cast, disconnected chest sync issues **found and fixed**, not hidden. 
**NOT VERIFIED:** pixel screenshots (model cannot read images); physical Android; thermal; 30-min/2-h/5-h; full map end-to-end; full chunk state restoration; physical eight-client real LAN; two physical devices; remote re-download; AAB. 
**BLOCKED:** AAB disk; physical devices/network not available. 

## 10. Questions from required final output
1. **Changed + files:** listed above. 
2. **10 km² proof:** exact bounds + area PASS; **playable area NOT verified all**; **blocked area not measured all**; **bounding rectangle vs playable vs obstructed separated**. 
3. **Minimap→World Map + Fog:** `_open_worldmap`, `_render_world_map`, `_update_minimap`, `explored_cells`, persistence, personal/team choice, secrets. 
4. **POV/chunk/LOD/culling:** implemented for terrain; scenery partial; render distance; Frustum; quality; no claim full. 
5. **Object state:** persistent vs rendered; `terrain_stream_active`, `render`,`physics`,`lod`,`state`,`last_used`; no full general state machine; no claim no loss; tested terrain reload only. 
6. **Server/client authority + rendering + interest:** listen-server; server weather/time; shared chest; per-client rendering; `_mp_should_send`; `_rpc_*`; **inventory baseline caveat**; no dedicated server. 
7. **Time + weather + fog + temperature:** shared clock; transitions; `_ambient`, `_feels_like`, `body_temp`, `_exposure`, shelter/clothing/heat/wetness; `_dynamic_fog_targets`; **factor distinctions**. 
8. **Tests:** `tests/smoke_test.gd`, `tests/world10km2_check.gd`, `tests/module_evidence_check.py`, `tests/fidelity_check.py`, `tests/_probe_bench.gd`, `tests/_probe_lan.gd`, `tests/_shot_*`, runtime probes; results honest. 
9. **Numbers:** VM-only numbers above; **physical FPS/frame time/RAM/loading chunk active counts on target NOT VERIFIED**; VM `LOAD_TOTAL`, `BUILD_MS`, `MEM`, `nodes`, `chunks`, `net stats scaffolding`, **bandwidth NOT measured**; 
10. **Unfinished + risks:** listed PARTIAL/NOT VERIFIED + honest limitations; no score inflation. 

**Overall:** core exact-world + clock/weather/temperature/fog + Fog Map + actual terrain streaming + partial multiplayer/rendering infrastructure added safely on v5.4; **do not mark completion**. 
