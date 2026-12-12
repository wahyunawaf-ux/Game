#!/usr/bin/env python3
"""Per-module evidence audit for the 200 pack modules.

Each module must have concrete evidence in the shipped code/config:
- plain token: substring must appear in main.gd
- presets:<token>: substring must appear in export_presets.cfg
- file:<path>: path must exist (relative to project root)

Run: python3 tests/module_evidence_check.py
Exit 1 if any module lacks evidence.
"""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def read(rel):
    p = os.path.join(ROOT, rel)
    if not os.path.exists(p):
        return ""
    with open(p, encoding="utf-8", errors="replace") as f:
        return f.read()


MAIN = read("main.gd")
PRESETS = read("export_presets.cfg")

# module -> list of required tokens (ALL must be present)
EVIDENCE = {
    # AI & wildlife
    "MOD-002": ["_update_enemies", "can_see", "sight_range"],
    "MOD-018": ["_update_wildlife", "flee_range", "Gallop"],
    "MOD-024": ["_update_night_spawner", "night_spawn_timer"],
    "MOD-054": ["_create_dog", "scout_with_dog", "dog_trust", "fed your dog", "tamed", "Wild Friend", "fox trusts you now"],
    "MOD-076": ["barr_hit", "A barricade was smashed!"],
    "MOD-077": ["_update_wildlife", "snatched"],
    "MOD-151": ["hear_range", "heard"],
    "MOD-152": ["last_known"],
    "MOD-153": ["retreat_t"],
    "MOD-154": ["call_cd", "The pack howls back!"],
    "MOD-155": ["distance_to(home) > 18.0"],
    "MOD-156": ["_update_wildlife", "to_home"],
    "MOD-157": ["Eating"],
    "MOD-158": ['kind == "fox" and pdist >= 2.2'],
    "MOD-159": ["_build_wildlife", "_spawn_wildlife"],
    "MOD-160": ["_update_night_spawner", 'is_night and kind == "wolf"'],
    # Animation / audio / feedback
    "MOD-013": ["PlayerAnimTree", "_player_drive_anim", "playback.travel", "tree.get_path_to(player_anim_player)", "tree.set_active(true)"],
    "MOD-014": ["_spawn_footprint", "last_fp_pos"],
    "MOD-015": ["_spawn_loot_parcel", "loot_drops"],
    "MOD-183": ["step_freq"],
    "MOD-184": ["harvest_anim_time"],
    "MOD-186": ["_update_held_items", "held_axe", "held_torch"],
    # Building / world interaction
    "MOD-008": ["_update_ghost_preview", "round(gp.x * 2.0) / 2.0", "round(pos.x * 2.0) / 2.0"],
    "MOD-036": ["_make_table", '"station": "workbench"'],
    "MOD-039": ["_chest_deposit_all", "chest_storage"],
    "MOD-049": ["Barricade repaired"],
    "MOD-063": ["DoorPanel", "Door opened."],
    "MOD-064": ["spike_traps", "Spike trap hit"],
    "MOD-069": ['["treasure",', '"treasure":'],
    "MOD-071": ['"zipline"', "ziplines.append"],
    "MOD-074": ['"purifier"', '"purify_water"'],
    "MOD-075": ['"signpost"', '"signpost":'],
    "MOD-131": ['"foundation"'],
    "MOD-132": ["Roof needs a foundation"],
    "MOD-133": ['"roof"', '== "roof" and (built_s["pos"]'],
    "MOD-134": ["Door closed."],
    "MOD-135": ["alarm_bells", "Alarm bell:"],
    "MOD-136": ["alarm_bells", "1250.0"],
    "MOD-137": ['["wood", "stone", "scrap", "cloth"]'],
    "MOD-138": ["Barricade repaired (%d/80)"],
    "MOD-139": ['source["fuel"] = maxf(0.0, float(source["fuel"]) - delta * 0.55)'],
    "MOD-140": ['"workbench2"', 'str(built["id"]) == "workbench2"'],
    # Combat
    "MOD-005": ["hitstop_until_ms"],
    "MOD-022": ["ragdolls"],
    "MOD-027": ["_spawn_damage_number"],
    "MOD-029": ["_toggle_lockon"],
    "MOD-035": ["_spawn_boss", "Ground slam!"],
    "MOD-037": ["_spawn_arrow"],
    "MOD-044": ["_spawn_blood_drop"],
    # Core / UI / platform
    "MOD-001": ["perform_interact", "harvest_anim_time"],
    "MOD-004": ["_init_inventory", "ITEM_WEIGHTS"],
    "MOD-010": ["save_game", "load_game"],
    "MOD-011": ["FrostboundWorld", "_build_terrain", "_create_player"],
    "MOD-020": ["func pause_game"],
    "MOD-025": ["_check_quests", "quest_index"],
    "MOD-030": ["_show_end", "_player_died"],
    "MOD-080": ["_unlock_achievement"],
    "MOD-082": ["autosave_timer", "save_game(true)"],
    "MOD-083": ["Run statistics:", "Resources gathered:"],
    "MOD-084": ["_update_hint", "hint_label"],
    "MOD-091": ["_apply_safe_area", "get_display_safe_area"],
    "MOD-092": ["FPS %d  Ping %dms"],
    "MOD-094": ["_unstuck_player", "stuck_timer"],
    "MOD-095": ["_apply_char_tint", '"character":', "Character & Outfit", "preview_viewport", "_update_preview", "preview_camera.current = true"],
    "MOD-097": ["_mp_on_server_disconnected", "mp_reconnect_tries"],
    "MOD-099": ["presets:Android AAB", "presets:gradle_build/export_format=1"],
    "MOD-100": ["file:docs/RELEASE_CHECKLIST.md"],
    "MOD-191": ['"journal":', "Codex: "],
    "MOD-196": ["stats_distance", "Distance: %dm"],
    "MOD-197": ['contains("Achievement")', "5.2 if important"],
    "MOD-198": ["_toggle_setting", '"sensitivity"'],
    "MOD-199": ["set_high_contrast", "set_big_touch", "set_reduce_flashing"],
    "MOD-200": ["set_auto_perf", "perf_elapsed"],
    # Gameplay
    "MOD-042": ['"fish_trap"', "_start_fishing", "_resolve_fishing", "fish_state", "Strike! Press Interact now!"],
    "MOD-047": ["climbing", '"ladder"'],
    "MOD-058": ["cave_inside", "cave_gate_pos"],
    "MOD-068": ["_merchant_buy", "_merchant_sell", "merchant_pos"],
    "MOD-078": ["_build_scenery"],
    "MOD-079": ['zone_id == "meteor" and kind == "stone"'],
    "MOD-096": ["respawn_point", "You woke at your totem"],
    "MOD-190": ["_toggle_photo_mode", "photo_mode", "_photo_blur_texture", "photo_blur_rect", "photo_dof_rect", "hint_screen_texture"],
    # Interaction feedback
    "MOD-189": ["_update_highlight", "highlight_ring"],
    # Items / progression / QoL
    "MOD-007": ["bob_y", "shake_amt"],
    "MOD-087": ["_chest_deposit_all"],
    "MOD-088": ["sorted_keys.sort()", "inv_parts"],
    "MOD-089": ["_roll_bounty", "Bounty complete!"],
    "MOD-093": ["loot_drops.duplicate()", "30.0"],
    "MOD-161": ["requires_blueprint", "blueprints"],
    "MOD-162": ["_process_craft_queue", '"time": 8.0'],
    "MOD-163": ["craft_queue"],
    "MOD-164": ["_damage_tool", '"repair_tools"'],
    "MOD-165": ["Superior quality craft!"],
    "MOD-166": ["ITEM_WEIGHTS", "_encumbrance_factor"],
    "MOD-167": ['zone_id == "bone_cave" and kind == "stone"'],
    "MOD-168": ["_roll_merchant_stock"],
    "MOD-169": ["0.7 + randf() * 0.8"],
    "MOD-170": ["ITEM_DESCS", "Inspect Items"],
    "MOD-192": ["_check_quests", "all_found"],
    "MOD-193": ["_roll_bounty", "done_day"],
    "MOD-194": ["skill_points", "_gain_xp"],
    "MOD-195": ["_codex_add", "Codex discovered:"],
    # Multiplayer
    "MOD-085": ["_rpc_sleep_vote", "Vote Sleep"],
    "MOD-098": ["_mp_kick", "mp_banned_names"],
    "MOD-171": ["_mp_toggle_ready", "mp_ready"],
    "MOD-172": ["_mp_set_character"],
    "MOD-173": ["_rpc_weather"],
    "MOD-174": ["_rpc_chest_op", "_rpc_chest_state"],
    "MOD-175": ["_rpc_revived", "mp_revive_progress"],
    "MOD-178": ["mp_tx_last", "mp_tx_seq"],
    "MOD-179": ["_rpc_request_state", "mp_reconnect_tries"],
    "MOD-180": ["mp_snapshot_timer", "_rpc_snapshot"],
    # Survival / gameplay
    "MOD-006": ["hunger = maxf(0.0, hunger - delta"],
    "MOD-016": ['["respawn"] = 45.0'],
    "MOD-017": ["dodge_timer = 0.35"],
    "MOD-021": ['1.5 if weapon == "rifle"'],
    "MOD-026": ['"cooked_meat", "name": "Cooked Meat"'],
    "MOD-032": ["_sleep_at_bed"],
    "MOD-034": ["jump_vy < -7.5"],
    "MOD-038": ["Perfect parry!"],
    "MOD-041": ['"rain_collector"', '"collector"'],
    "MOD-043": ["bleed_timer", "sick_timer"],
    "MOD-045": ["flashlight.visible", "held_torch"],
    "MOD-046": ["oxygen = maxf(0.0, oxygen - delta"],
    "MOD-048": ["_harvest_farm"],
    "MOD-051": ["dmg *= 0.85"],
    "MOD-052": ["_use_herb", "Herbal cure worked"],
    "MOD-053": ['"smelt_ingot"', '"ore"'],
    "MOD-055": ['"fish_trap"'],
    "MOD-056": ["snowballs.append"],
    "MOD-061": ["_gain_xp", "skill_points"],
    "MOD-062": ["_encumbrance_factor"],
    "MOD-065": ['"Day %d survived.'],
    "MOD-066": ['"drying_rack"'],
    "MOD-067": ["spoiled."],
    "MOD-072": ["flashlight_battery"],
    "MOD-141": ["thirst = maxf(0.0, thirst - delta"],
    "MOD-142": ["drink_water", "dirty_water"],
    "MOD-143": ["calories = maxf"],
    "MOD-144": ["Varied diet bonus."],
    "MOD-145": ["Bleeding! Use a bandage."],
    "MOD-146": ["sprain_timer"],
    "MOD-147": ["warm shelter", "rough sleep"],
    "MOD-148": ["Bone-chilling cold is making you sick"],
    "MOD-149": ["use_bandage"],
    "MOD-150": ["_near_heat_source() and hunger > 30.0"],
    # UI / exploration
    "MOD-012": ["Heat %d"],
    "MOD-019": ["minimap_viewport", "SubViewport"],
    "MOD-023": ["vignette_rect"],
    "MOD-031": ["hotbar_label"],
    "MOD-033": ["compass_label"],
    "MOD-040": ["_place_ping", "ping_markers"],
    "MOD-050": ["_do_emote", "chat_bubble"],
    "MOD-057": ["_place_waypoint", "waypoint_on"],
    "MOD-060": ['marker.visible = bool(zone["discovered"])'],
    "MOD-073": ["zoom_active"],
    "MOD-081": ["photo_mode", "_toggle_photo_mode"],
    "MOD-090": ["vibrate_handheld(45)"],
    "MOD-121": ["[undiscovered]"],
    "MOD-122": ["_place_waypoint", "_place_ping"],
    "MOD-123": ["sin(elapsed * 11.0) * 9.0"],
    "MOD-124": ['"signpost"'],
    "MOD-125": ["cave_pos", "oxygen"],
    "MOD-126": ["pitons", "piton route"],
    "MOD-127": ["bridge_pivot"],
    "MOD-128": ["lift_pos", "Mine lift"],
    "MOD-129": ["zone_label.visible"],
    "MOD-130": ["cave_locks", "Cave lock released"],
    "MOD-176": ['"PING"'],
    "MOD-177": ["_rpc_emote_idx", "_do_emote_remote"],
    # World / environment
    "MOD-003": ["DAY_LENGTH", "time_hours +="],
    "MOD-009": ["fog_density", "fog_depth_end"],
    "MOD-028": ["step_freq", "freq *= 0.72"],
    "MOD-059": ["next_lightning", "lightning_light"],
    "MOD-070": ["wind_angle"],
    "MOD-086": ["combat_pulse_last", "_music_pad_stream", "_music_combat_stream", "_update_music", "music_threat"],
    "MOD-101": ["file:assets/polyhaven"],
    "MOD-102": ["_spawn_footprint"],
    "MOD-103": ["wind_angle +="],
    "MOD-104": ["fog_end *= 1.0 - weather_intensity * 0.45", "fog_depth_begin"],  # dynamic storm fog reduction
    "MOD-105": ["var on_ice :="],
    "MOD-106": ["_spawn_ice_crack"],
    "MOD-107": ["hypothermia_tier"],
    "MOD-108": ["wetness > 40.0"],
    "MOD-109": ["exposure *= 1.0 + wetness / 200.0"],  # temperature exposure refactor
    "MOD-110": ["exposure *= 0.55"],  # temperature exposure refactor: shelter reduction inside _exposure_factor
    "MOD-111": ["fallen_tree", "Path cleared!"],
    "MOD-112": ["wet_wood", "dry_wood"],
    "MOD-113": ["rockslide_next", "Rockslide!"],
    "MOD-114": ['reward["ore"] = int(reward.get("ore", 0)) + 1'],
    "MOD-115": ["Rich vein! Double yield."],
    "MOD-116": ["day % 2 == 0"],
    "MOD-117": ["_ambient_temperature() < -25.0"],
    "MOD-118": ["_ambient_temperature() < -20.0"],
    "MOD-119": ["nests", "Scavenged the nest"],
    "MOD-120": ["The storm destroyed a"],
    "MOD-181": ["freq *= 0.72"],
    "MOD-182": ["duration *= 1.35", "_apply_area_audio", "tap1"],
    "MOD-185": ['weather == "storm" and not _near_heat_source()'],
    "MOD-187": ["breath_puffs", "last_breath"],
    "MOD-188": ["flashlight.light_energy = 1.2"],
}


def token_ok(tok):
    if tok.startswith("presets:"):
        return tok[len("presets:"):] in PRESETS
    if tok.startswith("file:"):
        return os.path.exists(os.path.join(ROOT, tok[len("file:"):]))
    return tok in MAIN


def main():
    failures = []
    for mod in sorted(EVIDENCE.keys()):
        missing = [t for t in EVIDENCE[mod] if not token_ok(t)]
        if missing:
            failures.append((mod, missing))
    total = len(EVIDENCE)
    print("Module evidence audit: %d/%d modules with full evidence" % (total - len(failures), total))
    if failures:
        for mod, missing in failures:
            print("FAIL %s missing: %s" % (mod, ", ".join(repr(m) for m in missing)))
        print("RESULT: FAIL")
        return 1
    print("RESULT: PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
