extends Node3D

const WORLD_MIN_X := -1600.0
const WORLD_MAX_X := 1600.0
const WORLD_MIN_Z := -1562.5
const WORLD_MAX_Z := 1562.5
const WORLD_WIDTH_X := WORLD_MAX_X - WORLD_MIN_X
const WORLD_WIDTH_Z := WORLD_MAX_Z - WORLD_MIN_Z
const WORLD_AREA_M2 := WORLD_WIDTH_X * WORLD_WIDTH_Z  # exactly 10,000,000 m^2
const WORLD_SEED := 20261212
const WORLD_GENERATOR_VERSION := 1
const CHUNK_SIZE_M := 125.0
const CHUNK_COLS := int(ceil(WORLD_WIDTH_X / CHUNK_SIZE_M))
const CHUNK_ROWS := int(ceil(WORLD_WIDTH_Z / CHUNK_SIZE_M))
const DAY_LENGTH := 360.0  # one configurable game day in seconds; shared world clock source
# In-game version source of truth for the update checker. Bump together with
# export_presets.cfg version/name + version/code and project.godot config/version.
const GAME_VERSION_NAME := "5.4.1"
const GAME_VERSION_CODE := 90
const UPDATE_RELEASES_API := "https://api.github.com/repos/wahyunawaf-ux/Game/releases/latest"
const UPDATE_RELEASES_URL := "https://github.com/wahyunawaf-ux/Game/releases"
const MOVE_SPEED := 7.0
const SPRINT_MULTIPLIER := 1.45

const COL_SNOW := Color(0.90, 0.94, 0.99, 1.0)
const COL_SNOW_DARK := Color(0.58, 0.70, 0.90, 1.0)
const COL_PATH := Color(0.42, 0.44, 0.46, 1.0)
const COL_ICE := Color(0.62, 0.82, 0.94, 1.0)
const COL_PANEL := Color(0.08, 0.13, 0.18, 0.92)
const COL_PANEL_LIGHT := Color(0.16, 0.24, 0.31, 0.96)
const COL_TEXT := Color(0.96, 0.98, 1.0, 1.0)
const COL_EMBER := Color(0.95, 0.55, 0.22, 1.0)
const COL_WOOD := Color(0.48, 0.32, 0.19, 1.0)
const COL_STONE := Color(0.48, 0.52, 0.56, 1.0)
const COL_SCRAP := Color(0.55, 0.68, 0.72, 1.0)
const COL_FOOD := Color(0.35, 0.72, 0.38, 1.0)
const COL_MEAT := Color(0.72, 0.36, 0.34, 1.0)
const COL_DANGER := Color(0.78, 0.30, 0.29, 1.0)
const COL_DOG := Color(0.62, 0.48, 0.32, 1.0)
const COL_COAT := Color(0.78, 0.38, 0.18, 1.0)
const COL_DARK := Color(0.16, 0.18, 0.20, 1.0)

const ZONE_DEFS := [
    {"id": "glade", "name": "Hunter's Glade", "pos": Vector3(0.0, 0.0, 4.0), "base_y": 0.0},
    {"id": "bone_cave", "name": "Bone Cave", "pos": Vector3(-49.0, 0.0, -41.0), "base_y": 1.2},
    {"id": "nomad", "name": "Nomad Camp", "pos": Vector3(49.0, 0.0, -35.0), "base_y": 0.4},
    {"id": "meteor", "name": "Meteorites", "pos": Vector3(41.0, 0.0, 49.0), "base_y": 1.8},
    {"id": "tower", "name": "Radio Tower", "pos": Vector3(-44.0, 0.0, 44.0), "base_y": 2.2},
]

const REGIONAL_LANDMARKS := [
    {"id": "northwest_forest", "name": "Whispering Pines", "pos": Vector3(-1180.0, 0.0, -1080.0), "kind": "forest", "biome": "snowy_forest"},
    {"id": "northeast_research", "name": "Frostwatch Research Post", "pos": Vector3(1120.0, 0.0, -980.0), "kind": "research", "biome": "research"},
    {"id": "southwest_ruins", "name": "Old Hollow Ruins", "pos": Vector3(-1080.0, 0.0, 980.0), "kind": "ruins", "biome": "ruins"},
    {"id": "southeast_industry", "name": "Iron Lantern Works", "pos": Vector3(1160.0, 0.0, 1020.0), "kind": "industrial", "biome": "industrial"},
    {"id": "east_mountain", "name": "Cragspine Overlook", "pos": Vector3(1370.0, 0.0, 120.0), "kind": "mountain", "biome": "mountain"},
    {"id": "west_valley", "name": "Amber Valley", "pos": Vector3(-1370.0, 0.0, -140.0), "kind": "valley", "biome": "valley"},
    {"id": "north_lake", "name": "Mirror Ice Lake", "pos": Vector3(80.0, 0.0, -1320.0), "kind": "lake", "biome": "frozen_lake"},
    {"id": "south_plains", "name": "Windward Plains", "pos": Vector3(-160.0, 0.0, 1260.0), "kind": "wind", "biome": "windy_plains"},
    {"id": "north_safe", "name": "North Cabin", "pos": Vector3(-340.0, 0.0, -760.0), "kind": "safe", "biome": "safe"},
    {"id": "south_safe", "name": "South Shelter", "pos": Vector3(350.0, 0.0, 760.0), "kind": "safe", "biome": "safe"},
    {"id": "east_mission", "name": "Signal Relay", "pos": Vector3(760.0, 0.0, -460.0), "kind": "mission", "biome": "research"},
    {"id": "west_cave", "name": "Frost Cavern", "pos": Vector3(-720.0, 0.0, 430.0), "kind": "cave", "biome": "mountain"},
]

const REGIONAL_NAMES_ID := {
    "northwest_forest": "Rimba Daun Berbisik",
    "northeast_research": "Pos Penelitian Frostwatch",
    "southwest_ruins": "Reruntuhan Lembah Tua",
    "southeast_industry": "Bengkel Lentera Besi",
    "east_mountain": "Menara Pandangan Cragspine",
    "west_valley": "Lembah Amber",
    "north_lake": "Danau Es Cermin",
    "south_plains": "Dataran Windward",
    "north_safe": "Kabin Utara",
    "south_safe": "Shelter Selatan",
    "east_mission": "Relai Sinyal",
    "west_cave": "Gua Es",
}

func _regional_name(id: String, fallback := "") -> String:
    if set_language == "id" and REGIONAL_NAMES_ID.has(id):
        return str(REGIONAL_NAMES_ID[id])
    return fallback if fallback != "" else id.capitalize()

func _biome_at(x: float, z: float) -> String:
    var nx := (x - WORLD_MIN_X) / WORLD_WIDTH_X
    var nz := (z - WORLD_MIN_Z) / WORLD_WIDTH_Z
    var field := sin(nx * TAU * 1.55) * cos(nz * TAU * 1.25) + sin((nx + nz) * TAU * 0.85) * 0.45 + _hash01(floorf(nx * 12.0), floorf(nz * 12.0)) * 0.18 - 0.09
    var elevation := sin(x * 0.0017) * cos(z * 0.0014) * 0.3
    if field + elevation > 0.88:
        return "mountain"
    if field + elevation < -0.78:
        return "valley"
    if sin(x * 0.0041 + z * 0.0013) < -0.72 and field < -0.2:
        return "frozen_lake"
    if sin(nx * TAU * 3.0 + 0.4) > 0.58 and sin(nz * TAU * 2.0 - 0.3) > 0.45:
        return "windy_plains"
    if field < -0.15:
        return "open_snow"
    if field > 0.42:
        return "snowy_forest"
    return "snowy_forest" if _hash01(floorf(x / 300.0), floorf(z / 300.0)) > 0.28 else "open_snow"

func _biome_tint(base_color: Color, p2: Vector2) -> Color:
    var biome := _biome_at(p2.x, p2.y)
    match biome:
        "snowy_forest": return base_color.lerp(Color(0.62, 0.72, 0.86), 0.12)
        "open_snow": return base_color.lerp(Color(0.98, 0.99, 1.0), 0.14)
        "mountain": return base_color.lerp(Color(0.58, 0.66, 0.82), 0.18)
        "valley": return base_color.lerp(Color(0.72, 0.82, 0.92), 0.12)
        "frozen_lake": return base_color.lerp(Color(0.55, 0.72, 0.95), 0.20)
        "windy_plains": return base_color.lerp(Color(0.94, 0.96, 1.0), 0.10)
        _: return base_color

const ZONE_NAMES := {
    "glade": ["Hunter's Glade", "Hunter's Glade"],
    "bone_cave": ["Gua Tulang", "Bone Cave"],
    "nomad": ["Kamp Nomaden", "Nomad Camp"],
    "meteor": ["Meteorit", "Meteorites"],
    "tower": ["Menara Radio", "Radio Tower"],
}

func _zone_name(id: String, fallback := "") -> String:
    if ZONE_NAMES.has(id):
        var pair: Array = ZONE_NAMES[id]
        return str(pair[0] if set_language == "id" else pair[1])
    return fallback if fallback != "" else id.capitalize()

const MODEL_PATHS := {
    "tree_snow_a": "res://assets/kenney_holiday/Models/GLB format/tree-snow-a.glb",
    "tree_snow_b": "res://assets/kenney_holiday/Models/GLB format/tree-snow-b.glb",
    "tree_snow_c": "res://assets/kenney_holiday/Models/GLB format/tree-snow-c.glb",
    "tree_pine_a": "res://assets/kenney_nature/Models/GLTF format/tree_pineDefaultA.glb",
    "tree_pine_b": "res://assets/kenney_nature/Models/GLTF format/tree_pineDefaultB.glb",
    "tree_pine_tall": "res://assets/kenney_nature/Models/GLTF format/tree_pineTallA.glb",
    "tree_pine_small": "res://assets/kenney_nature/Models/GLTF format/tree_pineSmallA.glb",
    "rock_large_a": "res://assets/kenney_nature/Models/GLTF format/rock_largeA.glb",
    "rock_large_b": "res://assets/kenney_nature/Models/GLTF format/rock_largeB.glb",
    "rock_small": "res://assets/kenney_nature/Models/GLTF format/rock_smallA.glb",
    "campfire_logs": "res://assets/kenney_nature/Models/GLTF format/campfire_logs.glb",
    "cliff_block": "res://assets/kenney_nature/Models/GLTF format/cliff_block_rock.glb",
    "bed": "res://assets/kenney_nature/Models/GLTF format/bed.glb",
    "bed_floor": "res://assets/kenney_nature/Models/GLTF format/bed_floor.glb",
    "floor_snow": "res://assets/kenney_holiday/Models/GLB format/floor-wood-snow.glb",
    "cabin_wall": "res://assets/kenney_holiday/Models/GLB format/cabin-wall.glb",
    "cabin_corner": "res://assets/kenney_holiday/Models/GLB format/cabin-corner-logs.glb",
    "cabin_doorway": "res://assets/kenney_holiday/Models/GLB format/cabin-doorway.glb",
    "cabin_window": "res://assets/kenney_holiday/Models/GLB format/cabin-window-large.glb",
    "roof_snow": "res://assets/kenney_holiday/Models/GLB format/cabin-roof-snow.glb",
    "roof_snow_corner": "res://assets/kenney_holiday/Models/GLB format/cabin-roof-snow-corner.glb",
    "roof_snow_point": "res://assets/kenney_holiday/Models/GLB format/cabin-roof-snow-point.glb",
    "roof_top": "res://assets/kenney_holiday/Models/GLB format/cabin-roof-top.glb",
    "roof_chimney": "res://assets/kenney_holiday/Models/GLB format/cabin-roof-snow-chimney.glb",
    "lantern": "res://assets/kenney_holiday/Models/GLB format/lantern.glb",
    "dog_husky": "res://assets/quaternius/husky.gltf",
    "soldier_m": "res://assets/quaternius/soldier_threejs.glb",
    "enemy_wolf": "res://assets/quaternius/enemy_wolf.glb",
    "enemy_knight": "res://assets/quaternius/enemy_knight.glb",
    "enemy_spider": "res://assets/quaternius/enemy_spider.glb",
    "weapon_axe": "res://assets/quaternius/weapon_axe.glb",
    "weapon_bow": "res://assets/quaternius/weapon_bow.glb",
    "weapon_rifle": "res://assets/quaternius/weapon_rifle.glb",
    "deer": "res://assets/quaternius/deer.gltf",
    "fox": "res://assets/quaternius/fox.gltf",
    "shiba": "res://assets/quaternius/shiba.glb",
    "stag": "res://assets/quaternius/stag.glb",
    "fence": "res://assets/kenney_holiday/Models/GLB format/cabin-fence.glb",
}

var rng := RandomNumberGenerator.new()
var materials: Dictionary = {}
var model_cache: Dictionary = {}
var zones: Array = []
var resources: Array = []
var enemies: Array = []
var built_objects: Array = []
var heat_sources: Array = []
var stations: Array = []
var obstacles: Array = []
var tracers: Array = []

var world: Node3D
var world_seed := WORLD_SEED
var world_generator_version := WORLD_GENERATOR_VERSION
var player: Node3D
var player_model: Node3D
var player_arm_left: Node3D
var player_arm_right: Node3D
var player_leg_left: Node3D
var player_leg_right: Node3D
var dog_leg_pivots: Array = []
var dog_tail_pivot: Node3D
var dog_run_phase := 0.0
var dog_anim_player: AnimationPlayer
var dog_anim_state := ""
var player_anim_player: AnimationPlayer
var player_anim_tree: AnimationTree
var player_anim_state := ""
var physics_props: Array = []
var snowballs: Array = []
var last_throw := -10.0
var swaying_trees: Array = []
var flag_pivots: Array = []
var wildlife: Array = []
var dmg_numbers: Array = []
var arrows_flying: Array = []
var shake_time := -10.0
var hitstop_until_ms := 0
var harvest_anim_time := -10.0
var emote_until := 0.0
var boss_spawned := false
var night_spawn_timer := 0.0
var pending_spawns: Array = []
var lock_target: Dictionary = {}
var lock_key_prev := false
var lock_marker: MeshInstance3D
var ragdolls: Array = []
var loot_drops: Array = []
var step_sound_last := -10.0
var ride: Dictionary = {}
var climbing := false
var climb_h := 0.0
var cave_locks := 0
var cave_gate_pos := Vector3.ZERO
var cave_dir := Vector3.RIGHT
var cave_panel: Node3D
var cave_inside := false
var ziplines: Array = []
var pitons: Array = []
var lift_pos := Vector3.ZERO
var lift_top := false
var fallen_tree: Dictionary = {}
var nests: Array = []
var bridge_pivot: Node3D
var wind_angle := 0.6
var last_breath := -10.0
var breath_puffs: Array = []
var rockslide_next := 80.0
var falling_rocks: Array = []
var wear_accum := 0.0
var minimap_viewport: SubViewport
var minimap_camera: Camera3D
var char_tint_idx := 0
var scarf_mesh: MeshInstance3D
var net_ping_ms := 0
var waypoint_pos := Vector3(9999.0, 0.0, 9999.0)
var waypoint_on := false
var waypoint_beacon: Node3D
var ping_markers: Array = []
var chat_bubble: Label3D
var chat_until := 0.0
var emote_idx := 0
var held_axe: Node3D
var held_torch: Node3D
var held_ranged: Node3D
var held_bow_node: Node3D
var held_rifle_node: Node3D
var prev_g := false
var prev_v := false
var prev_c := false
var prev_r := false
var mp_mode := "off"
var mp_my_name := "Player"
var mp_peers: Dictionary = {}
var mp_ready := false
var mp_snapshot_timer := 0.0
var mp_reconnect_tries := 0
var mp_reconnect_timer := 0.0
var mp_address := "127.0.0.1"
var mp_host_addr := ""
var mp_last_error := ""
var mp_ip_input: LineEdit
var panel_vbox: VBoxContainer
var panel_scroll: ScrollContainer
var remote_avatar: Node3D
var remote_label: Label3D
var remote_pos := Vector3.ZERO
var remote_facing := Vector3(0.0, 0.0, -1.0)
var remote_anim_state := "Idle"
var remote_hp := 100.0
var remote_down := false
var remote_peer_id := 0
var remote_avatars: Dictionary = {}  # per-client rendered avatars; rendering remains local
var mp_chunk_subscriptions: Dictionary = {}  # peer_id -> stable chunk ids requested by that client
var mp_remote_positions: Dictionary = {}  # peer_id -> latest relayed position + update time
var mp_interest_radius_m := 900.0
var mp_net_stats := {"sent": 0, "received": 0, "filtered": 0, "bytes_estimate": 0}
var mp_down := false
var mp_revive_progress := 0.0
var mp_sleep_vote := false
var mp_sleep_votes: Dictionary = {}
var mp_tx_seq := 0
var mp_tx_last: Dictionary = {}
var mp_banned_names: Array = []
var combat_pulse_last := -10.0
var autosave_timer := 0.0
var dog_trust := 0
var dog_feed_cd := 0.0
var highlight_ring: MeshInstance3D
var fish_state := ""
var fish_bite_at := 0.0
var fish_window_end := 0.0
var fish_target := Vector3.ZERO
var fish_bobber: Node3D
var fish_ring: MeshInstance3D
var photo_blur_rect: TextureRect
var music_pad: AudioStreamPlayer
var music_combat: AudioStreamPlayer
var music_threat := 0.0
var preview_viewport: SubViewport
var preview_camera: Camera3D
var preview_rect: TextureRect
var photo_dof_rect: ColorRect
var hud_diamonds: Dictionary = {}
var hud_smooth: Dictionary = {}
var hud_temp_label: Label
var hud_clock_label: Label
var hud_fps_label: Label
var hud_fps_t := 0.0
var hud_ammo_label: Label
var compass_line: ColorRect
var compass_center_tick: ColorRect
var compass_letters: Dictionary = {}
var compass_obj_marker: ColorRect
var compass_wp_marker: ColorRect
var compass_zone_markers: Dictionary = {}
var hotbar_slots: Array = []
var hotbar_selected := 0
var hotbar_key_prev := -1
var hud_icons: Dictionary = {}
var hud_delta := 0.0
var hud_safe_top := 0.0
var hud_last_yaw := 999.0
var hud_status_kind := ""
var touch_controls: Array = []
var hud_scale := 1.0
var hud_cache: Dictionary = {}
var hud_top_buttons: HBoxContainer
var hud_actions_left: VBoxContainer
var hud_actions_right: VBoxContainer
var centered_boxes: Array = []
var cutscene_bar_top: ColorRect
var cutscene_bar_bottom: ColorRect
var render_scale := 1.0
var snow_dusk_factor := 1.0
var downed_pending := false
var flow_state := "loading"
var loading_layer: CanvasLayer
var loading_phase_label: Label
var loading_bar: ProgressBar
var loading_abort := false
var menu_layer: CanvasLayer
var menu_continue_btn: Button
var cutscene_layer: CanvasLayer
var cutscene_subtitle: Label
var cutscene_active := false
var cutscene_lines: Array = []
var cutscene_idx := 0
var cutscene_t := 0.0
var cutscene_key_prev := false
var cutscene_seen: Dictionary = {}
var cutscene_chapter_id := ""
var pending_win := false
var seen_intro := false
var set_language := "id"
var set_music_vol_db := 0.0
var set_sfx_vol_db := 0.0
var set_dynamic_music := true
var set_tips_enabled := true
var set_autosave_enabled := true
var worldmap_open := false
var wm_center := Vector2(0.0, 4.0)
var wm_zoom := 70.0
var explored_cells: Dictionary = {}
var explored_last_reveal_pos := Vector3(9999.0, 0.0, 9999.0)
var map_reveal_radius_m := 95.0
var map_exploration_mode := "personal"  # personal Fog of War; team markers synced separately
const MAP_FOG_COLS := 32
const MAP_FOG_ROWS := 31
var worldmap_panel: PanelContainer
var worldmap_viewport: SubViewport
var worldmap_camera: Camera3D
var wm_map_control: Control
var wm_markers: Dictionary = {}
var objective_panel_node: PanelContainer
var objective_pinned := true
var objective_pin_btn: Button
var downed_timer := 0.0
var player_backpack: Node3D
var fp_shared_mesh: SphereMesh
var fp_shared_mat: StandardMaterial3D
var unit_sphere_mesh: SphereMesh
var unit_box_mesh: BoxMesh
var blood_shared_mat: StandardMaterial3D
var crack_shared_mat: StandardMaterial3D
var puff_shared_mat: StandardMaterial3D
var player_vel := Vector3.ZERO
var last_hp := 100.0
var photo_mode := false
var zoom_active := false
var photo_key_prev := false
var zoom_key_prev := false
var vignette_rect: TextureRect
var lightning_light: OmniLight3D
var next_lightning := 0.0
var snow_process: ParticleProcessMaterial
var dyn_footprints: Array = []
var last_fp_pos := Vector3(999.0, 0.0, 999.0)
var last_dog_fp_pos := Vector3(999.0, 0.0, 999.0)
var dog_step_side := false
var stuck_timer := 0.0
var stuck_last_pos := Vector3.ZERO
var perf_elapsed := 0.0
var perf_total := 0.0
var perf_frames := 0
var perf_index := 1
var perf_good_windows := 0
var dog: Node3D
var dog_model: Node3D
var camera: Camera3D
var sun: DirectionalLight3D
var moon_light: DirectionalLight3D
var minimap_last_pos := Vector3(9999.0, 0.0, 9999.0)
var minimap_last_t := -10.0
var flashlight: SpotLight3D
var environment: Environment
var sky_material: ProceduralSkyMaterial
var _pine_mat: StandardMaterial3D
var _pine_mat2: StandardMaterial3D
var _pine_mat3: StandardMaterial3D
var snow_particles: GPUParticles3D
var campfire_light: OmniLight3D
var audio_player: AudioStreamPlayer
var audio_cache: Dictionary = {}

var camera_yaw := 0.0
var camera_pitch := -0.04
var walk_phase := 0.0
var keyboard_move := Vector2.ZERO
var joystick_input := Vector2.ZERO
var joystick_id := -1
var joystick_origin := Vector2.ZERO
var camera_touch_id := -1
var camera_last := Vector2.ZERO
var mouse_camera_drag := false

var inventory: Dictionary = {}
var health := 100.0
const ITEM_WEIGHTS := {"wood": 0.4, "stone": 0.6, "scrap": 0.5, "cloth": 0.2, "raw_meat": 0.5, "cooked_meat": 0.4, "fat": 0.4, "pelt": 0.5, "arrows": 0.1, "ammo": 0.1, "bandage": 0.1, "dirty_water": 0.8, "clean_water": 0.8, "ingot": 0.8, "ore": 0.7, "fish": 0.4, "dried_meat": 0.3, "herb": 0.1, "wet_wood": 0.5}
const ITEM_DESCS := {"wood": "Firewood and building timber.", "stone": "Heavy rock for tools and structures.", "scrap": "Salvaged metal. Currency at the trading post.", "cloth": "Woven cloth from scavenged gear.", "raw_meat": "Raw meat. Cook it, or risk sickness.", "cooked_meat": "Hot cooked meat. Restores hunger and some health.", "fat": "Renderable fat for cooking and bandages.", "pelt": "Warm fur pelt for coats.", "arrows": "Wooden arrows for the bow.", "ammo": "Rifle cartridges.", "bandage": "Stops bleeding, restores health.", "dirty_water": "Meltwater. Drinkable, may make you sick.", "clean_water": "Purified water. Safe and refreshing.", "ingot": "Smelted iron ingot. Valuable trade good.", "ore": "Iron ore from the meteorites. Smelt at a furnace.", "fish": "Fresh fish. Cook it for a full meal.", "dried_meat": "Preserved meat that never spoils.", "herb": "Medicinal herbs. Cure sickness with bandages and rest.", "recording": "The Bone Cave recording, for the Glade radio.", "wet_wood": "Storm-soaked wood. Dry it at a campfire before crafting."}
const ITEM_DESCS_ID := {"wood": "Kayu bakar dan material bangunan.", "stone": "Batu berat untuk alat dan bangunan.", "scrap": "Logam bekas. Mata uang di pos dagang.", "cloth": "Kain tenun dari perlengkapan bekas.", "raw_meat": "Daging mentah. Masak dulu atau berisiko sakit.", "cooked_meat": "Daging masak hangat. Mengisi lapar dan sedikit nyawa.", "fat": "Lemak untuk masak dan perban.", "pelt": "Kulit bulu hangat untuk mantel.", "arrows": "Anak panah kayu untuk busur.", "ammo": "Peluru senapan.", "bandage": "Menghentikan pendarahan, memulihkan nyawa.", "dirty_water": "Air salju. Bisa diminum, mungkin bikin sakit.", "clean_water": "Air bersih. Aman dan menyegarkan.", "ingot": "Ingot besi hasil leburan. Barang dagang berharga.", "ore": "Bijih besi dari meteorit. Lebur di tungku.", "fish": "Ikan segar. Masak untuk makanan lengkap.", "dried_meat": "Daging awet yang tidak basi.", "herb": "Herba obat. Sembuhkan sakit dengan perban dan istirahat.", "recording": "Rekaman Gua Tulang untuk radio Glade.", "wet_wood": "Kayu basah badai. Keringkan di api unggun sebelum crafting."}
const CRAFT_NAMES_ID := {
    "Campfire": "Api Unggun",
    "Brazier": "Brazier Besi",
    "Workbench": "Meja Kerja",
    "Cooking Pot": "Panci Masak",
    "Bed": "Tempat Tidur",
    "Shelter": "Tempat Perlindungan",
    "Water Purifier": "Penyaring Air",
    "Drying Rack": "Rak Pengering",
    "Furnace": "Tungku",
    "Farm Plot": "Lahan Tanam",
    "Fish Trap": "Perangkap Ikan",
    "Melt Collector": "Penampung Salju",
    "Storage Chest": "Peti Penyimpanan",
    "Respawn Totem": "Totem Kebangkitan",
    "Door": "Pintu",
    "Spike Trap": "Perangkap Duri",
    "Alarm Bell": "Lonceng Alarm",
    "Barricade": "Barikade",
    "Foundation": "Fondasi",
    "Roof": "Atap",
    "Upgraded Workbench": "Meja Kerja Lanjutan",
    "Signpost": "Papan Petunjuk",
    "Zipline": "Zipline",
    "Ladder": "Tangga",
    "Stone Axe": "Kapak Batu",
    "Stone Pickaxe": "Beliung Batu",
    "Warm Coat": "Mantel Hangat",
    "Crude Bow": "Busur Sederhana",
    "Repaired Rifle": "Senapan Diperbaiki",
    "Wooden Arrows x6": "Anak Panah Kayu x6",
    "Rifle Ammo x6": "Amunisi Senapan x6",
    "Cooked Meat": "Daging Masak",
    "Dry Wood": "Kayu Kering",
    "Bandage": "Perban",
    "Melt Snow (Dirty Water)": "Lelehkan Salju (Air Kotor)",
    "Purify Water": "Murnikan Air",
    "Repair Tools": "Perbaiki Alat",
    "Dried Meat": "Daging Kering",
    "Smelt Ingot": "Lelehkan Ingot",
    "Charge Battery": "Isi Baterai",
}

func _craft_name(en: String) -> String:
    if set_language != "id":
        return en
    return str(CRAFT_NAMES_ID.get(en, en))

const STATION_NAMES := {
    "workbench": ["Meja Kerja", "Workbench"],
    "cooking": ["Panci Masak", "Cooking Pot"],
    "campfire": ["Api Unggun", "Campfire"],
    "drying_rack": ["Rak Pengering", "Drying Rack"],
    "furnace": ["Tungku", "Furnace"],
    "purifier": ["Penyaring Air", "Water Purifier"],
}

const SKILL_NAMES := {
    "survival": ["Bertahan Hidup", "Survival"],
    "tracker": ["Pelacak", "Tracker"],
    "builder": ["Pembangun", "Builder"],
    "marksman": ["Penembak", "Marksman"],
}

const ACH_NAMES := {
    "first_ingot": ["Ingot Pertama", "First Ingot"],
    "first_craft": ["Karya Pertama", "First Craft"],
    "bounty_hunter": ["Pemburu Bounty", "Bounty Hunter"],
    "first_trade": ["Transaksi Pertama", "First Trade"],
    "boss_slayer": ["Pembunuh Bos", "Boss Slayer"],
    "first_kill": ["Bunuh Pertama", "First Kill"],
    "explorer": ["Penjelajah Penuh", "Full Explorer"],
    "wild_friend": ["Sahabat Liar", "Wild Friend"],
    "perfect_catch": ["Tangkapan Sempurna", "Perfect Catch"],
    "survived_3_days": ["Tiga Hari", "Three Days"],
    "first_storm": ["Penyintas Badai", "Storm Survivor"],
}

const TINT_NAMES := {
    0: ["Merah Karat", "Rust Red"],
    1: ["Teal Gletser", "Glacier Teal"],
    2: ["Emas Sinyal", "Signal Gold"],
    3: ["Violet", "Violet"],
}

const CODEX_NAMES := {
    "ingot": ["Ingot Besi", "Iron Ingot"],
    "blueprint": ["Blueprint Tungku", "Furnace Blueprint"],
    "boss_down": ["Meteor Horror dikalahkan", "Meteor Horror defeated"],
    "boss": ["Meteor Horror terbangun", "Meteor Horror awakened"],
    "fox_friend": ["Rubah pendamping dijinakkan", "Fox companion tamed"],
    "storm": ["Badai Salju", "Snowstorm"],
}

const CHAR_CLASSES := {
    0: ["Pengintai", "Scout"],
    1: ["Medis", "Medic"],
    2: ["Pembangun", "Builder"],
    3: ["Pelacak", "Tracker"],
}

func _class_name(idx: int) -> String:
    var pair: Array = CHAR_CLASSES.get(posmod(idx, 4), ["?", "?"])
    return str(pair[0] if set_language == "id" else pair[1])

func _codex_name(key: String, fallback := "") -> String:
    if CODEX_NAMES.has(key):
        var pair: Array = CODEX_NAMES[key]
        return str(pair[0] if set_language == "id" else pair[1])
    if key.begins_with("zone_"):
        var zid := key.substr(5)
        return _zone_name(zid) + (" ditemukan" if set_language == "id" else " discovered")
    return fallback if fallback != "" else key.capitalize()

func _station_name(key: String) -> String:
    if STATION_NAMES.has(key):
        var pair: Array = STATION_NAMES[key]
        return str(pair[0] if set_language == "id" else pair[1])
    return key.capitalize()

func _skill_name(key: String) -> String:
    var pair: Array = SKILL_NAMES.get(key, [key.capitalize(), key.capitalize()])
    return str(pair[0] if set_language == "id" else pair[1])

func _ach_name(aid: String, fallback := "") -> String:
    if ACH_NAMES.has(aid):
        var pair: Array = ACH_NAMES[aid]
        return str(pair[0] if set_language == "id" else pair[1])
    return fallback if fallback != "" else aid.capitalize()

func _tint_name(idx: int) -> String:
    var pair: Array = TINT_NAMES.get(posmod(idx, 4), ["?", "?"])
    return str(pair[0] if set_language == "id" else pair[1])

func _item_desc(key: String) -> String:
    if set_language == "id":
        return str(ITEM_DESCS_ID.get(key, "Barang bertahan hidup yang berguna."))
    return str(ITEM_DESCS.get(key, "A useful survival item."))

const ITEM_NAMES := {
    "wood": ["Kayu", "Wood"], "stone": ["Batu", "Stone"], "scrap": ["Scrap", "Scrap"],
    "cloth": ["Kain", "Cloth"], "raw_meat": ["Daging mentah", "Raw meat"],
    "cooked_meat": ["Daging masak", "Cooked meat"], "fat": ["Lemak", "Fat"],
    "pelt": ["Kulit bulu", "Pelt"], "arrows": ["Anak panah", "Arrows"],
    "ammo": ["Amunisi", "Ammo"], "bandage": ["Perban", "Bandage"],
    "dirty_water": ["Air kotor", "Dirty water"], "clean_water": ["Air bersih", "Clean water"],
    "ingot": ["Ingot besi", "Iron ingot"], "ore": ["Bijih besi", "Iron ore"],
    "fish": ["Ikan", "Fish"], "dried_meat": ["Daging kering", "Dried meat"],
    "herb": ["Herba", "Herb"], "recording": ["Rekaman", "Recording"],
    "wet_wood": ["Kayu basah", "Wet wood"], "axe": ["Kapak", "Axe"],
    "pickaxe": ["Beliung", "Pickaxe"], "bow": ["Busur", "Bow"], "rifle": ["Senapan", "Rifle"],
    "coat": ["Mantel", "Coat"], "flashlight": ["Senter", "Flashlight"],
    "meat": ["Daging", "Meat"], "bandage_item": ["Perban", "Bandage"],
}
var hunger := 100.0
var thirst := 85.0
var wetness := 0.0
var calories := 1600.0
var oxygen := 100.0
var bleed_timer := 0.0
var sick_timer := 0.0
var sprain_timer := 0.0
var last_food_kind := ""
var tool_durability := {"axe": 100.0, "pickaxe": 100.0, "bow": 100.0, "rifle": 100.0}
var tools_crafted := {}
var item_born := {}
var jump_y := 0.0
var jump_vy := 0.0
var grounded := true
var crouching := false
var dodge_timer := 0.0
var dodge_cd := 0.0
var dodge_vel := Vector3.ZERO
var block_press_time := -10.0
var block_key_prev := false
var hypothermia_tier := 0
var producers: Array = []
var craft_queue: Array = []
var blueprints := {}
var chest_storage := {}
var bounty := {"item": "wood", "need": 10, "progress": 0, "done_day": -1}
var codex := {}
var achievements_done := {}
var stats_gathered := 0
var stats_kills := 0
var stats_distance := 0.0
var flashlight_battery := 100.0
var merchant_prices := {}
var merchant_pos := Vector3.ZERO
var spike_traps: Array = []
var alarm_bells: Array = []
var barricades: Array = []
var respawn_point := Vector3(9999.0, 0.0, 9999.0)
var ghost_preview: MeshInstance3D
var preview_build_id := ""
var set_sensitivity := 1.0
var set_invert_y := false
var set_haptics := true
var set_auto_perf := true
var set_auto_update_check := true
var update_http: HTTPRequest
var update_checking := false
var update_checked_once := false
var update_available := false
var update_latest_tag := ""
var update_latest_version := ""
var update_download_url := ""
var update_release_name := ""
var update_release_notes := ""
var update_status_state := "not_checked"
var update_origin := "menu"
var set_high_contrast := false
var set_big_touch := false
var set_reduce_flashing := false
var hint_label: Label
var hint_stage := -1
var body_temp := 100.0
var stamina := 100.0
var xp := 0
var level := 1
var skill_points := 0
var skills: Dictionary = {"survival": 0, "tracker": 0, "builder": 0, "marksman": 0}
var equipment: Dictionary = {"axe": false, "pickaxe": false, "coat": false, "bow": false, "rifle": false, "flashlight": false}
var game_state := "loading"
var quest_index := 0
var recording_found := false
var radio_repaired := false
var tower_repaired := false
var storms_survived := 0
var time_hours := 8.0
var day := 1
var weather := "clear"
var storm_timer := 0.0
var next_storm_in := 95.0
var weather_intensity := 0.0
var wind_speed := 0.0
var wind_direction := 0.0
var humidity := 0.55
var weather_transition_duration := 12.0
var weather_transition_amount := 1.0
var day_length_seconds := DAY_LENGTH  # configurable shared-world 24h cycle duration
const WEATHER_TYPES := ["clear", "cloudy", "light_snow", "snow", "storm", "local_fog", "wind"]
const WEATHER_CONFIG := {
    "clear": {"intensity": 0.0, "wind": 0.15, "humidity": 0.45, "duration": 90.0, "particle": 0.0},
    "cloudy": {"intensity": 0.25, "wind": 0.35, "humidity": 0.55, "duration": 60.0, "particle": 0.0},
    "light_snow": {"intensity": 0.35, "wind": 0.35, "humidity": 0.70, "duration": 55.0, "particle": 0.35},
    "snow": {"intensity": 0.65, "wind": 0.55, "humidity": 0.78, "duration": 55.0, "particle": 0.65},
    "storm": {"intensity": 1.0, "wind": 1.0, "humidity": 0.90, "duration": 28.0, "particle": 1.0},
    "local_fog": {"intensity": 0.35, "wind": 0.12, "humidity": 0.92, "duration": 50.0, "particle": 0.08},
    "wind": {"intensity": 0.40, "wind": 0.95, "humidity": 0.50, "duration": 50.0, "particle": 0.25},
}
var elapsed := 0.0
var dog_mode := "follow"
var dog_target := Vector3.ZERO
var dog_cooldown := 0.0
var player_facing := Vector3(0.0, 0.0, -1.0)
var quality := "medium"
var last_hud_text := ""
var message_timer := 0.0
var last_notice_raw := ""
var panel_mode := "menu"

var ui_layer: CanvasLayer
var stats_label: Label
var status_label: Label
var objective_label: Label
var compass_label: Label
var message_label: Label
var hotbar_label: Label
var crosshair_label: Label
var hud_hidden := false
var panel: PanelContainer
var panel_title: Label
var panel_body: Label
var panel_buttons: VBoxContainer
var radial_panel: PanelContainer
var overlay: PanelContainer
var overlay_title: Label
var overlay_body: Label
var overlay_resume_button: Button
var overlay_restart_button: Button
var joystick_base: Panel
var joystick_knob: Panel
var minimap_panel: Panel
var minimap_markers: Dictionary = {}
var player_marker: ColorRect

func _build_post_layers() -> void:
    vignette_rect = TextureRect.new()
    vignette_rect.texture = _vignette_texture()
    vignette_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
    vignette_rect.stretch_mode = TextureRect.STRETCH_SCALE
    vignette_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    vignette_rect.modulate = Color(1.0, 1.0, 1.0, 0.0)
    ui_layer.add_child(vignette_rect)
    var photo_layer := CanvasLayer.new()
    photo_layer.layer = 5
    add_child(photo_layer)
    photo_blur_rect = TextureRect.new()
    photo_blur_rect.texture = _photo_blur_texture()
    photo_blur_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
    photo_blur_rect.stretch_mode = TextureRect.STRETCH_SCALE
    photo_blur_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    photo_blur_rect.visible = false
    photo_layer.add_child(photo_blur_rect)
    photo_dof_rect = ColorRect.new()
    photo_dof_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
    photo_dof_rect.color = Color(1.0, 1.0, 1.0, 1.0)
    photo_dof_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var dof_shader := Shader.new()
    dof_shader.code = """
shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
void fragment() {
    vec2 uv = SCREEN_UV;
    vec2 centered = uv - vec2(0.5, 0.5);
    float dist = length(centered * vec2(1.25, 1.7));
    float radius = clamp((dist - 0.16) * 0.045, 0.0, 0.014);
    vec3 col = texture(screen, uv).rgb;
    col += texture(screen, uv + vec2(radius, 0.0)).rgb;
    col += texture(screen, uv - vec2(radius, 0.0)).rgb;
    col += texture(screen, uv + vec2(0.0, radius)).rgb;
    col += texture(screen, uv - vec2(0.0, radius)).rgb;
    col += texture(screen, uv + vec2(radius * 0.7071, radius * 0.7071)).rgb;
    col += texture(screen, uv - vec2(radius * 0.7071, radius * 0.7071)).rgb;
    col += texture(screen, uv + vec2(radius * 0.7071, -radius * 0.7071)).rgb;
    col += texture(screen, uv - vec2(radius * 0.7071, -radius * 0.7071)).rgb;
    COLOR = vec4(col / 9.0, 1.0);
}
"""
    var dof_mat := ShaderMaterial.new()
    dof_mat.shader = dof_shader
    photo_dof_rect.material = dof_mat
    photo_dof_rect.visible = false
    photo_layer.add_child(photo_dof_rect)


func _build_world_steps() -> void:
    var steps: Array = [
        [_tr("load_terrain"), func() -> void: _build_terrain(), 500],
        [_tr("load_scenery"), func() -> void: _build_scenery(), 55],
        [_tr("load_zones"), func() -> void: _build_zones(), 20],
        [_tr("load_world_events"), func() -> void: _build_world_events(), 2],
        [_tr("load_resources"), func() -> void: _build_resources(), 10],
        [_tr("load_characters"), func() -> void: _build_enemies(), 85],
        [_tr("load_characters"), func() -> void: _build_wildlife(), 20],
        [_tr("load_characters"), func() -> void: _create_player(), 340],
        [_tr("load_characters"), func() -> void: _create_dog(), 340],
        [_tr("load_ui"), func() -> void: _create_snowfall(), 1],
        [_tr("load_ui"), func() -> void: _create_ui_core(), 30],
        [_tr("load_ui"), func() -> void: _create_hud_redesign(), 15],
        [_tr("load_ui"), func() -> void: _create_flow_ui(), 5],
        [_tr("load_ui"), func() -> void: _create_worldmap_ui(), 10],
        [_tr("load_ui"), func() -> void: _apply_safe_area(), 1],
        [_tr("load_ui"), func() -> void: _build_post_layers(), 20],
        [_tr("load_audio"), func() -> void: _create_audio_player(), 1],
        [_tr("load_audio"), func() -> void: _create_music(), 135],
        [_tr("load_audio"), func() -> void: _mp_setup_signals(), 1],
        [_tr("load_shadows"), func() -> void: _optimize_shadows(), 5],
        [_tr("load_menus"), func() -> void: _finish_loading_state(), 45],
    ]
    var total_weight := 0
    for step_v in steps:
        total_weight += int((step_v as Array)[2])
    var done_weight := 0
    for i in range(steps.size()):
        if loading_abort:
            if loading_phase_label != null:
                loading_phase_label.text = _tr("load_aborted")
            return
        var step: Array = steps[i]
        loading_phase_label.text = str(step[0])
        loading_bar.value = minf(99.0, float(done_weight) / float(total_weight) * 100.0)
        var step_start := Time.get_ticks_msec()
        (step[1] as Callable).call()
        var step_ms := Time.get_ticks_msec() - step_start
        print("LOAD_STEP ", step[0], " ", step_ms, "ms")
        done_weight += int(step[2])
        loading_bar.value = minf(100.0, float(done_weight) / float(total_weight) * 100.0)
        var frame_start := Time.get_ticks_msec()
        await get_tree().process_frame
        var frame_ms := Time.get_ticks_msec() - frame_start
        if frame_ms > 120:
            print("LOAD_FRAME ", i, " ", frame_ms, "ms")
    print("LOAD_TOTAL ", Time.get_ticks_msec(), "ms weights=", total_weight)
    if loading_phase_label != null:
        loading_phase_label.text = _tr("load_ready")

func _finish_loading_state() -> void:
    _load_settings()
    _setup_audio_buses()
    _apply_audio_volumes()
    _reset_run()
    _apply_language_live()

func _preload_language() -> void:
    var cfg := ConfigFile.new()
    if cfg.load("user://settings.cfg") == OK:
        var lang := str(cfg.get_value("settings", "language", set_language))
        if lang in ["id", "en"]:
            set_language = lang

func _load_optional_rust_extension() -> void:
    if OS.has_feature("android") or ClassDB.class_exists("FrostboundRustTerrain"):
        return
    var ext_path := "res://extensions/frostbound_rust/frostbound_rust.gdextension.desktop"
    if not FileAccess.file_exists(ext_path):
        return
    # Copy verified desktop-only config to user:// with Godot's discoverable suffix.
    var source_file := FileAccess.open(ext_path, FileAccess.READ)
    if source_file == null:
        return
    var config_bytes := source_file.get_buffer(source_file.get_length())
    source_file.close()
    var runtime_ext_path := "user://frostbound_rust.gdextension"
    var runtime_file := FileAccess.open(runtime_ext_path, FileAccess.WRITE)
    if runtime_file == null:
        return
    runtime_file.store_buffer(config_bytes)
    runtime_file.close()
    var status = GDExtensionManager.load_extension(runtime_ext_path)
    print("RUST_GDEXTENSION load_status=", status, "available=", ClassDB.class_exists("FrostboundRustTerrain"))

func _ready() -> void:
    _load_optional_rust_extension()
    Engine.max_fps = 60
    Engine.physics_ticks_per_second = 30
    rng.seed = world_seed
    _preload_language()
    print("LOAD_ENGINE_READY ", Time.get_ticks_msec(), "ms")
    _init_inventory()
    _init_zones()
    _create_environment()
    world = Node3D.new()
    world.name = "FrostboundWorld"
    add_child(world)
    _set_quality("low" if OS.has_feature("android") else "medium")
    _show_loading_overlay()
    await _build_world_steps()
    _hide_loading_overlay()
    Engine.max_fps = 30
    print("LOAD_MENU_READY ", Time.get_ticks_msec(), "ms")
    game_state = "menu"
    flow_state = "menu"
    var cli_args := OS.get_cmdline_user_args()
    if cli_args.has("--mp-host"):
        _mp_host()
        _enter_gameplay()
    elif cli_args.has("--mp-join"):
        _mp_join("127.0.0.1")
        _enter_gameplay()
    else:
        _enter_main_menu()
    _update_hud(true)
    if flow_state == "menu":
        call_deferred("_auto_check_for_updates")

func _init_inventory() -> void:
    for key in ["wood", "stone", "scrap", "cloth", "raw_meat", "cooked_meat", "fat", "pelt", "arrows", "ammo", "recording", "dirty_water", "clean_water", "ingot", "ore", "fish", "dried_meat", "herb", "wet_wood"]:
        inventory[key] = 0

func _init_zones() -> void:
    zones.clear()
    for def_v in ZONE_DEFS:
        var def: Dictionary = def_v
        zones.append({
            "id": str(def["id"]),
            "name": str(def["name"]),
            "pos": def["pos"],
            "base_y": float(def["base_y"]),
            "discovered": str(def["id"]) == "glade",
        })

func _create_environment() -> void:
    environment = Environment.new()
    sky_material = ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.30, 0.48, 0.78)
    sky_material.sky_horizon_color = Color(0.80, 0.88, 0.97)
    sky_material.sky_curve = 0.26
    sky_material.sky_energy_multiplier = 1.15
    sky_material.ground_bottom_color = Color(0.55, 0.66, 0.80)
    sky_material.ground_horizon_color = Color(0.84, 0.91, 0.98)
    sky_material.ground_curve = 0.08
    sky_material.ground_energy_multiplier = 0.9
    sky_material.sun_angle_max = 28.0
    sky_material.sun_curve = 0.15
    var sky := Sky.new()
    sky.sky_material = sky_material
    environment.sky = sky
    environment.background_mode = Environment.BG_SKY
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.82, 0.90, 1.0)
    environment.ambient_light_energy = 0.82
    environment.tonemap_mode = Environment.TONE_MAPPER_ACES
    environment.adjustment_enabled = true
    environment.adjustment_brightness = 0.80
    environment.adjustment_contrast = 1.08
    environment.adjustment_saturation = 1.03
    environment.glow_enabled = true
    environment.glow_intensity = 0.35
    environment.glow_strength = 0.8
    environment.glow_bloom = 0.08
    environment.fog_enabled = true
    environment.fog_mode = Environment.FOG_MODE_DEPTH
    environment.fog_light_color = Color(0.78, 0.85, 0.96)
    environment.fog_density = 0.0028
    environment.fog_depth_begin = 28.0
    environment.fog_depth_end = 170.0
    environment.fog_depth_curve = 1.0
    environment.fog_sky_affect = 0.85
    environment.fog_aerial_perspective = 0.35
    var we := WorldEnvironment.new()
    we.environment = environment
    add_child(we)

    sun = DirectionalLight3D.new()
    sun.name = "Sun"
    sun.light_color = Color(1.0, 0.95, 0.86)
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 55.0
    add_child(sun)
    moon_light = DirectionalLight3D.new()
    moon_light.name = "Moonlight"
    moon_light.light_color = Color(0.55, 0.70, 1.0)
    moon_light.light_energy = 0.0
    moon_light.shadow_enabled = false
    moon_light.rotation = Vector3(-0.9, 2.2, 0.0)
    add_child(moon_light)
    lightning_light = OmniLight3D.new()
    lightning_light.name = "Lightning"
    lightning_light.light_color = Color(0.75, 0.82, 1.0)
    lightning_light.light_energy = 0.0
    lightning_light.omni_range = 90.0
    lightning_light.position = Vector3(0.0, 26.0, -15.0)
    add_child(lightning_light)

    camera = Camera3D.new()
    camera.name = "Camera3D"
    camera.fov = 62.0
    camera.near = 0.08
    camera.far = 320.0
    camera.current = true
    add_child(camera)

func _create_snowfall() -> void:
    snow_particles = GPUParticles3D.new()
    snow_particles.name = "Snowfall"
    snow_particles.amount = 90
    snow_particles.lifetime = 7.0
    snow_particles.preprocess = 7.0
    snow_particles.local_coords = false
    snow_particles.visibility_aabb = AABB(Vector3(-14.0, -4.0, -14.0), Vector3(28.0, 10.0, 28.0))
    var process := ParticleProcessMaterial.new()
    process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
    process.emission_sphere_radius = 8.0
    process.direction = Vector3(0.25, -1.0, 0.18)
    process.spread = 10.0
    process.gravity = Vector3(0.15, -0.55, 0.08)
    process.initial_velocity_min = 0.5
    process.initial_velocity_max = 1.3
    process.scale_min = 0.5
    process.scale_max = 0.9
    snow_particles.process_material = process
    snow_process = process
    var flake := SphereMesh.new()
    flake.radius = 0.016
    flake.height = 0.032
    flake.radial_segments = 6
    flake.rings = 3
    var flake_mat := StandardMaterial3D.new()
    flake_mat.albedo_color = Color(1.0, 1.0, 1.0, 0.85)
    flake_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    flake_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    flake.material = flake_mat
    snow_particles.draw_pass_1 = flake
    world.add_child(snow_particles)

func _create_audio_player() -> void:
    _setup_audio_buses()
    audio_player = AudioStreamPlayer.new()
    audio_player.bus = "SFX"
    audio_player.name = "SfxPlayer"
    audio_player.volume_db = -14.0
    add_child(audio_player)

func _music_pad_stream() -> AudioStreamWAV:
    var sample_rate := 22050
    var seconds := 8.0
    var frames := int(sample_rate * seconds)
    var data := PackedByteArray()
    data.resize(frames)
    var roots := [110.0, 87.31, 98.0, 130.81]
    for i in range(frames):
        var t := float(i) / float(sample_rate)
        var seg := int(t / 2.0) % 4
        var local_t := fmod(t, 2.0)
        var env := pow(sin(PI * local_t / 2.0), 0.7)
        var root_f: float = roots[seg]
        var sample := (sin(TAU * root_f * t) * 0.55 + sin(TAU * root_f * 1.5 * t) * 0.28 + sin(TAU * root_f * 2.0 * t) * 0.17) * env * 0.34
        data[i] = int(clampf(128.0 + sample * 110.0, 1.0, 254.0))
    var stream := AudioStreamWAV.new()
    stream.format = AudioStreamWAV.FORMAT_8_BITS
    stream.mix_rate = sample_rate
    stream.stereo = false
    stream.data = data
    stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
    stream.loop_begin = 0
    stream.loop_end = frames
    return stream

func _music_combat_stream() -> AudioStreamWAV:
    var sample_rate := 22050
    var seconds := 4.0
    var frames := int(sample_rate * seconds)
    var data := PackedByteArray()
    data.resize(frames)
    var notes := [220.0, 261.63, 329.63, 440.0, 349.23, 440.0, 523.25, 659.25, 196.0, 246.94, 293.66, 392.0, 164.81, 196.0, 261.63, 329.63]
    for i in range(frames):
        var t := float(i) / float(sample_rate)
        var step := int(t / 0.25) % 16
        var local_t := fmod(t, 0.25)
        var f: float = notes[step]
        var env := exp(-local_t * 9.0)
        var sample := (sin(TAU * f * t) + sin(TAU * f * 2.0 * t) * 0.3) * env * 0.36
        data[i] = int(clampf(128.0 + sample * 110.0, 1.0, 254.0))
    var stream := AudioStreamWAV.new()
    stream.format = AudioStreamWAV.FORMAT_8_BITS
    stream.mix_rate = sample_rate
    stream.stereo = false
    stream.data = data
    stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
    stream.loop_begin = 0
    stream.loop_end = frames
    return stream

func _create_music() -> void:
    _setup_audio_buses()
    music_pad = AudioStreamPlayer.new()
    music_pad.bus = "Music"
    music_pad.name = "MusicPad"
    music_pad.stream = _music_pad_stream()
    music_pad.volume_db = -23.0
    add_child(music_pad)
    music_combat = AudioStreamPlayer.new()
    music_combat.bus = "Music"
    music_combat.name = "MusicCombat"
    music_combat.stream = _music_combat_stream()
    music_combat.volume_db = -34.0
    add_child(music_combat)
    music_pad.play()
    music_combat.play()

func _update_music(delta: float) -> void:
    if music_pad == null or music_combat == null or player == null:
        return
    var threat := 0.0
    var foe: Dictionary = _nearest_enemy(14.0, false) if set_dynamic_music else {}
    if not foe.is_empty():
        var d := player.position.distance_to(foe["pos"])
        threat = clampf(1.0 - (d - 4.0) / 10.0, 0.15, 1.0)
    music_threat = lerpf(music_threat, threat, minf(1.0, delta * 2.5))
    var theme_boost := 0.0
    if weather == "storm":
        theme_boost = 2.0
    if music_threat < 0.3 and _near_heat_source():
        theme_boost = maxf(theme_boost, 1.5)
    var daylight_m := clampf(sin((time_hours - 6.0) / 12.0 * PI), 0.0, 1.0)
    music_pad.volume_db = lerpf(-23.0, -14.0, music_threat) + set_music_vol_db + theme_boost
    music_pad.pitch_scale = lerpf(0.97, 1.0, daylight_m)
    music_combat.volume_db = lerpf(-34.0, -11.0, music_threat) + set_music_vol_db
    music_combat.pitch_scale = lerpf(0.97, 1.10, music_threat)

func _apply_area_audio(samples: PackedFloat32Array, freq: float) -> PackedFloat32Array:
    if player == null:
        return samples
    var zone := _zone_at_player()
    var out := samples.duplicate()
    if zone == "bone_cave":
        var tap1 := 1890
        var tap2 := 4200
        for i in range(out.size()):
            var v := samples[i]
            if i >= tap1:
                v += samples[i - tap1] * 0.42
            if i >= tap2:
                v += samples[i - tap2] * 0.22
            out[i] = clampf(v, -1.0, 1.0)
    elif zone == "meteor":
        for i in range(out.size()):
            var t := float(i) / 22050.0
            var env := 1.0 - float(i) / float(maxi(1, out.size()))
            out[i] = clampf(samples[i] + sin(TAU * freq * 2.76 * t) * env * 0.16, -1.0, 1.0)
    return out

func material_for(color: Color, roughness := 0.92, metallic := 0.0, emission := 0.0) -> StandardMaterial3D:
    var key := "%s|%s|%s|%s" % [color, roughness, metallic, emission]
    if materials.has(key):
        return materials[key] as StandardMaterial3D
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = roughness
    mat.metallic = metallic
    if emission > 0.0:
        mat.emission_enabled = true
        mat.emission = color
        mat.emission_energy_multiplier = emission
    materials[key] = mat
    return mat

func load_model_scene(key: String) -> PackedScene:
    if model_cache.has(key):
        return model_cache[key] as PackedScene
    var path: String = str(MODEL_PATHS.get(key, ""))
    var scene: PackedScene = null
    if path != "" and ResourceLoader.exists(path):
        scene = load(path) as PackedScene
    model_cache[key] = scene
    return scene

func add_model(parent: Node, key: String, position: Vector3, scale_value: float, rotation_y := 0.0) -> Node3D:
    var scene := load_model_scene(key)
    var node: Node3D = null
    if scene != null:
        node = scene.instantiate() as Node3D
    if node == null:
        node = _fallback_model(key)
    node.position = position
    node.scale = Vector3.ONE * scale_value
    node.rotation.y = rotation_y
    parent.add_child(node)
    return node

func _fallback_model(key: String) -> Node3D:
    var root := Node3D.new()
    root.name = "Fallback_" + key
    if key.begins_with("tree"):
        add_cylinder(root, 0.08, 0.12, 0.8, Vector3(0.0, 0.4, 0.0), COL_WOOD)
        add_cone(root, 0.55, 1.5, Vector3(0.0, 1.2, 0.0), Color(0.25, 0.48, 0.38))
        add_cone(root, 0.42, 1.1, Vector3(0.0, 1.9, 0.0), COL_SNOW)
    elif key.begins_with("rock") or key == "cliff_block":
        add_sphere(root, 0.5, Vector3(0.0, 0.25, 0.0), COL_STONE, Vector3(1.0, 0.6, 1.0))
    elif key == "campfire_logs":
        add_cylinder(root, 0.05, 0.05, 0.7, Vector3.ZERO, COL_WOOD, Vector3(0.0, 0.0, PI * 0.5))
    else:
        add_box(root, Vector3(1.0, 1.0, 1.0), Vector3(0.0, 0.5, 0.0), COL_WOOD)
    return root

func add_box(parent: Node, size: Vector3, position: Vector3, color: Color, rotation := Vector3.ZERO) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh.material = material_for(color)
    var node := MeshInstance3D.new()
    node.mesh = mesh
    node.position = position
    node.rotation = rotation
    parent.add_child(node)
    return node

func add_sphere(parent: Node, radius: float, position: Vector3, color: Color, scale_value := Vector3.ONE) -> MeshInstance3D:
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    mesh.radial_segments = 24
    mesh.rings = 14
    mesh.material = material_for(color)
    var node := MeshInstance3D.new()
    node.mesh = mesh
    node.position = position
    node.scale = scale_value
    parent.add_child(node)
    return node

func add_cylinder(parent: Node, top_radius: float, bottom_radius: float, height: float, position: Vector3, color: Color, rotation := Vector3.ZERO) -> MeshInstance3D:
    var mesh := CylinderMesh.new()
    mesh.top_radius = top_radius
    mesh.bottom_radius = bottom_radius
    mesh.height = height
    mesh.radial_segments = 20
    mesh.material = material_for(color)
    var node := MeshInstance3D.new()
    node.mesh = mesh
    node.position = position
    node.rotation = rotation
    parent.add_child(node)
    return node

func add_cone(parent: Node, radius: float, height: float, position: Vector3, color: Color) -> MeshInstance3D:
    return add_cylinder(parent, 0.02, radius, height, position, color)

func add_capsule(parent: Node, radius: float, height: float, position: Vector3, color: Color, rotation := Vector3.ZERO) -> MeshInstance3D:
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    mesh.radial_segments = 20
    mesh.rings = 10
    mesh.material = material_for(color)
    var node := MeshInstance3D.new()
    node.mesh = mesh
    node.position = position
    node.rotation = rotation
    parent.add_child(node)
    return node

func ground_y(x: float, z: float) -> float:
    var h := sin(x * 0.11) * cos(z * 0.09) * 0.85 + sin((x + z) * 0.045) * 0.65
    h += _hash01(x * 0.37, z * 0.41) * 0.22
    var edge: float = smoothstep(42.0, 58.0, maxf(absf(x), absf(z)))
    h += edge * 5.0
    for zone_v in zones:
        var zone: Dictionary = zone_v
        var center: Vector3 = zone["pos"]
        var base_y := float(zone["base_y"])
        var d := Vector2(x - center.x, z - center.z).length()
        var mix_value: float = smoothstep(4.0, 12.0, d)
        h = lerpf(base_y, h, mix_value)
    return h

func _hash01(x: float, z: float) -> float:
    var v := sin(x * 12.9898 + z * 78.233) * 43758.5453
    return v - floor(v)

func _distance_to_segment(p: Vector2, a: Vector2, b: Vector2) -> float:
    var ab := b - a
    var t := clampf((p - a).dot(ab) / maxf(0.001, ab.length_squared()), 0.0, 1.0)
    return p.distance_to(a + ab * t)

func _snow_texture() -> ImageTexture:
    var img := Image.create(512, 512, false, Image.FORMAT_RGB8)
    var local_rng := RandomNumberGenerator.new()
    local_rng.seed = 9917
    for y in range(512):
        for x in range(512):
            var patch := 0.5 + 0.5 * sin(float(x) * 0.11) * cos(float(y) * 0.09)
            var n := local_rng.randf()
            var c := Color(0.94, 0.96, 1.0).lerp(Color(0.60, 0.71, 0.90), patch * 0.85)
            if n > 0.95:
                c = Color(1.0, 1.0, 1.0)
            elif n < 0.05:
                c = Color(0.50, 0.62, 0.84)
            elif n < 0.16:
                c = Color(0.68, 0.78, 0.90)
            img.set_pixel(x, y, c)
    return ImageTexture.create_from_image(img)

func _moon_texture() -> ImageTexture:
    var img := Image.create(256, 128, false, Image.FORMAT_RGB8)
    var local_rng := RandomNumberGenerator.new()
    local_rng.seed = 4242
    for y in range(128):
        for x in range(256):
            var patch := 0.5 + 0.5 * sin(float(x) * 0.16 + float(y) * 0.07) * cos(float(y) * 0.13)
            var c := Color(0.90, 0.90, 0.94).lerp(Color(0.62, 0.70, 0.86), patch * 0.55)
            var warm := clampf((float(y) - 55.0) / 73.0, 0.0, 1.0)
            c = c.lerp(Color(0.96, 0.76, 0.56), warm * 0.60)
            img.set_pixel(x, y, c)
    for gy in range(128):
        for gx in range(256):
            var gd := Vector2((float(gx) - 70.0) / 62.0, (float(gy) - 88.0) / 40.0).length()
            if gd < 1.0:
                var cur_px := img.get_pixel(gx, gy)
                img.set_pixel(gx, gy, cur_px.lerp(Color(0.96, 0.48, 0.10), (1.0 - gd) * 0.55))
    for crack_index in range(20):
        var cx := local_rng.randi_range(18, 238)
        var cy := local_rng.randi_range(14, 114)
        var angle := local_rng.randf_range(0.0, TAU)
        for step in range(24):
            var px := int(cx + cos(angle) * float(step) * 1.7)
            var py := int(cy + sin(angle) * float(step) * 1.1)
            angle += local_rng.randf_range(-0.22, 0.22)
            for ox in range(-2, 3):
                for oy in range(-2, 3):
                    var qx := clampi(px + ox, 0, 255)
                    var qy := clampi(py + oy, 0, 127)
                    img.set_pixel(qx, qy, Color(0.88, 0.38, 0.02))
    return ImageTexture.create_from_image(img)

func _camo_texture() -> ImageTexture:
    var img := Image.create(512, 512, false, Image.FORMAT_RGB8)
    var local_rng := RandomNumberGenerator.new()
    local_rng.seed = 7311
    for y in range(512):
        for x in range(512):
            var fx := float(x) / 512.0
            var fy := float(y) / 512.0
            var v := sin(TAU * fx * 1.0 + sin(TAU * fy * 3.0) * 1.2) + cos(TAU * fy * 5.0 + sin(TAU * fx * 2.0) * 1.2) + 0.5 * sin(TAU * (fx * 0.5 + fy) * 3.0)
            var n := local_rng.randf_range(-0.07, 0.07)
            var c := Color(0.82, 0.85, 0.88)
            if v > 0.55:
                c = Color(0.28, 0.34, 0.44)
            elif v > 0.05:
                c = Color(0.50, 0.57, 0.66)
            elif v < -1.20:
                c = Color(0.93, 0.95, 0.98)
            if x % 128 < 2 or y % 128 < 2:
                c = c.lerp(Color(0.30, 0.36, 0.44), 0.45)
            img.set_pixel(x, y, Color(clampf(c.r + n, 0.0, 1.0), clampf(c.g + n, 0.0, 1.0), clampf(c.b + n, 0.0, 1.0)))
    return ImageTexture.create_from_image(img)

func _facade_texture() -> ImageTexture:
    var img := Image.create(128, 256, false, Image.FORMAT_RGB8)
    var local_rng := RandomNumberGenerator.new()
    local_rng.seed = 5150
    for y in range(256):
        for x in range(128):
            var grad := float(y) / 256.0
            var c := Color(0.34, 0.42, 0.55).lerp(Color(0.24, 0.32, 0.46), grad)
            var n := local_rng.randf_range(-0.05, 0.05)
            c = Color(clampf(c.r + n, 0.0, 1.0), clampf(c.g + n, 0.0, 1.0), clampf(c.b + n, 0.0, 1.0))
            if y < 16 and local_rng.randf() > 0.35:
                c = Color(0.82, 0.87, 0.94)
            img.set_pixel(x, y, c)
    for row in range(11):
        for col in range(6):
            var wx := col * 21 + 5
            var wy := row * 23 + 6
            var roll := local_rng.randf()
            var wc := Color(0.24, 0.32, 0.44)
            if roll < 0.28:
                wc = Color(0.38, 0.46, 0.58)
            elif roll < 0.26:
                wc = Color(0.16, 0.22, 0.34)
            for py in range(wy, mini(wy + 12, 255)):
                for px in range(wx, mini(wx + 11, 127)):
                    img.set_pixel(px, py, wc)
    for streak in range(7):
        var sx := local_rng.randi_range(4, 120)
        var sw := local_rng.randi_range(3, 9)
        for py in range(30, 240):
            var fade := 1.0 - float(py) / 260.0
            for px in range(sx, mini(sx + sw, 127)):
                var cur := img.get_pixel(px, py)
                img.set_pixel(px, py, cur.lerp(Color(0.06, 0.08, 0.13), fade * 0.85))
    return ImageTexture.create_from_image(img)

func _dog_fur_texture() -> ImageTexture:
    var img := Image.create(256, 256, false, Image.FORMAT_RGB8)
    var local_rng := RandomNumberGenerator.new()
    local_rng.seed = 8842
    for y in range(256):
        for x in range(256):
            var fx := float(x) / 256.0
            var fy := float(y) / 256.0
            var v := sin(TAU * fx * 3.0 + sin(TAU * fy * 2.0) * 1.2) + cos(TAU * fy * 2.0 + sin(TAU * fx * 2.0) * 1.2)
            var n := local_rng.randf_range(-0.06, 0.06)
            var c := Color(0.44, 0.34, 0.23)
            if v > 0.85:
                c = Color(0.28, 0.21, 0.14)
            elif v < -1.05:
                c = Color(0.58, 0.47, 0.35)
            img.set_pixel(x, y, Color(clampf(c.r + n, 0.0, 1.0), clampf(c.g + n, 0.0, 1.0), clampf(c.b + n, 0.0, 1.0)))
    return ImageTexture.create_from_image(img)

func _pack_texture() -> ImageTexture:
    var img := Image.create(512, 512, false, Image.FORMAT_RGB8)
    var local_rng := RandomNumberGenerator.new()
    local_rng.seed = 3317
    for y in range(512):
        for x in range(512):
            var n := local_rng.randf_range(-0.05, 0.05)
            var c := Color(0.21, 0.24, 0.25)
            if (y >= 116 and y <= 156) or (y >= 300 and y <= 340):
                c = Color(0.50, 0.53, 0.55)
            if (x >= 136 and x <= 168) or (x >= 344 and x <= 376):
                c = Color(0.15, 0.17, 0.18)
            if x >= 160 and x <= 352 and y >= 224 and y <= 428:
                c = Color(0.29, 0.32, 0.33)
            if x >= 160 and x <= 352 and y >= 224 and y <= 256:
                c = Color(0.40, 0.43, 0.44)
            if (y >= 116 and y <= 156) or (y >= 300 and y <= 340):
                if x % 16 < 3:
                    c = c.lerp(Color(0.18, 0.20, 0.21), 0.6)
            img.set_pixel(x, y, Color(clampf(c.r + n, 0.0, 1.0), clampf(c.g + n, 0.0, 1.0), clampf(c.b + n, 0.0, 1.0)))
    for bx in [152, 360]:
        for by in [136, 320]:
            for py in range(by, by + 28):
                for px in range(bx, bx + 28):
                    img.set_pixel(px, py, Color(0.62, 0.65, 0.67))
            for py in range(by + 9, by + 19):
                for px in range(bx + 9, bx + 19):
                    img.set_pixel(px, py, Color(0.20, 0.22, 0.23))
    return ImageTexture.create_from_image(img)

func _pine_texture() -> ImageTexture:
    var img := Image.create(128, 128, false, Image.FORMAT_RGB8)
    var local_rng := RandomNumberGenerator.new()
    local_rng.seed = 6640
    for y in range(128):
        for x in range(128):
            var col_shade := 0.80 + 0.40 * _hash01(float(x) * 1.7, 3.3)
            var row_shade := 0.92 + 0.16 * sin(float(y) * 0.35)
            var c := Color(0.20 * col_shade * row_shade, 0.30 * col_shade * row_shade, 0.32 * col_shade * row_shade)
            if local_rng.randf() > 0.88:
                c = c.lerp(Color(0.85, 0.90, 0.96), 0.55)
            img.set_pixel(x, y, c)
    return ImageTexture.create_from_image(img)

func _pine_material() -> StandardMaterial3D:
    if _pine_mat == null:
        var tex := _pine_texture()
        _pine_mat = StandardMaterial3D.new()
        _pine_mat.albedo_texture = tex
        _pine_mat.albedo_color = Color(1.0, 1.0, 1.0)
        _pine_mat.roughness = 0.95
        _pine_mat2 = StandardMaterial3D.new()
        _pine_mat2.albedo_texture = tex
        _pine_mat2.albedo_color = Color(1.0, 1.0, 1.0)
        _pine_mat2.roughness = 0.95
        _pine_mat3 = StandardMaterial3D.new()
        _pine_mat3.albedo_texture = tex
        _pine_mat3.albedo_color = Color(1.02, 0.98, 0.90)
        _pine_mat3.roughness = 0.95
    return _pine_mat

func _dog_body_texture() -> ImageTexture:
    var img := Image.create(512, 512, false, Image.FORMAT_RGB8)
    var local_rng := RandomNumberGenerator.new()
    local_rng.seed = 90210
    for y in range(512):
        for x in range(512):
            var u := float(x) / 512.0
            var v := float(y) / 512.0
            var fx := float(x) / 512.0
            var fy := float(y) / 512.0
            var blotch := sin(TAU * fx * 3.0 + sin(TAU * fy * 2.0) * 1.2) + cos(TAU * fy * 2.0 + sin(TAU * fx * 2.0) * 1.2)
            var n := local_rng.randf_range(-0.06, 0.06)
            var c := Color(0.44, 0.34, 0.23)
            if blotch > 0.85:
                c = Color(0.28, 0.21, 0.14)
            elif blotch < -1.05:
                c = Color(0.58, 0.47, 0.35)
            var edge_noise := sin(TAU * u * 9.0) * 0.03 + sin(TAU * v * 7.0) * 0.03
            if u > 0.60 + edge_noise and u < 0.90 - edge_noise and v > 0.26 and v < 0.74:
                c = Color(0.10, 0.09, 0.08)
            elif u > 0.10 and u < 0.40 and v > 0.30 and v < 0.70:
                c = Color(0.60, 0.49, 0.37)
            img.set_pixel(x, y, Color(clampf(c.r + n, 0.0, 1.0), clampf(c.g + n, 0.0, 1.0), clampf(c.b + n, 0.0, 1.0)))
    return ImageTexture.create_from_image(img)

func _vignette_texture() -> ImageTexture:
    var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
    for y in range(256):
        for x in range(256):
            var d := Vector2(float(x) - 127.5, float(y) - 127.5).length() / 127.5
            var a := clampf((d - 0.42) / 0.58, 0.0, 1.0)
            img.set_pixel(x, y, Color(0.35, 0.02, 0.02, a))
    return ImageTexture.create_from_image(img)

func _spawn_footprint(pos: Vector3, facing: Vector3, sc: float, side: float = 0.0) -> void:
    if fp_shared_mesh == null:
        fp_shared_mesh = SphereMesh.new()
        fp_shared_mesh.radius = 1.0
        fp_shared_mesh.height = 2.0
        fp_shared_mesh.radial_segments = 10
        fp_shared_mesh.rings = 6
        fp_shared_mat = material_for(Color(0.55, 0.65, 0.82), 0.9)
        fp_shared_mesh.material = fp_shared_mat
    var fp := MeshInstance3D.new()
    fp.mesh = fp_shared_mesh
    fp.scale = Vector3(0.16 * sc, 0.0352 * sc, 0.24 * sc)
    fp.position = Vector3(pos.x, ground_y(pos.x, pos.z) + 0.03, pos.z) + Vector3(-facing.z, 0.0, facing.x) * (0.12 * sc + side * 0.10)
    fp.rotation.y = atan2(facing.x, facing.z)
    world.add_child(fp)
    dyn_footprints.append({"node": fp, "born": elapsed})
    while dyn_footprints.size() > 70:
        var old_fp: Dictionary = dyn_footprints.pop_front()
        var old_node: Node = old_fp["node"]
        if is_instance_valid(old_node):
            old_node.queue_free()

func _photo_blur_texture() -> ImageTexture:
    var size := 256
    var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
    for y in range(size):
        for x in range(size):
            var d := Vector2(float(x) - 127.5, float(y) - 127.5).length() / 127.5
            var a := clampf((d - 0.42) / 0.58, 0.0, 1.0) * 0.55
            img.set_pixel(x, y, Color(0.82, 0.90, 1.0, a))
    return ImageTexture.create_from_image(img)

func _toggle_photo_mode() -> void:
    photo_mode = not photo_mode
    hud_hidden = photo_mode
    if ui_layer != null:
        ui_layer.visible = not photo_mode
    if photo_blur_rect != null:
        photo_blur_rect.visible = photo_mode
    if photo_dof_rect != null:
        photo_dof_rect.visible = photo_mode
    Engine.time_scale = 0.25 if photo_mode else 1.0
    notify("Photo mode on - P to exit" if photo_mode else "Photo mode off")

func _unstuck_player() -> void:
    var base_ang := atan2(player_facing.x, player_facing.z)
    for k in range(8):
        var ang := base_ang + float(k) * PI * 0.25
        var cand := player.position + Vector3(sin(ang), 0.0, cos(ang)) * 2.2
        var blocked := false
        for ob_v in obstacles:
            var ob: Dictionary = ob_v
            var ob_pos: Vector3 = ob["pos"]
            if Vector2(cand.x - ob_pos.x, cand.z - ob_pos.z).length() < float(ob["radius"]) + 0.6:
                blocked = true
                break
        if blocked:
            continue
        player.position = Vector3(cand.x, ground_y(cand.x, cand.z), cand.z)
        player_vel = Vector3.ZERO
        notify("Slipped free of the snowdrift.")
        break

func _snow_normal_texture() -> ImageTexture:
    var size := 256
    var heights := PackedFloat32Array()
    heights.resize(size * size)
    var local_rng := RandomNumberGenerator.new()
    local_rng.seed = 4451
    for y in range(size):
        for x in range(size):
            var fx := float(x) / float(size)
            var fy := float(y) / float(size)
            var h := sin(TAU * fx * 6.0 + sin(TAU * fy * 5.0) * 1.5) * 0.6 + cos(TAU * fy * 7.0 + sin(TAU * fx * 4.0) * 1.5) * 0.4 + local_rng.randf_range(-0.08, 0.08)
            heights[y * size + x] = h
    var img := Image.create(size, size, false, Image.FORMAT_RGB8)
    for y in range(size):
        for x in range(size):
            var hx1: float = heights[y * size + ((x + 1) % size)]
            var hx0: float = heights[y * size + ((x - 1 + size) % size)]
            var hy1: float = heights[((y + 1) % size) * size + x]
            var hy0: float = heights[((y - 1 + size) % size) * size + x]
            var n := Vector3(-(hx1 - hx0) * 1.4, (hy1 - hy0) * 1.4, 1.0).normalized()
            img.set_pixel(x, y, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5))
    return ImageTexture.create_from_image(img)

func _knit_texture() -> ImageTexture:
    var img := Image.create(128, 128, false, Image.FORMAT_RGB8)
    var local_rng := RandomNumberGenerator.new()
    local_rng.seed = 2210
    for y in range(128):
        for x in range(128):
            var band := 0.92 if int(y / 4) % 2 == 0 else 1.05
            var rib := 0.88 if x % 8 < 2 else 1.0
            var n := local_rng.randf_range(-0.05, 0.05)
            var c := Color(0.62 * band * rib + n, 0.48 * band * rib + n, 0.32 * band * rib + n)
            img.set_pixel(x, y, c)
    return ImageTexture.create_from_image(img)

func _glow_texture() -> ImageTexture:
    var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
    for y in range(128):
        for x in range(128):
            var d := Vector2(float(x) - 63.5, float(y) - 63.5).length() / 63.5
            var a := clampf(1.0 - d, 0.0, 1.0)
            img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a * a))
    return ImageTexture.create_from_image(img)

func _plank_texture() -> ImageTexture:
    var img := Image.create(128, 128, false, Image.FORMAT_RGB8)
    var local_rng := RandomNumberGenerator.new()
    local_rng.seed = 6060
    for y in range(128):
        for x in range(128):
            var plank := int(y / 32)
            var shade := 0.82 + 0.30 * _hash01(float(plank) * 7.3, 2.9) + local_rng.randf_range(-0.06, 0.06)
            var c := Color(0.48 * shade, 0.36 * shade, 0.24 * shade)
            if y % 32 < 2 or x % 32 < 2:
                c = c.lerp(Color(0.16, 0.12, 0.08), 0.7)
            img.set_pixel(x, y, c)
    return ImageTexture.create_from_image(img)

var terrain_stream_active: Dictionary = {}
var terrain_stream_material: StandardMaterial3D
var use_rust_terrain := true  # Rust hot path when GDExtension is available; automatic GDScript fallback
var terrain_ground_body: StaticBody3D
var terrain_stream_queue: Array = []
var terrain_stream_last_center := Vector2i(-9999, -9999)
var terrain_stream_last_lead_key := -1
var terrain_stream_queued_ids: Dictionary = {}
var terrain_stream_queue_peak := 0
var terrain_stream_last_lod := -1
var terrain_chunks_built_total := 0
var terrain_chunks_unloaded_total := 0
var terrain_hitch_samples_ms: Array = []
const TERRAIN_FULL_STEPS_PER_CHUNK := 25  # 5 m spacing inside a 125 m chunk
const TERRAIN_STREAM_BUDGET_PER_FRAME := 1

func _terrain_chunk_cols() -> int:
    return maxi(1, int(ceil(WORLD_WIDTH_X / CHUNK_SIZE_M)))

func _terrain_chunk_rows() -> int:
    return maxi(1, int(ceil(WORLD_WIDTH_Z / CHUNK_SIZE_M)))

func _terrain_chunk_count() -> int:
    return _terrain_chunk_cols() * _terrain_chunk_rows()

func _terrain_chunk_id(ix: int, iz: int) -> String:
    return "%d_%d" % [ix, iz]

func _terrain_chunk_origin(ix: int, iz: int) -> Vector2:
    return Vector2(WORLD_MIN_X + float(ix) * CHUNK_SIZE_M, WORLD_MIN_Z + float(iz) * CHUNK_SIZE_M)

func _terrain_chunk_bounds(ix: int, iz: int) -> Rect2:
    var o: Vector2 = _terrain_chunk_origin(ix, iz)
    var w := minf(CHUNK_SIZE_M, WORLD_MAX_X - o.x)
    var h := minf(CHUNK_SIZE_M, WORLD_MAX_Z - o.y)
    return Rect2(o, Vector2(w, h))

func _terrain_chunk_lod_for(ix: int, iz: int, center: Vector2i) -> int:
    var dx: int = absi(ix - center.x)
    var dz: int = absi(iz - center.y)
    var d := maxi(dx, dz)
    var profile_range: int = {"low": 1, "medium": 3, "high": 4}.get(quality, 3)
    if d > profile_range:
        return 0  # not loaded
    if d <= maxi(0, profile_range - 1):
        return 3  # highest detail near player
    if quality == "low":
        return 1
    if quality == "high" and d <= profile_range - 1:
        return 2
    return 1

func _terrain_render_radius_chunks() -> int:
    return {"low": 1, "medium": 3, "high": 4}.get(quality, 3)

func _terrain_material() -> StandardMaterial3D:
    if terrain_stream_material != null:
        return terrain_stream_material
    var mat := StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo = true
    mat.albedo_color = Color(1.0, 1.0, 1.0)
    if ResourceLoader.exists("res://assets/polyhaven/snow_diff_1k.jpg"):
        mat.albedo_texture = load("res://assets/polyhaven/snow_diff_1k.jpg") as Texture2D
        mat.normal_texture = load("res://assets/polyhaven/snow_nor_1k.jpg") as Texture2D
        mat.normal_scale = 1.0
        mat.albedo_color = Color(1.25, 1.28, 1.35)
    else:
        mat.albedo_texture = _snow_texture()
        mat.normal_texture = _snow_normal_texture()
        mat.normal_scale = 1.3
    mat.texture_repeat = 1
    mat.roughness = 0.94
    terrain_stream_material = mat
    return mat

func _terrain_normal(x: float, z: float) -> Vector3:
    var e := 0.75
    var hl := ground_y(x - e, z)
    var hr := ground_y(x + e, z)
    var hd := ground_y(x, z - e)
    var hu := ground_y(x, z + e)
    return Vector3(hl - hr, 2.0 * e, hd - hu).normalized()

func _terrain_vertex_color(p2: Vector2) -> Color:
    var shade := _hash01(p2.x * 0.35, p2.y * 0.35)
    var color := COL_SNOW.lerp(Color(0.45, 0.58, 0.82), shade * 1.0)
    if shade > 0.86:
        color = Color(1.0, 1.0, 1.0)
    color = _biome_tint(color, p2)
    var path_pairs := [
        [Vector2(0.0, 4.0), Vector2(-49.0, -41.0)],
        [Vector2(0.0, 4.0), Vector2(49.0, -35.0)],
        [Vector2(0.0, 4.0), Vector2(41.0, 49.0)],
        [Vector2(0.0, 4.0), Vector2(-44.0, 44.0)],
    ]
    for pair_v in path_pairs:
        var pair: Array = pair_v
        if _distance_to_segment(p2, pair[0], pair[1]) < 1.9:
            color = Color(0.38, 0.41, 0.47)
    return color

func _rust_terrain_available() -> bool:
    return bool(use_rust_terrain) and ClassDB.class_exists("FrostboundRustTerrain")

func _build_terrain_chunk_mesh(x0: float, z0: float, w: float, h: float, n_x: int, n_z: int, step_x: float, step_z: float, lod: int) -> ArrayMesh:
    var mesh := ArrayMesh.new()
    if _rust_terrain_available():
        var rust = ClassDB.instantiate("FrostboundRustTerrain")
        var zone_pos := PackedVector3Array()
        var zone_base_y := PackedFloat32Array()
        for zone_v in zones:
            var zone: Dictionary = zone_v
            var zp: Vector3 = zone["pos"]
            zone_pos.append(zp)
            zone_base_y.append(float(zone.get("base_y", 0.0)))
        var data: Dictionary = rust.call("build_terrain_chunk_mesh", x0, z0, step_x, step_z, n_x, n_z, zone_pos, zone_base_y)
        var arrays: Array = []
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX] = data.get("vertices", PackedVector3Array())
        arrays[Mesh.ARRAY_NORMAL] = data.get("normals", PackedVector3Array())
        arrays[Mesh.ARRAY_COLOR] = data.get("colors", PackedColorArray())
        arrays[Mesh.ARRAY_TEX_UV] = data.get("uvs", PackedVector2Array())
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
        return mesh
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var tris := [0, 1, 2, 0, 2, 3]
    for ix2 in range(n_x):
        for iz2 in range(n_z):
            var local_x0 := x0 + float(ix2) * step_x
            var local_z0 := z0 + float(iz2) * step_z
            var corners := [
                Vector2(local_x0, local_z0), Vector2(local_x0 + step_x, local_z0),
                Vector2(local_x0 + step_x, local_z0 + step_z), Vector2(local_x0, local_z0 + step_z)
            ]
            for idx in tris:
                var p2: Vector2 = corners[idx]
                st.set_color(_terrain_vertex_color(p2))
                st.set_uv(Vector2(p2.x, p2.y) / 10.0)
                st.set_normal(_terrain_normal(p2.x, p2.y))
                st.add_vertex(Vector3(p2.x, ground_y(p2.x, p2.y), p2.y))
    return st.commit()

func _build_terrain_chunk(ix: int, iz: int, lod: int) -> void:
    var chunk_t0 := Time.get_ticks_msec()
    var id := _terrain_chunk_id(ix, iz)
    _unload_terrain_chunk(id)
    var bounds := _terrain_chunk_bounds(ix, iz)
    var x0: float = bounds.position.x
    var z0: float = bounds.position.y
    var w: float = bounds.size.x
    var h: float = bounds.size.y
    var lod_clamped := clampi(lod, 1, 3)
    var full_step := CHUNK_SIZE_M / float(TERRAIN_FULL_STEPS_PER_CHUNK)
    var detail_divisor := 1.0 if lod_clamped == 3 else (2.0 if lod_clamped == 2 else 4.0)
    var n_x := maxi(1, int(ceil(w / (full_step * detail_divisor))))
    var n_z := maxi(1, int(ceil(h / (full_step * detail_divisor))))
    var step_x := w / float(n_x)
    var step_z := h / float(n_z)
    var mesh := _build_terrain_chunk_mesh(x0, z0, w, h, n_x, n_z, step_x, step_z, lod_clamped)
    mesh.surface_set_material(0, _terrain_material())
    var render_chunk := MeshInstance3D.new()
    render_chunk.name = "SnowTerrain_%d_%d" % [ix, iz]
    render_chunk.mesh = mesh
    render_chunk.set_meta("chunk_id", id)
    render_chunk.set_meta("chunk_coord", Vector2i(ix, iz))
    render_chunk.set_meta("lod", lod_clamped)
    world.add_child(render_chunk)
    terrain_stream_active[id] = {"render": render_chunk, "physics": null, "physics_node": null, "lod": lod_clamped, "coord": Vector2i(ix, iz), "state": "Rendered", "last_used": elapsed}
    _ensure_terrain_chunk_physics(ix, iz)
    terrain_chunks_built_total += 1
    var chunk_ms := Time.get_ticks_msec() - chunk_t0
    if chunk_ms > 120:
        print("CHUNK_BUILD_SLOW ", id, " ", chunk_ms, "ms lod=", lod_clamped)

func _ensure_terrain_chunk_physics(ix: int, iz: int) -> void:
    var id := _terrain_chunk_id(ix, iz)
    if not terrain_stream_active.has(id):
        return
    var entry: Dictionary = terrain_stream_active[id]
    if entry.get("physics", false):
        return
    if terrain_ground_body == null:
        return
    var bounds := _terrain_chunk_bounds(ix, iz)
    var w: float = maxf(1.0, bounds.size.x)
    var h: float = maxf(1.0, bounds.size.y)
    var physical_n_x := maxi(1, int(ceil(w / 5.0)))
    var physical_n_z := maxi(1, int(ceil(h / 5.0)))
    var shape := HeightMapShape3D.new()
    var hdata := PackedFloat32Array()
    hdata.resize((physical_n_x + 1) * (physical_n_z + 1))
    for iz2 in range(physical_n_z + 1):
        var sample_z := bounds.position.y + (float(iz2) / float(physical_n_z)) * h
        for ix2 in range(physical_n_x + 1):
            var sample_x := bounds.position.x + (float(ix2) / float(physical_n_x)) * w
            hdata[iz2 * (physical_n_x + 1) + ix2] = ground_y(sample_x, sample_z)
    shape.map_width = physical_n_x + 1
    shape.map_depth = physical_n_z + 1
    shape.map_data = hdata
    var collision := CollisionShape3D.new()
    collision.name = "TerrainChunk_%s" % id
    collision.shape = shape
    collision.position = Vector3(bounds.position.x + w * 0.5, 0.0, bounds.position.y + h * 0.5)
    collision.scale = Vector3(w / float(physical_n_x), 1.0, h / float(physical_n_z))
    collision.set_meta("chunk_id", id)
    terrain_ground_body.add_child(collision)
    entry["physics"] = true
    entry["physics_node"] = collision
    entry["state"] = "Simulated"
    terrain_stream_active[id] = entry

func _unload_terrain_chunk(id: String) -> void:
    if not terrain_stream_active.has(id):
        return
    var entry: Dictionary = terrain_stream_active[id]
    var render_node: Node = entry.get("render")
    if render_node != null and is_instance_valid(render_node):
        render_node.queue_free()
    var phys_node: Node = entry.get("physics_node")
    if phys_node != null and is_instance_valid(phys_node):
        phys_node.queue_free()
    terrain_stream_active.erase(id)
    terrain_chunks_unloaded_total += 1

func _clear_terrain_chunks() -> void:
    for id in terrain_stream_active.keys():
        _unload_terrain_chunk(str(id))
    terrain_stream_active.clear()
    terrain_stream_last_center = Vector2i(-9999, -9999)
    terrain_stream_last_lod = -1
    terrain_stream_last_lead_key = -1
    terrain_stream_queue.clear()
    terrain_stream_queued_ids.clear()

func _build_terrain() -> void:
    _clear_terrain_chunks()
    terrain_ground_body = StaticBody3D.new()
    terrain_ground_body.name = "GroundPhysics"
    world.add_child(terrain_ground_body)
    var center_x := clampf(0.0, WORLD_MIN_X, WORLD_MAX_X)
    var center_z := clampf(4.0, WORLD_MIN_Z, WORLD_MAX_Z)
    _update_terrain_chunk_streaming(Vector3(center_x, 0.0, center_z), true, true)
    var lake_pos := Vector3(18.0, ground_y(18.0, 18.0) + 0.03, 18.0)
    var lake := add_cylinder(world, 6.0, 6.0, 0.08, lake_pos, COL_ICE)
    lake.name = "FrozenLake"

func _terrain_max_chunks_per_frame() -> int:
    return {"low": 1, "medium": 2, "high": 3}.get(quality, 2)

func _update_terrain_chunk_streaming(player_pos: Vector3, force := false, build_all := false) -> void:
    if terrain_ground_body == null or world == null:
        return
    # Load around current player and preload in movement direction; rendering remains per-client.
    var stream_pos := player_pos
    var velocity_dir := Vector3.ZERO
    if player != null:
        var horizontal_velocity := Vector3(player_vel.x, 0.0, player_vel.z)
        var speed := horizontal_velocity.length()
        if speed > 0.15:
            velocity_dir = horizontal_velocity.normalized()
        else:
            var facing := Vector3(player_facing.x, 0.0, player_facing.z)
            if facing.length() > 0.05:
                velocity_dir = facing.normalized()
        var lead_m := clampf(speed * 1.25, 0.0, CHUNK_SIZE_M * 2.0)
        if lead_m < CHUNK_SIZE_M * 0.35 and game_state == "playing":
            lead_m = CHUNK_SIZE_M * 0.35
        stream_pos += velocity_dir * lead_m
    var clamped_x := clampf(stream_pos.x, WORLD_MIN_X, WORLD_MAX_X)
    var clamped_z := clampf(stream_pos.z, WORLD_MIN_Z, WORLD_MAX_Z)
    var center_x := clampi(floori((clamped_x - WORLD_MIN_X) / CHUNK_SIZE_M), 0, _terrain_chunk_cols() - 1)
    var center_z := clampi(floori((clamped_z - WORLD_MIN_Z) / CHUNK_SIZE_M), 0, _terrain_chunk_rows() - 1)
    var center := Vector2i(center_x, center_z)
    var player_x := clampf(player_pos.x, WORLD_MIN_X, WORLD_MAX_X)
    var player_z := clampf(player_pos.z, WORLD_MIN_Z, WORLD_MAX_Z)
    var player_center := Vector2i(clampi(floori((player_x - WORLD_MIN_X) / CHUNK_SIZE_M), 0, _terrain_chunk_cols() - 1), clampi(floori((player_z - WORLD_MIN_Z) / CHUNK_SIZE_M), 0, _terrain_chunk_rows() - 1))
    var lead_key := (int(velocity_dir.x * 100.0) * 131 + int(velocity_dir.z * 100.0) * 17 + center.x * 7 + center.y) & 0x3fffffff
    var lod_profile: int = _terrain_render_radius_chunks()
    var rebuild := force or terrain_stream_last_center != center or terrain_stream_last_lod != lod_profile or terrain_stream_last_lead_key != lead_key
    if rebuild:
        var radius := _terrain_render_radius_chunks()
        var wanted := {}
        for iz in range(maxi(0, center_z - radius), mini(_terrain_chunk_rows() - 1, center_z + radius) + 1):
            for ix in range(maxi(0, center_x - radius), mini(_terrain_chunk_cols() - 1, center_x + radius) + 1):
                var id := _terrain_chunk_id(ix, iz)
                var lod := _terrain_chunk_lod_for(ix, iz, center)
                if lod <= 0:
                    continue
                wanted[id] = lod
        var player_id := _terrain_chunk_id(player_center.x, player_center.y)
        if not wanted.has(player_id):
            var player_lod := _terrain_chunk_lod_for(player_center.x, player_center.y, center)
            if player_lod <= 0:
                player_lod = 3
            wanted[player_id] = player_lod
        for id in terrain_stream_active.keys():
            if not wanted.has(str(id)):
                _unload_terrain_chunk(str(id))
        var jobs: Array = []
        for id_v in wanted.keys():
            var wid := str(id_v)
            var wl := int(wanted[wid])
            if terrain_stream_active.has(wid) and int(terrain_stream_active[wid].get("lod", 0)) == wl:
                continue
            var parts := wid.split("_")
            var cix := int(parts[0])
            var ciz := int(parts[1])
            var dist := maxi(absi(cix - player_center.x), absi(ciz - player_center.y))
            var off := Vector2(float(cix - player_center.x), float(ciz - player_center.y))
            var dot := 0.0
            if off.length() > 0.01:
                dot = off.normalized().dot(Vector2(velocity_dir.x, velocity_dir.z))
            jobs.append({"id": wid, "ix": cix, "iz": ciz, "lod": wl, "dist": dist, "dot": dot})
        jobs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
            var ap := str(a["id"]) == player_id
            var bp := str(b["id"]) == player_id
            if ap != bp:
                return ap
            if int(a["dist"]) != int(b["dist"]):
                return int(a["dist"]) < int(b["dist"])
            return float(a["dot"]) > float(b["dot"])
        )
        terrain_stream_queue = jobs
        terrain_stream_queued_ids.clear()
        for job_v in jobs:
            terrain_stream_queued_ids[str(job_v["id"])] = true
        terrain_stream_queue_peak = maxi(terrain_stream_queue_peak, jobs.size())
        terrain_stream_last_center = center
        terrain_stream_last_lod = lod_profile
        terrain_stream_last_lead_key = lead_key
        if mp_mode == "client":
            _rpc_chunk_subscribe.rpc_id(1, wanted.keys(), world_generator_version, world_seed)
        elif mp_mode == "host":
            mp_chunk_subscriptions[multiplayer.get_unique_id()] = wanted.keys()
    if terrain_stream_queue.is_empty():
        return
    var player_id_now := _terrain_chunk_id(player_center.x, player_center.y)
    var budget := 999999 if build_all else _terrain_max_chunks_per_frame()
    var built_now := 0
    while not terrain_stream_queue.is_empty():
        var job: Dictionary = terrain_stream_queue[0]
        var jid := str(job["id"])
        var is_player_job := jid == player_id_now
        if built_now >= budget and not is_player_job:
            break
        terrain_stream_queue.remove_at(0)
        terrain_stream_queued_ids.erase(jid)
        if terrain_stream_active.has(jid) and int(terrain_stream_active[jid].get("lod", 0)) == int(job["lod"]):
            continue
        _build_terrain_chunk(int(job["ix"]), int(job["iz"]), int(job["lod"]))
        built_now += 1

func _zone_pos(zone_id: String) -> Vector3:
    for zone_v in zones:
        var zone: Dictionary = zone_v
        if str(zone["id"]) == zone_id:
            return zone["pos"]
    return Vector3.ZERO

func _remove_obstacle_at(pos: Vector3) -> void:
    for ob_v in obstacles.duplicate():
        var ob: Dictionary = ob_v
        if (ob["pos"] as Vector3).distance_to(pos) < 0.5:
            obstacles.erase(ob_v)

func _add_obstacle(pos: Vector3, radius: float, dynamic := false) -> void:
    obstacles.append({"pos": pos, "radius": radius, "dynamic": dynamic})

func _is_clear_spot(pos: Vector3, min_zone_distance := 5.0) -> bool:
    for zone_v in zones:
        var zone: Dictionary = zone_v
        var center: Vector3 = zone["pos"]
        if Vector2(pos.x - center.x, pos.z - center.z).length() < min_zone_distance:
            return false
    return true

func _in_start_corridor(pos: Vector3) -> bool:
    return pos.x > -4.0 and pos.x < 9.0 and pos.z > 5.0 and pos.z < 17.0

func _make_snow_pine(parent: Node, pos: Vector3, scale_value: float, rotation_y: float) -> Node3D:
    var node := Node3D.new()
    node.position = pos
    node.rotation.y = rotation_y
    node.rotation.z = rng.randf_range(-0.04, 0.04)
    node.scale = Vector3.ONE * scale_value
    parent.add_child(node)
    add_cylinder(node, 0.07, 0.11, 0.75, Vector3(0.0, 0.36, 0.0), Color(0.34, 0.24, 0.17))
    var pine_dark := Color(0.16, 0.26, 0.28)
    var pine_mid := Color(0.22, 0.32, 0.32)
    if rng.randf() < 0.5:
        var swap_tmp := pine_dark
        pine_dark = pine_mid
        pine_mid = swap_tmp
    var tiers := rng.randi_range(6, 8)
    var pine_mat := _pine_material()
    for i in range(tiers):
        var tf := float(i) / float(maxi(tiers - 1, 1))
        var radius := 0.85 * (1.0 - tf * 0.72) * rng.randf_range(0.9, 1.1)
        var y := 0.80 + float(i) * (2.1 / float(tiers))
        var tier_mesh := add_cone(node, radius, 0.55, Vector3(rng.randf_range(-0.04, 0.04), y, rng.randf_range(-0.04, 0.04)), pine_dark if i % 2 == 0 else pine_mid)
        tier_mesh.material_override = pine_mat
        add_cylinder(node, radius * 0.72, radius * 0.80, 0.07, Vector3(0.0, y + 0.12, 0.0), Color(0.90, 0.94, 0.98))
    add_cone(node, 0.16, 0.5, Vector3(0.0, 3.15, 0.0), Color(0.96, 0.98, 1.0))
    swaying_trees.append({"node": node, "base": node.rotation.z, "phase": rng.randf_range(0.0, TAU)})
    return node

func _build_scatter_multimeshes(scatter: Dictionary) -> void:
    var box_mesh := BoxMesh.new()
    box_mesh.size = Vector3.ONE
    var cyl_mesh := CylinderMesh.new()
    cyl_mesh.top_radius = 1.0
    cyl_mesh.bottom_radius = 1.0
    cyl_mesh.height = 1.0
    cyl_mesh.radial_segments = 10
    cyl_mesh.rings = 0
    var sph_mesh := SphereMesh.new()
    sph_mesh.radius = 1.0
    sph_mesh.height = 2.0
    sph_mesh.radial_segments = 12
    sph_mesh.rings = 6
    var vc_mat := StandardMaterial3D.new()
    vc_mat.vertex_color_use_as_albedo = true
    vc_mat.roughness = 0.92
    box_mesh.material = vc_mat
    cyl_mesh.material = vc_mat
    sph_mesh.material = vc_mat
    var parts: Dictionary = {"box": [box_mesh, scatter["box_xf"], scatter["box_col"]], "cyl": [cyl_mesh, scatter["cyl_xf"], scatter["cyl_col"]], "sph": [sph_mesh, scatter["sph_xf"], scatter["sph_col"]]}
    for part_v in parts.keys():
        var pdata: Array = parts[part_v]
        var xs: Array = pdata[1]
        var cs: Array = pdata[2]
        if xs.is_empty():
            continue
        var mm := MultiMesh.new()
        mm.transform_format = MultiMesh.TRANSFORM_3D
        mm.use_colors = true
        mm.mesh = pdata[0]
        mm.instance_count = xs.size()
        for i in range(xs.size()):
            mm.set_instance_transform(i, xs[i])
            mm.set_instance_color(i, cs[i])
        var mmi := MultiMeshInstance3D.new()
        mmi.name = "SnowMoundScatter" if str(part_v) == "sph" else "ScatterMultimesh_" + str(part_v)
        mmi.multimesh = mm
        mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        world.add_child(mmi)
    var rock_xs: Array = scatter["rock_xf"]
    if not rock_xs.is_empty():
        var rock_scene := load_model_scene("rock_small")
        if rock_scene != null:
            var probe := rock_scene.instantiate() as Node3D
            var rock_mesh_inst := probe.find_child("*", false, false)
            var found_mesh: Mesh = null
            var stack_r: Array = [probe]
            while not stack_r.is_empty() and found_mesh == null:
                var rn: Node = stack_r.pop_back()
                if rn is MeshInstance3D and (rn as MeshInstance3D).mesh != null:
                    found_mesh = (rn as MeshInstance3D).mesh
                for rc in rn.get_children():
                    stack_r.append(rc)
            probe.queue_free()
            if found_mesh != null:
                var rmm := MultiMesh.new()
                rmm.transform_format = MultiMesh.TRANSFORM_3D
                rmm.mesh = found_mesh
                rmm.instance_count = rock_xs.size()
                for i in range(rock_xs.size()):
                    rmm.set_instance_transform(i, rock_xs[i])
                var rmmi := MultiMeshInstance3D.new()
                rmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                rmmi.name = "RockMultimesh"
                rmmi.multimesh = rmm
                world.add_child(rmmi)

func _build_simple_multimesh(mesh: Mesh, transforms: Array, colors: Array, node_name: String, use_vertex_colors: bool) -> void:
    if transforms.is_empty():
        return
    var mm := MultiMesh.new()
    mm.transform_format = MultiMesh.TRANSFORM_3D
    mm.use_colors = use_vertex_colors
    mm.mesh = mesh
    mm.instance_count = transforms.size()
    for i in range(transforms.size()):
        mm.set_instance_transform(i, transforms[i])
        if use_vertex_colors:
            mm.set_instance_color(i, colors[i])
    var mmi := MultiMeshInstance3D.new()
    mmi.name = node_name
    mmi.multimesh = mm
    mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    world.add_child(mmi)

func _build_pine_multimeshes(trees: Array) -> void:
    if trees.is_empty():
        return
    var pine_a := _pine_merged_mesh(false)
    var pine_b := _pine_merged_mesh(true)
    var pine_dead := _pine_dead_mesh()
    var variant_a: Array = []
    var variant_b: Array = []
    var dead_list: Array = []
    for entry_v in trees:
        var e: Dictionary = entry_v
        var pos: Vector3 = e["pos"]
        var s: float = e["scale"]
        var rot_y: float = e["rot_y"]
        var tilt: float = e["tilt"]
        var base_b := Basis(Vector3(0.0, 0.0, 1.0), tilt) * Basis(Vector3.UP, rot_y)
        base_b = base_b.scaled(Vector3.ONE * s)
        var base := Transform3D(base_b, pos)
        if bool(e.get("dead", false)):
            dead_list.append(base)
        elif rng.randf() < 0.5:
            variant_a.append(base)
        else:
            variant_b.append(base)
    var groups: Array = [[pine_a, variant_a, "PineA"], [pine_b, variant_b, "PineB"], [pine_dead, dead_list, "PineDead"]]
    for group_v in groups:
        var g: Array = group_v
        var mesh: Mesh = g[0]
        var xs: Array = g[1]
        if xs.is_empty():
            continue
        var chunks := _group_instance_indices(xs, 48.0)
        for key_v in chunks.keys():
            var idxs: Array = chunks[key_v]
            var key: Vector2i = key_v
            var mm := MultiMesh.new()
            mm.transform_format = MultiMesh.TRANSFORM_3D
            mm.mesh = mesh
            mm.instance_count = idxs.size()
            for j in range(idxs.size()):
                mm.set_instance_transform(j, xs[idxs[j]])
            var mmi := MultiMeshInstance3D.new()
            mmi.name = "%s_%d_%d" % [g[2], key.x, key.y]
            mmi.multimesh = mm
            mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            _apply_veg_chunk_range(mmi)
            world.add_child(mmi)

func _append_mesh_colored(st: SurfaceTool, mesh: Mesh, xform: Transform3D, color: Color) -> void:
    var arrays := mesh.surface_get_arrays(0)
    var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
    var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
    var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
    var nmat := xform.basis.inverse().transposed()
    if indices.is_empty():
        for i in range(verts.size()):
            st.set_color(color)
            st.set_normal((nmat * normals[i]).normalized())
            st.add_vertex(xform * verts[i])
    else:
        for idx in indices:
            st.set_color(color)
            st.set_normal((nmat * normals[idx]).normalized())
            st.add_vertex(xform * verts[idx])

func _pine_merged_mesh(swap: bool) -> ArrayMesh:
    var trunk := CylinderMesh.new()
    trunk.top_radius = 0.07
    trunk.bottom_radius = 0.11
    trunk.height = 0.75
    trunk.radial_segments = 8
    trunk.rings = 0
    var cone := CylinderMesh.new()
    cone.top_radius = 0.0
    cone.bottom_radius = 1.0
    cone.height = 1.0
    cone.radial_segments = 10
    cone.rings = 0
    var snow := CylinderMesh.new()
    snow.top_radius = 0.72
    snow.bottom_radius = 0.80
    snow.height = 0.07
    snow.radial_segments = 10
    snow.rings = 0
    var pine_dark := Color(0.16, 0.26, 0.28)
    var pine_mid := Color(0.22, 0.32, 0.32)
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    _append_mesh_colored(st, trunk, Transform3D(Basis(), Vector3(0.0, 0.36, 0.0)), Color(0.34, 0.24, 0.17))
    var tiers := 7
    for i in range(tiers):
        var tf := float(i) / float(tiers - 1)
        var radius := 0.85 * (1.0 - tf * 0.72)
        var y := 0.80 + float(i) * (2.1 / float(tiers))
        var tier_col := (pine_mid if swap else pine_dark) if i % 2 == 0 else (pine_dark if swap else pine_mid)
        _append_mesh_colored(st, cone, Transform3D(Basis().scaled(Vector3(radius, 0.55, radius)), Vector3(0.0, y, 0.0)), tier_col)
        _append_mesh_colored(st, snow, Transform3D(Basis().scaled(Vector3(radius, 1.0, radius)), Vector3(0.0, y + 0.12, 0.0)), Color(0.90, 0.94, 0.98))
    _append_mesh_colored(st, cone, Transform3D(Basis().scaled(Vector3(0.16, 0.5, 0.16)), Vector3(0.0, 3.15, 0.0)), Color(0.96, 0.98, 1.0))
    _append_mesh_colored(st, snow, Transform3D(Basis().scaled(Vector3(0.13, 1.0, 0.13)), Vector3(0.0, 3.30, 0.0)), Color(0.96, 0.98, 1.0))
    var mat := StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo = true
    mat.roughness = 0.93
    var arr := st.commit()
    arr.surface_set_material(0, mat)
    return arr

func _pine_dead_mesh() -> ArrayMesh:
    var trunk := CylinderMesh.new()
    trunk.top_radius = 0.07
    trunk.bottom_radius = 0.11
    trunk.height = 0.75
    trunk.radial_segments = 8
    trunk.rings = 0
    var cone := CylinderMesh.new()
    cone.top_radius = 0.0
    cone.bottom_radius = 1.0
    cone.height = 1.0
    cone.radial_segments = 8
    cone.rings = 0
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    _append_mesh_colored(st, trunk, Transform3D(Basis().scaled(Vector3(1.0, 1.9, 1.0)), Vector3(0.0, 0.62, 0.0)), Color(0.36, 0.25, 0.17))
    _append_mesh_colored(st, cone, Transform3D(Basis().scaled(Vector3(0.09, 0.75, 0.09)), Vector3(0.10, 3.05, 0.0)), Color(0.30, 0.24, 0.18))
    _append_mesh_colored(st, cone, Transform3D(Basis(Vector3(0.0, 0.0, 1.0), 0.75).scaled(Vector3(0.06, 0.55, 0.06)), Vector3(0.22, 2.25, 0.0)), Color(0.30, 0.24, 0.18))
    _append_mesh_colored(st, cone, Transform3D(Basis(Vector3(0.0, 0.0, 1.0), -0.65).scaled(Vector3(0.05, 0.45, 0.05)), Vector3(-0.18, 2.5, 0.05)), Color(0.30, 0.24, 0.18))
    var mat := StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo = true
    mat.roughness = 0.95
    var arr := st.commit()
    arr.surface_set_material(0, mat)
    return arr

func _group_instance_indices(transforms: Array, chunk_size := 32.0) -> Dictionary:
    var chunks: Dictionary = {}
    for i in range(transforms.size()):
        var origin: Vector3 = (transforms[i] as Transform3D).origin
        var key := Vector2i(floori(origin.x / chunk_size), floori(origin.z / chunk_size))
        if not chunks.has(key):
            chunks[key] = []
        (chunks[key] as Array).append(i)
    return chunks

func _veg_view_distance() -> float:
    return float({"low": 92.0, "medium": 112.0, "high": 135.0}.get(quality, 112.0))

func _apply_veg_chunk_range(mmi: MultiMeshInstance3D) -> void:
    mmi.add_to_group("veg_chunk")
    mmi.visibility_range_end = _veg_view_distance()
    mmi.visibility_range_end_margin = 10.0

func _build_scenery() -> void:
    var pine_data: Array = []
    var scatter: Dictionary = {"box_xf": [], "box_col": [], "cyl_xf": [], "cyl_col": [], "sph_xf": [], "sph_col": [], "rock_xf": []}
    var placed := 0
    var attempts := 0
    while placed < 130 and attempts < 1100:
        attempts += 1
        var angle := rng.randf_range(0.0, TAU)
        var radius := rng.randf_range(10.0, 84.0)
        var x := cos(angle) * radius
        var z := sin(angle) * radius + 2.0
        var pos := Vector3(x, ground_y(x, z) - 0.04, z)
        if not _is_clear_spot(pos, 5.0) or _in_start_corridor(pos) or (pos.x > 7.0 and pos.z > -4.0) or (pos.x > 18.0 and pos.z < -6.0) or (pos.x > 8.0 and pos.z < -14.0 and pos.z > -45.0) or (pos.x > 8.0 and pos.z < -6.0 and pos.z > -32.0) or Vector2(pos.x - 1.8, pos.z - 7.2).length() < 17.0:
            continue
        var s := rng.randf_range(1.5, 2.9)
        if pos.x > -62.0 and pos.x < -28.0 and pos.z > -52.0 and pos.z < -20.0:
            s = minf(s, 1.55)
        if pos.x < 0.0 and pos.z > -20.0:
            s = minf(s, 2.1)
        pine_data.append({"pos": pos, "scale": s, "rot_y": rng.randf_range(0.0, TAU), "tilt": rng.randf_range(-0.04, 0.04), "dead": rng.randf() < 0.22})
        _add_obstacle(pos, 0.45 * s)
        placed += 1

    # Dense snow-covered forest band on the left/west of the valley and a
    # sparser band east, matching the layered depth of the reference view.
    for i in range(46):
        var band_x := rng.randf_range(-84.0, -11.0)
        var band_z := rng.randf_range(-70.0, -10.0)
        var band_pos := Vector3(band_x, ground_y(band_x, band_z) - 0.04, band_z)
        if not _is_clear_spot(band_pos, 4.0) or Vector2(band_pos.x - 1.8, band_pos.z - 7.2).length() < 17.0:
            continue
        var bs := rng.randf_range(1.3, 2.5)
        if band_x > -62.0 and band_x < -28.0 and band_z > -52.0 and band_z < -20.0:
            bs = minf(bs, 1.55)
        pine_data.append({"pos": band_pos, "scale": bs, "rot_y": rng.randf_range(0.0, TAU), "tilt": rng.randf_range(-0.04, 0.04), "dead": rng.randf() < 0.22})
        _add_obstacle(band_pos, 0.42 * bs)
    for i in range(3):
        var eband_x := rng.randf_range(20.0, 76.0)
        var eband_z := rng.randf_range(-80.0, -40.0)
        var eband_pos := Vector3(eband_x, ground_y(eband_x, eband_z) - 0.04, eband_z)
        if not _is_clear_spot(eband_pos, 4.0):
            continue
        var es := rng.randf_range(1.3, 2.4)
        pine_data.append({"pos": eband_pos, "scale": es, "rot_y": rng.randf_range(0.0, TAU), "tilt": rng.randf_range(-0.04, 0.04)})
        _add_obstacle(eband_pos, 0.42 * es)

    # Wreckage/debris field and snow clumps in the midground valley so the
    # snow surface has readable variation near the start view.
    for i in range(34):
        var dx := rng.randf_range(-9.0, 13.0)
        var dz := rng.randf_range(-27.0, -11.0)
        var dpos := Vector3(dx, ground_y(dx, dz), dz)
        if _in_start_corridor(dpos):
            continue
        var plank_euler := Vector3(rng.randf_range(-0.16, 0.16), rng.randf_range(0.0, TAU), rng.randf_range(-0.14, 0.14))
        scatter["box_xf"].append(Transform3D(Basis.from_euler(plank_euler).scaled(Vector3(rng.randf_range(1.2, 3.0), 0.10, rng.randf_range(0.22, 0.40))), dpos + Vector3(0.0, 0.10, 0.0)))
        scatter["box_col"].append(Color(0.30, 0.22, 0.16))
    for i in range(6):
        var kx := rng.randf_range(-7.0, 10.0)
        var kz := rng.randf_range(-20.0, -10.0)
        var kpos := Vector3(kx, ground_y(kx, kz) + 0.28, kz)
        if _in_start_corridor(kpos):
            continue
        scatter["box_xf"].append(Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.12, 0.12), rng.randf_range(0.0, TAU), rng.randf_range(-0.10, 0.10))).scaled(Vector3.ONE * 0.85), kpos))
        scatter["box_col"].append(Color(0.36, 0.27, 0.18))
    for i in range(18):
        var px := rng.randf_range(-7.0, 11.0)
        var pz := rng.randf_range(-25.0, -12.0)
        var ppos2 := Vector3(px, ground_y(px, pz) + 0.16, pz)
        var pipe_len := rng.randf_range(1.2, 2.4)
        scatter["cyl_xf"].append(Transform3D(Basis.from_euler(Vector3(PI * 0.5, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(0.09, pipe_len, 0.09)), ppos2))
        scatter["cyl_col"].append(Color(0.32, 0.36, 0.40))
    for i in range(18):
        var cx2 := rng.randf_range(-22.0, 24.0)
        var cz2 := rng.randf_range(-30.0, 6.0)
        var cpos := Vector3(cx2, ground_y(cx2, cz2) + 0.03, cz2)
        if _in_start_corridor(cpos) or Vector2(cpos.x - 1.8, cpos.z - 7.2).length() < 9.0:
            continue
        var clump_r := rng.randf_range(0.20, 0.40)
        scatter["sph_xf"].append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(clump_r * 1.3, clump_r * 0.45, clump_r * 1.3)), cpos))
        scatter["sph_col"].append(Color(0.80, 0.87, 0.95))

    var framing_trees := [
        Vector3(-14.0, 0.0, -9.0), Vector3(-19.0, 0.0, -12.0),
        Vector3(-18.0, 0.0, -2.0),
    ]
    for ftree in framing_trees:
        var fpos: Vector3 = ftree
        var fground := Vector3(fpos.x, ground_y(fpos.x, fpos.z) - 0.04, fpos.z)
        pine_data.append({"pos": fground, "scale": 1.05, "rot_y": rng.randf_range(0.0, TAU), "tilt": rng.randf_range(-0.04, 0.04)})
        _add_obstacle(Vector3(fpos.x, ground_y(fpos.x, fpos.z), fpos.z), 0.8)

    for i in range(26):
        var pine_angle := float(i) * 2.399963
        var pine_radius := 11.0 + float((i * 7) % 39)
        var pine_x := cos(pine_angle) * pine_radius
        var pine_z := sin(pine_angle) * pine_radius + 2.0
        var pine_pos := Vector3(pine_x, ground_y(pine_x, pine_z) - 0.04, pine_z)
        if not _is_clear_spot(pine_pos, 5.0) or _in_start_corridor(pine_pos) or (pine_pos.x > 6.0 and pine_pos.z > -4.0) or (pine_pos.x > 18.0 and pine_pos.z < -6.0) or (pine_pos.x > 8.0 and pine_pos.z < -14.0 and pine_pos.z > -45.0) or (pine_pos.x > 8.0 and pine_pos.z < -6.0 and pine_pos.z > -32.0) or Vector2(pine_pos.x - 1.8, pine_pos.z - 7.2).length() < 17.0:
            continue
        var ps := rng.randf_range(1.5, 2.6)
        pine_data.append({"pos": pine_pos, "scale": ps, "rot_y": rng.randf_range(0.0, TAU), "tilt": rng.randf_range(-0.04, 0.04), "dead": rng.randf() < 0.22})
        _add_obstacle(pine_pos, 0.42 * ps)

    for i in range(26):
        var stone_angle := rng.randf_range(0.0, TAU)
        var stone_radius := rng.randf_range(8.0, 48.0)
        var stone_x := cos(stone_angle) * stone_radius
        var stone_z := sin(stone_angle) * stone_radius + 2.0
        var stone_pos := Vector3(stone_x, ground_y(stone_x, stone_z) + 0.05, stone_z)
        if _is_clear_spot(stone_pos, 3.5) and not _in_start_corridor(stone_pos) and Vector2(stone_pos.x - 1.8, stone_pos.z - 7.2).length() > 12.0:
            var stone_r := rng.randf_range(0.18, 0.42)
            scatter["sph_xf"].append(Transform3D(Basis().scaled(Vector3(stone_r, stone_r * 0.45, stone_r)), stone_pos))
            scatter["sph_col"].append(Color(0.32, 0.38, 0.44))
    for i in range(24):
        var bush_angle := rng.randf_range(0.0, TAU)
        var bush_radius := rng.randf_range(9.0, 42.0)
        var bush_x := cos(bush_angle) * bush_radius
        var bush_z := sin(bush_angle) * bush_radius + 2.0
        var bush_pos := Vector3(bush_x, ground_y(bush_x, bush_z), bush_z)
        if not _is_clear_spot(bush_pos, 4.0) or _in_start_corridor(bush_pos):
            continue
        var bush_yaw := rng.randf_range(0.0, TAU)
        var bush_base := Transform3D(Basis(Vector3.UP, bush_yaw), bush_pos)
        for b in range(4):
            var branch_off := Vector3(sin(float(b) * 1.7) * 0.16, 0.34, cos(float(b) * 1.7) * 0.16)
            var branch_rot := Vector3(rng.randf_range(-0.55, 0.55), 0.0, rng.randf_range(-0.55, 0.55))
            scatter["cyl_xf"].append(bush_base * Transform3D(Basis(), branch_off) * Transform3D(Basis.from_euler(branch_rot).scaled(Vector3(0.024, 0.75, 0.024)), Vector3.ZERO))
            scatter["cyl_col"].append(Color(0.24, 0.20, 0.17))
        scatter["sph_xf"].append(Transform3D(Basis().scaled(Vector3(0.19, 0.072, 0.19)), bush_pos + Vector3(0.0, 0.58, 0.0)))
        scatter["sph_col"].append(Color(0.92, 0.96, 1.0))
    for i in range(40):
        var tuft_angle := rng.randf_range(-2.4, -0.7)
        var tuft_radius := rng.randf_range(13.0, 42.0)
        var tuft_x := cos(tuft_angle) * tuft_radius
        var tuft_z := sin(tuft_angle) * tuft_radius + 2.0
        var tuft_pos := Vector3(tuft_x, ground_y(tuft_x, tuft_z), tuft_z)
        if not _is_clear_spot(tuft_pos, 3.5) or _in_start_corridor(tuft_pos) or Vector2(tuft_pos.x - 1.8, tuft_pos.z - 7.2).length() < 11.0:
            continue
        var tuft_base := Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)), tuft_pos)
        for b in range(3):
            var blade_rot := Vector3(rng.randf_range(-0.3, 0.3), 0.0, rng.randf_range(-0.35, 0.35))
            var blade_off := Vector3(sin(float(b) * 2.1) * 0.06, 0.16, cos(float(b) * 2.1) * 0.06)
            scatter["cyl_xf"].append(tuft_base * Transform3D(Basis(), blade_off) * Transform3D(Basis.from_euler(blade_rot).scaled(Vector3(0.022, 0.38, 0.022)), Vector3.ZERO))
            scatter["cyl_col"].append(Color(0.45, 0.40, 0.30))
    var path_targets := [Vector2(-49.0, -41.0), Vector2(49.0, -35.0), Vector2(41.0, 49.0), Vector2(-44.0, 44.0)]
    var path_origin := Vector2(0.0, 4.0)
    for target_v in path_targets:
        var target2: Vector2 = target_v
        var seg_dir := (target2 - path_origin).normalized()
        var seg_angle := atan2(seg_dir.x, seg_dir.y)
        for step_index in range(9):
            var t := float(step_index + 1) / 10.0
            var along := path_origin.lerp(target2, t)
            var side_offset := 0.42 if step_index % 2 == 0 else -0.42
            var pp := along + Vector2(-seg_dir.y, seg_dir.x) * side_offset
            var ppos := Vector3(pp.x, ground_y(pp.x, pp.y) + 0.12, pp.y)
            scatter["sph_xf"].append(Transform3D(Basis(Vector3.UP, seg_angle).scaled(Vector3(0.38, 0.084, 0.55)), ppos))
            scatter["sph_col"].append(Color(0.36, 0.38, 0.40))

    var footprint_origin := Vector2(0.0, 4.0)
    var footprint_targets := [Vector2(-49.0, -41.0), Vector2(49.0, -35.0)]
    for target_v in footprint_targets:
        var ftarget: Vector2 = target_v
        var fdir := (ftarget - footprint_origin).normalized()
        var fangle := atan2(fdir.x, fdir.y)
        for step_index in range(28):
            var t := float(step_index + 1) / 30.0
            var along := footprint_origin.lerp(ftarget, t)
            var side_offset := 0.34 if step_index % 2 == 0 else -0.34
            var fp := along + Vector2(-fdir.y, fdir.x) * side_offset
            var fpos := Vector3(fp.x, ground_y(fp.x, fp.y) + 0.14, fp.y)
            scatter["sph_xf"].append(Transform3D(Basis(Vector3.UP, fangle).scaled(Vector3(0.30, 0.054, 0.48)), fpos))
            scatter["sph_col"].append(Color(0.45, 0.56, 0.72))

    var rock_keys := ["rock_large_a", "rock_large_b", "rock_small"]
    for i in range(42):
        var angle2 := rng.randf_range(0.0, TAU)
        var radius2 := rng.randf_range(8.0, 56.0)
        var x2 := cos(angle2) * radius2
        var z2 := sin(angle2) * radius2
        var pos2 := Vector3(x2, ground_y(x2, z2) - 0.03, z2)
        if not _is_clear_spot(pos2, 3.5) or _in_start_corridor(pos2) or Vector2(pos2.x - 1.8, pos2.z - 7.2).length() < 14.0 or (pos2.x > 12.0 and pos2.z > -22.0):
            continue
        var rs := rng.randf_range(1.2, 3.2)
        scatter["rock_xf"].append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * rs), pos2))
        _add_obstacle(pos2, 0.42 * rs)

    for i in range(36):
        var mound_angle := rng.randf_range(0.0, TAU)
        var mound_radius := rng.randf_range(6.0, 54.0)
        var mound_x := cos(mound_angle) * mound_radius
        var mound_z := sin(mound_angle) * mound_radius
        var mound_pos := Vector3(mound_x, ground_y(mound_x, mound_z) - 0.10, mound_z)
        if _in_start_corridor(mound_pos) or Vector2(mound_pos.x - 1.8, mound_pos.z - 7.2).length() < 10.0:
            continue
        var mound_r := rng.randf_range(0.5, 1.0)
        scatter["sph_xf"].append(Transform3D(Basis().scaled(Vector3(mound_r * 1.4, mound_r * 0.50, mound_r * 1.4)), mound_pos))
        scatter["sph_col"].append(Color(0.74, 0.82, 0.93))

    var mountain_xf: Array = []
    var mountain_col: Array = []
    for i in range(11):
        var angle3 := TAU * float(i) / 11.0 + 0.22
        var mx := cos(angle3) * 70.0
        var mz := sin(angle3) * 70.0
        var mountain_height := rng.randf_range(14.0, 22.0)
        var mountain_radius := rng.randf_range(12.0, 20.0)
        mountain_xf.append(Transform3D(Basis().scaled(Vector3(mountain_radius, mountain_height, mountain_radius)), Vector3(mx, ground_y(mx, mz) + mountain_height * 0.22, mz)))
        mountain_col.append(Color(0.42, 0.50, 0.64))
        mountain_xf.append(Transform3D(Basis().scaled(Vector3(mountain_radius * 0.62, mountain_height * 0.72, mountain_radius * 0.62)), Vector3(mx + mountain_radius * 0.52, ground_y(mx, mz) + mountain_height * 0.18, mz - 3.0)))
        mountain_col.append(Color(0.42, 0.50, 0.64))
        _add_obstacle(Vector3(mx, ground_y(mx, mz), mz), mountain_radius * 0.75)
        _add_obstacle(Vector3(mx + mountain_radius * 0.52, ground_y(mx, mz), mz - 3.0), mountain_radius * 0.45)
    var mountain_mesh := CylinderMesh.new()
    mountain_mesh.top_radius = 0.0
    mountain_mesh.bottom_radius = 1.0
    mountain_mesh.height = 1.0
    mountain_mesh.radial_segments = 12
    var mountain_mat := StandardMaterial3D.new()
    mountain_mat.vertex_color_use_as_albedo = true
    mountain_mat.roughness = 0.95
    mountain_mesh.material = mountain_mat
    _build_simple_multimesh(mountain_mesh, mountain_xf, mountain_col, "MountainRange", true)

    # Distant ruined skyline and cracked moon give the start view the same
    # depth cues as the reference screenshots without copying any original art.
    var facade_mat := StandardMaterial3D.new()
    facade_mat.albedo_texture = _facade_texture()
    facade_mat.roughness = 0.92
    var sky_facade_xf: Array = []
    var sky_plain_xf: Array = []
    var sky_plain_col: Array = []
    var sky_sph_xf: Array = []
    var sky_sph_col: Array = []
    for i in range(16):
        var bx := -92.0 + float(i) * 3.4 + rng.randf_range(-1.0, 1.0)
        var bz := -72.0 + rng.randf_range(-4.0, 5.0)
        var bh := rng.randf_range(12.0, 22.0)
        var bw := rng.randf_range(1.8, 3.2)
        var by := ground_y(bx, bz)
        if i == 5:
            bh *= 0.45
        var tower_color := Color(0.15, 0.23, 0.38)
        var tower_euler := Vector3(0.0, rng.randf_range(-0.08, 0.08), rng.randf_range(-0.09, 0.09))
        sky_facade_xf.append(Transform3D(Basis.from_euler(tower_euler).scaled(Vector3(bw, bh, bw)), Vector3(bx, by + bh * 0.5, bz)))
        if bx > WORLD_MIN_X + 2.0 and bx < WORLD_MAX_X - 2.0 and bz > WORLD_MIN_Z + 2.0 and bz < WORLD_MAX_Z - 2.0:
            _add_obstacle(Vector3(bx, by, bz), bw * 0.85)
        sky_plain_xf.append(Transform3D(Basis().scaled(Vector3(bw + 0.18, 0.18, bw + 0.18)), Vector3(bx, by + bh + 0.08, bz)))
        sky_plain_col.append(Color(0.55, 0.64, 0.78))
        for wy in range(4):
            var win_y := by + bh * (0.18 + float(wy) * 0.20)
            for wx in range(3):
                sky_plain_xf.append(Transform3D(Basis().scaled(Vector3(bw * 0.20, bh * 0.11, 0.10)), Vector3(bx - bw * 0.28 + float(wx) * bw * 0.28, win_y, bz + bw * 0.5 + 0.06)))
                sky_plain_col.append(Color(0.05, 0.09, 0.18))
        if i % 4 == 1:
            var extra_h1 := rng.randf_range(1.2, 2.4)
            sky_facade_xf.append(Transform3D(Basis().scaled(Vector3(bw * 0.55, extra_h1, bw * 0.5)), Vector3(bx - bw * 0.2, by + bh + extra_h1 * 0.5, bz)))
            var extra_h2 := rng.randf_range(0.8, 1.6)
            sky_facade_xf.append(Transform3D(Basis().scaled(Vector3(bw * 0.4, extra_h2, bw * 0.45)), Vector3(bx + bw * 0.28, by + bh + extra_h2 * 0.5, bz + 0.3)))
        if i % 2 == 0:
            sky_plain_xf.append(Transform3D(Basis(Vector3(0.0, 0.0, 1.0), rng.randf_range(-0.45, 0.45)).scaled(Vector3(bw * 1.15, 0.55, bw * 0.85)), Vector3(bx + bw * 0.25, by + bh + 0.65, bz)))
            sky_plain_col.append(Color(0.20, 0.30, 0.48))
            sky_sph_xf.append(Transform3D(Basis().scaled(Vector3(bw * 0.65, bw * 0.225, bw * 0.5)), Vector3(bx + bw * 0.4, by + 0.25, bz + bw * 0.7)))
            sky_sph_col.append(Color(0.20, 0.26, 0.38))
            add_sphere(world, bw * 0.34, Vector3(bx - bw * 0.3, by + 0.18, bz + bw * 0.85), Color(0.26, 0.32, 0.44), Vector3(1.2, 0.4, 1.0))
        if i % 2 == 0:
            add_cylinder(world, 0.09, 0.09, 3.4, Vector3(bx, by + bh + 2.2, bz), Color(0.18, 0.28, 0.46))
    for i in range(11):
        var fx := -100.0 + float(i) * 4.8 + rng.randf_range(-1.5, 1.5)
        var fz := -92.0 + rng.randf_range(-3.0, 3.0)
        var fh := rng.randf_range(8.0, 16.0)
        var fw := rng.randf_range(3.0, 5.4)
        var fy := ground_y(fx, fz)
        sky_facade_xf.append(Transform3D(Basis(Vector3(0.0, 0.0, 1.0), rng.randf_range(-0.04, 0.04)).scaled(Vector3(fw, fh, fw)), Vector3(fx, fy + fh * 0.5, fz)))
        if fx > WORLD_MIN_X + 2.0 and fx < WORLD_MAX_X - 2.0 and fz > WORLD_MIN_Z + 2.0 and fz < WORLD_MAX_Z - 2.0:
            _add_obstacle(Vector3(fx, fy, fz), fw * 0.85)
        sky_plain_xf.append(Transform3D(Basis().scaled(Vector3(fw + 0.2, 0.25, fw + 0.2)), Vector3(fx, fy + fh + 0.10, fz)))
        sky_plain_col.append(Color(0.50, 0.60, 0.74))
        if i % 3 == 0:
            sky_plain_xf.append(Transform3D(Basis(Vector3(0.0, 0.0, 1.0), rng.randf_range(-0.35, 0.35)).scaled(Vector3(fw * 1.1, 0.5, fw * 0.8)), Vector3(fx + 0.4, fy + fh + 0.7, fz)))
            sky_plain_col.append(Color(0.40, 0.50, 0.66))
    var sky_box_mesh := BoxMesh.new()
    sky_box_mesh.size = Vector3.ONE
    sky_box_mesh.material = facade_mat
    _build_simple_multimesh(sky_box_mesh, sky_facade_xf, [], "SkylineTowers", false)
    var sky_plain_mesh := BoxMesh.new()
    sky_plain_mesh.size = Vector3.ONE
    var sky_plain_mat := StandardMaterial3D.new()
    sky_plain_mat.vertex_color_use_as_albedo = true
    sky_plain_mat.roughness = 0.92
    sky_plain_mesh.material = sky_plain_mat
    _build_simple_multimesh(sky_plain_mesh, sky_plain_xf, sky_plain_col, "SkylineDetails", true)
    var sky_sph_mesh := SphereMesh.new()
    sky_sph_mesh.radius = 1.0
    sky_sph_mesh.height = 2.0
    sky_sph_mesh.radial_segments = 10
    sky_sph_mesh.rings = 5
    sky_sph_mesh.material = sky_plain_mat
    _build_simple_multimesh(sky_sph_mesh, sky_sph_xf, sky_sph_col, "SkylineRubble", true)
    var spire_x := -18.0
    var spire_z := -72.0
    var spire_y := ground_y(spire_x, spire_z)
    var spire_base := add_box(world, Vector3(4.2, 13.0, 4.2), Vector3(spire_x, spire_y + 6.5, spire_z), Color(0.13, 0.21, 0.36))
    spire_base.material_override = facade_mat
    add_cone(world, 2.4, 8.0, Vector3(spire_x, spire_y + 17.0, spire_z), Color(0.16, 0.26, 0.42))
    add_box(world, Vector3(4.5, 0.45, 4.5), Vector3(spire_x, spire_y + 12.6, spire_z), Color(0.52, 0.62, 0.76))
    add_cylinder(world, 0.08, 0.08, 4.0, Vector3(spire_x, spire_y + 22.5, spire_z), Color(0.10, 0.16, 0.28))
    add_box(world, Vector3(1.6, 0.08, 0.08), Vector3(spire_x, spire_y + 23.2, spire_z), Color(0.10, 0.16, 0.28))
    add_box(world, Vector3(0.08, 0.08, 1.6), Vector3(spire_x, spire_y + 23.2, spire_z), Color(0.10, 0.16, 0.28))
    _add_obstacle(Vector3(spire_x, spire_y, spire_z), 2.6)
    var spire_beacon := add_sphere(world, 0.16, Vector3(spire_x, spire_y + 24.6, spire_z), COL_DANGER)
    spire_beacon.material_override = material_for(COL_DANGER, 0.4, 0.0, 2.2)
    var moon_pos := Vector3(30.0, 25.0, -96.0)
    var moon := add_sphere(world, 10.5, moon_pos, Color(0.88, 0.92, 0.97))
    var moon_mat := StandardMaterial3D.new()
    var moon_tex := _moon_texture()
    moon_mat.albedo_texture = moon_tex
    moon_mat.emission_enabled = false
    moon_mat.emission_texture = moon_tex
    moon_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    moon_mat.disable_fog = true
    moon_mat.albedo_color = Color(1.0, 1.0, 1.0)
    moon_mat.emission_energy_multiplier = 0.60
    moon_mat.roughness = 0.8
    moon.material_override = moon_mat
    moon.rotation.y = 2.4
    moon.name = "CrackedMoon"
    var halo := Sprite3D.new()
    halo.texture = _glow_texture()
    halo.modulate = Color(1.0, 0.85, 0.65, 0.35)
    halo.pixel_size = 0.22
    halo.position = moon_pos
    world.add_child(halo)
    var crack_mat := StandardMaterial3D.new()
    crack_mat.albedo_color = Color(0.95, 0.45, 0.08)
    crack_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    crack_mat.disable_fog = true
    for i in range(12):
        var crack_x := rng.randf_range(-6.5, 2.5)
        var crack_y := rng.randf_range(-6.5, 2.5)
        var crack_z := sqrt(maxf(1.0, 110.25 - crack_x * crack_x - crack_y * crack_y)) + 0.18
        var crack := add_box(world, Vector3(rng.randf_range(1.0, 1.8), 0.18, 0.18), moon_pos + Vector3(crack_x, crack_y, crack_z), Color(0.82, 0.24, 0.02))
        crack.material_override = crack_mat
        crack.rotation.z = rng.randf_range(-1.1, 1.1)
    var fog_mat := StandardMaterial3D.new()
    fog_mat.albedo_color = Color(0.85, 0.90, 0.97, 0.45)
    fog_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    fog_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    fog_mat.disable_fog = true
    for i in range(7):
        var bank_x := -36.0 + float(i) * 12.0 + rng.randf_range(-3.0, 3.0)
        var bank_z := rng.randf_range(-72.0, -52.0)
        var bank := add_sphere(world, rng.randf_range(6.0, 10.0), Vector3(bank_x, ground_y(bank_x, bank_z) + 1.6, bank_z), Color(0.85, 0.90, 0.97), Vector3(1.6, 0.34, 1.0))
        bank.material_override = fog_mat
        bank.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _build_pine_multimeshes(pine_data)
    _build_scatter_multimeshes(scatter)
    _build_regional_scenery()

func _label3d(parent: Node, text: String, pos: Vector3, color := COL_TEXT) -> Label3D:
    var label := Label3D.new()
    label.text = text
    label.font_size = 58
    label.pixel_size = 0.0075
    label.modulate = Color(color.r, color.g, color.b, 0.82)
    label.outline_size = 8
    label.outline_modulate = Color(0.02, 0.04, 0.06, 0.85)
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.no_depth_test = false
    label.position = pos
    parent.add_child(label)
    return label

func _build_cabin_visual(parent: Node, origin: Vector3, scale_value: float, rotation_y: float, repaired: bool) -> Node3D:
    var cabin := Node3D.new()
    cabin.position = origin
    cabin.rotation.y = rotation_y
    parent.add_child(cabin)
    var s := scale_value
    var span := 3.0 * s
    var wall_h := 1.08 * s
    var half_span := span * 0.5
    for corner_x2 in [-half_span, half_span]:
        for corner_z2 in [-half_span, half_span]:
            var corner_off := Vector3(corner_x2, 0.0, corner_z2).rotated(Vector3.UP, rotation_y)
            _add_obstacle(origin + corner_off, 0.85)
    var log_a := Color(0.34, 0.24, 0.16)
    var log_b := Color(0.43, 0.31, 0.21)
    var snow_tint := Color(0.94, 0.97, 1.0)
    add_box(cabin, Vector3(span + 0.9 * s, 0.22 * s, span + 0.9 * s), Vector3(0.0, 0.11 * s, 0.0), Color(0.84, 0.90, 0.96))
    add_box(cabin, Vector3(span, 0.16 * s, span), Vector3(0.0, 0.24 * s, 0.0), Color(0.42, 0.30, 0.20))
    for corner_x in [-half_span, half_span]:
        for corner_z in [-half_span, half_span]:
            add_cylinder(cabin, 0.14 * s, 0.16 * s, wall_h, Vector3(corner_x, wall_h * 0.5 + 0.2 * s, corner_z), Color(0.36, 0.27, 0.19))
    if repaired:
        add_box(cabin, Vector3(span, wall_h, 0.16 * s), Vector3(0.0, wall_h * 0.5 + 0.25 * s, -half_span + 0.06 * s), log_a)
        add_box(cabin, Vector3(0.16 * s, wall_h, span), Vector3(-half_span + 0.06 * s, wall_h * 0.5 + 0.25 * s, 0.0), log_a)
        add_box(cabin, Vector3(0.16 * s, wall_h, span), Vector3(half_span - 0.06 * s, wall_h * 0.5 + 0.25 * s, 0.0), log_a)
        add_box(cabin, Vector3(span * 0.36, wall_h, 0.16 * s), Vector3(-half_span * 0.62, wall_h * 0.5 + 0.25 * s, half_span - 0.06 * s), log_a)
        add_box(cabin, Vector3(span * 0.36, wall_h, 0.16 * s), Vector3(half_span * 0.62, wall_h * 0.5 + 0.25 * s, half_span - 0.06 * s), log_a)
        for i in range(6):
            var y := 0.45 * s + float(i) * (wall_h / 6.0)
            var log_color: Color = log_a if i % 2 == 0 else log_b
            add_cylinder(cabin, 0.085 * s, 0.085 * s, span, Vector3(0.0, y, -half_span + 0.14 * s), log_color, Vector3(0.0, 0.0, PI * 0.5))
            add_cylinder(cabin, 0.085 * s, 0.085 * s, span, Vector3(-half_span + 0.14 * s, y, 0.0), log_color, Vector3(PI * 0.5, 0.0, 0.0))
            add_cylinder(cabin, 0.085 * s, 0.085 * s, span, Vector3(half_span - 0.14 * s, y, 0.0), log_color, Vector3(PI * 0.5, 0.0, 0.0))
            add_cylinder(cabin, 0.085 * s, 0.085 * s, span * 0.36, Vector3(-half_span * 0.62, y, half_span - 0.14 * s), log_color, Vector3(0.0, 0.0, PI * 0.5))
            add_cylinder(cabin, 0.085 * s, 0.085 * s, span * 0.36, Vector3(half_span * 0.62, y, half_span - 0.14 * s), log_color, Vector3(0.0, 0.0, PI * 0.5))
        var door := add_box(cabin, Vector3(0.95 * s, 1.85 * s, 0.12 * s), Vector3(0.52 * s, 0.95 * s, half_span + 0.08 * s), Color(0.30, 0.22, 0.16))
        door.rotation.y = -0.55
        var win_mat := material_for(Color(1.0, 0.72, 0.32), 0.35, 0.0, 1.7)
        var win_l := add_box(cabin, Vector3(0.08 * s, 0.55 * s, 0.85 * s), Vector3(-half_span - 0.04 * s, 1.05 * s, 0.0), Color(1.0, 0.72, 0.32))
        win_l.material_override = win_mat
        var win_r := add_box(cabin, Vector3(0.08 * s, 0.55 * s, 0.85 * s), Vector3(half_span + 0.04 * s, 1.05 * s, 0.0), Color(1.0, 0.72, 0.32))
        win_r.material_override = win_mat
        var roof_a := add_box(cabin, Vector3(span + 0.85 * s, 0.18 * s, 2.05 * s), Vector3(0.0, wall_h + 0.58 * s, -0.80 * s), snow_tint)
        roof_a.rotation.x = -0.60
        var roof_b := add_box(cabin, Vector3(span + 0.85 * s, 0.18 * s, 2.05 * s), Vector3(0.0, wall_h + 0.58 * s, 0.80 * s), snow_tint)
        roof_b.rotation.x = 0.60
        add_box(cabin, Vector3(span + 0.75 * s, 0.18 * s, 0.38 * s), Vector3(0.0, wall_h + 1.12 * s, 0.0), snow_tint)
        add_box(cabin, Vector3(0.42 * s, 0.85 * s, 0.42 * s), Vector3(1.15 * s, wall_h + 1.05 * s, -0.55 * s), COL_STONE)
        add_box(cabin, Vector3(0.55 * s, 0.16 * s, 0.55 * s), Vector3(1.15 * s, wall_h + 1.55 * s, -0.55 * s), snow_tint)
        add_model(cabin, "lantern", Vector3(half_span + 0.45 * s, 0.0, half_span + 0.35 * s), s * 0.9, 0.4)
    else:
        add_box(cabin, Vector3(span, wall_h, 0.16 * s), Vector3(0.0, wall_h * 0.5 + 0.25 * s, -half_span + 0.06 * s), log_a)
        add_box(cabin, Vector3(0.16 * s, wall_h, span), Vector3(-half_span + 0.06 * s, wall_h * 0.5 + 0.25 * s, 0.0), log_a)
        for i in range(6):
            var y2 := 0.45 * s + float(i) * (wall_h / 6.0)
            var log_color2: Color = log_a if i % 2 == 0 else log_b
            add_cylinder(cabin, 0.085 * s, 0.085 * s, span, Vector3(0.0, y2, -half_span + 0.14 * s), log_color2, Vector3(0.0, 0.0, PI * 0.5))
            add_cylinder(cabin, 0.085 * s, 0.085 * s, span, Vector3(-half_span + 0.14 * s, y2, 0.0), log_color2, Vector3(PI * 0.5, 0.0, 0.0))
        var broken_roof := add_box(cabin, Vector3(span * 0.82, 0.16 * s, 1.85 * s), Vector3(-0.35 * s, wall_h + 0.32 * s, -0.55 * s), snow_tint)
        broken_roof.rotation = Vector3(-0.48, 0.12, 0.08)
        add_box(cabin, Vector3(1.1 * s, 0.22 * s, 0.35 * s), Vector3(0.9 * s, 0.28 * s, half_span + 0.4 * s), log_b, Vector3(0.0, 0.5, 0.0))
        add_box(cabin, Vector3(0.8 * s, 0.2 * s, 0.3 * s), Vector3(-half_span * 0.4, 0.25 * s, half_span + 0.55 * s), log_a, Vector3(0.0, -0.3, 0.0))
    add_model(cabin, "bed", Vector3(-0.85 * s, 0.30 * s, -0.85 * s), s * 1.35, 0.2)
    return cabin

func _make_wreck(parent: Node, pos: Vector3, rot_y: float) -> Node3D:
    var node := Node3D.new()
    node.position = pos
    node.rotation.y = rot_y
    parent.add_child(node)
    var rust := Color(0.45, 0.34, 0.28)
    var dark := Color(0.20, 0.23, 0.26)
    add_box(node, Vector3(1.5, 0.75, 3.6), Vector3(0.0, 0.62, 0.0), rust)
    add_box(node, Vector3(1.35, 0.65, 1.45), Vector3(0.0, 1.22, -0.35), dark)
    add_box(node, Vector3(1.7, 0.22, 3.8), Vector3(0.0, 1.08, 0.0), COL_SNOW)
    add_box(node, Vector3(1.25, 0.42, 0.9), Vector3(0.0, 1.55, -0.35), Color(0.35, 0.50, 0.62))
    for sx in [-0.78, 0.78]:
        for sz in [-1.25, 1.25]:
            var wheel := add_cylinder(node, 0.36, 0.36, 0.22, Vector3(sx, 0.36, sz), COL_DARK, Vector3(0.0, 0.0, PI * 0.5))
            wheel.name = "WreckWheel"
    add_box(node, Vector3(1.3, 0.35, 0.25), Vector3(0.0, 0.55, 1.95), COL_SCRAP, Vector3(0.0, 0.0, 0.15))
    return node

func _make_table(parent: Node, pos: Vector3, rot_y: float) -> Node3D:
    var node := Node3D.new()
    node.position = pos
    node.rotation.y = rot_y
    parent.add_child(node)
    add_box(node, Vector3(1.9, 0.12, 0.9), Vector3(0.0, 0.92, 0.0), COL_WOOD)
    for sx in [-0.8, 0.8]:
        for sz in [-0.32, 0.32]:
            add_box(node, Vector3(0.12, 0.9, 0.12), Vector3(sx, 0.45, sz), COL_WOOD)
    add_box(node, Vector3(0.55, 0.18, 0.35), Vector3(-0.45, 1.08, 0.0), COL_SCRAP)
    add_cylinder(node, 0.03, 0.03, 0.7, Vector3(0.42, 1.08, 0.12), COL_WOOD, Vector3(0.0, 0.0, 1.15))
    return node

func _make_campfire(parent: Node, pos: Vector3, lit: bool) -> Node3D:
    var node := Node3D.new()
    node.position = pos
    parent.add_child(node)
    add_model(node, "campfire_logs", Vector3(0.0, 0.06, 0.0), 3.2, rng.randf_range(0.0, TAU))
    for i in range(8):
        var a := TAU * float(i) / 8.0
        add_sphere(node, 0.16, Vector3(cos(a) * 0.55, 0.10, sin(a) * 0.55), COL_STONE, Vector3(1.0, 0.65, 1.0))
    if lit:
        var flame_mat := material_for(COL_EMBER, 0.55, 0.0, 2.2)
        var flame := add_cone(node, 0.30, 0.85, Vector3(0.0, 0.55, 0.0), COL_EMBER)
        flame.material_override = flame_mat
        var inner := add_cone(node, 0.16, 0.55, Vector3(0.05, 0.48, 0.04), Color(1.0, 0.82, 0.42))
        inner.material_override = material_for(Color(1.0, 0.82, 0.42), 0.5, 0.0, 2.6)
    return node

func _make_brazier(parent: Node, pos: Vector3) -> Node3D:
    var node := Node3D.new()
    node.position = pos
    parent.add_child(node)
    add_cylinder(node, 0.12, 0.18, 0.75, Vector3(0.0, 0.38, 0.0), COL_SCRAP)
    add_cylinder(node, 0.48, 0.30, 0.28, Vector3(0.0, 0.85, 0.0), COL_DARK)
    var flame := add_cone(node, 0.24, 0.55, Vector3(0.0, 1.15, 0.0), COL_EMBER)
    flame.material_override = material_for(COL_EMBER, 0.55, 0.0, 2.0)
    return node

func _build_regional_scenery() -> void:
    var route_xf: Array = []
    var route_col: Array = []
    var route_origins := [Vector2(0.0, 4.0), Vector2(-49.0, -41.0), Vector2(49.0, -35.0), Vector2(41.0, 49.0), Vector2(-44.0, 44.0)]
    var regional_cursor := 0
    for landmark_v in REGIONAL_LANDMARKS:
        var landmark: Dictionary = landmark_v
        var anchor_pos: Vector3 = landmark["pos"]
        var x: float = anchor_pos.x
        var z: float = anchor_pos.z
        var y: float = ground_y(x, z)
        var pos := Vector3(x, y, z)
        var kind := str(landmark.get("kind", "landmark"))
        var id := str(landmark["id"])
        var name := _regional_name(id, str(landmark["name"]))
        var marker := _label3d(world, name, pos + Vector3(0.0, 6.0, 0.0), Color(0.82, 0.91, 1.0, 1.0))
        marker.name = "RegionalLandmarkLabel_%s" % id
        add_cylinder(world, 1.15, 1.25, 0.22, pos + Vector3(0.0, 0.11, 0.0), COL_STONE)
        _add_obstacle(pos, 1.1)
        match kind:
            "forest":
                for tree_i in range(8):
                    var ang := TAU * float(tree_i) / 8.0
                    var tx := x + cos(ang) * rng.randf_range(5.0, 14.0)
                    var tz := z + sin(ang) * rng.randf_range(5.0, 14.0)
                    _make_snow_pine(world, Vector3(tx, ground_y(tx, tz) - 0.04, tz), rng.randf_range(1.3, 2.4), rng.randf_range(0.0, TAU))
                add_box(world, Vector3(3.0, 1.6, 2.0), pos + Vector3(0.0, 0.8, -4.0), COL_WOOD)
                _add_obstacle(pos + Vector3(0.0, 0.0, -4.0), 1.8)
            "research":
                add_box(world, Vector3(5.0, 2.4, 4.0), pos + Vector3(0.0, 1.2, 0.0), Color(0.45, 0.52, 0.58))
                add_cylinder(world, 0.12, 0.18, 5.0, pos + Vector3(1.8, 2.5, -1.8), COL_SCRAP)
                add_sphere(world, 0.25, pos + Vector3(1.8, 5.1, -1.8), Color(0.95, 0.35, 0.22))
                _add_obstacle(pos, 3.0)
            "ruins":
                for ruin_i in range(4):
                    var rang := PI * float(ruin_i)
                    add_box(world, Vector3(0.45, rng.randf_range(1.8, 4.0), 0.45), pos + Vector3(cos(rang) * 3.0, 1.2, sin(rang) * 3.0), COL_STONE)
                add_box(world, Vector3(5.0, 0.35, 1.0), pos + Vector3(0.0, 2.5, 0.0), COL_STONE)
                _add_obstacle(pos + Vector3(3.0, 0.0, 0.0), 0.7)
                _add_obstacle(pos + Vector3(-3.0, 0.0, 0.0), 0.7)
            "industrial":
                add_box(world, Vector3(5.5, 2.0, 3.4), pos + Vector3(0.0, 1.0, 0.0), Color(0.35, 0.39, 0.42))
                add_cylinder(world, 0.45, 0.55, 4.0, pos + Vector3(2.0, 2.0, 1.5), COL_SCRAP)
                add_cone(world, 0.6, 0.8, pos + Vector3(2.0, 4.2, 1.5), COL_SNOW)
                _add_obstacle(pos, 3.2)
            "mountain":
                add_cone(world, 5.0, 4.0, pos + Vector3(0.0, 2.0, -3.0), COL_STONE)
                add_cone(world, 3.0, 2.8, pos + Vector3(3.5, 1.4, 1.5), COL_STONE)
                _add_obstacle(pos + Vector3(0.0, 0.0, -3.0), 3.5)
            "valley":
                add_box(world, Vector3(4.0, 1.0, 3.0), pos + Vector3(0.0, 0.5, 0.0), COL_WOOD)
                for valley_i in range(6):
                    var vang := TAU * float(valley_i) / 6.0
                    add_cone(world, 0.35, 1.2, pos + Vector3(cos(vang) * 4.0, 0.6, sin(vang) * 4.0), Color(0.18, 0.27, 0.24))
            "lake":
                var ice := add_cylinder(world, 7.5, 7.5, 0.04, pos + Vector3(0.0, 0.03, 0.0), COL_ICE)
                ice.name = "RegionalFrozenLake"
            "wind":
                for wind_i in range(3):
                    add_box(world, Vector3(8.0, 0.10, 0.18), pos + Vector3(0.0, 0.35 + float(wind_i) * 0.45, float(wind_i - 1) * 1.4), COL_SCRAP)
                _add_obstacle(pos, 2.0)
            "safe":
                add_box(world, Vector3(3.2, 1.8, 3.0), pos + Vector3(4.0, 0.9, 3.0), COL_WOOD)
                _add_obstacle(pos + Vector3(4.0, 0.0, 3.0), 2.0)
                _make_campfire(world, pos + Vector3(-2.0, 0.03, -1.5), true)
                _add_obstacle(pos + Vector3(-2.0, 0.0, -1.5), 0.8)
            "mission":
                _make_radio_tower(world, pos)
                _add_obstacle(pos, 1.0)
            "cave":
                add_cone(world, 5.5, 4.5, pos + Vector3(0.0, 1.0, -3.0), COL_STONE)
                add_cone(world, 4.0, 3.4, pos + Vector3(4.0, 0.8, 2.0), COL_STONE)
                _add_obstacle(pos + Vector3(0.0, 0.0, -3.0), 3.5)
                _add_obstacle(pos + Vector3(4.0, 0.0, 2.0), 2.5)
        var route_start: Vector2 = route_origins[posmod(regional_cursor, route_origins.size())]
        var route_target := Vector2(x, z)
        for route_i in range(18):
            var rt := float(route_i + 1) / 20.0
            var along := route_start.lerp(route_target, rt)
            var rx := along.x
            var rz := along.y
            route_xf.append(Transform3D(Basis().scaled(Vector3(0.24, 0.045, 0.24)), Vector3(rx, ground_y(rx, rz) + 0.12, rz)))
            route_col.append(Color(0.45, 0.56, 0.72))
        regional_cursor += 1
    if not route_xf.is_empty():
        _build_regional_routes({"sph_xf": route_xf, "sph_col": route_col})

func _build_regional_routes(route_scatter: Dictionary) -> void:
    var sphere_mesh := SphereMesh.new()
    sphere_mesh.radius = 1.0
    sphere_mesh.height = 1.0
    sphere_mesh.radial_segments = 8
    sphere_mesh.rings = 4
    var mat := StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo = true
    mat.roughness = 0.9
    sphere_mesh.material = mat
    _build_simple_multimesh(sphere_mesh, route_scatter["sph_xf"], route_scatter["sph_col"], "RegionalRoutes", false)

func _make_tent(parent: Node, pos: Vector3, rot_y: float, color: Color) -> Node3D:
    var node := Node3D.new()
    node.position = pos
    node.rotation.y = rot_y
    parent.add_child(node)
    add_cone(node, 1.35, 1.8, Vector3(0.0, 0.9, 0.0), color)
    add_cylinder(node, 0.035, 0.035, 2.25, Vector3(0.0, 1.12, 0.0), COL_WOOD)
    add_cone(node, 1.18, 0.55, Vector3(0.0, 1.82, 0.0), COL_SNOW)
    return node

func _make_radio_tower(parent: Node, pos: Vector3) -> Node3D:
    var node := Node3D.new()
    node.position = pos
    parent.add_child(node)
    for sx in [-0.55, 0.55]:
        for sz in [-0.55, 0.55]:
            add_cylinder(node, 0.07, 0.09, 5.2, Vector3(sx, 2.6, sz), COL_SCRAP)
    for y in [1.2, 2.5, 3.8, 5.0]:
        add_box(node, Vector3(1.35, 0.09, 0.09), Vector3(0.0, y, -0.55), COL_SCRAP)
        add_box(node, Vector3(1.35, 0.09, 0.09), Vector3(0.0, y, 0.55), COL_SCRAP)
        add_box(node, Vector3(0.09, 0.09, 1.3), Vector3(-0.55, y, 0.0), COL_SCRAP)
        add_box(node, Vector3(0.09, 0.09, 1.3), Vector3(0.55, y, 0.0), COL_SCRAP)
    var dish := add_sphere(node, 0.85, Vector3(0.0, 4.7, -0.55), Color(0.78, 0.84, 0.90), Vector3(1.0, 0.28, 1.0))
    dish.rotation.x = -0.7
    var beacon_mat := material_for(COL_DANGER, 0.4, 0.0, 2.4)
    var beacon := add_sphere(node, 0.13, Vector3(0.0, 5.45, 0.0), COL_DANGER)
    beacon.material_override = beacon_mat
    return node

func _build_zones() -> void:
    for zone_v in zones:
        var zone: Dictionary = zone_v
        var center: Vector3 = zone["pos"]
        var base_y := float(zone["base_y"])
        var label_pos := center + Vector3(0.0, base_y + 5.2, 0.0)
        var zone_label := _label3d(world, str(zone["name"]), label_pos)
        zone_label.visible = false
        zone["label"] = zone_label

    var glade := _zone_pos("glade")
    var glade_y := ground_y(glade.x, glade.z)
    _build_cabin_visual(world, Vector3(glade.x + 10.0, ground_y(glade.x + 10.0, glade.z - 18.0), glade.z - 18.0), 2.2, 0.5, false)
    _make_campfire(world, Vector3(glade.x + 5.5, glade_y + 0.03, glade.z - 4.0), false)
    _make_table(world, Vector3(glade.x + 8.5, ground_y(glade.x + 8.5, glade.z - 7.0), glade.z - 7.0), -0.4)
    stations.append({"kind": "workbench", "pos": Vector3(glade.x + 8.5, glade_y, glade.z - 7.0), "radius": 3.0})
    stations.append({"kind": "cooking", "pos": Vector3(glade.x + 5.5, glade_y, glade.z - 4.0), "radius": 3.2})
    stations.append({"kind": "bed", "pos": Vector3(glade.x + 10.0, ground_y(glade.x + 10.0, glade.z - 18.0), glade.z - 18.0), "radius": 3.4})
    stations.append({"kind": "radio", "pos": Vector3(glade.x - 2.6, glade_y, glade.z + 2.2), "radius": 2.8})
    add_box(world, Vector3(1.0, 0.65, 0.55), Vector3(glade.x - 2.6, glade_y + 0.45, glade.z + 2.2), COL_SCRAP)
    add_cylinder(world, 0.035, 0.035, 1.5, Vector3(glade.x - 2.6, glade_y + 1.15, glade.z + 2.2), COL_SCRAP)
    merchant_pos = Vector3(glade.x + 6.0, ground_y(glade.x + 6.0, glade.z - 8.0), glade.z - 8.0)
    var merchant_post := Node3D.new()
    merchant_post.position = merchant_pos
    merchant_post.rotation.y = 0.4
    world.add_child(merchant_post)
    add_box(merchant_post, Vector3(2.2, 0.12, 0.9), Vector3(0.0, 1.05, 0.0), COL_WOOD)
    for mx in [-0.95, 0.95]:
        add_cylinder(merchant_post, 0.045, 0.055, 2.3, Vector3(mx, 1.15, -0.35), COL_WOOD)
    add_box(merchant_post, Vector3(2.4, 0.06, 1.1), Vector3(0.0, 2.32, -0.1), Color(0.55, 0.32, 0.20))
    add_box(merchant_post, Vector3(0.5, 0.4, 0.5), Vector3(-0.6, 0.35, 0.3), COL_SCRAP)
    add_sphere(merchant_post, 0.22, Vector3(0.7, 1.3, 0.1), Color(0.75, 0.65, 0.45))
    stations.append({"kind": "merchant", "pos": merchant_pos, "radius": 3.2})
    for i in range(4):
        var fence_pos := Vector3(glade.x - 5.0 + float(i) * 1.05, glade_y + 0.03, glade.z + 4.2)
        add_model(world, "fence", fence_pos, 1.3, 0.1 * float(i))
    var wreck_pos := Vector3(glade.x - 16.0, ground_y(glade.x - 16.0, glade.z - 14.0), glade.z - 14.0)
    _make_wreck(world, wreck_pos, 0.55)
    _add_obstacle(wreck_pos, 1.7)
    var debris_spots := [
        Vector3(9.0, 0.0, -13.0), Vector3(-9.0, 0.0, -6.0), Vector3(10.0, 0.0, -9.0),
        Vector3(-3.5, 0.0, -7.5), Vector3(2.5, 0.0, -8.5), Vector3(-8.5, 0.0, 3.5),
    ]
    var debris_index := 0
    for debris_v in debris_spots:
        var drel: Vector3 = debris_v
        var dpos := Vector3(glade.x + drel.x, ground_y(glade.x + drel.x, glade.z + drel.z), glade.z + drel.z)
        if debris_index % 3 == 0:
            add_cylinder(world, 0.42, 0.42, 1.20, dpos + Vector3(0.0, 0.60, 0.0), COL_SCRAP)
            add_cylinder(world, 0.44, 0.44, 0.12, dpos + Vector3(0.0, 1.24, 0.0), COL_SNOW)
        elif debris_index % 3 == 1:
            add_box(world, Vector3(1.25, 0.90, 1.25), dpos + Vector3(0.0, 0.46, 0.0), COL_WOOD, Vector3(0.0, 0.4 * float(debris_index), 0.0))
            add_box(world, Vector3(1.35, 0.18, 1.35), dpos + Vector3(0.0, 1.00, 0.0), COL_SNOW, Vector3(0.0, 0.4 * float(debris_index), 0.0))
        else:
            add_cylinder(world, 0.22, 0.22, 2.0, dpos + Vector3(0.0, 0.26, 0.0), COL_WOOD, Vector3(0.0, 0.3 * float(debris_index), PI * 0.5))
            add_cylinder(world, 0.19, 0.19, 1.6, dpos + Vector3(0.25, 0.55, 0.15), COL_WOOD, Vector3(0.35, 0.2, PI * 0.48))
        _add_obstacle(dpos, 0.75)
        debris_index += 1
    var view_debris := [
        Vector3(-6.0, 0.0, -10.0), Vector3(7.0, 0.0, -14.0), Vector3(0.0, 0.0, -18.0),
        Vector3(-10.0, 0.0, -16.0), Vector3(12.0, 0.0, -20.0), Vector3(3.0, 0.0, -24.0),
        Vector3(-4.0, 0.0, -22.0), Vector3(9.0, 0.0, -9.0),
    ]
    var view_index := 0
    for rel_v in view_debris:
        var rel: Vector3 = rel_v
        var vp := Vector3(glade.x + rel.x, ground_y(glade.x + rel.x, glade.z + rel.z), glade.z + rel.z)
        if view_index % 3 == 0:
            add_cylinder(world, 0.24, 0.24, 2.4, vp + Vector3(0.0, 0.26, 0.0), Color(0.30, 0.21, 0.14), Vector3(0.0, 0.4 * float(view_index), PI * 0.5))
            add_cylinder(world, 0.20, 0.20, 1.8, vp + Vector3(0.3, 0.55, 0.2), Color(0.38, 0.27, 0.18), Vector3(0.3, 0.2, PI * 0.48))
        elif view_index % 3 == 1:
            add_sphere(world, 0.75, vp + Vector3(0.0, 0.30, 0.0), Color(0.34, 0.40, 0.46), Vector3(1.2, 0.55, 1.0))
            add_sphere(world, 0.38, vp + Vector3(0.55, 0.16, 0.25), Color(0.26, 0.32, 0.38), Vector3(1.0, 0.5, 1.0))
        else:
            add_cone(world, 0.75, 1.4, vp + Vector3(0.0, 0.70, 0.0), Color(0.18, 0.26, 0.24))
            add_sphere(world, 0.30, vp + Vector3(0.0, 1.02, 0.0), Color(0.92, 0.96, 1.0), Vector3(1.2, 0.4, 1.2))
        _add_obstacle(vp, 0.8)
        view_index += 1

    var plank_mat := StandardMaterial3D.new()
    plank_mat.albedo_texture = _plank_texture()
    plank_mat.roughness = 0.9
    var crate_spots := [Vector3(8.5, 0.0, -14.0), Vector3(8.5, 0.0, -14.0), Vector3(6.5, 0.0, -2.0), Vector3(-3.0, 0.0, 6.0), Vector3(12.0, 0.0, -10.0)]
    var crate_i := 0
    for crate_v in crate_spots:
        var cpos_v: Vector3 = crate_v
        var crate := RigidBody3D.new()
        crate.mass = 1.2
        var crate_mesh := MeshInstance3D.new()
        var crate_box := BoxMesh.new()
        crate_box.size = Vector3(0.9, 0.9, 0.9)
        crate_box.material = plank_mat
        crate_mesh.mesh = crate_box
        crate.add_child(crate_mesh)
        var crate_col := CollisionShape3D.new()
        var crate_shape := BoxShape3D.new()
        crate_shape.size = Vector3(0.9, 0.9, 0.9)
        crate_col.shape = crate_shape
        crate.add_child(crate_col)
        var lvl := 1.0 if crate_i == 1 else 0.0
        crate.position = Vector3(glade.x + cpos_v.x, ground_y(glade.x + cpos_v.x, glade.z + cpos_v.z) + 0.45 + lvl * 0.92, glade.z + cpos_v.z)
        crate.rotation.y = rng.randf_range(0.0, TAU)
        world.add_child(crate)
        physics_props.append(crate)
        crate_i += 1
    for barrel_v in [Vector3(7.5, 0.0, -5.0), Vector3(-3.5, 0.0, 6.5), Vector3(11.0, 0.0, -12.0)]:
        var bpos_v: Vector3 = barrel_v
        var barrel := RigidBody3D.new()
        barrel.mass = 2.5
        var barrel_mesh := MeshInstance3D.new()
        var barrel_cyl := CylinderMesh.new()
        barrel_cyl.top_radius = 0.32
        barrel_cyl.bottom_radius = 0.32
        barrel_cyl.height = 0.9
        barrel_cyl.radial_segments = 16
        barrel_cyl.material = material_for(Color(0.45, 0.30, 0.20), 0.8, 0.25)
        barrel_mesh.mesh = barrel_cyl
        barrel.add_child(barrel_mesh)
        var barrel_col := CollisionShape3D.new()
        var barrel_shape := CylinderShape3D.new()
        barrel_shape.radius = 0.32
        barrel_shape.height = 0.9
        barrel_col.shape = barrel_shape
        barrel.add_child(barrel_col)
        barrel.position = Vector3(glade.x + bpos_v.x, ground_y(glade.x + bpos_v.x, glade.z + bpos_v.z) + 0.45, glade.z + bpos_v.z)
        world.add_child(barrel)
        physics_props.append(barrel)
    var flag_base := Vector3(glade.x + 7.5, ground_y(glade.x + 7.5, glade.z - 15.5), glade.z - 15.5)
    add_cylinder(world, 0.035, 0.05, 4.6, flag_base + Vector3(0.0, 2.3, 0.0), COL_WOOD)
    var flag_parent := Node3D.new()
    flag_parent.position = flag_base + Vector3(0.0, 4.35, 0.0)
    flag_parent.rotation.y = 0.5
    world.add_child(flag_parent)
    var flag_prev: Node3D = flag_parent
    for seg in range(3):
        var seg_pivot := Node3D.new()
        seg_pivot.position = Vector3(0.55 if seg > 0 else 0.03, 0.0, 0.0)
        flag_prev.add_child(seg_pivot)
        add_box(seg_pivot, Vector3(0.55, 0.30, 0.02), Vector3(0.28, 0.0, 0.0), Color(0.60, 0.22, 0.16))
        flag_pivots.append(seg_pivot)
        flag_prev = seg_pivot

    var cave := _zone_pos("bone_cave")
    var cave_y := ground_y(cave.x, cave.z)
    for i in range(7):
        var cliff_pos := Vector3(cave.x - 4.0 + float(i) * 1.35, cave_y + 0.8, cave.z - 3.6)
        add_model(world, "cliff_block", cliff_pos, 3.4, float(i) * 0.22)
        _add_obstacle(cliff_pos, 1.8)
    for sx in [-3.6, 3.6]:
        var side_pos := Vector3(cave.x + sx, cave_y + 0.8, cave.z - 1.0)
        add_model(world, "cliff_block", side_pos, 3.2, 0.4)
        _add_obstacle(side_pos, 1.7)
    add_box(world, Vector3(4.8, 2.6, 0.35), Vector3(cave.x, cave_y + 1.3, cave.z - 2.2), Color(0.02, 0.03, 0.05))
    for i in range(6):
        var bone_pos := Vector3(cave.x - 2.0 + float(i) * 0.75, cave_y + 0.18, cave.z + 1.2 + sin(float(i)) * 0.7)
        add_cylinder(world, 0.05, 0.05, 0.8, bone_pos, Color(0.92, 0.90, 0.82), Vector3(PI * 0.5, 0.0, float(i) * 0.5))
        add_sphere(world, 0.11, bone_pos + Vector3(0.35, 0.0, 0.0), Color(0.92, 0.90, 0.82))

    var nomad := _zone_pos("nomad")
    var nomad_y := ground_y(nomad.x, nomad.z)
    _make_tent(world, Vector3(nomad.x - 3.0, nomad_y, nomad.z - 1.5), 0.4, Color(0.72, 0.55, 0.34))
    _make_tent(world, Vector3(nomad.x + 2.6, nomad_y, nomad.z + 1.8), -0.7, Color(0.48, 0.55, 0.52))
    _make_campfire(world, Vector3(nomad.x, nomad_y + 0.03, nomad.z), true)
    heat_sources.append({"pos": Vector3(nomad.x, nomad_y, nomad.z), "radius": 5.0, "kind": "campfire", "fuel": 100.0})
    _make_table(world, Vector3(nomad.x + 3.0, ground_y(nomad.x + 3.0, nomad.z - 2.4), nomad.z - 2.4), 0.5)
    stations.append({"kind": "workbench", "pos": Vector3(nomad.x + 3.0, nomad_y, nomad.z - 2.4), "radius": 3.0})
    stations.append({"kind": "cooking", "pos": Vector3(nomad.x, nomad_y, nomad.z), "radius": 3.2})
    for i in range(3):
        var crate_pos := Vector3(nomad.x - 2.2 + float(i) * 1.1, nomad_y + 0.35, nomad.z + 3.0)
        add_box(world, Vector3(0.8, 0.7, 0.8), crate_pos, COL_WOOD)

    var meteor := _zone_pos("meteor")
    var meteor_y := ground_y(meteor.x, meteor.z)
    for i in range(7):
        var mp := Vector3(meteor.x + cos(float(i) * 0.9) * (1.5 + float(i % 3)), meteor_y + 0.25, meteor.z + sin(float(i) * 0.9) * (1.5 + float(i % 3)))
        add_model(world, "rock_large_a" if i % 2 == 0 else "rock_large_b", mp, rng.randf_range(2.4, 4.2), rng.randf_range(0.0, TAU))
        _add_obstacle(mp, 1.4)
        if i % 2 == 0:
            var core := add_sphere(world, 0.18, mp + Vector3(0.4, 0.65, 0.2), Color(0.25, 0.85, 0.95))
            core.material_override = material_for(Color(0.25, 0.85, 0.95), 0.35, 0.0, 2.0)

    var tower := _zone_pos("tower")
    var tower_y := ground_y(tower.x, tower.z)
    _make_radio_tower(world, Vector3(tower.x, tower_y, tower.z))
    stations.append({"kind": "tower_radio", "pos": Vector3(tower.x, tower_y, tower.z), "radius": 3.4})
    add_box(world, Vector3(1.3, 0.75, 0.65), Vector3(tower.x + 1.8, tower_y + 0.42, tower.z + 1.2), COL_SCRAP)
    var tower_wreck_pos := Vector3(tower.x - 5.5, ground_y(tower.x - 5.5, tower.z + 4.5), tower.z + 4.5)
    _make_wreck(world, tower_wreck_pos, -0.8)
    _add_obstacle(tower_wreck_pos, 1.7)
    _add_obstacle(Vector3(tower.x, tower_y, tower.z), 1.1)

func _spawn_resource(kind: String, pos: Vector3) -> void:
    var node := Node3D.new()
    node.position = pos
    world.add_child(node)
    var accent := COL_WOOD
    match kind:
        "wood":
            add_cylinder(node, 0.16, 0.16, 1.15, Vector3(0.0, 0.22, 0.0), COL_WOOD, Vector3(0.0, 0.0, PI * 0.5))
            add_cylinder(node, 0.13, 0.13, 0.9, Vector3(0.15, 0.42, 0.1), COL_WOOD, Vector3(0.4, 0.3, PI * 0.45))
            accent = COL_WOOD
        "stone":
            add_model(node, "rock_small", Vector3(0.0, 0.08, 0.0), 1.5, rng.randf_range(0.0, TAU))
            accent = COL_STONE
        "scrap":
            add_box(node, Vector3(0.85, 0.62, 0.85), Vector3(0.0, 0.34, 0.0), COL_WOOD)
            add_box(node, Vector3(0.9, 0.12, 0.9), Vector3(0.0, 0.68, 0.0), COL_SCRAP)
            accent = COL_SCRAP
        "food":
            add_sphere(node, 0.48, Vector3(0.0, 0.42, 0.0), Color(0.30, 0.52, 0.36), Vector3(1.0, 0.72, 1.0))
            add_sphere(node, 0.09, Vector3(0.22, 0.72, 0.12), COL_DANGER)
            add_sphere(node, 0.09, Vector3(-0.18, 0.76, -0.10), COL_DANGER)
            accent = COL_FOOD
        "meat":
            add_box(node, Vector3(0.75, 0.32, 0.45), Vector3(0.0, 0.22, 0.0), COL_MEAT)
            add_sphere(node, 0.18, Vector3(0.25, 0.28, 0.12), Color(0.92, 0.88, 0.80), Vector3(1.0, 0.8, 1.0))
            accent = COL_MEAT
        "fat":
            add_sphere(node, 0.36, Vector3(0.0, 0.30, 0.0), Color(0.90, 0.84, 0.68), Vector3(1.15, 0.7, 0.9))
            accent = Color(0.90, 0.84, 0.68)
        "recording":
            var rec := add_box(node, Vector3(0.45, 0.18, 0.32), Vector3(0.0, 0.45, 0.0), Color(0.15, 0.75, 0.90))
            rec.material_override = material_for(Color(0.15, 0.75, 0.90), 0.35, 0.0, 1.8)
            add_cylinder(node, 0.03, 0.03, 0.8, Vector3(0.0, 0.15, 0.0), COL_SCRAP)
            accent = Color(0.15, 0.75, 0.90)
        "ore":
            add_model(node, "rock_small", Vector3(0.0, 0.08, 0.0), 1.6, rng.randf_range(0.0, TAU))
            for ox in [-0.2, 0.1, 0.3]:
                var crystal := add_cone(node, 0.09, 0.35, Vector3(ox, 0.45, 0.1), Color(0.85, 0.55, 0.20))
                crystal.material_override = material_for(Color(0.85, 0.55, 0.20), 0.4, 0.0, 0.8)
            accent = Color(0.85, 0.55, 0.20)
        "blueprint":
            var bp_box := add_box(node, Vector3(0.5, 0.12, 0.38), Vector3(0.0, 0.4, 0.0), Color(0.25, 0.55, 0.95))
            bp_box.material_override = material_for(Color(0.25, 0.55, 0.95), 0.4, 0.0, 1.2)
            add_cylinder(node, 0.04, 0.04, 0.55, Vector3(0.15, 0.5, 0.1), Color(0.85, 0.85, 0.9), Vector3(0.0, 0.0, PI * 0.5))
            accent = Color(0.25, 0.55, 0.95)
        "treasure":
            add_sphere(node, 0.5, Vector3(0.0, 0.1, 0.0), Color(0.42, 0.34, 0.24), Vector3(1.3, 0.4, 1.3))
            add_box(node, Vector3(0.55, 0.3, 0.4), Vector3(0.1, 0.25, 0.05), COL_WOOD)
            var gold := add_sphere(node, 0.12, Vector3(0.1, 0.45, 0.05), Color(0.85, 0.68, 0.25))
            gold.material_override = material_for(Color(0.85, 0.68, 0.25), 0.35, 0.7, 0.4)
            accent = Color(0.85, 0.68, 0.25)
    var marker := add_sphere(node, 0.10, Vector3(0.0, 1.08, 0.0), accent)
    marker.material_override = material_for(accent, 0.45, 0.0, 0.7)
    resources.append({"kind": kind, "pos": pos, "node": node, "active": true, "respawn": 0.0})

func _build_resources() -> void:
    var glade := _zone_pos("glade")
    var cave := _zone_pos("bone_cave")
    var nomad := _zone_pos("nomad")
    var meteor := _zone_pos("meteor")
    var tower := _zone_pos("tower")
    var spots := [
        ["wood", glade + Vector3(6.0, 0.0, -4.0)], ["wood", glade + Vector3(-7.0, 0.0, 5.0)], ["stone", glade + Vector3(6.0, 0.0, -2.0)],
        ["scrap", glade + Vector3(-5.0, 0.0, -6.0)], ["food", glade + Vector3(9.0, 0.0, -6.0)], ["fat", glade + Vector3(-8.0, 0.0, -3.0)],
        ["wood", cave + Vector3(7.0, 0.0, 5.0)], ["stone", cave + Vector3(-6.0, 0.0, 6.0)], ["meat", cave + Vector3(4.0, 0.0, -5.0)],
        ["fat", cave + Vector3(-4.0, 0.0, -6.0)], ["scrap", cave + Vector3(8.0, 0.0, -3.0)],
        ["wood", nomad + Vector3(7.0, 0.0, -5.0)], ["food", nomad + Vector3(-7.0, 0.0, 4.0)], ["scrap", nomad + Vector3(5.0, 0.0, 6.0)],
        ["stone", nomad + Vector3(-5.0, 0.0, -6.0)], ["meat", nomad + Vector3(6.0, 0.0, 4.0)],
        ["stone", meteor + Vector3(6.0, 0.0, -5.0)], ["scrap", meteor + Vector3(-6.0, 0.0, 5.0)], ["fat", meteor + Vector3(4.0, 0.0, 7.0)],
        ["ore", meteor + Vector3(3.0, 0.0, -3.0)], ["ore", meteor + Vector3(-4.0, 0.0, -6.0)], ["blueprint", meteor + Vector3(1.0, 0.0, 2.0)],
        ["treasure", nomad + Vector3(9.0, 0.0, 8.0)], ["treasure", cave + Vector3(-8.0, 0.0, 7.0)],
        ["wood", tower + Vector3(6.0, 0.0, -5.0)], ["scrap", tower + Vector3(-5.0, 0.0, 5.0)], ["food", tower + Vector3(5.0, 0.0, 6.0)],
        ["recording", cave + Vector3(0.0, 0.0, 1.8)],
    ]
    for item_v in spots:
        var item: Array = item_v
        var base_pos: Vector3 = item[1]
        var pos := Vector3(base_pos.x, ground_y(base_pos.x, base_pos.z), base_pos.z)
        _spawn_resource(str(item[0]), pos)
    for i in range(18):
        var angle := rng.randf_range(0.0, TAU)
        var radius := rng.randf_range(14.0, 50.0)
        var x := cos(angle) * radius
        var z := sin(angle) * radius
        var kinds := ["wood", "stone", "scrap", "food", "fat"]
        var p := Vector3(x, ground_y(x, z), z)
        if _is_clear_spot(p, 4.0) and not _in_start_corridor(p):
            _spawn_resource(kinds[i % kinds.size()], p)
    # Bounded regional resources at every planned landmark/safe area; persistent when chunks unload.
    var regional_kinds := ["wood", "stone", "scrap", "fat", "meat", "ore", "herb", "fish", "treasure"]
    var regional_index := 0
    for landmark_v in REGIONAL_LANDMARKS:
        var landmark: Dictionary = landmark_v
        var anchor_pos: Vector3 = landmark["pos"]
        var rx := anchor_pos.x + 6.0
        var rz := anchor_pos.z + 5.0
        var rp := Vector3(rx, ground_y(rx, rz), rz)
        _spawn_resource(regional_kinds[posmod(regional_index, regional_kinds.size())], rp)
        _spawn_resource("wood" if regional_index % 2 == 0 else "stone", Vector3(rx - 3.0, ground_y(rx - 3.0, rz + 2.0), rz + 2.0))
        regional_index += 1

func _make_wolf(parent: Node) -> Node3D:
    var node := Node3D.new()
    parent.add_child(node)
    add_box(node, Vector3(0.55, 0.55, 1.25), Vector3(0.0, 0.72, 0.0), Color(0.36, 0.34, 0.33))
    add_box(node, Vector3(0.48, 0.42, 0.55), Vector3(0.0, 0.92, 0.82), Color(0.42, 0.40, 0.38))
    add_box(node, Vector3(0.28, 0.24, 0.42), Vector3(0.0, 0.82, 1.22), Color(0.30, 0.29, 0.28))
    add_cone(node, 0.13, 0.34, Vector3(-0.16, 1.22, 0.68), Color(0.30, 0.29, 0.28))
    add_cone(node, 0.13, 0.34, Vector3(0.16, 1.22, 0.68), Color(0.30, 0.29, 0.28))
    for sx in [-0.20, 0.20]:
        for sz in [-0.42, 0.42]:
            add_cylinder(node, 0.07, 0.07, 0.62, Vector3(sx, 0.32, sz), Color(0.28, 0.27, 0.26))
    add_cylinder(node, 0.06, 0.09, 0.65, Vector3(0.0, 0.82, -0.78), Color(0.34, 0.33, 0.32), Vector3(1.0, 0.0, 0.0))
    return node

func _make_bot(parent: Node) -> Node3D:
    var node := Node3D.new()
    parent.add_child(node)
    add_box(node, Vector3(0.72, 0.95, 0.45), Vector3(0.0, 1.05, 0.0), Color(0.38, 0.45, 0.50))
    add_box(node, Vector3(0.48, 0.42, 0.42), Vector3(0.0, 1.78, 0.05), Color(0.30, 0.36, 0.40))
    var eye := add_box(node, Vector3(0.30, 0.08, 0.04), Vector3(0.0, 1.82, 0.28), COL_DANGER)
    eye.material_override = material_for(COL_DANGER, 0.35, 0.0, 2.2)
    for sx in [-0.48, 0.48]:
        add_cylinder(node, 0.09, 0.09, 0.78, Vector3(sx, 1.08, 0.08), Color(0.30, 0.36, 0.40), Vector3(0.5, 0.0, sx * 0.25))
        add_cylinder(node, 0.11, 0.11, 0.72, Vector3(sx * 0.45, 0.36, 0.0), Color(0.25, 0.29, 0.33))
    add_box(node, Vector3(0.55, 0.18, 0.08), Vector3(0.48, 1.02, 0.35), COL_SCRAP, Vector3(0.0, 0.0, -0.35))
    return node

func _find_anim(ap: AnimationPlayer, suffixes: Array, anim_list: Array = []) -> String:
    if ap == null:
        return ""
    var anims: Array = anim_list if not anim_list.is_empty() else ap.get_animation_list()
    for suf_v in suffixes:
        var suf := str(suf_v)
        for anim_name in anims:
            if str(anim_name).ends_with(suf):
                return str(anim_name)
    return ""

func _enemy_set_anim(enemy: Dictionary, suffixes: Array) -> void:
    var ap: AnimationPlayer = enemy.get("anim_player")
    if ap == null:
        return
    var found := _find_anim(ap, suffixes, enemy.get("anim_list", []))
    if found != "" and str(enemy.get("anim_state", "")) != found:
        enemy["anim_state"] = found
        ap.play(found)

func _spawn_enemy(kind: String, pos: Vector3, home_id: String) -> void:
    var node := Node3D.new()
    node.position = pos
    world.add_child(node)
    var ap: AnimationPlayer = null
    var label_y := 2.55
    var shadow_r := 0.85
    var model_key := ""
    var model_scale := 1.0
    var model_rot := 0.0
    match kind:
        "wolf":
            model_key = "enemy_wolf"
            model_scale = 0.38
            label_y = 1.35
            shadow_r = 0.7
        "raider":
            model_key = "enemy_knight"
            model_scale = 0.32
            label_y = 2.3
            model_rot = PI
        "boss":
            model_key = "enemy_spider"
            model_scale = 0.55
            label_y = 1.9
            shadow_r = 1.6
    var spawned_model := false
    if model_key != "":
        var escene := load_model_scene(model_key)
        if escene != null:
            var emodel := escene.instantiate() as Node3D
            emodel.scale = Vector3.ONE * model_scale
            emodel.rotation.y = model_rot
            node.add_child(emodel)
            ap = emodel.find_child("AnimationPlayer", true, false) as AnimationPlayer
            spawned_model = true
    if not spawned_model:
        if kind == "wolf":
            _make_wolf(node)
        else:
            _make_bot(node)
        if kind == "boss":
            node.scale = Vector3.ONE * 1.65
    _add_blob_shadow(node, shadow_r)
    var label := _label3d(node, kind.to_upper(), Vector3(0.0, label_y, 0.0), COL_TEXT)
    label.font_size = 48
    label.pixel_size = 0.008
    var base_hp := 500.0 if kind == "boss" else (70.0 if kind == "wolf" else 120.0)
    enemies.append({
        "kind": kind, "node": node, "pos": pos, "spawn": pos, "home": home_id,
        "hp": base_hp, "max_hp": base_hp,
        "active": true, "attack_timer": 0.0, "label": label,
        "alert": 0.0, "last_known": pos, "retreat_t": 0.0, "call_cd": 0.0,
        "slam_cd": 0.0, "blood_pos": pos,
        "anim_player": ap, "anim_list": ap.get_animation_list() if ap != null else [], "anim_state": "", "attack_anim_t": 0.0,
    })

func _spawn_wildlife(kind: String, pos: Vector3) -> void:
    var scene := load_model_scene(kind)
    if scene == null:
        return
    var node := scene.instantiate() as Node3D
    node.position = pos
    world.add_child(node)
    node.scale = Vector3.ONE * float({"deer": 0.375, "fox": 0.231, "shiba": 0.28, "stag": 0.34}.get(kind, 0.3))
    var ap := node.find_child("AnimationPlayer", true, false) as AnimationPlayer
    wildlife.append({"kind": kind, "node": node, "pos": pos, "home": pos, "anim_player": ap, "anim_state": "", "wander_t": rng.randf_range(2.0, 6.0), "target": pos, "steal_cd": 0.0, "phase": rng.randf_range(0.0, TAU), "trust": 0, "tamed": false, "anim_list": ap.get_animation_list() if ap != null else []})

func _build_wildlife() -> void:
    var glade := _zone_pos("glade")
    var nomad := _zone_pos("nomad")
    var tower := _zone_pos("tower")
    var meteor := _zone_pos("meteor")
    var cave := _zone_pos("bone_cave")
    _spawn_wildlife("deer", Vector3(glade.x + 10.0, ground_y(glade.x + 10.0, glade.z + 6.0), glade.z + 6.0))
    _spawn_wildlife("deer", Vector3(nomad.x - 8.0, ground_y(nomad.x - 8.0, nomad.z + 8.0), nomad.z + 8.0))
    _spawn_wildlife("deer", Vector3(tower.x + 12.0, ground_y(tower.x + 12.0, tower.z - 6.0), tower.z - 6.0))
    _spawn_wildlife("deer", Vector3(glade.x - 14.0, ground_y(glade.x - 14.0, glade.z - 4.0), glade.z - 4.0))
    _spawn_wildlife("fox", Vector3(meteor.x + 8.0, ground_y(meteor.x + 8.0, meteor.z + 8.0), meteor.z + 8.0))
    _spawn_wildlife("fox", Vector3(cave.x - 10.0, ground_y(cave.x - 10.0, cave.z + 10.0), cave.z + 10.0))
    _spawn_wildlife("shiba", Vector3(nomad.x + 9.0, ground_y(nomad.x + 9.0, nomad.z + 7.0), nomad.z + 7.0))
    _spawn_wildlife("stag", Vector3(meteor.x - 10.0, ground_y(meteor.x - 10.0, meteor.z - 8.0), meteor.z - 8.0))
    _spawn_wildlife("stag", Vector3(glade.x - 16.0, ground_y(glade.x - 16.0, glade.z + 12.0), glade.z + 12.0))

func _update_wildlife(delta: float) -> void:
    for w_v in wildlife:
        var w: Dictionary = w_v
        var wnode: Node3D = w["node"]
        if not is_instance_valid(wnode):
            continue
        var wpos: Vector3 = w["pos"]
        var whome: Vector3 = w["home"]
        var kind := str(w["kind"])
        var to_player := Vector2(player.position.x - wpos.x, player.position.z - wpos.z)
        var pdist := to_player.length()
        var flee_range := 9.0 if kind in ["deer", "stag"] else 5.0
        var want_anim := "Idle"
        if bool(w.get("tamed", false)):
            var side_v: Vector3 = player_facing.cross(Vector3.UP).normalized()
            var follow_pos := player.position - player_facing * 1.4 - side_v * 1.8
            var to_follow := follow_pos - wpos
            to_follow.y = 0.0
            if to_follow.length() > 2.2:
                var fspeed := 4.2 if to_follow.length() > 6.0 else 2.6
                wpos += to_follow.normalized() * delta * fspeed
                wnode.rotation.y = lerp_angle(wnode.rotation.y, atan2(to_follow.x, to_follow.z), minf(1.0, delta * 6.0))
                want_anim = "Gallop" if to_follow.length() > 5.0 else "Walk"
            else:
                want_anim = "Eating" if sin(elapsed * 0.5 + float(w["phase"])) > 0.2 else "Idle"
        elif kind == "fox" and pdist >= 2.2 and pdist < 7.0 and game_state == "playing":
            var toward := Vector3(to_player.x, 0.0, to_player.y).normalized()
            wpos += toward * delta * 1.1
            wnode.rotation.y = lerp_angle(wnode.rotation.y, atan2(toward.x, toward.z), minf(1.0, delta * 5.0))
            want_anim = "Walk"
        elif pdist < flee_range and game_state == "playing":
            var away := Vector3(-to_player.x, 0.0, -to_player.y).normalized()
            wpos += away * delta * (3.6 if kind in ["deer", "stag"] else 3.0)
            wnode.rotation.y = lerp_angle(wnode.rotation.y, atan2(away.x, away.z), minf(1.0, delta * 6.0))
            want_anim = "Gallop"
        elif weather == "storm":
            var to_home := whome - wpos
            to_home.y = 0.0
            if to_home.length() > 1.2:
                wpos += to_home.normalized() * delta * 1.8
                wnode.rotation.y = lerp_angle(wnode.rotation.y, atan2(to_home.x, to_home.z), minf(1.0, delta * 5.0))
                want_anim = "Walk"
            else:
                want_anim = "Idle"
        else:
            w["wander_t"] = float(w["wander_t"]) - delta
            var wtarget: Vector3 = w["target"]
            if float(w["wander_t"]) <= 0.0:
                w["wander_t"] = rng.randf_range(3.0, 7.0)
                var wa := rng.randf_range(0.0, TAU)
                var wr := rng.randf_range(2.0, 9.0)
                wtarget = Vector3(whome.x + cos(wa) * wr, 0.0, whome.z + sin(wa) * wr)
                w["target"] = wtarget
            var to_w := wtarget - wpos
            to_w.y = 0.0
            if to_w.length() > 0.6:
                wpos += to_w.normalized() * delta * 0.9
                wnode.rotation.y = lerp_angle(wnode.rotation.y, atan2(to_w.x, to_w.z), minf(1.0, delta * 4.0))
                want_anim = "Walk"
            else:
                want_anim = "Eating" if sin(elapsed * 0.4 + float(w["phase"])) > -0.2 else "Idle"
        if kind == "fox" and not bool(w.get("tamed", false)) and pdist < 2.2 and elapsed > float(w["steal_cd"]) and game_state == "playing":
            var stolen := ""
            if _item_count("cooked_meat") > 0:
                stolen = "cooked_meat"
            elif _item_count("raw_meat") > 0:
                stolen = "raw_meat"
            if stolen != "":
                inventory[stolen] = _item_count(stolen) - 1
                w["steal_cd"] = elapsed + 30.0
                notify("A fox snatched your %s!" % _item_label(stolen))
                _play_tone(980.0, 0.12)
                _update_hud(true)
        w["pos"] = wpos
        wnode.position = Vector3(wpos.x, ground_y(wpos.x, wpos.z), wpos.z)
        var wap: AnimationPlayer = w["anim_player"]
        if wap != null:
            wap.playback_active = pdist < 38.0
            var resolved_anim := _find_anim(wap, [want_anim], w.get("anim_list", []))
            if resolved_anim != "" and str(w["anim_state"]) != resolved_anim:
                w["anim_state"] = resolved_anim
                wap.play(resolved_anim)

func _build_enemies() -> void:
    var cave := _zone_pos("bone_cave")
    var nomad := _zone_pos("nomad")
    var meteor := _zone_pos("meteor")
    var tower := _zone_pos("tower")
    _spawn_enemy("wolf", Vector3(cave.x + 5.0, ground_y(cave.x + 5.0, cave.z + 4.0), cave.z + 4.0), "bone_cave")
    _spawn_enemy("wolf", Vector3(cave.x - 5.0, ground_y(cave.x - 5.0, cave.z - 4.0), cave.z - 4.0), "bone_cave")
    _spawn_enemy("raider", Vector3(nomad.x + 4.0, ground_y(nomad.x + 4.0, nomad.z - 3.0), nomad.z - 3.0), "nomad")
    _spawn_enemy("raider", Vector3(nomad.x - 6.0, ground_y(nomad.x - 6.0, nomad.z + 5.0), nomad.z + 5.0), "nomad")
    _spawn_enemy("wolf", Vector3(meteor.x + 5.0, ground_y(meteor.x + 5.0, meteor.z - 4.0), meteor.z - 4.0), "meteor")
    _spawn_enemy("wolf", Vector3(meteor.x - 6.0, ground_y(meteor.x - 6.0, meteor.z + 5.0), meteor.z + 5.0), "meteor")
    _spawn_enemy("raider", Vector3(tower.x + 3.0, ground_y(tower.x + 3.0, tower.z + 3.0), tower.z + 3.0), "tower")
    _spawn_enemy("raider", Vector3(tower.x - 3.0, ground_y(tower.x - 3.0, tower.z - 3.0), tower.z - 3.0), "tower")
    _spawn_enemy("wolf", Vector3(-58.0, ground_y(-58.0, 18.0), 18.0), "west")
    _spawn_enemy("raider", Vector3(58.0, ground_y(58.0, -30.0), -30.0), "east")

func _add_blob_shadow(parent: Node, radius: float) -> void:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.10, 0.16, 0.24, 0.38)
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    var shadow := add_sphere(parent, radius, Vector3(0.0, 0.04, 0.0), Color(0.10, 0.16, 0.24), Vector3(1.0, 0.08, 1.0))
    shadow.material_override = mat
    shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _create_player() -> void:
    player = Node3D.new()
    player.name = "Player"
    world.add_child(player)
    player_model = Node3D.new()
    player_model.name = "PlayerModel"
    player_model.scale = Vector3.ONE * 1.32
    player.add_child(player_model)
    _add_blob_shadow(player, 0.62)
    var coat_light := Color(0.62, 0.66, 0.70)
    var coat_shadow := Color(0.38, 0.42, 0.46)
    var pants := Color(0.16, 0.19, 0.23)
    var camo_mat := StandardMaterial3D.new()
    camo_mat.albedo_texture = _camo_texture()
    camo_mat.roughness = 0.95
    camo_mat.uv1_scale = Vector3(1.4, 1.4, 1.0)
    var knit_mat := StandardMaterial3D.new()
    knit_mat.albedo_texture = _knit_texture()
    knit_mat.roughness = 0.95
    var pack_mat := StandardMaterial3D.new()
    pack_mat.albedo_texture = _pack_texture()
    pack_mat.roughness = 0.92
    for sx in [-0.17, 0.17]:
        var leg_pivot := Node3D.new()
        leg_pivot.position = Vector3(sx, 0.74, 0.0)
        player_model.add_child(leg_pivot)
        add_capsule(leg_pivot, 0.14, 0.55, Vector3(0.0, -0.26, 0.0), pants)
        add_sphere(leg_pivot, 0.13, Vector3(0.0, -0.44, -0.02), pants)
        add_capsule(leg_pivot, 0.11, 0.45, Vector3(0.0, -0.58, 0.01), pants, Vector3(0.08, 0.0, 0.0))
        add_sphere(leg_pivot, 0.15, Vector3(0.0, -0.66, 0.08), COL_DARK, Vector3(0.95, 0.55, 1.5))
        if sx < 0.0:
            player_leg_left = leg_pivot
        else:
            player_leg_right = leg_pivot
    var torso := add_capsule(player_model, 0.34, 1.05, Vector3(0.0, 1.04, 0.0), coat_light)
    torso.scale = Vector3(1.28, 1.0, 0.80)
    torso.material_override = camo_mat
    add_box(player_model, Vector3(0.74, 0.20, 0.46), Vector3(0.0, 0.70, 0.0), coat_shadow)
    var coat_skirt := add_box(player_model, Vector3(0.82, 0.34, 0.52), Vector3(0.0, 0.58, -0.06), coat_light)
    coat_skirt.material_override = camo_mat
    add_cylinder(player_model, 0.40, 0.43, 0.28, Vector3(0.0, 1.48, 0.0), Color(0.60, 0.29, 0.15))
    player_arm_left = Node3D.new()
    player_arm_left.position = Vector3(-0.55, 1.30, 0.0)
    player_model.add_child(player_arm_left)
    var arm_left_mesh := add_capsule(player_arm_left, 0.135, 0.60, Vector3(0.0, -0.28, 0.0), coat_light)
    arm_left_mesh.material_override = camo_mat
    add_box(player_arm_left, Vector3(0.20, 0.18, 0.24), Vector3(0.0, -0.58, 0.0), coat_shadow)
    player_arm_right = Node3D.new()
    player_arm_right.position = Vector3(0.55, 1.30, 0.0)
    player_model.add_child(player_arm_right)
    var arm_right_mesh := add_capsule(player_arm_right, 0.135, 0.60, Vector3(0.0, -0.28, 0.10), coat_light)
    arm_right_mesh.material_override = camo_mat
    var forearm_left := add_capsule(player_arm_left, 0.10, 0.45, Vector3(0.0, -0.62, 0.08), coat_light, Vector3(0.45, 0.0, 0.0))
    forearm_left.material_override = camo_mat
    var forearm_right := add_capsule(player_arm_right, 0.10, 0.45, Vector3(0.0, -0.60, 0.14), coat_light, Vector3(0.55, 0.0, 0.0))
    forearm_right.material_override = camo_mat
    add_box(player_arm_right, Vector3(0.20, 0.18, 0.24), Vector3(0.0, -0.56, 0.16), coat_shadow)
    # Held rifle/tool reads clearly in over-shoulder view and matches the reference silhouette.
    var rifle := Node3D.new()
    rifle.name = "HeldRifle"
    rifle.position = Vector3(0.08, -0.58, 0.34)
    rifle.rotation = Vector3(0.12, 0.0, -0.08)
    player_arm_right.add_child(rifle)
    add_box(rifle, Vector3(0.09, 0.14, 0.78), Vector3(0.0, 0.0, 0.18), Color(0.36, 0.24, 0.15))
    add_cylinder(rifle, 0.028, 0.028, 0.78, Vector3(0.0, 0.05, 0.72), COL_DARK, Vector3(PI * 0.5, 0.0, 0.0))
    add_box(rifle, Vector3(0.07, 0.16, 0.28), Vector3(0.0, -0.12, 0.38), COL_DARK)
    add_sphere(player_model, 0.24, Vector3(0.0, 1.62, 0.0), Color(0.84, 0.64, 0.50))
    var beanie_mesh := add_sphere(player_model, 0.30, Vector3(0.0, 1.70, -0.02), Color(0.62, 0.48, 0.32), Vector3(1.12, 0.82, 1.12))
    beanie_mesh.material_override = knit_mat
    add_cylinder(player_model, 0.33, 0.35, 0.18, Vector3(0.0, 1.58, 0.0), Color(0.18, 0.16, 0.14))
    var flap_left := add_box(player_model, Vector3(0.10, 0.30, 0.22), Vector3(-0.25, 1.50, 0.0), Color(0.62, 0.48, 0.32))
    flap_left.material_override = knit_mat
    var flap_right := add_box(player_model, Vector3(0.10, 0.30, 0.22), Vector3(0.25, 1.50, 0.0), Color(0.62, 0.48, 0.32))
    flap_right.material_override = knit_mat
    add_cylinder(player_model, 0.335, 0.345, 0.07, Vector3(0.0, 1.66, -0.02), Color(0.35, 0.22, 0.14))
    add_cylinder(player_model, 0.33, 0.35, 0.16, Vector3(0.0, 1.50, 0.0), Color(0.92, 0.95, 1.0))
    add_sphere(player_model, 0.09, Vector3(0.0, 1.94, -0.02), Color(0.92, 0.95, 1.0))
    var hood_trim := MeshInstance3D.new()
    var hood_mesh := TorusMesh.new()
    hood_mesh.inner_radius = 0.24
    hood_mesh.outer_radius = 0.38
    hood_mesh.material = material_for(Color(0.92, 0.95, 1.0))
    hood_trim.mesh = hood_mesh
    hood_trim.position = Vector3(0.0, 1.52, 0.0)
    player_model.add_child(hood_trim)
    add_box(player_model, Vector3(0.16, 0.42, 0.05), Vector3(-0.20, 1.26, -0.36), Color(0.60, 0.29, 0.15), Vector3(0.0, 0.0, 0.18))
    add_sphere(player_model, 0.16, Vector3(-0.42, 1.42, -0.05), Color(0.88, 0.90, 0.93), Vector3(1.2, 0.6, 1.0))
    add_sphere(player_model, 0.16, Vector3(0.42, 1.42, -0.05), Color(0.88, 0.90, 0.93), Vector3(1.2, 0.6, 1.0))
    var pack_mesh := add_box(player_model, Vector3(0.54, 0.82, 0.32), Vector3(0.0, 1.06, -0.40), Color(0.09, 0.11, 0.13))
    pack_mesh.material_override = pack_mat
    var pack_handle := MeshInstance3D.new()
    var handle_mesh := TorusMesh.new()
    handle_mesh.inner_radius = 0.05
    handle_mesh.outer_radius = 0.09
    handle_mesh.material = material_for(Color(0.20, 0.22, 0.23))
    pack_handle.mesh = handle_mesh
    pack_handle.position = Vector3(0.0, 1.52, -0.45)
    pack_handle.rotation.x = PI * 0.5
    player_model.add_child(pack_handle)
    add_cylinder(player_model, 0.09, 0.09, 0.70, Vector3(0.0, 1.50, -0.48), Color(0.30, 0.34, 0.24), Vector3(0.0, 0.0, PI * 0.5))
    add_box(player_model, Vector3(0.50, 0.15, 0.08), Vector3(0.0, 1.32, -0.585), Color(0.58, 0.61, 0.64))
    add_box(player_model, Vector3(0.50, 0.13, 0.08), Vector3(0.0, 0.82, -0.585), Color(0.58, 0.61, 0.64))
    add_box(player_model, Vector3(0.36, 0.44, 0.12), Vector3(0.0, 1.00, -0.60), Color(0.16, 0.18, 0.20))
    add_box(player_model, Vector3(0.46, 0.15, 0.13), Vector3(0.0, 1.26, -0.63), Color(0.24, 0.27, 0.30))
    add_box(player_model, Vector3(0.07, 0.09, 0.05), Vector3(-0.12, 1.08, -0.70), Color(0.62, 0.65, 0.68))
    add_box(player_model, Vector3(0.07, 0.09, 0.05), Vector3(0.12, 1.08, -0.70), Color(0.62, 0.65, 0.68))
    for sx in [-0.22, 0.22]:
        add_cylinder(player_model, 0.11, 0.11, 0.70, Vector3(sx * 1.85, 1.16, -0.62), Color(0.68, 0.70, 0.72), Vector3(0.12, 0.0, 0.0))
        add_cylinder(player_model, 0.115, 0.115, 0.09, Vector3(sx * 1.85, 1.16, -0.62), Color(0.16, 0.18, 0.20), Vector3(0.12, 0.0, 0.0))
        add_cylinder(player_model, 0.115, 0.115, 0.09, Vector3(sx * 1.85, 1.48, -0.64), COL_DARK, Vector3(0.12, 0.0, 0.0))
        add_box(player_model, Vector3(0.40, 0.56, 0.28), Vector3(sx * 1.95, 0.78, -0.54), Color(0.10, 0.12, 0.14))
        add_box(player_model, Vector3(0.42, 0.17, 0.30), Vector3(sx * 1.95, 1.09, -0.54), Color(0.58, 0.61, 0.64))
        add_box(player_model, Vector3(0.10, 0.66, 0.06), Vector3(sx * 0.72, 1.06, -0.55), COL_DARK)
    add_cylinder(rifle, 0.035, 0.035, 0.30, Vector3(0.0, 0.14, 0.42), COL_DARK, Vector3(PI * 0.5, 0.0, 0.0))
    player_arm_left.rotation.z = -0.30
    player_arm_right.rotation.z = 0.30
    add_sphere(player_arm_left, 0.15, Vector3(-0.20, -0.72, -0.16), Color(0.08, 0.07, 0.06), Vector3(0.85, 1.2, 0.95))
    add_sphere(player_arm_right, 0.15, Vector3(0.20, -0.68, -0.04), Color(0.08, 0.07, 0.06), Vector3(0.85, 1.2, 0.95))
    add_cylinder(player_arm_left, 0.12, 0.13, 0.14, Vector3(-0.14, -0.60, -0.12), Color(0.25, 0.27, 0.30))
    add_cylinder(player_arm_right, 0.12, 0.13, 0.14, Vector3(0.14, -0.58, -0.02), Color(0.25, 0.27, 0.30))
    add_sphere(player_arm_left, 0.17, Vector3(-0.10, -0.30, -0.14), Color(0.20, 0.24, 0.28), Vector3(1.1, 0.7, 0.8))
    add_sphere(player_arm_left, 0.15, Vector3(-0.08, -0.48, -0.14), Color(0.80, 0.84, 0.88), Vector3(1.1, 0.6, 0.8))
    add_sphere(player_arm_right, 0.17, Vector3(0.10, -0.32, -0.14), Color(0.20, 0.24, 0.28), Vector3(1.1, 0.7, 0.8))
    add_sphere(player_arm_right, 0.15, Vector3(0.08, -0.50, -0.14), Color(0.80, 0.84, 0.88), Vector3(1.1, 0.6, 0.8))
    var camo_spots := [
        Vector3(-0.18, 1.22, -0.24), Vector3(0.20, 0.92, -0.26), Vector3(-0.24, 0.78, -0.20),
        Vector3(0.14, 1.34, -0.18), Vector3(-0.10, 0.62, -0.24),
    ]
    var camo_index := 0
    for spot_v in camo_spots:
        var spot: Vector3 = spot_v
        add_sphere(player_model, 0.16, spot, Color(0.20, 0.24, 0.28) if camo_index % 2 == 0 else Color(0.80, 0.84, 0.88), Vector3(1.2, 0.5, 0.7))
        camo_index += 1
    var coat_panel_left := add_capsule(player_model, 0.17, 0.85, Vector3(-0.46, 1.10, -0.06), coat_light)
    coat_panel_left.material_override = camo_mat
    coat_panel_left.scale = Vector3(1.0, 1.0, 0.75)
    coat_panel_left.rotation.x = -0.15
    var coat_panel_right := add_capsule(player_model, 0.17, 0.85, Vector3(0.46, 1.10, -0.06), coat_light)
    coat_panel_right.material_override = camo_mat
    coat_panel_right.scale = Vector3(1.0, 1.0, 0.75)
    coat_panel_right.rotation.x = -0.15
    add_sphere(player_model, 0.17, Vector3(-0.44, 1.36, -0.16), Color(0.20, 0.24, 0.28), Vector3(1.1, 0.55, 0.8))
    add_sphere(player_model, 0.17, Vector3(0.44, 1.30, -0.16), Color(0.80, 0.84, 0.88), Vector3(1.1, 0.55, 0.8))
    add_sphere(player_model, 0.15, Vector3(-0.46, 1.08, -0.10), Color(0.80, 0.84, 0.88), Vector3(1.1, 0.5, 0.8))
    add_sphere(player_model, 0.15, Vector3(0.46, 1.02, -0.10), Color(0.20, 0.24, 0.28), Vector3(1.1, 0.5, 0.8))
    var slung := Node3D.new()
    slung.name = "SlungRifle"
    slung.position = Vector3(0.30, 1.10, -0.66)
    slung.rotation.z = 0.35
    player_model.add_child(slung)
    add_box(slung, Vector3(0.10, 0.85, 0.13), Vector3(0.0, -0.10, 0.0), Color(0.18, 0.12, 0.08))
    add_cylinder(slung, 0.045, 0.045, 1.0, Vector3(0.0, 0.42, 0.0), COL_DARK)
    add_box(slung, Vector3(0.08, 0.22, 0.10), Vector3(0.0, 0.78, 0.0), COL_DARK)
    add_sphere(player_model, 0.16, Vector3(-0.38, 1.42, -0.10), Color(0.95, 0.97, 1.0), Vector3(1.0, 0.35, 1.0))
    add_sphere(player_model, 0.16, Vector3(0.38, 1.42, -0.10), Color(0.95, 0.97, 1.0), Vector3(1.0, 0.35, 1.0))
    add_box(player_model, Vector3(0.50, 0.10, 0.20), Vector3(0.0, 1.48, -0.40), Color(0.94, 0.97, 1.0))
    var flash := SpotLight3D.new()
    flash.name = "Flashlight"
    flash.light_color = Color(1.0, 0.94, 0.78)
    flash.light_energy = 2.0
    flash.spot_range = 16.0
    flash.spot_angle = 28.0
    flash.position = Vector3(0.25, 1.45, 0.35)
    flash.rotation = Vector3(-0.12, 0.0, 0.0)
    flash.visible = false
    player.add_child(flash)
    flashlight = flash
    var soldier_scene := load_model_scene("soldier_m")
    if soldier_scene != null:
        for child in player_model.get_children():
            child.visible = false
        var soldier_holder := Node3D.new()
        soldier_holder.position = Vector3(0.0, 1.78, 0.0)
        player_model.add_child(soldier_holder)
        var soldier := soldier_scene.instantiate() as Node3D
        soldier.name = "SoldierModel"
        soldier.scale = Vector3.ONE * 0.973
        soldier.position = Vector3(0.0, -1.78, 0.0)
        soldier.rotation.y = PI
        soldier_holder.add_child(soldier)
        player_anim_player = soldier.find_child("AnimationPlayer", true, false) as AnimationPlayer
        if player_anim_player != null and player_anim_player.has_animation("Idle") and player_anim_player.has_animation("Walk") and player_anim_player.has_animation("Run"):
            var tree := AnimationTree.new()
            tree.name = "PlayerAnimTree"
            var sm := AnimationNodeStateMachine.new()
            for state_name in ["Idle", "Walk", "Run"]:
                var anim_node := AnimationNodeAnimation.new()
                anim_node.animation = state_name
                sm.add_node(state_name, anim_node, Vector2(120.0 + float(state_name.length()) * 60.0, 120.0))
            var state_list := ["Idle", "Walk", "Run"]
            for from_state in state_list:
                for to_state in state_list:
                    if from_state != to_state:
                        var trans := AnimationNodeStateMachineTransition.new()
                        trans.xfade_time = 0.15
                        sm.add_transition(from_state, to_state, trans)
            tree.tree_root = sm
            soldier_holder.add_child(tree)
            tree.anim_player = tree.get_path_to(player_anim_player)
            tree.set_active(false)
            tree.set_active(true)
            tree.set_process(true)
            player_anim_tree = tree




func _create_dog() -> void:
    dog = Node3D.new()
    dog.name = "DogCompanion"
    world.add_child(dog)
    dog_model = Node3D.new()
    dog_model.name = "DogModel"
    dog_model.scale = Vector3.ONE * 0.98
    dog.add_child(dog_model)
    _add_blob_shadow(dog, 0.52)
    var dog_tan := Color(0.42, 0.32, 0.22)
    var dog_dark := Color(0.10, 0.09, 0.08)
    var fur_mat := StandardMaterial3D.new()
    fur_mat.albedo_texture = _dog_fur_texture()
    fur_mat.roughness = 0.95
    var body_mat := StandardMaterial3D.new()
    body_mat.albedo_texture = _dog_body_texture()
    body_mat.roughness = 0.95
    var dog_body := add_capsule(dog_model, 0.26, 1.05, Vector3(0.0, 0.54, 0.0), dog_tan)
    dog_body.rotation.x = PI * 0.5
    dog_body.scale = Vector3(0.9, 1.0, 0.9)
    dog_body.material_override = body_mat
    var chest_mesh := add_sphere(dog_model, 0.28, Vector3(0.0, 0.58, 0.45), dog_tan, Vector3(0.95, 1.0, 1.05))
    chest_mesh.material_override = fur_mat
    var hind_mesh := add_sphere(dog_model, 0.27, Vector3(0.0, 0.56, -0.42), dog_tan, Vector3(0.95, 1.0, 1.1))
    hind_mesh.material_override = fur_mat
    add_box(dog_model, Vector3(0.50, 0.24, 0.92), Vector3(0.0, 0.80, -0.08), dog_dark)
    add_sphere(dog_model, 0.26, Vector3(0.0, 0.82, -0.08), dog_dark, Vector3(0.95, 0.50, 1.7))
    add_cylinder(dog_model, 0.17, 0.19, 0.34, Vector3(0.0, 0.70, 0.42), Color(0.42, 0.30, 0.19), Vector3(PI * 0.5, 0.0, 0.0))
    var dog_head := add_sphere(dog_model, 0.32, Vector3(0.0, 0.82, 0.76), Color(0.58, 0.42, 0.26), Vector3(0.9, 0.85, 1.40))
    dog_head.material_override = fur_mat
    add_sphere(dog_model, 0.16, Vector3(0.0, 0.66, 1.25), dog_dark, Vector3(0.9, 0.8, 1.35))
    add_sphere(dog_model, 0.10, Vector3(0.0, 0.54, 1.32), Color(0.30, 0.24, 0.18), Vector3(1.0, 0.7, 1.2))
    add_sphere(dog_model, 0.24, Vector3(0.0, 1.03, 0.88), dog_dark, Vector3(0.82, 0.52, 1.15))
    var ear_left := add_cone(dog_model, 0.13, 0.30, Vector3(-0.17, 1.20, 0.78), dog_dark)
    ear_left.rotation.z = 0.16
    ear_left.scale = Vector3(1.15, 1.0, 0.65)
    var ear_right := add_cone(dog_model, 0.13, 0.28, Vector3(0.17, 1.16, 0.62), dog_dark)
    ear_right.rotation.z = -0.16
    ear_right.scale = Vector3(1.15, 1.0, 0.65)
    add_sphere(dog_model, 0.045, Vector3(-0.21, 0.86, 0.96), Color(0.05, 0.04, 0.04))
    add_sphere(dog_model, 0.045, Vector3(0.21, 0.86, 0.96), Color(0.05, 0.04, 0.04))
    dog_leg_pivots.clear()
    for sx in [-0.15, 0.15]:
        for sz in [-0.30, 0.30]:
            var dog_leg := Node3D.new()
            dog_leg.position = Vector3(sx, 0.52, sz)
            dog_model.add_child(dog_leg)
            add_capsule(dog_leg, 0.115, 0.34, Vector3(0.0, -0.10, 0.0), Color(0.55, 0.42, 0.29))
            add_sphere(dog_leg, 0.11, Vector3(0.0, -0.04, 0.0), Color(0.48, 0.37, 0.25), Vector3(0.9, 1.1, 0.9))
            add_cylinder(dog_leg, 0.07, 0.07, 0.30, Vector3(0.0, -0.36, 0.03 if sz > 0.0 else -0.03), Color(0.52, 0.40, 0.27))
            add_sphere(dog_leg, 0.09, Vector3(0.0, -0.47, 0.07), dog_dark, Vector3(0.8, 0.5, 1.35))
            var phase_off := 0.0 if (sx < 0.0) == (sz > 0.0) else PI
            dog_leg_pivots.append({"node": dog_leg, "off": phase_off})
    dog_tail_pivot = Node3D.new()
    dog_tail_pivot.position = Vector3(0.0, 0.66, -0.52)
    dog_model.add_child(dog_tail_pivot)
    add_cylinder(dog_tail_pivot, 0.04, 0.06, 0.58, Vector3(0.0, 0.06, -0.10), dog_dark, Vector3(-0.85, 0.0, 0.0))
    add_sphere(dog_tail_pivot, 0.055, Vector3(0.0, 0.18, -0.18), dog_dark)
    add_sphere(dog_tail_pivot, 0.05, Vector3(0.0, 0.30, -0.32), dog_dark)

    add_box(dog_model, Vector3(0.07, 0.09, 0.02), Vector3(0.10, 0.52, 0.60), Color(0.75, 0.62, 0.25))
    add_box(dog_model, Vector3(0.56, 0.12, 0.16), Vector3(0.0, 0.60, 0.40), dog_dark)
    add_box(dog_model, Vector3(0.16, 0.10, 0.30), Vector3(0.0, 0.92, 0.62), dog_dark)
    add_cylinder(dog_model, 0.07, 0.13, 0.45, Vector3(0.0, 0.64, 1.38), dog_dark, Vector3(PI * 0.5 + 0.18, 0.0, 0.0))
    add_sphere(dog_model, 0.09, Vector3(0.0, 0.60, 1.72), Color(0.04, 0.04, 0.04))
    add_cone(dog_model, 0.045, 0.20, Vector3(-0.17, 1.19, 0.87), Color(0.60, 0.45, 0.35))
    add_cone(dog_model, 0.045, 0.20, Vector3(0.17, 1.15, 0.71), Color(0.60, 0.45, 0.35))
    add_sphere(dog_model, 0.05, Vector3(-0.17, 1.20, 0.68), Color(0.94, 0.97, 1.0), Vector3(1.0, 0.3, 1.0))
    add_sphere(dog_model, 0.05, Vector3(0.17, 1.20, 0.68), Color(0.94, 0.97, 1.0), Vector3(1.0, 0.3, 1.0))
    add_box(dog_model, Vector3(0.34, 0.28, 0.10), Vector3(0.0, 0.48, 0.74), Color(0.92, 0.88, 0.80))
    add_box(dog_model, Vector3(0.44, 0.08, 0.70), Vector3(0.0, 0.90, -0.08), Color(0.94, 0.97, 1.0))
    add_box(dog_model, Vector3(0.40, 0.06, 0.60), Vector3(0.0, 1.00, -0.08), Color(0.94, 0.97, 1.0))
    add_sphere(dog_model, 0.13, Vector3(0.0, 1.10, 0.64), Color(0.94, 0.97, 1.0), Vector3(1.0, 0.35, 1.0))
    var husky_scene := load_model_scene("dog_husky")
    if husky_scene != null:
        for child in dog_model.get_children():
            child.visible = false
        var husky := husky_scene.instantiate() as Node3D
        husky.name = "HuskyModel"
        husky.scale = Vector3.ONE * 0.32
        dog_model.add_child(husky)
        dog_anim_player = husky.find_child("AnimationPlayer", true, false) as AnimationPlayer


func _style_box(style: StyleBoxFlat, bg: Color, border: Color) -> void:
    style.bg_color = bg
    style.border_color = border
    style.border_width_left = 1
    style.border_width_right = 1
    style.border_width_top = 1
    style.border_width_bottom = 1
    style.corner_radius_top_left = 7
    style.corner_radius_top_right = 7
    style.corner_radius_bottom_left = 7
    style.corner_radius_bottom_right = 7
    style.content_margin_left = 10.0
    style.content_margin_right = 10.0
    style.content_margin_top = 7.0
    style.content_margin_bottom = 7.0

func _make_button(text: String, parent: Node, min_size := Vector2.ZERO) -> Button:
    var button := Button.new()
    button.text = text
    button.custom_minimum_size = min_size
    button.add_theme_color_override("font_color", COL_TEXT)
    button.add_theme_color_override("font_hover_color", Color(1.0, 0.82, 0.55))
    button.add_theme_color_override("font_pressed_color", COL_EMBER)
    button.add_theme_color_override("font_disabled_color", Color(0.62, 0.68, 0.72))
    button.add_theme_color_override("font_focus_color", Color(1.0, 0.82, 0.55))
    button.add_theme_font_size_override("font_size", 16)
    var normal := StyleBoxFlat.new()
    _style_box(normal, COL_PANEL, Color(0.62, 0.76, 0.84, 0.65))
    var hover := StyleBoxFlat.new()
    _style_box(hover, Color(0.20, 0.31, 0.39, 0.98), COL_EMBER)
    var pressed := StyleBoxFlat.new()
    _style_box(pressed, Color(0.30, 0.18, 0.10, 0.98), COL_EMBER)
    var disabled := StyleBoxFlat.new()
    _style_box(disabled, Color(0.12, 0.15, 0.18, 0.92), Color(0.30, 0.36, 0.40))
    button.add_theme_stylebox_override("normal", normal)
    button.add_theme_stylebox_override("hover", hover)
    button.add_theme_stylebox_override("pressed", pressed)
    button.add_theme_stylebox_override("disabled", disabled)
    button.add_theme_stylebox_override("focus", hover)
    button.focus_mode = Control.FOCUS_ALL
    parent.add_child(button)
    return button

func _make_label(parent: Node, text: String, pos: Vector2, size: Vector2, font_size := 16, color := COL_TEXT) -> Label:
    var label := Label.new()
    label.text = text
    label.position = pos
    label.custom_minimum_size = size
    label.size = size
    label.add_theme_color_override("font_color", color)
    label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.65))
    label.add_theme_constant_override("shadow_offset_x", 1)
    label.add_theme_constant_override("shadow_offset_y", 1)
    label.add_theme_font_size_override("font_size", font_size)
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    parent.add_child(label)
    return label

func _panel_style(parent: Node, pos: Vector2, size: Vector2) -> PanelContainer:
    var panel := PanelContainer.new()
    panel.position = pos
    panel.size = size
    panel.custom_minimum_size = size
    var style := StyleBoxFlat.new()
    _style_box(style, COL_PANEL, Color(0.62, 0.76, 0.84, 0.55))
    panel.add_theme_stylebox_override("panel", style)
    parent.add_child(panel)
    return panel

func _round_panel(color: Color) -> Panel:
    var panel := Panel.new()
    var style := StyleBoxFlat.new()
    _style_box(style, color, Color(0.95, 0.98, 1.0, 0.45))
    style.corner_radius_top_left = 48
    style.corner_radius_top_right = 48
    style.corner_radius_bottom_left = 48
    style.corner_radius_bottom_right = 48
    panel.add_theme_stylebox_override("panel", style)
    return panel

func _create_ui_core() -> void:
    ui_layer = CanvasLayer.new()
    ui_layer.name = "GameUI"
    add_child(ui_layer)

    var stats_panel := _panel_style(ui_layer, Vector2(14.0, 12.0), Vector2(342.0, 104.0))
    var stats_margin := MarginContainer.new()
    stats_margin.add_theme_constant_override("margin_left", 10)
    stats_margin.add_theme_constant_override("margin_right", 10)
    stats_margin.add_theme_constant_override("margin_top", 8)
    stats_margin.add_theme_constant_override("margin_bottom", 8)
    stats_panel.add_child(stats_margin)
    var stats_vbox := VBoxContainer.new()
    stats_vbox.add_theme_constant_override("separation", 2)
    stats_margin.add_child(stats_vbox)
    stats_label = Label.new()
    stats_label.add_theme_color_override("font_color", COL_TEXT)
    stats_label.add_theme_font_size_override("font_size", 16)
    stats_vbox.add_child(stats_label)
    status_label = Label.new()
    status_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.52))
    status_label.add_theme_font_size_override("font_size", 14)
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    stats_vbox.add_child(status_label)
    stats_panel.visible = false

    objective_panel_node = _panel_style(ui_layer, Vector2(14.0, 262.0), Vector2(300.0, 54.0))
    var objective_panel := objective_panel_node
    var obj_style := objective_panel.get_theme_stylebox("panel") as StyleBoxFlat
    if obj_style != null:
        var obj_dup := obj_style.duplicate() as StyleBoxFlat
        obj_dup.bg_color = Color(0.04, 0.07, 0.11, 0.38)
        objective_panel.add_theme_stylebox_override("panel", obj_dup)
    var obj_margin := MarginContainer.new()
    obj_margin.add_theme_constant_override("margin_left", 10)
    obj_margin.add_theme_constant_override("margin_right", 10)
    obj_margin.add_theme_constant_override("margin_top", 6)
    obj_margin.add_theme_constant_override("margin_bottom", 6)
    objective_panel.add_child(obj_margin)
    objective_label = Label.new()
    objective_label.add_theme_color_override("font_color", COL_TEXT)
    objective_label.add_theme_font_size_override("font_size", 13)
    objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    obj_margin.add_child(objective_label)

    compass_label = _make_label(ui_layer, "N", Vector2(500.0, 82.0), Vector2(76.0, 24.0), 16, Color(0.82, 0.92, 1.0))
    compass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    compass_label.visible = false
    crosshair_label = _make_label(ui_layer, "+", Vector2(468.0, 252.0), Vector2(24.0, 24.0), 24, Color(1.0, 1.0, 1.0, 0.9))
    crosshair_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    crosshair_label.visible = false

    var top_buttons := HBoxContainer.new()
    hud_top_buttons = top_buttons
    top_buttons.position = Vector2(736.0, 12.0)
    top_buttons.add_theme_constant_override("separation", 6)
    ui_layer.add_child(top_buttons)
    var menu_button := _make_button("≡", top_buttons, Vector2(44.0, 44.0))
    menu_button.pressed.connect(func() -> void: show_panel("menu"))
    var map_button := _make_button("◎", top_buttons, Vector2(44.0, 44.0))
    map_button.pressed.connect(func() -> void: _open_worldmap())
    var radial_button := _make_button("◆", top_buttons, Vector2(44.0, 44.0))
    radial_button.pressed.connect(toggle_radial)

    minimap_panel = _round_panel(Color(0.78, 0.86, 0.94, 0.88))
    minimap_panel.position = Vector2(14.0, 124.0)
    minimap_panel.size = Vector2(132.0, 132.0)
    var mm_style := StyleBoxFlat.new()
    mm_style.bg_color = Color(0.05, 0.08, 0.11, 0.30)
    mm_style.border_width_left = 0
    mm_style.border_width_right = 0
    mm_style.border_width_top = 0
    mm_style.border_width_bottom = 0
    mm_style.set_corner_radius_all(10)
    minimap_panel.add_theme_stylebox_override("panel", mm_style)
    ui_layer.add_child(minimap_panel)
    var map_label := _make_label(minimap_panel, _tr("hud_map_label"), Vector2(58.0, 4.0), Vector2(48.0, 20.0), 13, COL_PANEL)
    map_label.visible = false
    minimap_viewport = SubViewport.new()
    minimap_viewport.size = Vector2i(116, 96)
    minimap_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
    add_child(minimap_viewport)
    minimap_camera = Camera3D.new()
    minimap_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    minimap_camera.size = 34.0
    minimap_camera.far = 90.0
    minimap_viewport.add_child(minimap_camera)
    var minimap_rect := TextureRect.new()
    minimap_rect.texture = minimap_viewport.get_texture()
    minimap_rect.position = Vector2(8.0, 26.0)
    minimap_rect.size = Vector2(116.0, 96.0)
    minimap_rect.stretch_mode = TextureRect.STRETCH_SCALE
    minimap_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    minimap_panel.add_child(minimap_rect)
    preview_viewport = SubViewport.new()
    preview_viewport.size = Vector2i(320, 240)
    preview_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
    add_child(preview_viewport)
    preview_camera = Camera3D.new()
    preview_camera.fov = 55.0
    preview_camera.far = 80.0
    preview_camera.current = true
    preview_viewport.add_child(preview_camera)
    preview_rect = TextureRect.new()
    preview_rect.texture = preview_viewport.get_texture()
    preview_rect.custom_minimum_size = Vector2(348.0, 200.0)
    preview_rect.stretch_mode = TextureRect.STRETCH_SCALE
    preview_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    preview_rect.visible = false
    for zone_v in zones:
        var zone: Dictionary = zone_v
        var marker := ColorRect.new()
        var zone_color := Color(0.20, 0.55, 0.88)
        match str(zone["id"]):
            "glade": zone_color = Color(0.95, 0.55, 0.22)
            "bone_cave": zone_color = Color(0.30, 0.34, 0.38)
            "nomad": zone_color = Color(0.35, 0.68, 0.38)
            "meteor": zone_color = Color(0.25, 0.78, 0.92)
            "tower": zone_color = COL_DANGER
        marker.color = zone_color
        marker.size = Vector2(10.0, 10.0)
        minimap_panel.add_child(marker)
        minimap_markers[str(zone["id"])] = marker
    player_marker = ColorRect.new()
    player_marker.color = Color(1.0, 0.25, 0.15)
    player_marker.size = Vector2(12.0, 12.0)
    minimap_panel.add_child(player_marker)

    hint_label = _make_label(ui_layer, "", Vector2(560.0, 440.0), Vector2(384.0, 26.0), 15, Color(0.94, 0.97, 1.0))
    hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    hint_label.autowrap_mode = TextServer.AUTOWRAP_OFF
    hint_label.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.07, 0.95))
    hint_label.add_theme_constant_override("outline_size", 4)
    var hint_box := StyleBoxFlat.new()
    hint_box.bg_color = Color(0.04, 0.07, 0.11, 0.68)
    hint_box.set_corner_radius_all(8)
    hint_box.content_margin_left = 12.0
    hint_box.content_margin_right = 12.0
    hint_box.content_margin_top = 4.0
    hint_box.content_margin_bottom = 4.0
    hint_box.border_color = Color(0.62, 0.76, 0.84, 0.35)
    hint_box.set_border_width_all(1)
    hint_label.add_theme_stylebox_override("normal", hint_box)
    hotbar_label = _make_label(ui_layer, "", Vector2(270.0, 488.0), Vector2(420.0, 40.0), 15, COL_TEXT)
    hotbar_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    var hotbar_bg := _panel_style(ui_layer, Vector2(262.0, 482.0), Vector2(436.0, 48.0))
    hotbar_bg.z_index = -1
    hotbar_bg.visible = false

    message_label = _make_label(ui_layer, "", Vector2(230.0, 438.0), Vector2(500.0, 28.0), 17, Color(1.0, 0.86, 0.62))
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

    var actions_left := VBoxContainer.new()
    hud_actions_left = actions_left
    actions_left.position = Vector2(788.0, 96.0)
    actions_left.add_theme_constant_override("separation", 8)
    ui_layer.add_child(actions_left)
    touch_controls.append(actions_left)
    var craft_button := _make_button("", actions_left, Vector2(52.0, 52.0))
    craft_button.icon = _hud_icon_texture("axe")
    craft_button.expand_icon = true
    craft_button.pressed.connect(func() -> void: show_panel("craft"))
    var build_button := _make_button("", actions_left, Vector2(52.0, 52.0))
    build_button.icon = _hud_icon_texture("pick")
    build_button.expand_icon = true
    build_button.pressed.connect(func() -> void: show_panel("build"))
    var light_button := _make_button("", actions_left, Vector2(52.0, 52.0))
    light_button.icon = _hud_icon_texture("flashlight")
    light_button.expand_icon = true
    light_button.pressed.connect(toggle_flashlight)
    var eat_button := _make_button("", actions_left, Vector2(52.0, 52.0))
    eat_button.icon = _hud_icon_texture("meat")
    eat_button.expand_icon = true
    eat_button.pressed.connect(eat_food)
    var actions := VBoxContainer.new()
    hud_actions_right = actions
    actions.position = Vector2(892.0, 96.0)
    actions.add_theme_constant_override("separation", 8)
    ui_layer.add_child(actions)
    touch_controls.append(actions)
    var interact_button := _make_button("", actions, Vector2(52.0, 52.0))
    interact_button.icon = _hud_icon_texture("apple")
    interact_button.expand_icon = true
    interact_button.pressed.connect(perform_interact)
    var attack_button := _make_button("", actions, Vector2(52.0, 52.0))
    attack_button.icon = _hud_icon_texture("bolt")
    attack_button.expand_icon = true
    attack_button.pressed.connect(perform_melee)
    var shoot_button := _make_button("", actions, Vector2(52.0, 52.0))
    shoot_button.icon = _hud_icon_texture("cross")
    shoot_button.expand_icon = true
    shoot_button.pressed.connect(perform_ranged)
    var dog_button := _make_button("", actions, Vector2(52.0, 52.0))
    dog_button.icon = _hud_icon_texture("heart")
    dog_button.expand_icon = true
    dog_button.pressed.connect(scout_with_dog)

    radial_panel = _panel_style(ui_layer, Vector2(318.0, 132.0), Vector2(324.0, 278.0))
    radial_panel.visible = false
    var radial_margin := MarginContainer.new()
    radial_margin.add_theme_constant_override("margin_left", 14)
    radial_margin.add_theme_constant_override("margin_right", 14)
    radial_margin.add_theme_constant_override("margin_top", 12)
    radial_margin.add_theme_constant_override("margin_bottom", 12)
    radial_panel.add_child(radial_margin)
    var radial_vbox := VBoxContainer.new()
    radial_vbox.add_theme_constant_override("separation", 7)
    radial_margin.add_child(radial_vbox)
    var radial_title := Label.new()
    radial_title.text = _tr("radial_title")
    radial_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    radial_title.add_theme_color_override("font_color", COL_TEXT)
    radial_title.add_theme_font_size_override("font_size", 20)
    radial_vbox.add_child(radial_title)
    var radial_gather := _make_button(_tr("radial_gather"), radial_vbox, Vector2(296.0, 42.0))
    radial_gather.pressed.connect(func() -> void: perform_interact())
    var radial_fire := _make_button(_tr("radial_fire"), radial_vbox, Vector2(296.0, 42.0))
    radial_fire.pressed.connect(func() -> void: build_item("campfire"))
    var radial_light := _make_button(_tr("radial_light"), radial_vbox, Vector2(296.0, 42.0))
    radial_light.pressed.connect(toggle_flashlight)
    var radial_return := _make_button(_tr("radial_return"), radial_vbox, Vector2(296.0, 42.0))
    radial_return.pressed.connect(func() -> void: fast_travel("glade"))
    var radial_dog := _make_button(_tr("radial_dog"), radial_vbox, Vector2(296.0, 42.0))
    radial_dog.pressed.connect(scout_with_dog)
    var radial_eat := _make_button(_tr("radial_eat"), radial_vbox, Vector2(296.0, 42.0))
    radial_eat.pressed.connect(eat_food)
    var radial_shelter := _make_button(_tr("radial_shelter"), radial_vbox, Vector2(296.0, 42.0))
    radial_shelter.pressed.connect(func() -> void: build_item("shelter"))
    var radial_close := _make_button(_tr("close"), radial_vbox, Vector2(296.0, 42.0))
    radial_close.pressed.connect(hide_radial)

    joystick_base = _round_panel(Color(0.95, 0.98, 1.0, 0.16))
    joystick_base.size = Vector2(112.0, 112.0)
    joystick_base.visible = false
    ui_layer.add_child(joystick_base)
    joystick_knob = _round_panel(Color(0.95, 0.55, 0.22, 0.72))
    joystick_knob.size = Vector2(52.0, 52.0)
    joystick_knob.visible = false
    ui_layer.add_child(joystick_knob)

    panel = _panel_style(ui_layer, Vector2(572.0, 72.0), Vector2(372.0, 420.0))
    panel.visible = false
    var margin := MarginContainer.new()
    margin.add_theme_constant_override("margin_left", 12)
    margin.add_theme_constant_override("margin_right", 12)
    margin.add_theme_constant_override("margin_top", 10)
    margin.add_theme_constant_override("margin_bottom", 10)
    panel.add_child(margin)
    var vbox := VBoxContainer.new()
    panel_vbox = vbox
    vbox.add_theme_constant_override("separation", 8)
    margin.add_child(vbox)
    panel_title = Label.new()
    panel_title.add_theme_color_override("font_color", COL_TEXT)
    panel_title.add_theme_font_size_override("font_size", 20)
    vbox.add_child(panel_title)
    panel_body = Label.new()
    panel_body.add_theme_color_override("font_color", COL_TEXT)
    panel_body.add_theme_font_size_override("font_size", 14)
    panel_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    panel_body.custom_minimum_size = Vector2(348.0, 74.0)
    vbox.add_child(panel_body)
    var scroll := ScrollContainer.new()
    scroll.custom_minimum_size = Vector2(348.0, 60.0)
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    panel_scroll = scroll
    vbox.add_child(scroll)
    panel_buttons = VBoxContainer.new()
    panel_buttons.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    panel_buttons.add_theme_constant_override("separation", 6)
    scroll.add_child(panel_buttons)
    # panels already end with a Back button; a second Close here duplicated it
    vbox.add_theme_constant_override("separation", 8)

    overlay = _panel_style(ui_layer, Vector2(280.0, 150.0), Vector2(400.0, 235.0))
    overlay.visible = false
    var overlay_margin := MarginContainer.new()
    overlay_margin.add_theme_constant_override("margin_left", 18)
    overlay_margin.add_theme_constant_override("margin_right", 18)
    overlay_margin.add_theme_constant_override("margin_top", 16)
    overlay_margin.add_theme_constant_override("margin_bottom", 16)
    overlay.add_child(overlay_margin)
    var overlay_vbox := VBoxContainer.new()
    overlay_vbox.add_theme_constant_override("separation", 10)
    overlay_margin.add_child(overlay_vbox)
    overlay_title = Label.new()
    overlay_title.add_theme_color_override("font_color", COL_TEXT)
    overlay_title.add_theme_font_size_override("font_size", 26)
    overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    overlay_vbox.add_child(overlay_title)
    overlay_body = Label.new()
    overlay_body.add_theme_color_override("font_color", COL_TEXT)
    overlay_body.add_theme_font_size_override("font_size", 16)
    overlay_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    overlay_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    overlay_body.custom_minimum_size = Vector2(364.0, 72.0)
    overlay_vbox.add_child(overlay_body)
    overlay_resume_button = _make_button(_tr("resume"), overlay_vbox, Vector2(364.0, 48.0))
    overlay_resume_button.pressed.connect(resume_game)
    overlay_restart_button = _make_button(_tr("restart"), overlay_vbox, Vector2(364.0, 48.0))
    overlay_restart_button.pressed.connect(restart_run)

func _create_ui() -> void:
    _create_ui_core()
    _create_hud_redesign()
    _create_flow_ui()
    _create_worldmap_ui()

func _reset_run() -> void:
    var kept_obstacles: Array = []
    for ob_v in obstacles:
        if not bool((ob_v as Dictionary).get("dynamic", false)):
            kept_obstacles.append(ob_v)
    obstacles = kept_obstacles
    for fp_v in dyn_footprints:
        var fp_old: Node = (fp_v as Dictionary).get("node")
        if is_instance_valid(fp_old):
            fp_old.queue_free()
    dyn_footprints.clear()
    for tr_v in tracers:
        var tr_old: Node = (tr_v as Dictionary).get("node")
        if is_instance_valid(tr_old):
            tr_old.queue_free()
    tracers.clear()
    for sb_v in snowballs:
        var sb_old: Node = (sb_v as Dictionary).get("node")
        if is_instance_valid(sb_old):
            sb_old.queue_free()
    snowballs.clear()
    producers.clear()
    for ping_old_v in ping_markers.duplicate():
        var ping_old_node: Node = (ping_old_v as Dictionary).get("node")
        if is_instance_valid(ping_old_node):
            ping_old_node.queue_free()
    ping_markers.clear()
    explored_cells.clear()
    explored_last_reveal_pos = Vector3(9999.0, 0.0, 9999.0)
    waypoint_on = false
    waypoint_pos = Vector3.ZERO
    if waypoint_beacon != null and is_instance_valid(waypoint_beacon):
        waypoint_beacon.visible = false
    _init_inventory()
    health = 100.0
    hunger = 82.0
    body_temp = 86.0
    stamina = 100.0
    thirst = 85.0
    wetness = 0.0
    calories = 1600.0
    oxygen = 100.0
    bleed_timer = 0.0
    sick_timer = 0.0
    sprain_timer = 0.0
    last_food_kind = ""
    tool_durability = {"axe": 100.0, "pickaxe": 100.0, "bow": 100.0, "rifle": 100.0}
    tools_crafted.clear()
    item_born.clear()
    jump_y = 0.0
    jump_vy = 0.0
    grounded = true
    crouching = false
    dodge_timer = 0.0
    dodge_cd = 0.0
    dodge_vel = Vector3.ZERO
    player_vel = Vector3.ZERO
    xp = 0
    level = 1
    skill_points = 0
    skills = {"survival": 0, "tracker": 0, "builder": 0, "marksman": 0}
    equipment = {"axe": false, "pickaxe": false, "coat": false, "bow": false, "rifle": false, "flashlight": false}
    quest_index = 0
    recording_found = false
    radio_repaired = false
    tower_repaired = false
    storms_survived = 0
    time_hours = 8.0
    day = 1
    _roll_bounty()
    _roll_merchant_stock()
    flashlight_battery = 100.0
    weather = "clear"
    storm_timer = 0.0
    next_storm_in = 95.0
    weather_intensity = 0.0
    wind_speed = 0.15
    wind_direction = 0.0
    humidity = 0.45
    weather_transition_amount = 1.0
    elapsed = 0.0
    dog_mode = "follow"
    dog_cooldown = 0.0
    camera_yaw = 0.05
    camera_pitch = -0.04
    player_facing = Vector3(-sin(camera_yaw), 0.0, -cos(camera_yaw)).normalized()
    for zone_v in zones:
        var zone: Dictionary = zone_v
        zone["discovered"] = str(zone["id"]) == "glade"
    for built_v in built_objects:
        var built: Dictionary = built_v
        var built_node: Node = built.get("node", null)
        if is_instance_valid(built_node):
            built_node.queue_free()
    built_objects.clear()
    var kept_sources: Array = []
    for source_v in heat_sources:
        var source: Dictionary = source_v
        var source_pos: Vector3 = source["pos"]
        if str(source["kind"]) == "campfire" and source_pos.distance_to(_zone_pos("nomad")) < 0.1:
            kept_sources.append(source)
    heat_sources = kept_sources
    for resource_v in resources:
        var resource: Dictionary = resource_v
        resource["active"] = true
        resource["respawn"] = 0.0
        var res_node: Node3D = resource["node"]
        res_node.visible = true
    for enemy_v in enemies:
        var enemy: Dictionary = enemy_v
        enemy["active"] = true
        enemy["hp"] = float(enemy["max_hp"])
        var enemy_pos: Vector3 = enemy["spawn"]
        enemy["pos"] = enemy_pos
        var enemy_node: Node3D = enemy["node"]
        enemy_node.visible = true
        enemy_node.position = enemy_pos
    var start := _zone_pos("glade") + Vector3(0.0, 0.0, 3.0)
    if player != null:
        player.position = Vector3(start.x, ground_y(start.x, start.z), start.z)
        player.rotation.y = atan2(player_facing.x, player_facing.z)
    if dog != null:
        var cam_right := Vector3(cos(camera_yaw), 0.0, -sin(camera_yaw))
        var dog_start: Vector3 = start + cam_right * 3.4 + player_facing * 0.6
        dog.position = Vector3(dog_start.x, ground_y(dog_start.x, dog_start.z), dog_start.z)
        dog.rotation.y = atan2(player_facing.x, player_facing.z) + 1.57
    if flashlight != null:
        flashlight.visible = false
    hud_hidden = false
    if ui_layer != null:
        ui_layer.visible = true
    game_state = "playing"
    overlay.visible = false
    hide_panel()
    hide_radial()
    _update_hud(true)

func restart_run() -> void:
    _reset_run()
    notify("New run started.")

func resume_game() -> void:
    if downed_pending:
        _respawn_at_glade()
        return
    if game_state == "paused":
        game_state = "playing"
    overlay.visible = false

func _set_quality(value: String, reset_scale := true) -> void:
    if not value in ["low", "medium", "high"]:
        value = "medium"
    quality = value
    perf_index = ["low", "medium", "high"].find(quality)
    if camera != null:
        camera.far = 150.0 if quality == "low" else (220.0 if quality == "medium" else 260.0)
    if reset_scale:
        render_scale = 0.75 if quality == "low" else 1.0
    _apply_render_scale()
    if sun != null:
        sun.shadow_enabled = quality != "low"
        sun.directional_shadow_max_distance = 40.0 if quality == "low" else (55.0 if quality == "medium" else 75.0)
    if environment != null:
        environment.glow_enabled = quality != "low"
    RenderingServer.directional_shadow_atlas_set_size(1024 if quality == "low" else (2048 if quality == "medium" else 4096), false)
    if is_inside_tree():
        for node in get_tree().get_nodes_in_group("veg_chunk"):
            if node is MultiMeshInstance3D and is_instance_valid(node):
                (node as MultiMeshInstance3D).visibility_range_end = _veg_view_distance()
        terrain_stream_last_lod = -1
        _update_terrain_chunk_streaming(player.position if player != null else Vector3.ZERO, true)
    _apply_particle_quality()

func _apply_particle_quality() -> void:
    if snow_particles != null:
        snow_particles.amount = {"low": 55, "medium": 90, "high": 130}.get(quality, 90)

func _apply_render_scale() -> void:
    var vp_root := get_viewport()
    if vp_root == null:
        return
    vp_root.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
    vp_root.scaling_3d_scale = clampf(render_scale, 0.5, 1.0)

func _cycle_render_scale() -> void:
    var steps := [0.5, 0.6, 0.7, 0.8, 0.9, 1.0]
    var best := 0
    for i in range(steps.size()):
        if absf(float(steps[i]) - render_scale) < 0.06:
            best = i
            break
    render_scale = float(steps[(best + 1) % steps.size()])
    _apply_render_scale()
    if panel != null and panel.visible:
        refresh_panel()

func _make_center_box(parent: Node, box_size := Vector2(960.0, 540.0)) -> Control:
    var box := Control.new()
    box.name = "CenterBox"
    box.size = box_size
    box.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(box)
    centered_boxes.append(box)
    _position_center_boxes()
    return box

func _position_center_boxes() -> void:
    var vp := get_viewport().get_visible_rect().size
    if vp.x <= 0.0 or vp.y <= 0.0:
        vp = Vector2(960.0, 540.0)
    for box_v in centered_boxes.duplicate():
        if not is_instance_valid(box_v):
            centered_boxes.erase(box_v)
            continue
        var box := box_v as Control
        if box == null:
            continue
        box.position = ((vp - box.size) * 0.5).round()

func _item_count(item: String) -> int:
    return int(inventory.get(item, 0))

func _add_item(item: String, amount: int) -> void:
    inventory[item] = _item_count(item) + amount
    if amount > 0 and item in ["cooked_meat", "raw_meat", "fish"]:
        item_born[item] = elapsed

func _cost_text(cost: Dictionary) -> String:
    var parts: Array[String] = []
    for key_v in cost.keys():
        var key := str(key_v)
        parts.append("%s %d" % [_item_label(key), int(cost[key])])
    return ", ".join(parts)

func _item_label(key: String) -> String:
    if ITEM_NAMES.has(key):
        var pair: Array = ITEM_NAMES[key]
        return str(pair[0] if set_language == "id" else pair[1])
    return key.capitalize()

func _can_afford(cost: Dictionary) -> bool:
    for key_v in cost.keys():
        var key := str(key_v)
        if _item_count(key) < int(cost[key]):
            return false
    return true

func _pay_cost(cost: Dictionary) -> bool:
    if not _can_afford(cost):
        return false
    for key_v in cost.keys():
        var key := str(key_v)
        inventory[key] = _item_count(key) - int(cost[key])
    return true

func _gain_xp(amount: int) -> void:
    xp += amount
    var needed := level * 60
    while xp >= needed:
        xp -= needed
        level += 1
        skill_points += 1
        needed = level * 60
        notify("Level up: skill point available in Skills.")

func notify(text: String) -> void:
    var important := text.contains("!") or text.contains("Achievement") or text.contains("Locked") or text.contains("WARNING")
    var shown := _localize_notice(text)
    last_notice_raw = text
    if message_label != null:
        message_label.text = shown
        message_label.add_theme_color_override("font_color", Color(1.0, 0.75, 0.55) if important else COL_TEXT)
    message_timer = 5.2 if important else 3.2

func _play_tone(freq: float, duration: float) -> void:
    if audio_player == null:
        return
    var area_zone := _zone_at_player() if player != null else ""
    if area_zone == "bone_cave":
        freq *= 0.72
        duration *= 1.35
    var key := str(freq) + "_" + str(duration) + "_" + area_zone
    if not audio_cache.has(key):
        var sample_rate := 22050
        var frames := int(sample_rate * duration)
        var samples := PackedFloat32Array()
        samples.resize(frames)
        for i in range(frames):
            var t := float(i) / float(sample_rate)
            var envelope := 1.0 - float(i) / float(maxi(1, frames))
            samples[i] = sin(TAU * freq * t) * envelope * 0.55
        samples = _apply_area_audio(samples, freq)
        var data := PackedByteArray()
        data.resize(frames)
        for i in range(frames):
            data[i] = int(clampf(128.0 + samples[i] * 110.0, 1.0, 254.0))
        var stream := AudioStreamWAV.new()
        stream.format = AudioStreamWAV.FORMAT_8_BITS
        stream.mix_rate = sample_rate
        stream.stereo = false
        stream.data = data
        audio_cache[key] = stream
    audio_player.stream = audio_cache[key] as AudioStreamWAV
    audio_player.pitch_scale = rng.randf_range(0.97, 1.03)
    audio_player.play()

func _world_position_ahead(distance: float) -> Vector3:
    var base := player.position
    var dir := player_facing
    dir.y = 0.0
    if dir.length() < 0.01:
        dir = Vector3(0.0, 0.0, -1.0)
    dir = dir.normalized()
    var pos := base + dir * distance
    pos.x = clampf(pos.x, WORLD_MIN_X + 2.0, WORLD_MAX_X - 2.0)
    pos.z = clampf(pos.z, WORLD_MIN_Z + 2.0, WORLD_MAX_Z - 2.0)
    pos.y = ground_y(pos.x, pos.z)
    return pos

func _near_station(kind: String) -> bool:
    for station_v in stations:
        var station: Dictionary = station_v
        if str(station["kind"]) == kind:
            var pos: Vector3 = station["pos"]
            if player.position.distance_to(pos) <= float(station["radius"]):
                return true
    for built_v in built_objects:
        var built: Dictionary = built_v
        if str(built["id"]) == kind or (kind == "workbench" and str(built["id"]) == "workbench2"):
            var pos2: Vector3 = built["pos"]
            if player.position.distance_to(pos2) <= 3.2:
                return true
    return false

func _recipes() -> Array:
    return [
        {"id": "stone_axe", "name": "Stone Axe", "desc": "Harvest wood faster.", "cost": {"wood": 2, "stone": 2}, "station": "workbench"},
        {"id": "stone_pickaxe", "name": "Stone Pickaxe", "desc": "Harvest stone faster.", "cost": {"wood": 2, "stone": 3}, "station": "workbench"},
        {"id": "warm_coat", "name": "Warm Coat", "desc": "Better cold resistance.", "cost": {"pelt": 2, "cloth": 1}, "station": "workbench"},
        {"id": "bow", "name": "Crude Bow", "desc": "Ranged weapon using arrows.", "cost": {"wood": 3, "fat": 1}, "station": "workbench"},
        {"id": "rifle", "name": "Repaired Rifle", "desc": "Strong ranged weapon using ammo.", "cost": {"scrap": 5, "wood": 2}, "station": "workbench", "requires_radio": true},
        {"id": "arrows", "name": "Wooden Arrows x6", "desc": "Ammo for the bow.", "cost": {"wood": 2, "stone": 1}, "station": ""},
        {"id": "ammo", "name": "Rifle Ammo x6", "desc": "Ammo for the rifle.", "cost": {"scrap": 2, "stone": 1}, "station": "workbench"},
        {"id": "cooked_meat", "name": "Cooked Meat", "desc": "Use fire fat. Better than raw meat.", "cost": {"raw_meat": 1, "wood": 1}, "station": "cooking"},
        {"id": "dry_wood", "name": "Dry Wood", "desc": "Dry storm-soaked wood by the fire.", "cost": {"wet_wood": 1}, "station": "campfire"},
        {"id": "bandage", "name": "Bandage", "desc": "Restore health.", "cost": {"cloth": 1, "fat": 1}, "station": "cooking"},
        {"id": "melt_water", "name": "Melt Snow (Dirty Water)", "desc": "Melt snow into dirty water at a cooking pot.", "cost": {}, "station": "cooking"},
        {"id": "purify_water", "name": "Purify Water", "desc": "Boil dirty water clean at a purifier.", "cost": {"dirty_water": 1}, "station": "purifier", "time": 4.0},
        {"id": "repair_tools", "name": "Repair Tools", "desc": "Restore tool durability at a workbench.", "cost": {"scrap": 2}, "station": "workbench"},
        {"id": "dried_meat", "name": "Dried Meat", "desc": "Preserve raw meat on a drying rack. Never spoils.", "cost": {"raw_meat": 1}, "station": "drying_rack", "time": 6.0},
        {"id": "smelt_ingot", "name": "Smelt Ingot", "desc": "Smelt ore into an iron ingot at a furnace.", "cost": {"ore": 2, "wood": 1}, "station": "furnace", "time": 8.0, "requires_blueprint": "furnace"},
        {"id": "charge_battery", "name": "Charge Battery", "desc": "Recharge the flashlight battery.", "cost": {"scrap": 1}, "station": "workbench"},
    ]

func _build_definitions() -> Array:
    var all_defs := [
        {"id": "campfire", "name": "Campfire", "desc": "Heat source. Burns fuel over time.", "cost": {"wood": 3, "stone": 2}},
        {"id": "brazier", "name": "Brazier", "desc": "Durable heat source.", "cost": {"wood": 2, "scrap": 2}},
        {"id": "workbench", "name": "Workbench", "desc": "Required for most crafting.", "cost": {"wood": 4, "scrap": 2}},
        {"id": "cooking_pot", "name": "Cooking Pot", "desc": "Cook meat near fire.", "cost": {"scrap": 2, "stone": 1}},
        {"id": "bed", "name": "Bed", "desc": "Sleep to morning. Requires shelter or campfire nearby.", "cost": {"wood": 4, "fat": 1}},
        {"id": "shelter", "name": "Shelter", "desc": "Warm base. Counts toward network.", "cost": {"wood": 6, "scrap": 4}},
        {"id": "purifier", "name": "Water Purifier", "desc": "Boil dirty water clean.", "cost": {"scrap": 2, "stone": 2}},
        {"id": "drying_rack", "name": "Drying Rack", "desc": "Preserve meat into dried meat.", "cost": {"wood": 4}},
        {"id": "furnace", "name": "Furnace", "desc": "Smelt ore into ingots. Needs Furnace Blueprint.", "cost": {"stone": 4, "scrap": 3}},
        {"id": "farm_plot", "name": "Farm Plot", "desc": "Grow herbs over time. Harvest at the plot.", "cost": {"wood": 3, "cloth": 1}},
        {"id": "fish_trap", "name": "Fish Trap", "desc": "Catches fish over time. Place near water.", "cost": {"wood": 3, "cloth": 1}},
        {"id": "rain_collector", "name": "Melt Collector", "desc": "Collects dirty water over time.", "cost": {"wood": 2, "cloth": 2}},
        {"id": "chest", "name": "Storage Chest", "desc": "Deposit and withdraw supplies.", "cost": {"wood": 4, "scrap": 1}},
        {"id": "respawn_totem", "name": "Respawn Totem", "desc": "Wake here instead of losing the run.", "cost": {"wood": 2, "stone": 3}},
        {"id": "door", "name": "Door", "desc": "Blocks the way when closed. Interact to toggle.", "cost": {"wood": 3}},
        {"id": "spike_trap", "name": "Spike Trap", "desc": "Damages enemies that step on it.", "cost": {"wood": 3, "stone": 2}},
        {"id": "alarm_bell", "name": "Alarm Bell", "desc": "Rings when enemies approach your base.", "cost": {"wood": 2, "scrap": 1}},
        {"id": "barricade", "name": "Barricade", "desc": "Wooden wall enemies must break through.", "cost": {"wood": 5}},
        {"id": "foundation", "name": "Foundation", "desc": "Dry platform for roofs and doors.", "cost": {"wood": 4}},
        {"id": "roof", "name": "Roof", "desc": "Shelter from storm wetness. Needs a foundation or shelter nearby.", "cost": {"wood": 5, "cloth": 2}},
        {"id": "workbench2", "name": "Upgraded Workbench", "desc": "Counts as a workbench, sturdier setup.", "cost": {"ingot": 2, "wood": 4}},
        {"id": "signpost", "name": "Signpost", "desc": "Interact to read directions.", "cost": {"wood": 1}},
        {"id": "purifier", "name": "Water Purifier", "desc": "Boil dirty water clean.", "cost": {"scrap": 2, "stone": 2}},
        {"id": "drying_rack", "name": "Drying Rack", "desc": "Preserve meat into dried meat.", "cost": {"wood": 4}},
        {"id": "furnace", "name": "Furnace", "desc": "Smelt ore into ingots. Needs Furnace Blueprint.", "cost": {"stone": 4, "scrap": 3}},
        {"id": "farm_plot", "name": "Farm Plot", "desc": "Grow herbs over time. Harvest at the plot.", "cost": {"wood": 3, "cloth": 1}},
        {"id": "fish_trap", "name": "Fish Trap", "desc": "Catches fish over time. Place near water.", "cost": {"wood": 3, "cloth": 1}},
        {"id": "rain_collector", "name": "Melt Collector", "desc": "Collects dirty water over time.", "cost": {"wood": 2, "cloth": 2}},
        {"id": "chest", "name": "Storage Chest", "desc": "Deposit and withdraw supplies.", "cost": {"wood": 4, "scrap": 1}},
        {"id": "respawn_totem", "name": "Respawn Totem", "desc": "Wake here instead of losing the run.", "cost": {"wood": 2, "stone": 3}},
        {"id": "door", "name": "Door", "desc": "Blocks the way when closed. Interact to toggle.", "cost": {"wood": 3}},
        {"id": "spike_trap", "name": "Spike Trap", "desc": "Damages enemies that step on it.", "cost": {"wood": 3, "stone": 2}},
        {"id": "alarm_bell", "name": "Alarm Bell", "desc": "Rings when enemies approach your base.", "cost": {"wood": 2, "scrap": 1}},
        {"id": "barricade", "name": "Barricade", "desc": "Wooden wall enemies must break through.", "cost": {"wood": 5}},
        {"id": "foundation", "name": "Foundation", "desc": "Dry platform. Kept wood burns better here.", "cost": {"wood": 4}},
        {"id": "roof", "name": "Roof", "desc": "Shelter from storm wetness. Needs a foundation or shelter nearby.", "cost": {"wood": 5, "cloth": 2}},
        {"id": "workbench2", "name": "Upgraded Workbench", "desc": "Counts as a workbench, sturdier setup.", "cost": {"ingot": 2, "wood": 4}},
        {"id": "signpost", "name": "Signpost", "desc": "Interact to read directions.", "cost": {"wood": 1}},
        {"id": "zipline", "name": "Zipline", "desc": "Ride between two posts. Interact at either end.", "cost": {"wood": 4, "scrap": 2, "cloth": 1}},
        {"id": "ladder", "name": "Ladder", "desc": "Climb up and down. Interact to grab it.", "cost": {"wood": 3}},
    ]
    var seen_ids := {}
    var unique_defs: Array = []
    for def_v in all_defs:
        var def_id := str(def_v["id"])
        if not seen_ids.has(def_id):
            seen_ids[def_id] = true
            unique_defs.append(def_v)
    return unique_defs

func _equipment_key_for_recipe(recipe_id: String) -> String:
    match recipe_id:
        "stone_axe": return "axe"
        "stone_pickaxe": return "pickaxe"
        "warm_coat": return "coat"
        "bow": return "bow"
        "rifle": return "rifle"
        _: return ""

func _apply_craft_effect(recipe_id: String) -> void:
    var equipment_key := _equipment_key_for_recipe(recipe_id)
    match recipe_id:
        "stone_axe", "stone_pickaxe", "warm_coat", "bow", "rifle":
            equipment[equipment_key] = true
            tools_crafted[equipment_key] = true
        "arrows":
            _add_item("arrows", 6)
        "ammo":
            _add_item("ammo", 6)
        "cooked_meat":
            _add_item("cooked_meat", 1)
        "bandage":
            _add_item("cloth", 0)
            inventory["bandage"] = int(inventory.get("bandage", 0)) + 1
        "melt_water":
            _add_item("dirty_water", 1)
        "dry_wood":
            _add_item("wood", 1)
        "purify_water":
            _add_item("clean_water", 1)
        "repair_tools":
            for tool_key in tool_durability.keys():
                tool_durability[tool_key] = minf(100.0, float(tool_durability[tool_key]) + 60.0)
                if float(tool_durability[tool_key]) > 0.0 and bool(tools_crafted.get(tool_key, false)):
                    equipment[tool_key] = true
            notify("Tools repaired.")
        "dried_meat":
            _add_item("dried_meat", 1)
        "smelt_ingot":
            _add_item("ingot", 1)
            _unlock_achievement("first_ingot", "First Ingot")
            _codex_add("ingot", "Iron Ingot")
        "charge_battery":
            flashlight_battery = 100.0
            notify("Flashlight charged.")
    if recipe_id in ["arrows", "ammo", "cooked_meat", "bandage"] and randf() < 0.20:
        if recipe_id == "arrows":
            _add_item("arrows", 3)
        elif recipe_id == "ammo":
            _add_item("ammo", 3)
        elif recipe_id == "cooked_meat":
            _add_item("cooked_meat", 1)
        elif recipe_id == "bandage":
            inventory["bandage"] = int(inventory.get("bandage", 0)) + 1
        notify("Superior quality craft!")

func _process_craft_queue() -> void:
    while not craft_queue.is_empty() and float(craft_queue[0]["finish"]) <= elapsed:
        var done: Dictionary = craft_queue.pop_front()
        var done_id := str(done["id"])
        _apply_craft_effect(done_id)
        _gain_xp(12)
        _play_tone(520.0, 0.14)
        notify("Crafted: " + _item_label(done_id))
        _unlock_achievement("first_craft", "First Craft")
        _check_quests()
        _update_hud(true)
        if panel.visible:
            refresh_panel()

func _tick_producers() -> void:
    for prod_v in producers:
        var prod: Dictionary = prod_v
        if elapsed < float(prod["next"]):
            continue
        match str(prod["kind"]):
            "farm":
                prod["stage"] = mini(3, int(prod["stage"]) + 1)
                var sprouts: Node3D = prod["sprouts"]
                if is_instance_valid(sprouts):
                    var ss := 0.35 + float(prod["stage"]) * 0.3
                    sprouts.scale = Vector3(ss, ss, ss)
                prod["next"] = elapsed + 45.0
            "fish_trap":
                _add_item("fish", 1)
                if player.position.distance_to(prod["pos"]) < 25.0:
                    notify("Fish trap caught a fish.")
                prod["next"] = elapsed + 50.0
            "collector":
                _add_item("dirty_water", 1)
                if player.position.distance_to(prod["pos"]) < 25.0:
                    notify("Melt collector gathered water.")
                prod["next"] = elapsed + (40.0 if weather == "storm" else 100.0) * (1.6 if _ambient_temperature() < -20.0 else 1.0)

func _harvest_farm(station_pos: Vector3) -> void:
    for prod_v in producers:
        var prod: Dictionary = prod_v
        if str(prod["kind"]) != "farm":
            continue
        var ppos: Vector3 = prod["pos"]
        if ppos.distance_to(player.position) > 3.0:
            continue
        if int(prod["stage"]) >= 3:
            prod["stage"] = 0
            var sprouts2: Node3D = prod["sprouts"]
            if is_instance_valid(sprouts2):
                sprouts2.scale = Vector3.ONE * 0.35
            prod["next"] = elapsed + 45.0
            if day % 2 == 0:
                _add_item("herb", 2)
            else:
                _add_item("herb", 1)
                _add_item("fish", 1)
            _add_item("raw_meat", 1)
            notify("Harvested herbs and greens.")
            _play_tone(660.0, 0.09)
            _update_hud(true)
        else:
            notify("Crops still growing (%d/3)." % int(prod["stage"]))
        return

func _roll_bounty() -> void:
    var items := ["wood", "stone", "scrap", "food"]
    bounty = {"item": items[rng.randi_range(0, items.size() - 1)], "need": rng.randi_range(8, 16), "progress": 0, "done_day": -1}

func _bounty_add(item: String, amount: int) -> void:
    if str(bounty.get("item", "")) != item or int(bounty.get("done_day", -1)) == day:
        return
    bounty["progress"] = int(bounty["progress"]) + amount
    if int(bounty["progress"]) >= int(bounty["need"]):
        bounty["done_day"] = day
        var reward := 3 + int(bounty["need"]) / 4
        _add_item("scrap", reward)
        _gain_xp(20)
        _unlock_achievement("bounty_hunter", "Bounty Hunter")
        notify("Bounty complete! +%d scrap." % reward)
        _play_tone(880.0, 0.15)

func _roll_merchant_stock() -> void:
    merchant_prices.clear()
    var bases := {"cooked_meat": 2, "clean_water": 1, "bandage": 2, "arrows": 1, "ammo": 1}
    for item in bases.keys():
        merchant_prices[item] = maxi(1, int(round(float(bases[item]) * (0.7 + randf() * 0.8))))

func _merchant_buy(item: String) -> bool:
    if not _near_station("merchant"):
        notify("Visit the trading post at Hunter's Glade first.")
        return false
    if merchant_prices.is_empty():
        _roll_merchant_stock()
    var price := int(merchant_prices.get(item, 99))
    if _item_count("scrap") < price:
        notify("Not enough scrap.")
        return false
    inventory["scrap"] = _item_count("scrap") - price
    _add_item(item, 1)
    _unlock_achievement("first_trade", "First Trade")
    notify("Bought %s for %d scrap." % [_item_label(item), price])
    _update_hud(true)
    if panel.visible:
        refresh_panel()
    return true

func _merchant_sell(item: String) -> bool:
    if not _near_station("merchant"):
        notify("Visit the trading post at Hunter's Glade first.")
        return false
    if _item_count(item) <= 0:
        notify("Nothing to sell.")
        return false
    var prices := {"pelt": 3, "ingot": 5, "fat": 1}
    var gain := int(prices.get(item, 1))
    inventory[item] = _item_count(item) - 1
    _add_item("scrap", gain)
    _unlock_achievement("first_trade", "First Trade")
    notify("Sold %s for %d scrap." % [_item_label(item), gain])
    _update_hud(true)
    if panel.visible:
        refresh_panel()
    return true

func _chest_deposit_all() -> void:
    if mp_mode == "client":
        mp_tx_seq += 1
        _rpc_chest_op.rpc_id(1, "deposit", mp_tx_seq)
        notify("Chest operation sent to host.")
        return
    for item in ["wood", "stone", "scrap", "cloth"]:
        var c := _item_count(item)
        if c > 0:
            chest_storage[item] = int(chest_storage.get(item, 0)) + c
            inventory[item] = 0
    notify("Deposited supplies into the chest.")
    if mp_mode == "host":
        _rpc_chest_state.rpc(_mp_chest_serialize())
    _update_hud(true)
    if panel.visible:
        refresh_panel()

func _chest_withdraw_all() -> void:
    if mp_mode == "client":
        mp_tx_seq += 1
        _rpc_chest_op.rpc_id(1, "withdraw", mp_tx_seq)
        notify("Chest operation sent to host.")
        return
    for item_v in chest_storage.keys():
        _add_item(str(item_v), int(chest_storage[item_v]))
    chest_storage.clear()
    if mp_mode == "host":
        _rpc_chest_state.rpc(_mp_chest_serialize())
    notify("Withdrew everything from the chest.")
    _update_hud(true)
    if panel.visible:
        refresh_panel()

func _codex_add(key: String, label: String) -> void:
    if not codex.has(key):
        codex[key] = label
        notify(_tr("notice_codex") % _codex_name(key, label))

func _unlock_achievement(aid: String, title: String) -> void:
    if achievements_done.has(aid):
        return
    achievements_done[aid] = true
    notify(_tr("notice_ach") % _ach_name(aid, title))
    _play_tone(990.0, 0.18)

func _player_died() -> void:
    if mp_mode != "off" and not mp_down:
        mp_down = true
        game_state = "playing"
        health = 0.0
        notify("You are DOWN! A partner must stay close for 3s to revive you.")
        _play_tone(220.0, 0.3)
        _update_hud(true)
        return
    if respawn_point.x < 9000.0:
        game_state = "playing"
        health = 45.0
        hunger = maxf(hunger, 40.0)
        thirst = maxf(thirst, 40.0)
        bleed_timer = 0.0
        sick_timer = 0.0
        player.position = Vector3(respawn_point.x, ground_y(respawn_point.x, respawn_point.z), respawn_point.z)
        player_vel = Vector3.ZERO
        jump_y = 0.0
        jump_vy = 0.0
        grounded = true
        var lost_wood := mini(_item_count("wood"), 5)
        inventory["wood"] = _item_count("wood") - lost_wood
        notify("You woke at your totem, weakened.")
        _play_tone(330.0, 0.20)
        _update_hud(true)
    else:
        if mp_mode != "off":
            game_state = "lost"
            _show_end(false)
        else:
            _enter_downed_solo()

func _current_version_name() -> String:
    var configured := str(ProjectSettings.get_setting("application/config/version", ""))
    return configured if configured.strip_edges() != "" else GAME_VERSION_NAME

func _version_parts_from_tag(tag: String) -> Array:
    var text := tag.strip_edges().to_lower()
    var vpos := text.rfind("v")
    if vpos >= 0:
        text = text.substr(vpos + 1)
    var parts: Array[int] = []
    for part_v in text.split("."):
        var part := str(part_v)
        var digits := ""
        for i in range(part.length()):
            var ch := part.substr(i, 1)
            if ch.is_valid_int():
                digits += ch
            else:
                break
        if digits != "":
            parts.append(int(digits))
    return parts

func _is_newer_version(latest: Array, current: Array) -> bool:
    var n := maxi(latest.size(), current.size())
    for i in range(n):
        var a := int(latest[i]) if i < latest.size() else 0
        var b := int(current[i]) if i < current.size() else 0
        if a != b:
            return a > b
    return false

func _version_parts_string(parts: Array) -> String:
    var out := ""
    for i in range(parts.size()):
        if i > 0:
            out += "."
        out += str(int(parts[i]))
    return out

func _pick_update_asset_url(assets: Array) -> String:
    var fallback := ""
    for asset_v in assets:
        if not (asset_v is Dictionary):
            continue
        var asset: Dictionary = asset_v
        var asset_name := str(asset.get("name", "")).to_lower()
        var url := str(asset.get("browser_download_url", ""))
        if url == "" or not asset_name.ends_with(".apk"):
            continue
        if fallback == "":
            fallback = url
        if asset_name.contains("frostbound") and not asset_name.contains("debug"):
            return url
    return fallback

func _update_status_text() -> String:
    match update_status_state:
        "checking":
            return _tr("update_status_checking")
        "up_to_date":
            return _tr("update_status_up_to_date") % _current_version_name()
        "available":
            return _tr("update_status_available") % update_latest_version
        "failed":
            return _tr("update_status_failed")
        _:
            return _tr("update_status_not_checked")

func _show_update_panel() -> void:
    if flow_state == "menu" and ui_layer != null:
        ui_layer.visible = true
    show_panel("update")

func _update_back() -> void:
    if update_origin == "settings" and flow_state == "gameplay":
        show_panel("settings")
    elif flow_state == "menu":
        hide_panel()
        if ui_layer != null:
            ui_layer.visible = false
        _enter_main_menu()
    else:
        show_panel("menu")

func _open_update_url() -> void:
    var url := update_download_url if update_download_url.strip_edges() != "" else UPDATE_RELEASES_URL
    var err := OS.shell_open(url)
    print("UPDATE_OPEN url=", url, " result=", err)
    if err == OK:
        notify(_tr("update_opening_browser"))

func _finish_update_failed(manual: bool) -> void:
    update_checking = false
    update_checked_once = true
    update_status_state = "failed"
    print("UPDATE_CHECK failed")
    if manual:
        notify(_tr("update_failed_notify"))
    if panel != null and panel.visible and panel_mode == "settings":
        refresh_panel()

func _auto_check_for_updates() -> void:
    if not set_auto_update_check or update_checked_once or update_checking:
        return
    update_origin = "menu"
    _check_for_updates(false)

func _check_for_updates(manual: bool) -> void:
    if update_checking:
        return
    if manual:
        if panel != null and panel.visible and panel_mode == "settings":
            update_origin = "settings"
        elif flow_state == "menu":
            update_origin = "menu"
        else:
            update_origin = "gameplay"
    if update_http == null:
        update_http = HTTPRequest.new()
        update_http.timeout = 10.0
        update_http.request_completed.connect(_on_update_request_completed)
        add_child(update_http)
    update_checking = true
    update_status_state = "checking"
    if manual:
        notify(_tr("update_checking_notify"))
        if panel != null and panel.visible and panel_mode == "settings":
            refresh_panel()
    var headers := PackedStringArray(["Accept: application/vnd.github+json", "User-Agent: Frostbound3D-Updater/5.4.1"])
    var err := update_http.request(UPDATE_RELEASES_API, headers)
    if err != OK:
        _finish_update_failed(manual)

func _on_update_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
    var manual := update_origin != "menu" or flow_state != "menu"
    if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
        print("UPDATE_CHECK http_error result=", result, " code=", response_code)
        _finish_update_failed(manual)
        return
    var parsed = JSON.parse_string(body.get_string_from_utf8())
    if not (parsed is Dictionary):
        _finish_update_failed(manual)
        return
    var data: Dictionary = parsed
    var tag := str(data.get("tag_name", ""))
    var latest_parts := _version_parts_from_tag(tag)
    var current_parts := _version_parts_from_tag(_current_version_name())
    update_checking = false
    update_checked_once = true
    if latest_parts.is_empty() or not _is_newer_version(latest_parts, current_parts):
        update_available = false
        update_download_url = ""
        if not latest_parts.is_empty():
            update_latest_version = _version_parts_string(latest_parts)
        update_status_state = "up_to_date"
        print("UPDATE_CHECK up_to_date latest=", tag)
        if manual:
            notify(_tr("update_up_to_date_notify") % _current_version_name())
        if panel != null and panel.visible and panel_mode == "settings":
            refresh_panel()
        return
    update_available = true
    update_status_state = "available"
    update_latest_tag = tag
    update_latest_version = _version_parts_string(latest_parts)
    update_release_name = str(data.get("name", tag))
    update_release_notes = str(data.get("body", "")).strip_edges().left(1200)
    var assets_v = data.get("assets", [])
    update_download_url = _pick_update_asset_url(assets_v) if assets_v is Array else ""
    print("UPDATE_CHECK available latest=", tag, " url=", update_download_url)
    if manual or flow_state == "menu":
        _show_update_panel()
    else:
        notify(_tr("update_available_notify") % update_latest_version)

func _toggle_setting(key: String) -> void:
    match key:
        "haptics":
            set_haptics = not set_haptics
        "auto_perf":
            set_auto_perf = not set_auto_perf
        "auto_update":
            set_auto_update_check = not set_auto_update_check
        "invert_y":
            set_invert_y = not set_invert_y
        "high_contrast":
            set_high_contrast = not set_high_contrast
        "big_touch":
            set_big_touch = not set_big_touch
        "reduce_flashing":
            set_reduce_flashing = not set_reduce_flashing
        "dynamic_music":
            set_dynamic_music = not set_dynamic_music
        "autosave_enabled":
            set_autosave_enabled = not set_autosave_enabled
        "tips_enabled":
            set_tips_enabled = not set_tips_enabled
        "sensitivity":
            var opts := [0.7, 1.0, 1.3]
            var idx := opts.find(set_sensitivity)
            set_sensitivity = opts[(idx + 1) % opts.size()]
    _save_settings()
    _apply_accessibility()
    notify("Setting updated: " + key)
    if panel.visible:
        refresh_panel()

func _apply_accessibility() -> void:
    if stats_label != null:
        stats_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.55) if set_high_contrast else COL_TEXT)

func _save_settings() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("settings", "sensitivity", set_sensitivity)
    cfg.set_value("settings", "invert_y", set_invert_y)
    cfg.set_value("settings", "haptics", set_haptics)
    cfg.set_value("settings", "auto_perf", set_auto_perf)
    cfg.set_value("settings", "auto_update_check", set_auto_update_check)
    cfg.set_value("settings", "high_contrast", set_high_contrast)
    cfg.set_value("settings", "big_touch", set_big_touch)
    cfg.set_value("settings", "reduce_flashing", set_reduce_flashing)
    cfg.set_value("settings", "language", set_language)
    cfg.set_value("settings", "music_vol_db", set_music_vol_db)
    cfg.set_value("settings", "sfx_vol_db", set_sfx_vol_db)
    cfg.set_value("settings", "dynamic_music", set_dynamic_music)
    cfg.set_value("settings", "tips_enabled", set_tips_enabled)
    cfg.set_value("settings", "autosave_enabled", set_autosave_enabled)
    cfg.set_value("settings", "quality", quality)
    cfg.set_value("settings", "seen_intro", seen_intro)
    var seen_list: Array = []
    for ck in cutscene_seen.keys():
        if bool(cutscene_seen[ck]):
            seen_list.append(str(ck))
    cfg.set_value("settings", "cutscenes_seen", seen_list)
    cfg.save("user://settings.cfg")

func _load_settings() -> void:
    var cfg := ConfigFile.new()
    if cfg.load("user://settings.cfg") != OK:
        return
    set_sensitivity = float(cfg.get_value("settings", "sensitivity", 1.0))
    set_invert_y = bool(cfg.get_value("settings", "invert_y", false))
    set_haptics = bool(cfg.get_value("settings", "haptics", true))
    set_auto_perf = bool(cfg.get_value("settings", "auto_perf", true))
    set_auto_update_check = bool(cfg.get_value("settings", "auto_update_check", true))
    set_high_contrast = bool(cfg.get_value("settings", "high_contrast", false))
    set_big_touch = bool(cfg.get_value("settings", "big_touch", false))
    set_reduce_flashing = bool(cfg.get_value("settings", "reduce_flashing", false))
    set_language = str(cfg.get_value("settings", "language", "id"))
    set_music_vol_db = float(cfg.get_value("settings", "music_vol_db", 0.0))
    set_sfx_vol_db = float(cfg.get_value("settings", "sfx_vol_db", 0.0))
    set_dynamic_music = bool(cfg.get_value("settings", "dynamic_music", true))
    set_tips_enabled = bool(cfg.get_value("settings", "tips_enabled", true))
    set_autosave_enabled = bool(cfg.get_value("settings", "autosave_enabled", true))
    seen_intro = bool(cfg.get_value("settings", "seen_intro", false))
    _set_quality(str(cfg.get_value("settings", "quality", "low" if OS.has_feature("android") else "medium")))
    cutscene_seen.clear()
    for ck2 in (cfg.get_value("settings", "cutscenes_seen", []) as Array):
        cutscene_seen[str(ck2)] = true
    _apply_accessibility()

func craft_item(recipe_id: String) -> bool:
    for recipe_v in _recipes():
        var recipe: Dictionary = recipe_v
        if str(recipe["id"]) != recipe_id:
            continue
        var equipment_key := _equipment_key_for_recipe(recipe_id)
        if equipment_key != "" and bool(equipment.get(equipment_key, false)):
            notify("Already crafted.")
            return false
        if bool(recipe.get("requires_radio", false)) and not radio_repaired:
            notify("Repair the radio first.")
            return false
        var bp := str(recipe.get("requires_blueprint", ""))
        if bp != "" and not bool(blueprints.get(bp, false)):
            notify("Need the %s blueprint (search the Meteorites)." % _craft_name(bp.capitalize()))
            return false
        var station := str(recipe.get("station", ""))
        if station != "" and not _near_station(station):
            notify("Need a " + station + " nearby.")
            return false
        var cost: Dictionary = recipe["cost"]
        if not _pay_cost(cost):
            notify("Not enough materials.")
            return false
        var craft_time := float(recipe.get("time", 0.0))
        if craft_time > 0.0:
            craft_queue.append({"id": recipe_id, "finish": elapsed + craft_time})
            notify("Crafting queued: " + _craft_name(str(recipe["name"])))
            _play_tone(520.0, 0.14)
            _update_hud(true)
            if panel.visible:
                refresh_panel()
            return true
        _apply_craft_effect(recipe_id)
        _gain_xp(12)
        _play_tone(520.0, 0.14)
        notify("Crafted: " + _craft_name(str(recipe["name"])))
        _unlock_achievement("first_craft", "First Craft")
        _check_quests()
        _update_hud(true)
        if panel.visible:
            refresh_panel()
        return true
    return false

func _spawn_built_object(build_id: String, pos: Vector3, rot_y: float, add_to_list: bool) -> Node3D:
    var ground := Vector3(pos.x, ground_y(pos.x, pos.z), pos.z)
    var node: Node3D = null
    match build_id:
        "campfire":
            node = _make_campfire(world, ground + Vector3(0.0, 0.03, 0.0), true)
            heat_sources.append({"pos": ground, "radius": 5.2, "kind": "campfire", "fuel": 100.0})
        "brazier":
            node = _make_brazier(world, ground)
            heat_sources.append({"pos": ground, "radius": 4.4, "kind": "brazier", "fuel": 100.0})
        "workbench":
            node = _make_table(world, ground, rot_y)
            stations.append({"kind": "workbench", "pos": ground, "radius": 3.0})
        "cooking_pot":
            node = Node3D.new()
            node.position = ground
            world.add_child(node)
            add_cylinder(node, 0.34, 0.26, 0.42, Vector3(0.0, 0.42, 0.0), COL_DARK)
            add_cylinder(node, 0.05, 0.05, 0.7, Vector3(-0.25, 0.2, 0.0), COL_SCRAP, Vector3(0.0, 0.0, 0.5))
            add_cylinder(node, 0.05, 0.05, 0.7, Vector3(0.25, 0.2, 0.0), COL_SCRAP, Vector3(0.0, 0.0, -0.5))
            stations.append({"kind": "cooking", "pos": ground, "radius": 3.0})
        "bed":
            node = add_model(world, "bed", ground + Vector3(0.0, 0.06, 0.0), 3.2, rot_y)
            stations.append({"kind": "bed", "pos": ground, "radius": 3.0})
        "shelter":
            node = _build_cabin_visual(world, ground, 2.2, rot_y, true)
            heat_sources.append({"pos": ground, "radius": 6.0, "kind": "shelter", "fuel": 999.0})
        "purifier":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_cylinder(node, 0.35, 0.40, 0.9, Vector3(0.0, 0.45, 0.0), COL_SCRAP)
            add_cylinder(node, 0.05, 0.05, 0.4, Vector3(0.0, 0.55, 0.45), COL_DARK, Vector3(PI * 0.5, 0.0, 0.0))
            add_box(node, Vector3(0.3, 0.22, 0.3), Vector3(0.0, 0.11, 0.55), COL_WOOD)
            stations.append({"kind": "purifier", "pos": ground, "radius": 3.0})
        "drying_rack":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            for px in [-0.8, 0.8]:
                add_cylinder(node, 0.045, 0.055, 1.7, Vector3(px, 0.85, 0.0), COL_WOOD)
            add_cylinder(node, 0.04, 0.04, 1.8, Vector3(0.0, 1.62, 0.0), COL_WOOD, Vector3(0.0, 0.0, PI * 0.5))
            for mx2 in [-0.5, 0.0, 0.5]:
                add_box(node, Vector3(0.3, 0.5, 0.08), Vector3(mx2, 1.25, 0.0), Color(0.55, 0.25, 0.20))
            stations.append({"kind": "drying_rack", "pos": ground, "radius": 3.0})
        "furnace":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_box(node, Vector3(0.95, 1.3, 0.95), Vector3(0.0, 0.65, 0.0), COL_STONE)
            add_cylinder(node, 0.16, 0.20, 0.9, Vector3(0.0, 1.75, 0.0), COL_STONE)
            var furnace_glow := add_box(node, Vector3(0.5, 0.5, 0.1), Vector3(0.0, 0.5, 0.48), Color(1.0, 0.5, 0.15))
            furnace_glow.material_override = material_for(Color(1.0, 0.5, 0.15), 0.6, 0.0, 1.6)
            stations.append({"kind": "furnace", "pos": ground, "radius": 3.0})
        "farm_plot":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_box(node, Vector3(1.6, 0.25, 1.2), Vector3(0.0, 0.12, 0.0), Color(0.30, 0.22, 0.15))
            var sprouts := Node3D.new()
            sprouts.name = "Sprouts"
            sprouts.position = Vector3(0.0, 0.25, 0.0)
            sprouts.scale = Vector3.ONE * 0.35
            node.add_child(sprouts)
            for sx3 in [-0.5, 0.0, 0.5]:
                add_cone(sprouts, 0.12, 0.4, Vector3(sx3, 0.2, 0.0), Color(0.35, 0.55, 0.28))
            producers.append({"kind": "farm", "pos": ground, "stage": 0, "next": elapsed + 45.0, "sprouts": sprouts})
            _add_obstacle(ground, 0.9, true)
        "fish_trap":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_cylinder(node, 0.08, 0.5, 0.9, Vector3(0.0, 0.5, 0.0), COL_WOOD, Vector3(PI * 0.5, 0.0, 0.0))
            producers.append({"kind": "fish_trap", "pos": ground, "next": elapsed + 50.0})
        "rain_collector":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_cylinder(node, 0.32, 0.36, 0.9, Vector3(0.0, 0.45, 0.0), Color(0.40, 0.38, 0.35))
            add_cylinder(node, 0.45, 0.08, 0.4, Vector3(0.0, 1.1, 0.0), COL_SCRAP)
            producers.append({"kind": "collector", "pos": ground, "next": elapsed + 60.0})
        "chest":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_box(node, Vector3(1.1, 0.6, 0.7), Vector3(0.0, 0.3, 0.0), COL_WOOD)
            add_box(node, Vector3(1.15, 0.12, 0.75), Vector3(0.0, 0.66, 0.0), Color(0.42, 0.31, 0.20))
            add_box(node, Vector3(0.16, 0.2, 0.06), Vector3(0.0, 0.5, 0.37), COL_SCRAP)
            stations.append({"kind": "chest", "pos": ground, "radius": 2.6})
        "respawn_totem":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_cylinder(node, 0.06, 0.09, 2.6, Vector3(0.0, 1.3, 0.0), COL_WOOD)
            add_cylinder(node, 0.04, 0.04, 1.1, Vector3(0.0, 2.25, 0.0), COL_WOOD, Vector3(0.0, 0.0, PI * 0.5))
            add_sphere(node, 0.22, Vector3(0.0, 2.45, 0.0), Color(0.90, 0.88, 0.82))
            respawn_point = ground
        "door":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_box(node, Vector3(0.14, 1.9, 0.14), Vector3(-0.62, 0.95, 0.0), COL_WOOD)
            add_box(node, Vector3(0.14, 1.9, 0.14), Vector3(0.62, 0.95, 0.0), COL_WOOD)
            add_box(node, Vector3(1.38, 0.14, 0.14), Vector3(0.0, 1.95, 0.0), COL_WOOD)
            var door_pivot := Node3D.new()
            door_pivot.name = "DoorPanel"
            door_pivot.position = Vector3(-0.55, 0.0, 0.0)
            node.add_child(door_pivot)
            add_box(door_pivot, Vector3(1.1, 1.9, 0.08), Vector3(0.55, 0.95, 0.0), Color(0.42, 0.31, 0.20))
            _add_obstacle(ground, 0.9, true)
        "spike_trap":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_box(node, Vector3(1.4, 0.15, 1.4), Vector3(0.0, 0.07, 0.0), COL_WOOD)
            for sx4 in [-0.45, 0.0, 0.45]:
                for sz4 in [-0.45, 0.45]:
                    add_cone(node, 0.09, 0.5, Vector3(sx4, 0.38, sz4), Color(0.55, 0.45, 0.32))
            spike_traps.append({"pos": ground, "node": node, "cd": 0.0})
        "alarm_bell":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_cylinder(node, 0.05, 0.07, 2.4, Vector3(0.0, 1.2, 0.0), COL_WOOD)
            add_cylinder(node, 0.04, 0.04, 1.0, Vector3(0.0, 2.3, 0.0), COL_WOOD, Vector3(0.0, 0.0, PI * 0.5))
            var bell := add_sphere(node, 0.22, Vector3(0.35, 2.05, 0.0), Color(0.75, 0.62, 0.25), Vector3(1.0, 1.15, 1.0))
            bell.material_override = material_for(Color(0.75, 0.62, 0.25), 0.35, 0.6)
            alarm_bells.append({"pos": ground, "node": node, "cd": 0.0})
        "barricade":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_box(node, Vector3(2.2, 1.3, 0.18), Vector3(0.0, 0.75, 0.0), COL_WOOD)
            add_box(node, Vector3(2.2, 0.18, 0.22), Vector3(0.0, 1.15, 0.05), Color(0.30, 0.21, 0.14), Vector3(0.0, 0.0, 0.12))
            add_box(node, Vector3(2.2, 0.18, 0.22), Vector3(0.0, 0.4, -0.05), Color(0.30, 0.21, 0.14), Vector3(0.0, 0.0, -0.10))
            barricades.append({"pos": ground, "node": node, "hp": 80.0})
            _add_obstacle(ground, 1.1, true)
        "foundation":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_box(node, Vector3(3.2, 0.25, 3.2), Vector3(0.0, 0.12, 0.0), COL_WOOD)
        "roof":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            for px2 in [-1.4, 1.4]:
                for pz2 in [-1.4, 1.4]:
                    add_cylinder(node, 0.06, 0.08, 2.6, Vector3(px2, 1.3, pz2), COL_WOOD)
            add_box(node, Vector3(3.2, 0.12, 3.2), Vector3(0.0, 2.65, 0.0), Color(0.55, 0.48, 0.38), Vector3(0.06, 0.0, 0.04))
        "workbench2":
            node = _make_table(world, ground, rot_y)
            add_box(node, Vector3(0.4, 0.25, 0.3), Vector3(-0.45, 1.05, 0.1), COL_SCRAP)
            add_box(node, Vector3(0.3, 0.35, 0.25), Vector3(0.5, 1.1, -0.1), Color(0.45, 0.30, 0.20))
            stations.append({"kind": "workbench2", "pos": ground, "radius": 3.0})
        "signpost":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_cylinder(node, 0.05, 0.07, 1.8, Vector3(0.0, 0.9, 0.0), COL_WOOD)
            add_box(node, Vector3(1.0, 0.4, 0.06), Vector3(0.1, 1.5, 0.0), Color(0.50, 0.38, 0.26), Vector3(0.0, 0.3, 0.0))
            add_box(node, Vector3(0.85, 0.32, 0.06), Vector3(-0.05, 1.05, 0.0), Color(0.45, 0.34, 0.23), Vector3(0.0, -0.2, 0.0))
            stations.append({"kind": "signpost", "pos": ground, "radius": 2.2})
        "zipline":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            var zdir := Vector3(sin(rot_y), 0.0, cos(rot_y))
            var zend := ground + zdir * 11.0
            zend.y = ground_y(zend.x, zend.z)
            add_cylinder(node, 0.07, 0.09, 2.6, Vector3(0.0, 1.3, 0.0), COL_WOOD)
            add_cylinder(world, 0.07, 0.09, 2.6, zend + Vector3(0.0, 1.3, 0.0), COL_WOOD)
            var zmid := (ground + zend) * 0.5 + Vector3(0.0, 2.45, 0.0)
            var cable := add_cylinder(world, 0.025, 0.025, 11.0, zmid, Color(0.55, 0.45, 0.32), Vector3(PI * 0.5, 0.0, 0.0))
            cable.rotation.y = rot_y
            ziplines.append({"a": ground + Vector3(0.0, 2.2, 0.0), "b": zend + Vector3(0.0, 2.2, 0.0)})
        "ladder":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            for lx3 in [-0.28, 0.28]:
                add_cylinder(node, 0.04, 0.04, 3.4, Vector3(lx3, 1.7, 0.0), COL_WOOD)
            for ry in [0.5, 1.1, 1.7, 2.3, 2.9]:
                add_cylinder(node, 0.03, 0.03, 0.62, Vector3(0.0, ry, 0.0), COL_WOOD, Vector3(0.0, 0.0, PI * 0.5))
        "purifier":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_cylinder(node, 0.35, 0.40, 0.9, Vector3(0.0, 0.45, 0.0), COL_SCRAP)
            add_cylinder(node, 0.05, 0.05, 0.4, Vector3(0.0, 0.55, 0.45), COL_DARK, Vector3(PI * 0.5, 0.0, 0.0))
            add_box(node, Vector3(0.3, 0.22, 0.3), Vector3(0.0, 0.11, 0.55), COL_WOOD)
            stations.append({"kind": "purifier", "pos": ground, "radius": 3.0})
        "drying_rack":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            for px in [-0.8, 0.8]:
                add_cylinder(node, 0.045, 0.055, 1.7, Vector3(px, 0.85, 0.0), COL_WOOD)
            add_cylinder(node, 0.04, 0.04, 1.8, Vector3(0.0, 1.62, 0.0), COL_WOOD, Vector3(0.0, 0.0, PI * 0.5))
            for mx2 in [-0.5, 0.0, 0.5]:
                add_box(node, Vector3(0.3, 0.5, 0.08), Vector3(mx2, 1.25, 0.0), Color(0.55, 0.25, 0.20))
            stations.append({"kind": "drying_rack", "pos": ground, "radius": 3.0})
        "furnace":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_box(node, Vector3(0.95, 1.3, 0.95), Vector3(0.0, 0.65, 0.0), COL_STONE)
            add_cylinder(node, 0.16, 0.20, 0.9, Vector3(0.0, 1.75, 0.0), COL_STONE)
            var furnace_glow := add_box(node, Vector3(0.5, 0.5, 0.1), Vector3(0.0, 0.5, 0.48), Color(1.0, 0.5, 0.15))
            furnace_glow.material_override = material_for(Color(1.0, 0.5, 0.15), 0.6, 0.0, 1.6)
            stations.append({"kind": "furnace", "pos": ground, "radius": 3.0})
        "farm_plot":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_box(node, Vector3(1.6, 0.25, 1.2), Vector3(0.0, 0.12, 0.0), Color(0.30, 0.22, 0.15))
            var sprouts := Node3D.new()
            sprouts.name = "Sprouts"
            sprouts.position = Vector3(0.0, 0.25, 0.0)
            sprouts.scale = Vector3.ONE * 0.35
            node.add_child(sprouts)
            for sx3 in [-0.5, 0.0, 0.5]:
                add_cone(sprouts, 0.12, 0.4, Vector3(sx3, 0.2, 0.0), Color(0.35, 0.55, 0.28))
            producers.append({"kind": "farm", "pos": ground, "stage": 0, "next": elapsed + 45.0, "sprouts": sprouts})
            _add_obstacle(ground, 0.9, true)
        "fish_trap":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_cylinder(node, 0.08, 0.5, 0.9, Vector3(0.0, 0.5, 0.0), COL_WOOD, Vector3(PI * 0.5, 0.0, 0.0))
            producers.append({"kind": "fish_trap", "pos": ground, "next": elapsed + 50.0})
        "rain_collector":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_cylinder(node, 0.32, 0.36, 0.9, Vector3(0.0, 0.45, 0.0), Color(0.40, 0.38, 0.35))
            add_cylinder(node, 0.45, 0.08, 0.4, Vector3(0.0, 1.1, 0.0), COL_SCRAP)
            producers.append({"kind": "collector", "pos": ground, "next": elapsed + 60.0})
        "chest":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_box(node, Vector3(1.1, 0.6, 0.7), Vector3(0.0, 0.3, 0.0), COL_WOOD)
            add_box(node, Vector3(1.15, 0.12, 0.75), Vector3(0.0, 0.66, 0.0), Color(0.42, 0.31, 0.20))
            add_box(node, Vector3(0.16, 0.2, 0.06), Vector3(0.0, 0.5, 0.37), COL_SCRAP)
            stations.append({"kind": "chest", "pos": ground, "radius": 2.6})
        "respawn_totem":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_cylinder(node, 0.06, 0.09, 2.6, Vector3(0.0, 1.3, 0.0), COL_WOOD)
            add_cylinder(node, 0.04, 0.04, 1.1, Vector3(0.0, 2.25, 0.0), COL_WOOD, Vector3(0.0, 0.0, PI * 0.5))
            add_sphere(node, 0.22, Vector3(0.0, 2.45, 0.0), Color(0.90, 0.88, 0.82))
            respawn_point = ground
        "door":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_box(node, Vector3(0.14, 1.9, 0.14), Vector3(-0.62, 0.95, 0.0), COL_WOOD)
            add_box(node, Vector3(0.14, 1.9, 0.14), Vector3(0.62, 0.95, 0.0), COL_WOOD)
            add_box(node, Vector3(1.38, 0.14, 0.14), Vector3(0.0, 1.95, 0.0), COL_WOOD)
            var door_pivot := Node3D.new()
            door_pivot.name = "DoorPanel"
            door_pivot.position = Vector3(-0.55, 0.0, 0.0)
            node.add_child(door_pivot)
            add_box(door_pivot, Vector3(1.1, 1.9, 0.08), Vector3(0.55, 0.95, 0.0), Color(0.42, 0.31, 0.20))
            _add_obstacle(ground, 0.9, true)
        "spike_trap":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_box(node, Vector3(1.4, 0.15, 1.4), Vector3(0.0, 0.07, 0.0), COL_WOOD)
            for sx4 in [-0.45, 0.0, 0.45]:
                for sz4 in [-0.45, 0.45]:
                    add_cone(node, 0.09, 0.5, Vector3(sx4, 0.38, sz4), Color(0.55, 0.45, 0.32))
            spike_traps.append({"pos": ground, "node": node, "cd": 0.0})
        "alarm_bell":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_cylinder(node, 0.05, 0.07, 2.4, Vector3(0.0, 1.2, 0.0), COL_WOOD)
            add_cylinder(node, 0.04, 0.04, 1.0, Vector3(0.0, 2.3, 0.0), COL_WOOD, Vector3(0.0, 0.0, PI * 0.5))
            var bell := add_sphere(node, 0.22, Vector3(0.35, 2.05, 0.0), Color(0.75, 0.62, 0.25), Vector3(1.0, 1.15, 1.0))
            bell.material_override = material_for(Color(0.75, 0.62, 0.25), 0.35, 0.6)
            alarm_bells.append({"pos": ground, "node": node, "cd": 0.0})
        "barricade":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_box(node, Vector3(2.2, 1.3, 0.18), Vector3(0.0, 0.75, 0.0), COL_WOOD)
            add_box(node, Vector3(2.2, 0.18, 0.22), Vector3(0.0, 1.15, 0.05), Color(0.30, 0.21, 0.14), Vector3(0.0, 0.0, 0.12))
            add_box(node, Vector3(2.2, 0.18, 0.22), Vector3(0.0, 0.4, -0.05), Color(0.30, 0.21, 0.14), Vector3(0.0, 0.0, -0.10))
            barricades.append({"pos": ground, "node": node, "hp": 80.0})
            _add_obstacle(ground, 1.1, true)
        "foundation":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_box(node, Vector3(3.2, 0.25, 3.2), Vector3(0.0, 0.12, 0.0), COL_WOOD)
        "roof":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            for px2 in [-1.4, 1.4]:
                for pz2 in [-1.4, 1.4]:
                    add_cylinder(node, 0.06, 0.08, 2.6, Vector3(px2, 1.3, pz2), COL_WOOD)
            add_box(node, Vector3(3.2, 0.12, 3.2), Vector3(0.0, 2.65, 0.0), Color(0.55, 0.48, 0.38), Vector3(0.06, 0.0, 0.04))
        "workbench2":
            node = _make_table(world, ground, rot_y)
            add_box(node, Vector3(0.4, 0.25, 0.3), Vector3(-0.45, 1.05, 0.1), COL_SCRAP)
            add_box(node, Vector3(0.3, 0.35, 0.25), Vector3(0.5, 1.1, -0.1), Color(0.45, 0.30, 0.20))
            stations.append({"kind": "workbench2", "pos": ground, "radius": 3.0})
        "signpost":
            node = Node3D.new()
            node.position = ground
            node.rotation.y = rot_y
            world.add_child(node)
            add_cylinder(node, 0.05, 0.07, 1.8, Vector3(0.0, 0.9, 0.0), COL_WOOD)
            add_box(node, Vector3(1.0, 0.4, 0.06), Vector3(0.1, 1.5, 0.0), Color(0.50, 0.38, 0.26), Vector3(0.0, 0.3, 0.0))
            add_box(node, Vector3(0.85, 0.32, 0.06), Vector3(-0.05, 1.05, 0.0), Color(0.45, 0.34, 0.23), Vector3(0.0, -0.2, 0.0))
            stations.append({"kind": "signpost", "pos": ground, "radius": 2.2})
    if node == null:
        node = Node3D.new()
        node.position = ground
        world.add_child(node)
    if build_id in ["campfire", "brazier", "shelter", "workbench"]:
        _add_obstacle(ground, 1.0 if build_id != "shelter" else 2.4, true)
    if add_to_list:
        built_objects.append({"id": build_id, "pos": ground, "rot_y": rot_y, "node": node})
    return node

func build_item(build_id: String) -> bool:
    for def_v in _build_definitions():
        var def: Dictionary = def_v
        if str(def["id"]) != build_id:
            continue
        if build_id == "roof":
            var has_base := false
            for base_v in built_objects:
                var base_b: Dictionary = base_v
                if str(base_b.get("id", "")) in ["foundation", "shelter"] and (base_b["pos"] as Vector3).distance_to(player.position) < 5.0:
                    has_base = true
                    break
            if not has_base:
                notify("Roof needs a foundation or shelter nearby.")
                return false
        if build_id == "bed" and built_objects.any(func(b: Dictionary) -> bool: return str(b.get("id", "")) == "bed"):
            notify("Bed already placed nearby in this run.")
            return false
        var too_close_to_shelter := false
        if build_id == "shelter":
            for existing_v in built_objects:
                var existing: Dictionary = existing_v
                var existing_pos: Vector3 = existing["pos"]
                if str(existing["id"]) == "shelter" and existing_pos.distance_to(player.position) < 5.0:
                    too_close_to_shelter = true
        if too_close_to_shelter:
            notify("Too close to an existing shelter.")
            return false
        var cost: Dictionary = def["cost"]
        if not _pay_cost(cost):
            notify("Not enough materials.")
            return false
        var pos := _world_position_ahead(2.3)
        pos.x = round(pos.x * 2.0) / 2.0
        pos.z = round(pos.z * 2.0) / 2.0
        var rot_y: float = round(atan2(player_facing.x, player_facing.z) / (PI / 12.0)) * (PI / 12.0)
        _spawn_built_object(build_id, pos, rot_y, true)
        _gain_xp(18)
        _play_tone(330.0, 0.16)
        notify("Built: " + _craft_name(str(def["name"])))
        _check_quests()
        _update_hud(true)
        if panel.visible:
            refresh_panel()
        return true
    return false

func _built_count(build_id: String) -> int:
    var count := 0
    for built_v in built_objects:
        var built: Dictionary = built_v
        if str(built["id"]) == build_id:
            count += 1
    return count

func _check_quests() -> void:
    if quest_index == 0 and _built_count("campfire") > 0:
        quest_index = 1
        _gain_xp(20)
        notify(_tr("quest_adv1"))
    elif quest_index == 1 and recording_found:
        quest_index = 2
        _gain_xp(25)
        notify(_tr("quest_adv2"))
    elif quest_index == 2 and radio_repaired:
        quest_index = 3
        _gain_xp(30)
        notify(_tr("quest_adv3"))
        if flow_state == "gameplay":
            _start_cutscene(["cut_storm1", "cut_storm2"], "storm")
    elif quest_index == 3 and _built_count("shelter") >= 1 and storms_survived >= 1:
        quest_index = 4
        _gain_xp(35)
        notify(_tr("quest_adv4"))
        if flow_state == "gameplay":
            _start_cutscene(["cut_night1", "cut_night2"], "night")
    elif quest_index == 4 and tower_repaired:
        quest_index = 5
        game_state = "won"
        pending_win = true
        _start_cutscene(["cut_end1", "cut_end2"], "ending")
        if not cutscene_active:
            pending_win = false
            _show_end(true)

func _distance_to_zone(zone_id: String) -> int:
    if player == null:
        return 0
    var center := _zone_pos(zone_id)
    return int(round(Vector2(player.position.x - center.x, player.position.z - center.z).length()))

func _quest_text() -> String:
    match quest_index:
        0: return _tr("quest_0") % [maxi(0, 3 - _item_count("wood")), maxi(0, 2 - _item_count("stone"))]
        1: return _tr("quest_1") % _distance_to_zone("bone_cave")
        2: return _tr("quest_2") % _distance_to_zone("glade")
        3: return _tr("quest_3") % [mini(1, _built_count("shelter")), mini(1, storms_survived)]
        4: return _tr("quest_4") % _distance_to_zone("tower")
        _: return _tr("quest_5")

func current_quest_index() -> int:
    return quest_index

func _total_weight() -> float:
    var total := 0.0
    for key_v in inventory.keys():
        total += float(ITEM_WEIGHTS.get(str(key_v), 0.3)) * float(int(inventory[key_v]))
    return total

func _encumbrance_factor() -> float:
    var w := _total_weight()
    if w <= 25.0:
        return 1.0
    return clampf(1.0 - 0.35 * (w - 25.0) / 25.0, 0.55, 1.0)

func _damage_tool(tool_key: String, amount: float) -> void:
    if not tool_durability.has(tool_key):
        return
    tool_durability[tool_key] = maxf(0.0, float(tool_durability[tool_key]) - amount)
    if float(tool_durability[tool_key]) <= 0.0 and bool(equipment.get(tool_key, false)):
        equipment[tool_key] = false
        notify("Your %s broke! Repair it at a workbench." % _item_label(tool_key))
        _update_hud(true)

func drink_water() -> bool:
    if _item_count("clean_water") > 0:
        inventory["clean_water"] = _item_count("clean_water") - 1
        thirst = minf(100.0, thirst + 50.0)
        calories = minf(2000.0, calories + 20.0)
        notify("Drank clean water.")
        _play_tone(500.0, 0.10)
        _update_hud(true)
        return true
    if _item_count("dirty_water") > 0:
        inventory["dirty_water"] = _item_count("dirty_water") - 1
        thirst = minf(100.0, thirst + 35.0)
        if randf() < 0.3:
            sick_timer = 22.0
            notify("Dirty water - you feel sick...")
        else:
            notify("Drank melted snow water.")
        _play_tone(460.0, 0.10)
        _update_hud(true)
        return true
    notify("No water. Melt snow at a cooking pot.")
    return false

func eat_food() -> bool:
    var kind := ""
    if _item_count("cooked_meat") > 0:
        kind = "cooked_meat"
        inventory["cooked_meat"] = _item_count("cooked_meat") - 1
        hunger = minf(100.0, hunger + 42.0)
        calories = minf(2000.0, calories + 450.0)
        health = minf(100.0, health + 8.0)
        if float(item_born.get("cooked_meat", elapsed)) < elapsed - 300.0:
            sick_timer = maxf(sick_timer, 18.0)
            notify("That meat was spoiled...")
    elif _item_count("dried_meat") > 0:
        kind = "dried_meat"
        inventory["dried_meat"] = _item_count("dried_meat") - 1
        hunger = minf(100.0, hunger + 30.0)
        calories = minf(2000.0, calories + 320.0)
        health = minf(100.0, health + 4.0)
    elif _item_count("raw_meat") > 0:
        kind = "raw_meat"
        inventory["raw_meat"] = _item_count("raw_meat") - 1
        hunger = minf(100.0, hunger + 22.0)
        calories = minf(2000.0, calories + 250.0)
        health = maxf(1.0, health - 3.0)
        if randf() < 0.25:
            sick_timer = maxf(sick_timer, 16.0)
    elif _item_count("fish") > 0:
        kind = "fish"
        inventory["fish"] = _item_count("fish") - 1
        hunger = minf(100.0, hunger + 26.0)
        calories = minf(2000.0, calories + 220.0)
        health = maxf(1.0, health - 2.0)
    elif drink_water():
        return true
    else:
        notify("No food. Hunt or scavenge.")
        return false
    if last_food_kind != "" and last_food_kind != kind:
        health = minf(100.0, health + 4.0)
        notify("Varied diet bonus.")
    last_food_kind = kind
    _play_tone(440.0, 0.10)
    _update_hud(true)
    return true

func use_bandage() -> bool:
    var count := int(inventory.get("bandage", 0))
    if count <= 0:
        notify("No bandage crafted.")
        return false
    inventory["bandage"] = count - 1
    health = minf(100.0, health + 35.0)
    bleed_timer = 0.0
    sick_timer = maxf(0.0, sick_timer - 10.0)
    notify("Health restored. Bleeding stopped.")
    _update_hud(true)
    return true

func toggle_flashlight() -> void:
    if flashlight == null:
        return
    equipment["flashlight"] = not bool(equipment["flashlight"])
    flashlight.visible = bool(equipment["flashlight"])
    notify("Flashlight on." if flashlight.visible else "Flashlight off.")

func _harvest_reward(kind: String) -> Dictionary:
    var reward: Dictionary = {}
    match kind:
        "wood":
            reward["wood"] = 2 if bool(equipment.get("axe", false)) else 1
        "stone":
            reward["stone"] = 2 if bool(equipment.get("pickaxe", false)) else 1
        "scrap":
            reward["scrap"] = 1
            reward["cloth"] = 1
        "food":
            reward["raw_meat"] = 1
            reward["fat"] = 1
        "meat":
            reward["raw_meat"] = 2
            reward["fat"] = 1
            reward["pelt"] = 1
        "fat":
            reward["fat"] = 1
            reward["pelt"] = 1
        "recording":
            reward["recording"] = 1
        "ore":
            reward["ore"] = 2 if bool(equipment.get("pickaxe", false)) else 1
        "blueprint":
            reward["blueprint"] = 1
        "treasure":
            reward["scrap"] = 2
            reward["ingot"] = 1
            reward["ammo"] = 2
    var zone_id := _zone_at_player()
    if zone_id == "meteor" and kind == "stone":
        reward["scrap"] = int(reward.get("scrap", 0)) + 1
    elif zone_id == "bone_cave" and kind == "stone":
        reward["ore"] = int(reward.get("ore", 0)) + 1
    elif zone_id == "glade" and kind == "food":
        reward["raw_meat"] = int(reward.get("raw_meat", 0)) + 1
    return reward

func perform_interact() -> bool:
    if game_state != "playing":
        return false
    if fish_state == "strike":
        _resolve_fishing()
        return true
    if fish_state == "cast":
        notify("Wait for the ripple...")
        return true
    if _interact_world_events():
        return true
    var best_res: Dictionary = {}
    var best_dist := 2.6
    for resource_v in resources:
        var resource: Dictionary = resource_v
        if not bool(resource["active"]):
            continue
        var pos: Vector3 = resource["pos"]
        var d := player.position.distance_to(pos)
        if d < best_dist:
            best_dist = d
            best_res = resource
    if not best_res.is_empty():
        var kind := str(best_res["kind"])
        var reward := _harvest_reward(kind)
        for key_v in reward.keys():
            if str(key_v) == "wood" and kind == "wood" and weather == "storm" and randf() < 0.5:
                _add_item("wet_wood", int(reward[key_v]))
                notify("That wood is soaked. Dry it at a campfire.")
            else:
                _add_item(str(key_v), int(reward[key_v]))
        if kind == "wood" and bool(equipment.get("axe", false)):
            _damage_tool("axe", 0.8)
        elif kind == "stone" and bool(equipment.get("pickaxe", false)):
            _damage_tool("pickaxe", 0.8)
        stats_gathered += 1
        harvest_anim_time = elapsed
        _codex_add("harvest_" + kind, kind.capitalize() + " resource")
        for bkey_v in reward.keys():
            _bounty_add(str(bkey_v), int(reward[str(bkey_v)]))
        if randf() < 0.18:
            for qkey_v in reward.keys():
                _add_item(str(qkey_v), int(reward[str(qkey_v)]))
            notify("Rich vein! Double yield.")
        best_res["active"] = false
        best_res["respawn"] = 45.0
        var res_node: Node3D = best_res["node"]
        res_node.visible = false
        if kind == "recording":
            recording_found = true
            quest_index = maxi(quest_index, 2) if quest_index == 1 else quest_index
            _check_quests()
            notify("Recording found. Return to the Glade radio.")
        elif kind == "blueprint":
            blueprints["furnace"] = true
            _codex_add("blueprint", "Furnace Blueprint")
            notify("Furnace blueprint learned! Smelt ore at a furnace.")
        else:
            _gain_xp(4)
            notify("Collected " + _cost_text(reward) + ".")
        _play_tone(660.0, 0.09)
        _update_hud(true)
        return true

    for door_v in built_objects:
        var door_b: Dictionary = door_v
        if str(door_b.get("id", "")) == "door":
            var door_pos: Vector3 = door_b["pos"]
            if player.position.distance_to(door_pos) < 2.4:
                var door_open := not bool(door_b.get("open", false))
                door_b["open"] = door_open
                var door_node: Node3D = door_b["node"]
                var door_panel := door_node.find_child("DoorPanel", true, false) as Node3D
                if door_panel != null:
                    door_panel.rotation.y = -1.2 if door_open else 0.0
                if door_open:
                    _remove_obstacle_at(door_pos)
                else:
                    _add_obstacle(door_pos, 0.9)
                notify("Door opened." if door_open else "Door closed.")
                _play_tone(340.0, 0.09)
                return true
    for farm_v in built_objects:
        var farm_b: Dictionary = farm_v
        if str(farm_b.get("id", "")) == "farm_plot" and player.position.distance_to(farm_b["pos"]) < 2.6:
            _harvest_farm(farm_b["pos"])
            return true
    for station_v in stations:
        var station: Dictionary = station_v
        var spos: Vector3 = station["pos"]
        if player.position.distance_to(spos) > float(station["radius"]):
            continue
        match str(station["kind"]):
            "radio":
                if recording_found and not radio_repaired:
                    radio_repaired = true
                    _check_quests()
                    notify("Radio repaired. Rifle blueprint unlocked at a workbench.")
                    _play_tone(880.0, 0.18)
                    _update_hud(true)
                    return true
                notify("Radio: no signal yet. Find the Bone Cave recording.")
                return true
            "tower_radio":
                if not radio_repaired:
                    notify("Repair the Glade radio first.")
                    return true
                if tower_repaired:
                    notify("Tower signal restored.")
                    return true
                if _item_count("scrap") < 5:
                    notify("Tower repair needs 5 scrap.")
                    return true
                inventory["scrap"] = _item_count("scrap") - 5
                tower_repaired = true
                _discover_zone("meteor")
                _gain_xp(35)
                _check_quests()
                notify("Radio Tower repaired. Meteorites mapped.")
                _play_tone(740.0, 0.20)
                _update_hud(true)
                return true
            "merchant":
                show_panel("merchant")
                return true
            "chest":
                show_panel("chest")
                return true
            "signpost":
                notify("Glade south | Bone Cave north-west | Meteorites south-east | Radio Tower south-west.")
                _play_tone(600.0, 0.08)
                return true
            "fish_trap":
                _start_fishing()
                return true
            "bed":
                _sleep_at_bed()
                return true
            "workbench":
                show_panel("craft")
                return true
            "cooking":
                show_panel("craft")
                return true
    if _near_fishing_spot():
        _start_fishing()
        return true
    notify("Nothing nearby. Move closer to resources or a station.")
    return false

func _sleep_at_bed() -> void:
    if respawn_point.distance_to(player.position) > 2.0:
        respawn_point = player.position
        notify("Shelter claimed as your respawn point.")
    var shelter_near := false
    for built_v in built_objects:
        var built_s2: Dictionary = built_v
        if str(built_s2.get("id", "")) == "shelter" and (built_s2["pos"] as Vector3).distance_to(player.position) < 6.0:
            shelter_near = true
            break
    var was_night := time_hours >= 18.0 or time_hours < 5.0
    time_hours = 7.0
    if was_night:
        day += 1
        _roll_bounty()
        _roll_merchant_stock()
    hunger = maxf(15.0, hunger - 18.0)
    health = minf(100.0, health + (22.0 if shelter_near else 8.0))
    stamina = 100.0 if shelter_near else minf(100.0, stamina + 45.0)
    body_temp = maxf(body_temp, 72.0)
    wetness = maxf(0.0, wetness - (40.0 if shelter_near else 10.0))
    notify("You slept until morning (%s)." % ("warm shelter" if shelter_near else "rough sleep"))
    _play_tone(392.0, 0.16)
    _update_hud(true)

func _nearest_enemy(max_distance: float, require_facing := false) -> Dictionary:
    if not lock_target.is_empty() and bool(lock_target.get("active", false)):
        var lpos: Vector3 = lock_target["pos"]
        if player.position.distance_to(lpos) <= max_distance:
            return lock_target
    var best: Dictionary = {}
    var best_dist := max_distance
    for enemy_v in enemies:
        var enemy: Dictionary = enemy_v
        if not bool(enemy["active"]):
            continue
        var pos: Vector3 = enemy["pos"]
        var d := player.position.distance_to(pos)
        if require_facing and d > 0.01:
            var to_enemy: Vector3 = (pos - player.position)
            to_enemy.y = 0.0
            if to_enemy.normalized().dot(player_facing) < 0.05:
                continue
        if d < best_dist:
            best_dist = d
            best = enemy
    return best

func _damage_enemy(enemy: Dictionary, damage: float) -> void:
    if enemy.is_empty() or not bool(enemy["active"]):
        return
    enemy["hp"] = maxf(0.0, float(enemy["hp"]) - damage)
    var label: Label3D = enemy["label"]
    label.text = "%s %d%%" % [str(enemy["kind"]).to_upper(), int(round(100.0 * float(enemy["hp"]) / float(enemy["max_hp"])))]
    _play_tone(180.0, 0.08)
    var hit_pos: Vector3 = enemy["pos"]
    _spawn_damage_number(hit_pos, damage)
    hitstop_until_ms = Time.get_ticks_msec() + 55
    enemy["alert"] = 1.0
    enemy["last_known"] = player.position
    if float(enemy["hp"]) > 0.0 and float(enemy["hp"]) / maxf(1.0, float(enemy["max_hp"])) < 0.28 and str(enemy["kind"]) != "boss":
        enemy["retreat_t"] = 1.6
    if float(enemy["hp"]) <= 0.0:
        enemy["active"] = false
        var node: Node3D = enemy["node"]
        ragdolls.append({"node": node, "born": elapsed})
        var kind := str(enemy["kind"])
        var loot_items := {}
        if kind == "wolf":
            loot_items = {"raw_meat": 1, "fat": 1, "pelt": 1}
        elif kind == "boss":
            loot_items = {"ingot": 2, "scrap": 4, "ammo": 4}
            _unlock_achievement("boss_slayer", "Boss Slayer")
            _codex_add("boss_down", "Meteor Horror defeated")
        else:
            loot_items = {"scrap": 2, "ammo": 2}
        _spawn_loot_parcel(hit_pos, loot_items)
        stats_kills += 1
        _codex_add("kill_" + kind, kind.capitalize() + " defeated")
        _unlock_achievement("first_kill", "First Kill")
        _gain_xp(22)
        notify("Target down. Walk over the loot parcel.")

func perform_melee() -> bool:
    if game_state != "playing":
        return false
    player_arm_right.rotation.x = -1.1
    var enemy := _nearest_enemy(2.7, true)
    if enemy.is_empty():
        enemy = _nearest_enemy(2.2, false)
    if enemy.is_empty():
        notify("No target in reach.")
        _update_hud(true)
        return false
    var damage := 16.0
    if bool(equipment.get("axe", false)):
        damage += 14.0
    damage += float(skills.get("marksman", 0)) * 2.0
    _damage_enemy(enemy, damage)
    if bool(equipment.get("axe", false)):
        _damage_tool("axe", 1.2)
    var epos: Vector3 = enemy["pos"]
    var push_dir: Vector3 = epos - player.position
    push_dir.y = 0.0
    if push_dir.length() > 0.01:
        enemy["pos"] = epos + push_dir.normalized() * 0.45
    _update_hud(true)
    return true

func perform_ranged() -> bool:
    if game_state != "playing":
        return false
    var weapon := ""
    var ammo_key := ""
    var damage := 0.0
    var prefer_bow := hotbar_selected == 2
    if not prefer_bow and bool(equipment.get("rifle", false)) and _item_count("ammo") > 0:
        weapon = "rifle"
        ammo_key = "ammo"
        damage = 62.0 + float(skills.get("marksman", 0)) * 5.0
    elif bool(equipment.get("bow", false)) and _item_count("arrows") > 0:
        weapon = "bow"
        ammo_key = "arrows"
        damage = 30.0 + float(skills.get("marksman", 0)) * 3.0
    elif bool(equipment.get("rifle", false)) and _item_count("ammo") > 0:
        weapon = "rifle"
        ammo_key = "ammo"
        damage = 62.0 + float(skills.get("marksman", 0)) * 5.0
    else:
        notify("Craft bow/rifle and ammo first.")
        return false
    inventory[ammo_key] = _item_count(ammo_key) - 1
    _damage_tool(weapon, 1.5 if weapon == "rifle" else 0.8)
    var enemy := _nearest_enemy(28.0, true)
    if enemy.is_empty():
        enemy = _nearest_enemy(8.0, false)
    _play_tone(740.0 if weapon == "bow" else 220.0, 0.10)
    var shot_from := player.position + Vector3(0.0, 1.35, 0.0) + player_facing * 0.5
    if enemy.is_empty():
        if weapon == "bow":
            _spawn_arrow(shot_from, shot_from + player_facing * 24.0 + Vector3(0.0, -1.0, 0.0), {}, damage)
        notify("Shot fired. No target hit.")
        _update_hud(true)
        return true
    var enemy_pos: Vector3 = enemy["pos"]
    if weapon == "bow":
        _spawn_arrow(shot_from, enemy_pos + Vector3(0.0, 1.1, 0.0), enemy, damage)
    else:
        _spawn_tracer(enemy_pos + Vector3(0.0, 1.0, 0.0))
        _damage_enemy(enemy, damage)
    _update_hud(true)
    return true

func _spawn_tracer(target_pos: Vector3) -> void:
    var start := player.position + Vector3(0.0, 1.35, 0.0) + player_facing * 0.5
    var mid := (start + target_pos) * 0.5
    var length := start.distance_to(target_pos)
    var mesh := CylinderMesh.new()
    mesh.top_radius = 0.025
    mesh.bottom_radius = 0.025
    mesh.height = length
    mesh.radial_segments = 6
    var tracer := MeshInstance3D.new()
    tracer.mesh = mesh
    tracer.material_override = material_for(Color(1.0, 0.72, 0.30), 0.4, 0.0, 1.8)
    tracer.position = mid
    world.add_child(tracer)
    tracer.look_at_from_position(mid, target_pos, Vector3.UP)
    tracer.rotate_object_local(Vector3.RIGHT, PI * 0.5)
    tracers.append({"node": tracer, "life": 0.10})

func scout_with_dog() -> bool:
    if game_state != "playing":
        return false
    if dog_cooldown > 0.0:
        notify("Dog is resting briefly.")
        return false
    var enemy := _nearest_enemy(24.0, false)
    if not enemy.is_empty():
        dog_mode = "scout_enemy"
        dog_target = enemy["pos"]
        notify("Dog scouts a nearby threat.")
        return true
    var best: Dictionary = {}
    var best_dist := 24.0
    for resource_v in resources:
        var resource: Dictionary = resource_v
        if bool(resource["active"]):
            var pos: Vector3 = resource["pos"]
            var d := player.position.distance_to(pos)
            if d < best_dist:
                best_dist = d
                best = resource
    if best.is_empty():
        notify("Dog found nothing nearby.")
        return false
    dog_mode = "scout_resource"
    dog_target = best["pos"]
    notify("Dog scouts " + str(best["kind"]) + ".")
    return true

func _discover_zone(zone_id: String) -> bool:
    for zone_v in zones:
        var zone: Dictionary = zone_v
        if str(zone["id"]) == zone_id and not bool(zone["discovered"]):
            zone["discovered"] = true
            notify("Discovered: " + _zone_name(str(zone["id"]), str(zone["name"])))
            _play_tone(587.0, 0.14)
            _gain_xp(10)
            _codex_add("zone_" + zone_id, str(zone["name"]) + " discovered")
            var all_found := true
            for zone_v2 in zones:
                if not bool(zone_v2["discovered"]):
                    all_found = false
                    break
            if all_found:
                _unlock_achievement("explorer", "Full Explorer")
            return true
    return false

func _zone_at_player() -> String:
    var best_id := "glade"
    var best_dist := 999.0
    for zone_v in zones:
        var zone: Dictionary = zone_v
        var center: Vector3 = zone["pos"]
        var d := Vector2(player.position.x - center.x, player.position.z - center.z).length()
        if d < best_dist:
            best_dist = d
            best_id = str(zone["id"])
    return best_id

func fast_travel(zone_id: String) -> bool:
    if game_state != "playing":
        return false
    if weather == "storm":
        notify("Fast travel unavailable during a snowstorm.")
        return false
    if not _nearest_enemy(10.0, false).is_empty():
        notify("Cannot fast travel during combat.")
        return false
    for zone_v in zones:
        var zone: Dictionary = zone_v
        if str(zone["id"]) != zone_id:
            continue
        if not bool(zone["discovered"]):
            notify("Location not discovered.")
            return false
        var center: Vector3 = zone["pos"]
        var dest := center + Vector3(2.0, 0.0, 3.0)
        player.position = Vector3(dest.x, ground_y(dest.x, dest.z), dest.z)
        stamina = maxf(0.0, stamina - 15.0)
        notify("Fast traveled to " + _zone_name(str(zone["id"]), str(zone["name"])) + ".")
        _play_tone(392.0, 0.12)
        _update_hud(true)
        return true
    return false

func _resolve_obstacles(node: Node3D, radius: float) -> void:
    for obstacle_v in obstacles:
        var obstacle: Dictionary = obstacle_v
        var pos: Vector3 = obstacle["pos"]
        var obs_radius := float(obstacle["radius"])
        var delta := Vector2(node.position.x - pos.x, node.position.z - pos.z)
        var min_dist := radius + obs_radius
        var d := delta.length()
        if d > 0.001 and d < min_dist:
            var push := delta.normalized() * (min_dist - d)
            node.position.x += push.x
            node.position.z += push.y
    node.position.x = clampf(node.position.x, WORLD_MIN_X + 1.5, WORLD_MAX_X - 1.5)
    node.position.z = clampf(node.position.z, WORLD_MIN_Z + 1.5, WORLD_MAX_Z - 1.5)
    node.position.y = ground_y(node.position.x, node.position.z)

func _player_drive_anim(anim_name: String) -> void:
    if player_anim_tree != null:
        var playback = player_anim_tree.get("parameters/playback")
        if playback != null:
            playback.travel(anim_name)
            return
    if player_anim_player != null and player_anim_player.has_animation(anim_name):
        player_anim_player.play(anim_name)

func _update_player(delta: float) -> void:
    if mp_down:
        return
    if cutscene_active or downed_pending:
        _player_drive_anim("Idle")
        return
    var input_vec := keyboard_move + joystick_input
    var sprinting := stamina > 5.0 and (Input.is_key_pressed(KEY_SHIFT) if OS.has_feature("pc") else false)
    dodge_timer = maxf(0.0, dodge_timer - delta)
    dodge_cd = maxf(0.0, dodge_cd - delta)
    crouching = Input.is_key_pressed(KEY_CTRL) if OS.has_feature("pc") else false
    var block_now := Input.is_key_pressed(KEY_Q)
    if block_now and not block_key_prev:
        block_press_time = elapsed
    block_key_prev = block_now
    if photo_mode:
        walk_phase = lerpf(walk_phase, round(walk_phase / PI) * PI, minf(1.0, delta * 8.0))
        return
    if input_vec.length() > 0.08:
        var cam_forward := -camera.global_transform.basis.z
        cam_forward.y = 0.0
        cam_forward = cam_forward.normalized()
        var cam_right := camera.global_transform.basis.x
        cam_right.y = 0.0
        cam_right = cam_right.normalized()
        var move_dir := cam_right * input_vec.x - cam_forward * input_vec.y
        move_dir.y = 0.0
        if move_dir.length() > 0.01:
            move_dir = move_dir.normalized()
            player_facing = move_dir
            var speed := MOVE_SPEED * (SPRINT_MULTIPLIER if sprinting else 1.0)
            if crouching:
                speed *= 0.55
            speed *= _encumbrance_factor()
            if sprain_timer > 0.0:
                speed *= 0.6
            if hypothermia_tier >= 1:
                speed *= 0.9
            if _ambient_temperature() < -25.0:
                speed *= 0.92
            if grounded and Input.is_key_pressed(KEY_SPACE):
                jump_vy = 5.4
                grounded = false
                jump_y = 0.01
            if Input.is_key_pressed(KEY_ALT) and dodge_cd <= 0.0 and stamina > 15.0:
                dodge_timer = 0.35
                dodge_cd = 0.9
                stamina -= 18.0
                dodge_vel = move_dir * 13.0
                _play_tone(300.0, 0.08)
            var on_ice := Vector2(player.position.x - 18.0, player.position.z - 18.0).length() < 5.8
            player_vel = player_vel.lerp(move_dir * speed, minf(1.0, delta * (1.3 if on_ice else 10.0)))
            player.position += player_vel * delta
            if dodge_timer > 0.0:
                player.position += dodge_vel * delta
                dodge_vel = dodge_vel.lerp(Vector3.ZERO, minf(1.0, delta * 5.0))
            if sprinting:
                stamina = maxf(0.0, stamina - delta * 18.0)
            else:
                stamina = minf(100.0, stamina + delta * 7.0)
            walk_phase += delta * (10.0 if sprinting else 7.0)
            stats_distance += player_vel.length() * delta
            for prop_v in physics_props:
                var prop := prop_v as RigidBody3D
                if prop != null and player.position.distance_to(prop.position) < 1.1 and prop.linear_velocity.length() < 2.5:
                    prop.apply_central_impulse(move_dir * 2.4 + Vector3(0.0, 1.4, 0.0))
            if last_fp_pos.distance_to(player.position) > 0.55:
                last_fp_pos = player.position
                _spawn_footprint(player.position, player_facing, 1.25 if sprinting else 1.0, 1.0 if sin(walk_phase) > 0.0 else -1.0)
                if on_ice and randf() < 0.45:
                    _spawn_ice_crack(player.position)
                if elapsed - step_sound_last > 0.24:
                    step_sound_last = elapsed
                    var zone_here := _zone_at_player()
                    var step_freq := 150.0
                    if zone_here == "bone_cave":
                        step_freq = 210.0
                    elif Vector2(player.position.x - 18.0, player.position.z - 18.0).length() < 5.8:
                        step_freq = 820.0
                    _play_tone(step_freq, 0.05)
        player.rotation.y = lerp_angle(player.rotation.y, atan2(player_facing.x, player_facing.z), minf(1.0, delta * 10.0))
    else:
        stamina = minf(100.0, stamina + delta * 10.0)
        walk_phase = lerpf(walk_phase, round(walk_phase / PI) * PI, minf(1.0, delta * 8.0))
        var on_ice_idle := Vector2(player.position.x - 18.0, player.position.z - 18.0).length() < 5.8
        player_vel = player_vel.lerp(Vector3.ZERO, minf(1.0, delta * (1.6 if on_ice_idle else 12.0)))
        player.position += player_vel * delta
    if player_model != null:
        player_model.position.y = absf(sin(walk_phase)) * 0.07
        player_arm_left.rotation.x = sin(walk_phase) * 0.55
        player_arm_right.rotation.x = -sin(walk_phase) * 0.45
        if elapsed - harvest_anim_time < 0.45:
            player_arm_right.rotation.x = -1.25 + sin(elapsed * 22.0) * 0.35
        if elapsed < emote_until:
            player_arm_right.rotation.x = -2.5 + sin(elapsed * 14.0) * 0.25
        if player_leg_left != null:
            player_leg_left.rotation.x = -sin(walk_phase) * 0.55
        if player_leg_right != null:
            player_leg_right.rotation.x = sin(walk_phase) * 0.55
        if player_anim_player != null:
            var want_panim := "Run" if sprinting else ("Walk" if input_vec.length() > 0.08 else "Idle")
            if player_anim_state != want_panim:
                player_anim_state = want_panim
                _player_drive_anim(want_panim)
    if Input.is_key_pressed(KEY_F) and elapsed - last_throw > 0.45:
        last_throw = elapsed
        var ball := RigidBody3D.new()
        var ball_mesh := MeshInstance3D.new()
        var ball_sphere := SphereMesh.new()
        ball_sphere.radius = 0.09
        ball_sphere.height = 0.18
        ball_sphere.radial_segments = 12
        ball_sphere.rings = 8
        ball_sphere.material = material_for(Color(0.95, 0.97, 1.0), 0.55)
        ball_mesh.mesh = ball_sphere
        ball.add_child(ball_mesh)
        var ball_col := CollisionShape3D.new()
        var ball_shape := SphereShape3D.new()
        ball_shape.radius = 0.09
        ball_col.shape = ball_shape
        ball.add_child(ball_col)
        ball.position = player.position + Vector3(0.0, 1.9, 0.0) + player_facing * 0.6
        world.add_child(ball)
        ball.apply_central_impulse(player_facing * 7.0 + Vector3(0.0, 3.0, 0.0))
        snowballs.append({"node": ball, "born": elapsed})
    _resolve_obstacles(player, 0.42)
    if not grounded or jump_y > 0.0:
        jump_vy -= 16.0 * delta
        jump_y += jump_vy * delta
        if jump_y <= 0.0:
            jump_y = 0.0
            if jump_vy < -7.5:
                var fall_dmg := (-jump_vy - 7.5) * 2.2
                health = maxf(1.0, health - fall_dmg)
                if fall_dmg > 6.0 and randf() < 0.5:
                    sprain_timer = 18.0
                notify("Hard landing!")
            jump_vy = 0.0
            grounded = true
    player.position.y = ground_y(player.position.x, player.position.z) + jump_y
    if flashlight != null and flashlight.visible:
        flashlight.look_at(player.position + player_facing * 8.0 + Vector3(0.0, -0.4, 0.0), Vector3.UP)

func _update_dog(delta: float) -> void:
    if dog == null:
        return
    var dog_right := Vector3(cos(camera_yaw), 0.0, -sin(camera_yaw))
    var target := player.position + dog_right * 3.4 + player_facing * 0.6
    if dog_mode == "scout_enemy" or dog_mode == "scout_resource":
        target = dog_target
        if dog.position.distance_to(target) < 1.2:
            if dog_mode == "scout_resource":
                _add_item("wood", 1)
                notify("Dog brought back wood.")
                _play_tone(587.0, 0.10)
            else:
                notify("Dog warns: hostile nearby.")
            dog_mode = "follow"
            dog_cooldown = 4.0
            _update_hud(true)
    var to_target: Vector3 = target - dog.position
    to_target.y = 0.0
    var dog_moving := false
    if to_target.length() > 0.7:
        dog_moving = true
        var dir := to_target.normalized()
        dog.position += dir * minf(to_target.length(), delta * 5.2)
        for prop_v in physics_props:
            var prop_d := prop_v as RigidBody3D
            if prop_d != null and dog.position.distance_to(prop_d.position) < 0.9 and prop_d.linear_velocity.length() < 2.5:
                prop_d.apply_central_impulse(dir * 1.2 + Vector3(0.0, 0.8, 0.0))
        if last_dog_fp_pos.distance_to(dog.position) > 0.45:
            last_dog_fp_pos = dog.position
            dog_step_side = not dog_step_side
            var dog_facing := Vector3(sin(dog.rotation.y), 0.0, cos(dog.rotation.y))
            var dog_side := Vector3(-dog_facing.z, 0.0, dog_facing.x) * (0.16 if dog_step_side else -0.16)
            _spawn_footprint(dog.position + dog_side, dog_facing, 0.55)
        dog.rotation.y = lerp_angle(dog.rotation.y, atan2(dir.x, dir.z), minf(1.0, delta * 8.0))
    elif dog_mode == "follow":
        dog.rotation.y = lerp_angle(dog.rotation.y, atan2(player_facing.x, player_facing.z) + 1.57, minf(1.0, delta * 3.5))
    if dog_model != null:
        if dog_moving:
            dog_run_phase += delta * 11.0
            dog_model.position.y = absf(sin(dog_run_phase)) * 0.05
        else:
            dog_model.position.y = absf(sin(elapsed * 1.8)) * 0.012
        for leg_v in dog_leg_pivots:
            var leg_node: Node3D = leg_v["node"]
            if dog_moving:
                leg_node.rotation.x = sin(dog_run_phase + float(leg_v["off"])) * 0.5
            else:
                leg_node.rotation.x = lerpf(leg_node.rotation.x, 0.0, minf(1.0, delta * 6.0))
        if dog_tail_pivot != null:
            dog_tail_pivot.rotation.y = sin(elapsed * (10.0 if dog_moving else 5.0)) * (0.4 if dog_moving else 0.25)
        if dog_anim_player != null:
            var want_anim := "Walk" if dog_moving else "Idle"
            if dog_anim_state != want_anim:
                dog_anim_state = want_anim
                if dog_anim_player.has_animation(want_anim):
                    dog_anim_player.play(want_anim)
    _resolve_obstacles(dog, 0.34)

func _world_temperature_at(location: Vector3) -> float:
    var daylight := clampf(sin((time_hours - 6.0) / 12.0 * PI), 0.0, 1.0)
    # Configurable daily curve: coolest before dawn, warmer day/sunset, cooling night; baseline Frostbound cold.
    var dawn_offset := 0.18 * sin((time_hours - 4.0) / 24.0 * TAU)
    var temp := lerpf(-30.0, -13.0, daylight) + dawn_offset
    match weather:
        "cloudy": temp += 1.5 * weather_intensity  # clouds retain heat at night, slightly shade sun
        "light_snow": temp -= 1.5 * weather_intensity
        "snow": temp -= 3.0 * weather_intensity
        "storm": temp -= 9.0 * weather_intensity
        "wind": temp -= clampf(wind_speed * 0.35, 0.0, 4.0)
        "local_fog": temp -= 0.5 * weather_intensity
    if daylight < 0.25 and weather in ["cloudy", "storm", "snow", "light_snow"]:
        temp += 1.0 * weather_intensity
    var elevation := maxf(0.0, ground_y(location.x, location.z))
    temp -= elevation * 0.035  # higher elevation cooler, per km-scale outdoor profile
    var biome := _biome_at(location.x, location.z)
    match biome:
        "mountain": temp -= 3.5
        "valley": temp += 1.5
        "frozen_lake": temp -= 1.5
        "windy_plains": temp -= clampf(wind_speed * 0.25, 0.0, 3.0)
        "open_snow": temp -= 0.5
        _: pass
    # Indoor/shelter reduces exposure to exterior weather but isn't an automatic heater.
    var sheltered := _is_sheltered_at(location)
    if sheltered:
        var outside_exposure := clampf(weather_intensity * 0.5 + wind_speed * 0.03, 0.0, 0.75)
        temp = lerpf(temp, temp + 3.0, 1.0 - outside_exposure)  # shelter reduces cooling/wind loss; no magic +heat
    return temp

func _ambient_temperature() -> float:
    var location := player.position if player != null else Vector3.ZERO
    var temp := _world_temperature_at(location)
    var zone_id := _zone_at_player()
    if zone_id == "bone_cave":
        temp -= 4.0
    elif zone_id == "meteor":
        temp -= 2.0
    return temp

func _is_sheltered_at(location: Vector3) -> bool:
    for built_v in built_objects:
        var built_s: Dictionary = built_v
        var bpos: Vector3 = built_s["pos"]
        var bid := str(built_s.get("id", ""))
        var radius := 5.0 if bid == "shelter" else (4.0 if bid == "roof" else (4.0 if bid == "bed" else 0.0))
        if radius > 0.0 and bpos.distance_to(location) < radius:
            return true
        if str(built_s["id"]) == "roof" and (built_s["pos"] as Vector3).distance_to(location) < 4.0:
            return true
    return false

func _near_heat_source_at(location: Vector3) -> bool:
    if player == null:
        return false
    var saved_player := player
    # _near_heat_source uses global player; location variant checks same heat source lists for temperature queries.
    for source_v in heat_sources:
        var source: Dictionary = source_v
        if float(source.get("fuel", 0.0)) <= 0.0:
            continue
        var pos: Vector3 = source["pos"]
        if pos.distance_to(location) <= float(source["radius"]):
            return true
    for built_v in built_objects:
        var built: Dictionary = built_v
        if str(built["id"]) == "shelter":
            var pos2: Vector3 = built["pos"]
            if pos2.distance_to(location) <= 6.0:
                return true
    return false

func _exposure_factor() -> float:
    var exposure := 1.0 + weather_intensity * 0.45 + clampf(wind_speed * 0.045, 0.0, 0.45)
    if humidity > 0.65:
        exposure += (humidity - 0.65) * 0.25
    if bool(equipment.get("coat", false)):
        exposure *= 0.72
    if _is_sheltered_at(player.position if player != null else Vector3.ZERO):
        exposure *= 0.55
    if _near_heat_source():
        exposure *= 0.45
    if wetness > 40.0:
        exposure *= 1.0 + wetness / 200.0
    return clampf(exposure, 0.25, 2.5)

func _feels_like_temperature() -> float:
    var ambient := _ambient_temperature()
    var feels := ambient - clampf(wind_speed * 0.32, 0.0, 6.0) * (1.0 - (0.35 if bool(equipment.get("coat", false)) else 0.0))
    if wetness > 40.0:
        feels -= (wetness - 40.0) * 0.025
    if bool(equipment.get("coat", false)):
        feels += 4.0
    if _near_heat_source():
        feels += 10.0
    if _is_sheltered_at(player.position if player != null else Vector3.ZERO):
        feels = lerpf(feels, ambient + 1.5, 0.25)
    return feels

func _near_heat_source() -> bool:
    for source_v in heat_sources:
        var source: Dictionary = source_v
        if float(source.get("fuel", 0.0)) <= 0.0:
            continue
        var pos: Vector3 = source["pos"]
        if player.position.distance_to(pos) <= float(source["radius"]):
            return true
    for built_v in built_objects:
        var built: Dictionary = built_v
        if str(built["id"]) == "shelter":
            var pos2: Vector3 = built["pos"]
            if player.position.distance_to(pos2) <= 6.0:
                return true
    return false

func _update_survival(delta: float) -> void:
    var cold_drain := (1.55 - float(skills.get("survival", 0)) * 0.12) * _exposure_factor()
    var near_shelter := _is_sheltered_at(player.position if player != null else Vector3.ZERO)
    var effective_temp := _feels_like_temperature()
    if _near_heat_source():
        body_temp = minf(100.0, body_temp + delta * 13.0 * clampf((body_temp - effective_temp + 12.0) / 24.0, 0.25, 1.0))
    else:
        var drain := cold_drain
        if effective_temp < -28.0:
            drain += 0.9
        # Temperature rate scales gradually rather than applying random or instant extreme damage.
        var temp_rate_scale := clampf(1.0 + maxf(0.0, -28.0 - effective_temp) * 0.025, 1.0, 1.8)
        body_temp = maxf(0.0, body_temp - delta * drain * temp_rate_scale)
    hunger = maxf(0.0, hunger - delta * 0.62 * (1.5 if calories < 200.0 else 1.0) * (1.4 if sick_timer > 0.0 else 1.0))
    var sprinting_now := player_vel.length() > 5.5
    thirst = maxf(0.0, thirst - delta * (0.8 if sprinting_now else 0.45))
    calories = maxf(0.0, calories - delta * (1.1 if sprinting_now else 0.45))
    if thirst <= 0.0:
        health = maxf(0.0, health - delta * 0.9)
    if weather == "storm" and not near_shelter:
        wetness = minf(100.0, wetness + delta * 3.0)
    elif _near_heat_source():
        wetness = maxf(0.0, wetness - delta * 1.6)
    else:
        wetness = maxf(0.0, wetness - delta * 0.25)
    var cave_pos := _zone_pos("bone_cave")
    if Vector2(player.position.x - cave_pos.x, player.position.z - cave_pos.z).length() < 11.0:
        oxygen = maxf(0.0, oxygen - delta * 3.2)
        if oxygen <= 0.0:
            health = maxf(0.0, health - delta * 2.0)
    else:
        oxygen = minf(100.0, oxygen + delta * 25.0)
    hypothermia_tier = 3 if body_temp < 6.0 else (2 if body_temp < 18.0 else (1 if body_temp < 35.0 else 0))
    if bleed_timer > 0.0:
        bleed_timer = maxf(0.0, bleed_timer - delta)
        health = maxf(0.0, health - delta * 1.1)
    if sick_timer > 0.0:
        sick_timer = maxf(0.0, sick_timer - delta)
        health = maxf(0.0, health - delta * 0.4)
    sprain_timer = maxf(0.0, sprain_timer - delta)
    for spoil_item in ["cooked_meat", "raw_meat", "fish"]:
        if _item_count(spoil_item) > 0 and item_born.has(spoil_item) and elapsed - float(item_born[spoil_item]) > 300.0:
            inventory[spoil_item] = _item_count(spoil_item) - 1
            item_born[spoil_item] = elapsed
            notify("Some %s spoiled." % _item_label(spoil_item))
    if bool(equipment.get("flashlight", false)) and flashlight != null and flashlight.visible:
        flashlight_battery = maxf(0.0, flashlight_battery - delta * 0.8)
        if flashlight_battery < 25.0:
            flashlight.light_energy = 1.2 + (0.9 if sin(elapsed * 23.0) > 0.2 else 0.0)
        else:
            flashlight.light_energy = 2.0
        if flashlight_battery <= 0.0:
            equipment["flashlight"] = false
            flashlight.visible = false
            notify("Flashlight battery died. Charge it at a workbench.")
    if _near_heat_source() and hunger > 30.0 and bleed_timer <= 0.0 and health < 100.0:
        health = minf(100.0, health + delta * 0.8)
    if body_temp < 12.0 and randf() < delta * 0.03 and sick_timer <= 0.0:
        sick_timer = 20.0
        notify("Bone-chilling cold is making you sick...")
    if body_temp < 18.0:
        health = maxf(0.0, health - delta * (2.4 if body_temp < 6.0 else 1.1))
    if hunger <= 0.0:
        health = maxf(0.0, health - delta * 1.4)
    if health <= 0.0 and game_state == "playing":
        game_state = "lost"
        _player_died()
    for source_v in heat_sources:
        var source: Dictionary = source_v
        if str(source["kind"]) in ["campfire", "brazier"]:
            source["fuel"] = maxf(0.0, float(source["fuel"]) - delta * 0.55)

func _spawn_damage_number(pos: Vector3, amount: float) -> void:
    var lbl := Label3D.new()
    lbl.text = "-%d" % int(round(amount))
    lbl.font_size = 72
    lbl.pixel_size = 0.012
    lbl.modulate = Color(1.0, 0.55, 0.30)
    lbl.outline_size = 10
    lbl.position = pos + Vector3(0.0, 2.3, 0.0)
    world.add_child(lbl)
    dmg_numbers.append({"node": lbl, "born": elapsed})

func _spawn_blood_drop(pos: Vector3) -> void:
    if unit_sphere_mesh == null:
        unit_sphere_mesh = SphereMesh.new()
        unit_sphere_mesh.radius = 1.0
        unit_sphere_mesh.height = 2.0
        unit_sphere_mesh.radial_segments = 10
        unit_sphere_mesh.rings = 6
        blood_shared_mat = material_for(Color(0.45, 0.05, 0.05), 0.7)
        unit_sphere_mesh.material = blood_shared_mat
    var drop := MeshInstance3D.new()
    drop.mesh = unit_sphere_mesh
    drop.scale = Vector3(0.10, 0.025, 0.10)
    drop.position = Vector3(pos.x, ground_y(pos.x, pos.z) + 0.04, pos.z)
    world.add_child(drop)
    dyn_footprints.append({"node": drop, "born": elapsed})

func _spawn_arrow(from_pos: Vector3, target_pos: Vector3, target_enemy: Dictionary, damage: float) -> void:
    var node := Node3D.new()
    node.position = from_pos
    world.add_child(node)
    add_cylinder(node, 0.018, 0.018, 0.7, Vector3.ZERO, COL_WOOD, Vector3(PI * 0.5, 0.0, 0.0))
    var arrow_tip := add_cone(node, 0.05, 0.16, Vector3(0.0, 0.0, 0.42), COL_SCRAP)
    arrow_tip.rotation.x = PI * 0.5
    var dir := (target_pos - from_pos)
    dir.y = 0.0
    if dir.length() < 0.01:
        dir = player_facing
    dir = dir.normalized()
    node.rotation.y = atan2(dir.x, dir.z)
    arrows_flying.append({"node": node, "target_pos": target_pos, "enemy": target_enemy, "damage": damage, "born": elapsed, "speed": 26.0})

func _toggle_lockon() -> void:
    if not lock_target.is_empty() and bool(lock_target.get("active", false)):
        lock_target = {}
        notify("Lock-on released.")
        return
    var enemy := _nearest_enemy(20.0, false)
    if enemy.is_empty():
        notify("No target to lock.")
        return
    lock_target = enemy
    notify("Locked: " + str(enemy["kind"]).to_upper())
    _play_tone(880.0, 0.08)

func _update_lockon_marker() -> void:
    if lock_marker == null:
        lock_marker = MeshInstance3D.new()
        var bm := BoxMesh.new()
        bm.size = Vector3(0.22, 0.22, 0.22)
        bm.material = material_for(Color(1.0, 0.75, 0.20), 0.3, 0.0, 1.8)
        lock_marker.mesh = bm
        lock_marker.visible = false
        world.add_child(lock_marker)
    if lock_target.is_empty() or not bool(lock_target.get("active", false)):
        lock_marker.visible = false
        return
    var tpos: Vector3 = lock_target["pos"]
    lock_marker.visible = true
    lock_marker.position = Vector3(tpos.x, ground_y(tpos.x, tpos.z) + 2.75 + sin(elapsed * 4.0) * 0.08, tpos.z)
    lock_marker.rotation.y = elapsed * 2.0
    lock_marker.rotation.x = 0.78

func _update_combat_fx(delta: float) -> void:
    _update_lockon_marker()
    if game_state == "playing" and elapsed - combat_pulse_last > 0.85:
        var foe := _nearest_enemy(10.0, false)
        if not foe.is_empty():
            combat_pulse_last = elapsed
            var foe_pos: Vector3 = foe["pos"]
            var foe_dist := player.position.distance_to(foe_pos)
            _play_tone(62.0 + clampf((10.0 - foe_dist) * 4.0, 0.0, 30.0), 0.16)
    for dn_v in dmg_numbers.duplicate():
        var dn: Dictionary = dn_v
        var dn_node: Label3D = dn["node"]
        if not is_instance_valid(dn_node):
            dmg_numbers.erase(dn_v)
            continue
        var age := elapsed - float(dn["born"])
        dn_node.position.y += delta * 1.1
        dn_node.rotation.y = camera_yaw + PI
        dn_node.modulate.a = clampf(1.0 - age / 0.85, 0.0, 1.0)
        if age > 0.85:
            dn_node.queue_free()
            dmg_numbers.erase(dn_v)
    for ar_v in arrows_flying.duplicate():
        var ar: Dictionary = ar_v
        var ar_node: Node3D = ar["node"]
        if not is_instance_valid(ar_node):
            arrows_flying.erase(ar_v)
            continue
        var goal: Vector3 = ar["target_pos"]
        var tgt: Dictionary = ar["enemy"]
        if not tgt.is_empty() and bool(tgt.get("active", false)):
            var tp: Vector3 = tgt["pos"]
            goal = Vector3(tp.x, ground_y(tp.x, tp.z) + 1.1, tp.z)
        var to_goal := goal - ar_node.position
        if to_goal.length() < 0.45:
            if not tgt.is_empty() and bool(tgt.get("active", false)):
                _damage_enemy(tgt, float(ar["damage"]))
            ar_node.queue_free()
            arrows_flying.erase(ar_v)
            continue
        ar_node.position += to_goal.normalized() * float(ar["speed"]) * delta
        if elapsed - float(ar["born"]) > 3.0:
            ar_node.queue_free()
            arrows_flying.erase(ar_v)
    for rd_v in ragdolls.duplicate():
        var rd: Dictionary = rd_v
        var rd_node: Node3D = rd["node"]
        if not is_instance_valid(rd_node):
            ragdolls.erase(rd_v)
            continue
        var rage := elapsed - float(rd["born"])
        if rage < 0.45:
            rd_node.rotation.x = -1.35 * (rage / 0.45)
        elif rage > 3.2:
            rd_node.position.y -= delta * 0.35
        if rage > 4.2:
            rd_node.visible = false
            ragdolls.erase(rd_v)
    for loot_v in loot_drops.duplicate():
        var loot: Dictionary = loot_v
        var loot_node: Node3D = loot["node"]
        if not is_instance_valid(loot_node):
            loot_drops.erase(loot_v)
            continue
        loot_node.rotation.y += delta * 1.5
        var lpos: Vector3 = loot["pos"]
        var collect := player.position.distance_to(lpos) < 1.8 and game_state == "playing"
        var expired := elapsed - float(loot["born"]) > 30.0
        if collect or expired:
            var items: Dictionary = loot["items"]
            for ik in items.keys():
                _add_item(str(ik), int(items[ik]))
            if collect:
                notify("Loot collected.")
            loot_node.queue_free()
            loot_drops.erase(loot_v)
            _update_hud(true)

func _spawn_loot_parcel(pos: Vector3, items: Dictionary) -> void:
    var node := Node3D.new()
    node.position = Vector3(pos.x, ground_y(pos.x, pos.z) + 0.45, pos.z)
    world.add_child(node)
    add_box(node, Vector3(0.42, 0.30, 0.42), Vector3.ZERO, Color(0.55, 0.42, 0.28))
    add_box(node, Vector3(0.46, 0.10, 0.46), Vector3(0.0, 0.18, 0.0), Color(0.42, 0.31, 0.20))
    loot_drops.append({"node": node, "pos": pos, "items": items, "born": elapsed})

func _update_defenses(delta: float) -> void:
    for trap_v in spike_traps:
        var trap: Dictionary = trap_v
        trap["cd"] = maxf(0.0, float(trap["cd"]) - delta)
    for bell_v in alarm_bells:
        var bell: Dictionary = bell_v
        bell["cd"] = maxf(0.0, float(bell["cd"]) - delta)
    for enemy_v in enemies:
        var enemy: Dictionary = enemy_v
        if not bool(enemy["active"]):
            continue
        var epos: Vector3 = enemy["pos"]
        for trap_v2 in spike_traps:
            var trap2: Dictionary = trap_v2
            if float(trap2["cd"]) <= 0.0 and epos.distance_to(trap2["pos"]) < 1.15:
                trap2["cd"] = 1.2
                _damage_enemy(enemy, 18.0)
                notify("Spike trap hit a %s." % str(enemy["kind"]))
                _play_tone(240.0, 0.08)
                break
        for bell_v2 in alarm_bells:
            var bell2: Dictionary = bell_v2
            if float(bell2["cd"]) <= 0.0 and epos.distance_to(bell2["pos"]) < 9.0 and game_state == "playing":
                bell2["cd"] = 6.0
                notify("Alarm bell: %s approaching base!" % str(enemy["kind"]).to_upper())
                _play_tone(1250.0, 0.25)
                break

func _spawn_boss(pos: Vector3) -> void:
    if boss_spawned:
        return
    boss_spawned = true
    _spawn_enemy("boss", pos, "meteor")
    _codex_add("boss", "Meteor Horror awakened")
    notify("Something huge stirs at the Meteorites...")
    _play_tone(90.0, 0.5)

func _update_night_spawner(delta: float) -> void:
    night_spawn_timer -= delta
    var is_night := time_hours >= 19.0 or time_hours < 5.0
    if not is_night or game_state != "playing":
        return
    if day >= 2 and not boss_spawned:
        var meteor := _zone_pos("meteor")
        _spawn_boss(Vector3(meteor.x, ground_y(meteor.x, meteor.z), meteor.z))
    if night_spawn_timer > 0.0:
        return
    night_spawn_timer = 26.0
    var active_count := 0
    for enemy_v in enemies:
        if bool(enemy_v["active"]):
            active_count += 1
    if active_count >= 12:
        return
    var ang := rng.randf_range(0.0, TAU)
    var sx := clampf(player.position.x + cos(ang) * 18.0, WORLD_MIN_X + 4.0, WORLD_MAX_X - 4.0)
    var sz := clampf(player.position.z + sin(ang) * 18.0, WORLD_MIN_Z + 4.0, WORLD_MAX_Z - 4.0)
    _spawn_enemy("wolf", Vector3(sx, ground_y(sx, sz), sz), "night")
    notify("Night wolves are gathering...")

func _update_enemies(delta: float) -> void:
    var is_night := time_hours >= 19.0 or time_hours < 5.0
    for enemy_v in enemies:
        var enemy: Dictionary = enemy_v
        if not bool(enemy["active"]):
            continue
        var node: Node3D = enemy["node"]
        var pos: Vector3 = enemy["pos"]
        var home: Vector3 = enemy["spawn"]
        if float(enemy.get("stun", 0.0)) > 0.0:
            enemy["stun"] = float(enemy["stun"]) - delta
            node.position = Vector3(pos.x, ground_y(pos.x, pos.z), pos.z)
            continue
        var kind := str(enemy["kind"])
        var is_boss := kind == "boss"
        if downed_pending:
            _enemy_set_anim(enemy, ["Idle"])
            continue
        var to_player: Vector3 = player.position - pos
        to_player.y = 0.0
        var dist := to_player.length()
        if dist > 70.0 and float(enemy.get("alert", 0.0)) <= 0.25 and pos.distance_to(home) < 1.5 and not is_boss:
            var far_ap: AnimationPlayer = enemy.get("anim_player")
            if far_ap != null and far_ap.playback_active:
                far_ap.playback_active = false
            enemy["attack_timer"] = maxf(0.0, float(enemy["attack_timer"]) - delta)
            continue
        var sight_range := 18.0 if is_boss else (14.0 if kind == "wolf" else 12.0)
        if is_night and kind == "wolf":
            sight_range += 4.0
        var can_see := dist < sight_range * (0.68 if crouching else 1.0)
        var p_speed := player_vel.length()
        var hear_range := 17.0 if p_speed > 5.5 else (9.0 if p_speed > 0.5 else 3.0)
        if crouching:
            hear_range = minf(hear_range, 2.5)
        var heard := dist < hear_range and p_speed > 0.5
        enemy["call_cd"] = maxf(0.0, float(enemy.get("call_cd", 0.0)) - delta)
        enemy["slam_cd"] = maxf(0.0, float(enemy.get("slam_cd", 0.0)) - delta)
        if can_see or heard:
            var fresh := float(enemy.get("alert", 0.0)) < 0.2
            enemy["alert"] = 1.0
            enemy["last_known"] = player.position
            if fresh and kind == "wolf" and float(enemy["call_cd"]) <= 0.0:
                enemy["call_cd"] = 9.0
                var called := 0
                for other_v in enemies:
                    var other: Dictionary = other_v
                    if other != enemy and bool(other["active"]) and str(other["kind"]) == "wolf":
                        var opos: Vector3 = other["pos"]
                        if opos.distance_to(pos) < 22.0:
                            other["alert"] = 1.0
                            other["last_known"] = player.position
                            called += 1
                if called > 0 and dist < 20.0:
                    notify("The pack howls back!")
                    _play_tone(660.0, 0.3)
        else:
            enemy["alert"] = maxf(0.0, float(enemy.get("alert", 0.0)) - delta * 0.08)
        var alert := float(enemy.get("alert", 0.0))
        var hp_ratio := float(enemy["hp"]) / maxf(1.0, float(enemy["max_hp"]))
        enemy["retreat_t"] = maxf(0.0, float(enemy.get("retreat_t", 0.0)) - delta)
        var target := home
        var chasing := false
        if float(enemy["retreat_t"]) > 0.0 and not is_boss:
            target = pos - to_player.normalized() * 4.0 if dist > 0.01 else home
        elif alert > 0.25:
            target = player.position if can_see else (enemy.get("last_known", home) as Vector3)
            chasing = true
        elif pos.distance_to(home) > 0.35:
            target = home
        var barr_hit := false
        if chasing and dist > 2.2 and not is_boss:
            for barr_v in barricades:
                var barr: Dictionary = barr_v
                if float(barr.get("hp", 0.0)) <= 0.0:
                    continue
                var bpos: Vector3 = barr["pos"]
                var to_barr := bpos - pos
                to_barr.y = 0.0
                if to_barr.length() < 2.3 and dist > 0.01 and to_barr.normalized().dot(to_player.normalized()) > 0.45:
                    barr_hit = true
                    target = bpos
                    if float(enemy["attack_timer"]) <= 0.0:
                        enemy["attack_timer"] = 0.9
                        barr["hp"] = float(barr["hp"]) - 14.0
                        _play_tone(170.0, 0.07)
                        if float(barr["hp"]) <= 0.0:
                            var bnode: Node3D = barr["node"]
                            if is_instance_valid(bnode):
                                bnode.queue_free()
                            _remove_obstacle_at(bpos)
                            notify("A barricade was smashed!")
                        else:
                            notify("Enemy hacks at your barricade!")
                    break
        var to_target: Vector3 = target - pos
        to_target.y = 0.0
        if to_target.length() > 0.25 and not barr_hit:
            var speed := 2.1 if is_boss else (3.1 if kind == "wolf" else 2.3)
            if chasing and is_night and kind == "wolf":
                speed *= 1.15
            if not chasing and pos.distance_to(home) > 18.0:
                speed *= 1.3
            pos += to_target.normalized() * speed * delta
            node.rotation.y = lerp_angle(node.rotation.y, atan2(to_target.x, to_target.z), minf(1.0, delta * 6.0))
        enemy["pos"] = pos
        node.position = Vector3(pos.x, ground_y(pos.x, pos.z), pos.z)
        if hp_ratio < 0.62:
            var bpos2: Vector3 = enemy.get("blood_pos", pos)
            if pos.distance_to(bpos2) > 1.3:
                enemy["blood_pos"] = pos
                _spawn_blood_drop(pos)
        enemy["attack_timer"] = maxf(0.0, float(enemy["attack_timer"]) - delta)
        enemy["attack_anim_t"] = maxf(0.0, float(enemy.get("attack_anim_t", 0.0)) - delta)
        var eap: AnimationPlayer = enemy.get("anim_player")
        if eap != null:
            eap.playback_active = dist < 42.0
            if float(enemy.get("attack_anim_t", 0.0)) > 0.0:
                if is_boss and float(enemy.get("slam_cd", 0.0)) > 3.4:
                    _enemy_set_anim(enemy, ["Jump"])
                else:
                    _enemy_set_anim(enemy, ["Attack"])
            elif chasing:
                _enemy_set_anim(enemy, ["Gallop", "Run", "Walk"])
            elif alert > 0.25:
                _enemy_set_anim(enemy, ["Walk"])
            else:
                _enemy_set_anim(enemy, ["Idle"])
        if is_boss and dist < 4.3 and float(enemy["slam_cd"]) <= 0.0 and game_state == "playing":
            enemy["slam_cd"] = 4.0
            enemy["attack_anim_t"] = 0.6
            shake_time = elapsed
            _play_tone(70.0, 0.4)
            if dodge_timer > 0.0 or (not grounded and jump_y > 0.45):
                notify("You leapt clear of the slam!")
            else:
                health = maxf(0.0, health - 18.0)
                notify("Ground slam! Roll or jump away.")
                if health <= 0.0:
                    _player_died()
        if dist < 1.65 and float(enemy["attack_timer"]) <= 0.0 and game_state == "playing" and not barr_hit:
            enemy["attack_timer"] = 1.0
            enemy["attack_anim_t"] = 0.45
            if dodge_timer > 0.0:
                notify("Dodged!")
                _play_tone(520.0, 0.08)
            elif block_key_prev and elapsed - block_press_time < 0.25:
                enemy["stun"] = 2.0
                notify("Perfect parry!")
                _play_tone(880.0, 0.12)
            else:
                var dmg := 11.0 if kind == "wolf" else (20.0 if is_boss else 15.0)
                if Input.is_key_pressed(KEY_Q):
                    dmg *= 0.3
                if bool(equipment.get("coat", false)):
                    dmg *= 0.85
                health = maxf(0.0, health - dmg)
                shake_time = elapsed
                if kind == "wolf" and randf() < 0.3:
                    bleed_timer = 10.0
                    notify("Bleeding! Use a bandage.")
                else:
                    notify("Hit by " + kind + ".")
                _play_tone(150.0, 0.10)
            if health <= 0.0:
                _player_died()

func _update_ghost_preview() -> void:
    if ghost_preview == null:
        ghost_preview = MeshInstance3D.new()
        var bm := BoxMesh.new()
        bm.size = Vector3(1.2, 1.6, 1.2)
        var gm := StandardMaterial3D.new()
        gm.albedo_color = Color(0.35, 0.95, 0.45, 0.35)
        gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        bm.material = gm
        ghost_preview.mesh = bm
        ghost_preview.visible = false
        world.add_child(ghost_preview)
    if panel == null or not panel.visible or panel_mode != "build" or game_state != "playing":
        ghost_preview.visible = false
        return
    var gp := _world_position_ahead(2.3)
    gp.x = round(gp.x * 2.0) / 2.0
    gp.z = round(gp.z * 2.0) / 2.0
    ghost_preview.visible = true
    ghost_preview.position = Vector3(gp.x, ground_y(gp.x, gp.z) + 0.8, gp.z)
    ghost_preview.rotation.y = round(atan2(player_facing.x, player_facing.z) / (PI / 12.0)) * (PI / 12.0)

func _start_ride(from_pos: Vector3, to_pos: Vector3, dur: float, arc: float, label: String) -> void:
    ride = {"from": from_pos, "to": to_pos, "t": 0.0, "dur": maxf(0.2, dur), "arc": arc}
    notify(label)
    _play_tone(700.0, 0.12)

func _update_ride(delta: float) -> void:
    if climbing:
        jump_y = 0.0
        grounded = true
        if keyboard_move.y < -0.1:
            climb_h = minf(3.2, climb_h + delta * 1.6)
        elif keyboard_move.y > 0.1:
            climb_h = maxf(0.0, climb_h - delta * 1.6)
        player.position.y = ground_y(player.position.x, player.position.z) + climb_h
        return
    if ride.is_empty():
        return
    ride["t"] = float(ride["t"]) + delta / float(ride["dur"])
    var t := clampf(float(ride["t"]), 0.0, 1.0)
    var from_pos: Vector3 = ride["from"]
    var to_pos: Vector3 = ride["to"]
    var nx := lerpf(from_pos.x, to_pos.x, t)
    var nz := lerpf(from_pos.z, to_pos.z, t)
    var ny := lerpf(from_pos.y, to_pos.y, t) + sin(t * PI) * float(ride["arc"])
    player.position = Vector3(nx, ny, nz)
    jump_y = 0.0
    grounded = true
    if t >= 1.0:
        ride = {}
        climb_h = 0.0
        notify("Arrived.")

func _spawn_ice_crack(pos: Vector3) -> void:
    if unit_box_mesh == null:
        unit_box_mesh = BoxMesh.new()
        unit_box_mesh.size = Vector3.ONE
        crack_shared_mat = material_for(Color(0.10, 0.22, 0.38), 0.4)
        unit_box_mesh.material = crack_shared_mat
    var crack := MeshInstance3D.new()
    crack.mesh = unit_box_mesh
    crack.scale = Vector3(0.05, 0.02, rng.randf_range(0.7, 1.6))
    crack.position = Vector3(pos.x, ground_y(pos.x, pos.z) + 0.05, pos.z)
    crack.rotation.y = rng.randf_range(0.0, TAU)
    world.add_child(crack)
    dyn_footprints.append({"node": crack, "born": elapsed})

func _build_world_events() -> void:
    var meteor := _zone_pos("meteor")
    var cave := _zone_pos("bone_cave")
    var glade := _zone_pos("glade")
    var tower := _zone_pos("tower")
    # Rope bridge across the frozen lake (lake center ~(18,18)).
    bridge_pivot = Node3D.new()
    bridge_pivot.position = Vector3(18.0, ground_y(18.0, 18.0) + 0.55, 18.0)
    world.add_child(bridge_pivot)
    for i in range(9):
        var bx := -6.4 + float(i) * 1.6
        add_box(bridge_pivot, Vector3(1.45, 0.12, 1.5), Vector3(bx, sin(float(i) / 8.0 * PI) * 0.18, 0.0), COL_WOOD)
    for rz in [-0.65, 0.65]:
        add_cylinder(bridge_pivot, 0.03, 0.03, 13.5, Vector3(0.0, 1.05, rz), Color(0.55, 0.45, 0.32), Vector3(0.0, 0.0, PI * 0.5))
    for px3 in [-7.2, 7.2]:
        for pz3 in [-0.85, 0.85]:
            add_cylinder(bridge_pivot, 0.07, 0.09, 1.9, Vector3(px3, 0.95, pz3), COL_WOOD)
    # Cave gate with three locks.
    var to_center := (Vector3.ZERO - cave)
    to_center.y = 0.0
    var cdir := to_center.normalized() if to_center.length() > 0.01 else Vector3(1.0, 0.0, 0.0)
    cave_gate_pos = Vector3(cave.x + cdir.x * 9.0, ground_y(cave.x + cdir.x * 9.0, cave.z + cdir.z * 9.0), cave.z + cdir.z * 9.0)
    cave_dir = cdir
    var gate := Node3D.new()
    gate.position = cave_gate_pos
    gate.rotation.y = atan2(cdir.x, cdir.z)
    world.add_child(gate)
    add_box(gate, Vector3(0.5, 3.0, 0.5), Vector3(-1.1, 1.5, 0.0), COL_STONE)
    add_box(gate, Vector3(0.5, 3.0, 0.5), Vector3(1.1, 1.5, 0.0), COL_STONE)
    add_box(gate, Vector3(2.7, 0.5, 0.5), Vector3(0.0, 3.1, 0.0), COL_STONE)
    cave_panel = Node3D.new()
    cave_panel.position = Vector3(-0.85, 0.0, 0.0)
    gate.add_child(cave_panel)
    add_box(cave_panel, Vector3(1.7, 2.6, 0.25), Vector3(0.85, 1.3, 0.0), Color(0.30, 0.24, 0.20))
    for lx in [0.4, 0.85, 1.3]:
        add_box(cave_panel, Vector3(0.18, 0.24, 0.10), Vector3(lx, 1.5, 0.16), Color(0.80, 0.62, 0.25))
    # Piton climb route at the meteor cliff.
    var piton_base := Vector3(meteor.x + 7.0, 0.0, meteor.z - 7.0)
    piton_base.y = ground_y(piton_base.x, piton_base.z)
    for i in range(3):
        var pp := piton_base + Vector3(float(i) * 2.6, float(i) * 1.1, float(i) * -2.6)
        pp.y = ground_y(pp.x, pp.z) + float(i) * 1.1
        var puck := add_sphere(world, 0.14, pp + Vector3(0.0, 0.5, 0.0), COL_SCRAP)
        puck.material_override = material_for(Color(0.75, 0.75, 0.80), 0.3, 0.8, 0.5)
        var ledge := pp + Vector3(1.3, 0.0, -1.3)
        ledge.y = ground_y(ledge.x, ledge.z) + float(i + 1) * 1.1
        pitons.append({"pos": pp, "ledge": ledge})
    # Manual mine lift at the meteorites.
    lift_pos = Vector3(meteor.x - 6.0, ground_y(meteor.x - 6.0, meteor.z + 6.0), meteor.z + 6.0)
    var lift := Node3D.new()
    lift.position = lift_pos
    world.add_child(lift)
    for lx2 in [-0.9, 0.9]:
        add_cylinder(lift, 0.07, 0.09, 6.0, Vector3(lx2, 3.0, 0.0), COL_WOOD)
    add_box(lift, Vector3(2.2, 0.14, 1.8), Vector3(0.0, 3.0, 0.0), COL_WOOD)
    var lift_plat := add_box(lift, Vector3(1.8, 0.15, 1.5), Vector3(0.0, 0.45, 0.0), COL_SCRAP)
    lift_plat.name = "LiftPlatform"
    add_cylinder(lift, 0.03, 0.03, 2.6, Vector3(0.0, 4.6, 0.0), Color(0.55, 0.45, 0.32))
    # Fallen tree blocking the Glade-to-Tower path.
    var ft_pos := Vector3((glade.x + tower.x) * 0.5 + 4.0, 0.0, (glade.z + tower.z) * 0.5 - 3.0)
    ft_pos.y = ground_y(ft_pos.x, ft_pos.z)
    var ft := Node3D.new()
    ft.position = ft_pos
    ft.rotation.y = 0.7
    world.add_child(ft)
    add_cylinder(ft, 0.32, 0.42, 6.5, Vector3(0.0, 0.42, 0.0), COL_WOOD, Vector3(0.0, 0.0, PI * 0.5))
    var ft_cone1 := add_cone(ft, 0.9, 2.2, Vector3(-3.4, 0.9, 0.0), Color(0.22, 0.38, 0.24))
    ft_cone1.rotation.z = 1.1
    var ft_cone2 := add_cone(ft, 0.7, 1.8, Vector3(2.8, 0.8, 0.3), Color(0.22, 0.38, 0.24))
    ft_cone2.rotation.z = -1.2
    fallen_tree = {"pos": ft_pos, "node": ft, "hp": 3, "active": true}
    _add_obstacle(ft_pos, 1.3)
    # Animal nests worth scavenging.
    var nest_spots := [Vector3(glade.x - 7.0, 0.0, glade.z + 11.0), Vector3(meteor.x + 12.0, 0.0, meteor.z - 4.0), Vector3(tower.x - 10.0, 0.0, tower.z + 9.0)]
    for ns_v in nest_spots:
        var ns: Vector3 = ns_v
        ns.y = ground_y(ns.x, ns.z)
        var nest := Node3D.new()
        nest.position = ns
        world.add_child(nest)
        add_cylinder(nest, 0.55, 0.38, 0.30, Vector3(0.0, 0.18, 0.0), Color(0.42, 0.33, 0.22))
        for ex in [-0.18, 0.05, 0.24]:
            add_sphere(nest, 0.11, Vector3(ex, 0.38, ex * 0.6), Color(0.92, 0.90, 0.84))
        nests.append({"pos": ns, "node": nest, "born": -1000.0})

func _interact_world_events() -> bool:
    # Feed the dog companion to build trust (taming).
    if dog != null and is_instance_valid(dog) and player.position.distance_to(dog.position) < 2.4 and _item_count("raw_meat") > 0 and elapsed >= dog_feed_cd:
        dog_feed_cd = elapsed + 8.0
        inventory["raw_meat"] = _item_count("raw_meat") - 1
        dog_trust = mini(100, dog_trust + 20)
        dog_cooldown = 0.0
        notify("You fed your dog. Trust: %d" % dog_trust)
        _play_tone(880.0, 0.10)
        _update_hud(true)
        return true
    # Tame a wild fox by feeding it gently.
    for w_v in wildlife:
        var w: Dictionary = w_v
        if str(w["kind"]) in ["fox", "shiba"] and not bool(w.get("tamed", false)):
            var wpos2: Vector3 = w["pos"]
            if player.position.distance_to(wpos2) < 2.4:
                var food := ""
                if _item_count("raw_meat") > 0:
                    food = "raw_meat"
                elif _item_count("fish") > 0:
                    food = "fish"
                if food == "":
                    notify("A wild fox watches you. Offer raw meat or fish.")
                    return true
                inventory[food] = _item_count(food) - 1
                w["trust"] = mini(100, int(w.get("trust", 0)) + 34)
                _play_tone(720.0, 0.10)
                if int(w["trust"]) >= 100:
                    w["tamed"] = true
                    var wnode2: Node3D = w["node"]
                    if is_instance_valid(wnode2):
                        var name_lbl := _label3d(wnode2, "Pip" if str(w["kind"]) == "fox" else "Mochi", Vector3(0.0, 1.5, 0.0), Color(1.0, 0.85, 0.55))
                        name_lbl.font_size = 40
                    _unlock_achievement("wild_friend", "Wild Friend")
                    _codex_add("fox_friend", "Fox companion tamed")
                    notify("The fox trusts you now! It will follow you.")
                else:
                    notify("The fox edges closer... trust %d/100." % int(w["trust"]))
                _update_hud(true)
                return true
    # Barricade repair (staged).
    for barr_v in barricades:
        var barr: Dictionary = barr_v
        if float(barr.get("hp", 0.0)) > 0.0 and float(barr["hp"]) < 80.0 and player.position.distance_to(barr["pos"]) < 2.6:
            if _item_count("wood") >= 2:
                inventory["wood"] = _item_count("wood") - 2
                barr["hp"] = minf(80.0, float(barr["hp"]) + 40.0)
                notify("Barricade repaired (%d/80).%s" % [int(float(barr["hp"])), " Fully restored!" if float(barr["hp"]) >= 80.0 else ""])
                _play_tone(300.0, 0.09)
                _update_hud(true)
            else:
                notify("Repair needs 2 wood.")
            return true
    # Fallen tree chopping.
    if not fallen_tree.is_empty() and bool(fallen_tree.get("active", false)):
        var ft_pos2: Vector3 = fallen_tree["pos"]
        if player.position.distance_to(ft_pos2) < 3.0:
            harvest_anim_time = elapsed
            if not bool(equipment.get("axe", false)):
                notify("Chopping needs a stone axe.")
                return true
            fallen_tree["hp"] = int(fallen_tree["hp"]) - 1
            _play_tone(190.0, 0.09)
            _damage_tool("axe", 1.0)
            if int(fallen_tree["hp"]) <= 0:
                fallen_tree["active"] = false
                var ft_node: Node3D = fallen_tree["node"]
                if is_instance_valid(ft_node):
                    ft_node.queue_free()
                _remove_obstacle_at(ft_pos2)
                _add_item("wood", 3)
                notify("Path cleared! +3 wood.")
            else:
                notify("Chopping... (%d hits left)" % int(fallen_tree["hp"]))
            _update_hud(true)
            return true
    # Cave gate: three locks, then portal in/out.
    if cave_gate_pos != Vector3.ZERO and (player.position.distance_to(cave_gate_pos) < 2.8 or (cave_inside and player.position.distance_to(_zone_pos("bone_cave")) < 4.5)):
        if cave_locks < 3:
            cave_locks += 1
            if cave_panel != null:
                cave_panel.rotation.y = -float(cave_locks) * 0.45
            notify("Cave lock released (%d/3)." % cave_locks)
            _play_tone(520.0 + float(cave_locks) * 120.0, 0.14)
            return true
        var cave_c := _zone_pos("bone_cave")
        var dest := Vector3(cave_c.x, ground_y(cave_c.x, cave_c.z), cave_c.z) if not cave_inside else cave_gate_pos + cave_dir * 3.0
        if cave_inside:
            dest.y = ground_y(dest.x, dest.z)
        player.position = dest
        player_vel = Vector3.ZERO
        jump_y = 0.0
        grounded = true
        cave_inside = not cave_inside
        notify("You step %s the cave gate." % ("into" if cave_inside else "out of"))
        _play_tone(430.0, 0.16)
        return true
    # Ziplines.
    for zp_v in ziplines:
        var zp: Dictionary = zp_v
        var za: Vector3 = zp["a"]
        var zb: Vector3 = zp["b"]
        if player.position.distance_to(za) < 2.6:
            _start_ride(player.position, zb + Vector3(0.0, 0.1, 0.0), za.distance_to(zb) / 9.0, -0.3, "Zipline!")
            return true
        if player.position.distance_to(zb) < 2.6:
            _start_ride(player.position, za + Vector3(0.0, 0.1, 0.0), za.distance_to(zb) / 9.0, -0.3, "Zipline back!")
            return true
    # Ladders.
    for built_v in built_objects:
        var built_e: Dictionary = built_v
        if str(built_e.get("id", "")) == "ladder" and player.position.distance_to(built_e["pos"]) < 2.6:
            climbing = not climbing
            if climbing:
                climb_h = 0.0
                notify("Climbing - W up, S down. Interact to step off.")
            else:
                notify("Stepped off the ladder.")
            _play_tone(500.0, 0.09)
            return true
    # Mine lift.
    if lift_pos != Vector3.ZERO and player.position.distance_to(lift_pos) < 2.8:
        var top_y := lift_pos.y + 5.0
        var dest_y := lift_pos.y if lift_top else top_y
        lift_top = not lift_top
        _start_ride(player.position, Vector3(lift_pos.x, dest_y + 0.6, lift_pos.z), 2.4, 0.0, "Mine lift moving...")
        return true
    # Piton route.
    for pit_v in pitons:
        var pit: Dictionary = pit_v
        var pnow: Vector3 = pit["pos"]
        if player.position.distance_to(pnow) < 2.6:
            var ledge: Vector3 = pit["ledge"]
            _start_ride(player.position, ledge, 1.3, 0.8, "Climbing the piton route...")
            return true
    # Nests.
    for nest_v in nests:
        var nest2: Dictionary = nest_v
        var npos: Vector3 = nest2["pos"]
        if player.position.distance_to(npos) < 2.4:
            if elapsed - float(nest2["born"]) < 120.0:
                notify("The nest is empty for now.")
            else:
                nest2["born"] = elapsed
                _add_item("herb", 1)
                _add_item("fat", 1)
                notify("Scavenged the nest: herb and fat.")
                _play_tone(640.0, 0.10)
                _update_hud(true)
            return true
    return false

func _update_world_events(delta: float) -> void:
    wind_angle += delta * (0.16 if weather == "storm" else 0.05)
    if bridge_pivot != null and is_instance_valid(bridge_pivot):
        var on_bridge := absf(player.position.x - 18.0) < 7.0 and absf(player.position.z - 18.0) < 1.1
        bridge_pivot.rotation.z = sin(elapsed * 1.4) * (0.03 if on_bridge else 0.012) + (0.02 * sin(elapsed * 7.0) if on_bridge and player_vel.length() > 0.5 else 0.0)
    # Breath puffs in freezing air.
    if game_state == "playing" and _ambient_temperature() < 0.0 and elapsed - last_breath < 0.0:
        pass
    if game_state == "playing" and _ambient_temperature() < 0.0 and elapsed - last_breath > 2.4:
        last_breath = elapsed
        if puff_shared_mat == null:
            puff_shared_mat = StandardMaterial3D.new()
            puff_shared_mat.albedo_color = Color(0.95, 0.97, 1.0, 0.45)
            puff_shared_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
            puff_shared_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        if unit_sphere_mesh == null:
            unit_sphere_mesh = SphereMesh.new()
            unit_sphere_mesh.radius = 1.0
            unit_sphere_mesh.height = 2.0
            unit_sphere_mesh.radial_segments = 10
            unit_sphere_mesh.rings = 6
        var puff := MeshInstance3D.new()
        puff.mesh = unit_sphere_mesh
        puff.material_override = puff_shared_mat
        puff.scale = Vector3.ONE * 0.13
        puff.position = player.position + player_facing * 0.55 + Vector3(0.0, 1.55, 0.0)
        world.add_child(puff)
        breath_puffs.append({"node": puff, "born": elapsed})
    for bp_v in breath_puffs.duplicate():
        var bp: Dictionary = bp_v
        var bp_node: Node3D = bp["node"]
        if not is_instance_valid(bp_node):
            breath_puffs.erase(bp_v)
            continue
        var bage := elapsed - float(bp["born"])
        bp_node.position += (player_facing * 0.5 + Vector3(0.0, 0.35, 0.0)) * delta
        var bs := 1.0 + bage * 1.6
        bp_node.scale = Vector3.ONE * 0.13 * bs
        if bage > 0.9:
            bp_node.queue_free()
            breath_puffs.erase(bp_v)
    # Rockslides near the meteor and cave cliffs.
    rockslide_next -= delta
    if rockslide_next <= 0.0 and game_state == "playing":
        rockslide_next = rng.randf_range(70.0, 120.0)
        var anchors := [_zone_pos("meteor") + Vector3(9.0, 0.0, -9.0), _zone_pos("bone_cave") + Vector3(-10.0, 0.0, 6.0)]
        var anchor: Vector3 = anchors[rng.randi_range(0, anchors.size() - 1)]
        if player.position.distance_to(anchor) < 30.0:
            for i in range(3):
                var rock := MeshInstance3D.new()
                var rsm := SphereMesh.new()
                rsm.radius = rng.randf_range(0.22, 0.4)
                rsm.height = rsm.radius * 2.0
                rsm.radial_segments = 8
                rsm.rings = 5
                rsm.material = material_for(COL_STONE, 0.9)
                rock.mesh = rsm
                var rx := anchor.x + rng.randf_range(-3.0, 3.0)
                var rz2 := anchor.z + rng.randf_range(-3.0, 3.0)
                rock.position = Vector3(rx, ground_y(rx, rz2) + rng.randf_range(4.0, 7.0), rz2)
                world.add_child(rock)
                falling_rocks.append({"node": rock, "vy": 0.0})
            notify("Rockslide! Mind the falling stones!")
            _play_tone(140.0, 0.2)
    for fr_v in falling_rocks.duplicate():
        var fr: Dictionary = fr_v
        var fr_node: Node3D = fr["node"]
        if not is_instance_valid(fr_node):
            falling_rocks.erase(fr_v)
            continue
        fr["vy"] = float(fr["vy"]) - 14.0 * delta
        fr_node.position.y += float(fr["vy"]) * delta
        fr_node.rotation.x += delta * 3.0
        if fr_node.position.y <= ground_y(fr_node.position.x, fr_node.position.z) + 0.25:
            if player.position.distance_to(fr_node.position) < 1.3 and game_state == "playing":
                health = maxf(0.0, health - 6.0)
                notify("Struck by falling rock!")
                if health <= 0.0:
                    _player_died()
            _play_tone(120.0, 0.08)
            fr_node.queue_free()
            falling_rocks.erase(fr_v)
    # Storm weather wears wooden structures.
    if weather == "storm" and game_state == "playing":
        wear_accum += delta
        if wear_accum >= 1.0:
            wear_accum = 0.0
            for built_v2 in built_objects:
                var built_w: Dictionary = built_v2
                if str(built_w.get("id", "")) in ["door", "barricade", "farm_plot", "foundation", "roof", "signpost", "chest", "ladder", "zipline"] and not bool(built_w.get("broken", false)):
                    built_w["hp"] = float(built_w.get("hp", 100.0)) - 0.6
                    if float(built_w["hp"]) <= 0.0:
                        built_w["broken"] = true
                        var wnode: Node3D = built_w["node"]
                        if is_instance_valid(wnode):
                            wnode.visible = false
                        _remove_obstacle_at(built_w["pos"])
                        notify("The storm destroyed a %s." % str(built_w["id"]))

func _apply_safe_area() -> void:
    var safe := DisplayServer.get_display_safe_area()
    var top_pad := float(safe.position.y)
    hud_safe_top = top_pad
    if top_pad <= 0.0:
        if not hud_diamonds.is_empty():
            _layout_hud()
        return
    if stats_label != null:
        stats_label.position.y += top_pad
    if minimap_panel != null:
        minimap_panel.position.y += top_pad
    if objective_label != null:
        objective_label.position.y += top_pad
    if not hud_diamonds.is_empty():
        _layout_hud()

func _update_hint() -> void:
    if hint_label == null:
        return
    hint_label.visible = set_tips_enabled
    if not set_tips_enabled:
        return
    var txt := ""
    if health < 35.0 and _item_count("bandage") <= 0:
        txt = _tr("hint_bandage")
    elif not bool(equipment.get("axe", false)) and _item_count("wood") < 2:
        txt = _tr("hint_gather")
    elif not bool(equipment.get("axe", false)):
        txt = _tr("hint_axe")
    elif quest_index == 1 and not recording_found:
        txt = _tr("hint_cave")
    elif recording_found and not radio_repaired:
        txt = _tr("hint_radio_return")
    elif quest_index == 2 and not radio_repaired:
        txt = _tr("hint_radio_repair")
    elif quest_index == 3 and _built_count("shelter") < 1:
        txt = _tr("hint_shelter_build")
    elif quest_index == 3 and storms_survived < 1:
        txt = _tr("hint_storm_wait")
    elif quest_index >= 4 and not tower_repaired:
        txt = _tr("hint_tower")
    elif _item_count("herb") > 0 and sick_timer > 0.0:
        txt = _tr("hint_herb")
    elif day == 1 and _built_count("shelter") <= 0:
        txt = _tr("hint_shelter1")
    else:
        txt = _tr("hint_controls")
    if hint_label.text != txt:
        hint_label.text = txt

func _use_herb() -> void:
    if game_state != "playing":
        return
    if _item_count("herb") <= 0:
        notify("No herbs. Pick them from farm plots or nests.")
        return
    inventory["herb"] = _item_count("herb") - 1
    if sick_timer > 0.0:
        sick_timer = 0.0
        health = minf(100.0, health + 6.0)
        notify("Herbal cure worked. Sickness gone.")
    else:
        health = minf(100.0, health + 8.0)
        notify("Herb eaten. Slightly refreshed.")
    _play_tone(720.0, 0.12)
    _update_hud(true)

func _apply_char_tint(advance: bool) -> void:
    var tints := [Color(0.80, 0.30, 0.22), Color(0.20, 0.65, 0.70), Color(0.85, 0.68, 0.25), Color(0.55, 0.45, 0.85)]
    if advance:
        char_tint_idx = (char_tint_idx + 1) % tints.size()
    if scarf_mesh == null and player != null:
        scarf_mesh = add_box(player, Vector3(0.36, 0.13, 0.12), Vector3(0.0, 1.48, 0.16), tints[char_tint_idx])
    if scarf_mesh != null:
        scarf_mesh.material_override = material_for(tints[char_tint_idx], 0.8)
    if advance:
        notify("Outfit tint updated.")
        if panel != null and panel.visible:
            refresh_panel()

func _place_ping() -> void:
    if game_state != "playing" or player == null:
        return
    var target := player.position + player_facing * 14.0
    target.y = ground_y(target.x, target.z)
    var node := Node3D.new()
    node.position = target
    world.add_child(node)
    add_cylinder(node, 0.04, 0.04, 2.2, Vector3(0.0, 1.1, 0.0), Color(1.0, 0.75, 0.20))
    var orb := add_sphere(node, 0.20, Vector3(0.0, 2.35, 0.0), Color(1.0, 0.75, 0.20), Vector3(1.0, 1.25, 1.0))
    orb.material_override = material_for(Color(1.0, 0.75, 0.20), 0.3, 0.0, 1.6)
    var lbl := _label3d(node, "PING", Vector3(0.0, 2.85, 0.0), Color(1.0, 0.85, 0.40))
    lbl.font_size = 40
    ping_markers.append({"node": node, "born": elapsed})
    notify("Ping placed.")
    _play_tone(990.0, 0.10)

func _place_waypoint() -> void:
    if game_state != "playing" or player == null:
        return
    if waypoint_on and waypoint_pos.distance_to(player.position + player_facing * 14.0) < 3.0:
        waypoint_on = false
        if waypoint_beacon != null:
            waypoint_beacon.visible = false
        notify("Waypoint cleared.")
        return
    waypoint_pos = player.position + player_facing * 14.0
    waypoint_pos.y = ground_y(waypoint_pos.x, waypoint_pos.z)
    waypoint_on = true
    if waypoint_beacon == null:
        waypoint_beacon = Node3D.new()
        world.add_child(waypoint_beacon)
        var pillar := add_cylinder(waypoint_beacon, 0.09, 0.09, 7.0, Vector3(0.0, 3.5, 0.0), Color(0.35, 0.95, 0.55))
        var pmat := StandardMaterial3D.new()
        pmat.albedo_color = Color(0.35, 0.95, 0.55, 0.45)
        pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        pillar.material_override = pmat
        var borb := add_sphere(waypoint_beacon, 0.28, Vector3(0.0, 7.2, 0.0), Color(0.35, 0.95, 0.55))
        borb.material_override = material_for(Color(0.35, 0.95, 0.55), 0.3, 0.0, 1.6)
    waypoint_beacon.position = waypoint_pos
    waypoint_beacon.visible = true
    notify("Waypoint beacon set. Follow the arrow.")
    _play_tone(880.0, 0.12)

func _do_emote(idx: int) -> void:
    if game_state != "playing" or player == null:
        return
    var phrases := ["Hello!", "Help!", "Nice!", "Go!", "Wait!", "Thanks!"]
    emote_idx = posmod(idx, phrases.size())
    emote_until = elapsed + 0.9
    if chat_bubble == null:
        chat_bubble = _label3d(world, "", Vector3.ZERO, COL_TEXT)
        chat_bubble.font_size = 44
        chat_bubble.pixel_size = 0.009
    chat_bubble.text = phrases[emote_idx]
    chat_until = elapsed + 2.6
    _play_tone(760.0 + float(emote_idx) * 40.0, 0.10)
    _rpc_emote(emote_idx)

func _near_fishing_spot() -> bool:
    if player == null:
        return false
    if Vector2(player.position.x - 18.0, player.position.z - 18.0).length() < 9.5:
        return true
    for station_v in stations:
        var station: Dictionary = station_v
        if str(station["kind"]) == "fish_trap" and (station["pos"] as Vector3).distance_to(player.position) < 3.5:
            return true
    for prod_v in producers:
        var prod: Dictionary = prod_v
        if str(prod["kind"]) == "fish_trap" and (prod["pos"] as Vector3).distance_to(player.position) < 3.5:
            return true
    return false

func _start_fishing() -> void:
    if game_state != "playing" or player == null:
        return
    if not _near_fishing_spot():
        notify("Find open water - the frozen lake or a fish trap.")
        return
    fish_target = player.position + player_facing * 3.2
    fish_target.y = ground_y(fish_target.x, fish_target.z)
    if fish_bobber == null:
        fish_bobber = Node3D.new()
        world.add_child(fish_bobber)
        add_sphere(fish_bobber, 0.09, Vector3(0.0, 0.05, 0.0), Color(0.92, 0.94, 0.96))
        add_sphere(fish_bobber, 0.07, Vector3(0.0, 0.14, 0.0), COL_DANGER)
    if fish_ring == null:
        fish_ring = MeshInstance3D.new()
        var tm := TorusMesh.new()
        tm.inner_radius = 0.30
        tm.outer_radius = 0.38
        tm.rings = 24
        tm.ring_segments = 6
        tm.material = material_for(Color(0.65, 0.85, 1.0), 0.3, 0.0, 0.8)
        fish_ring.mesh = tm
        world.add_child(fish_ring)
    fish_bobber.position = fish_target + Vector3(0.0, 0.10, 0.0)
    fish_bobber.visible = true
    fish_ring.position = fish_target + Vector3(0.0, 0.05, 0.0)
    fish_ring.visible = true
    fish_state = "cast"
    fish_bite_at = elapsed + rng.randf_range(2.0, 4.0)
    notify("Fishing... watch the bobber!")
    _play_tone(500.0, 0.08)

func _update_fishing(delta: float) -> void:
    if fish_state == "":
        return
    if player != null and player.position.distance_to(fish_target) > 14.0:
        fish_state = ""
        if fish_bobber != null:
            fish_bobber.visible = false
        if fish_ring != null:
            fish_ring.visible = false
        notify("Fishing abandoned (too far).")
        return
    if fish_bobber != null and is_instance_valid(fish_bobber):
        fish_bobber.position.y = ground_y(fish_bobber.position.x, fish_bobber.position.z) + 0.10 + sin(elapsed * 5.0) * 0.03
    if fish_state == "cast":
        if fish_ring != null and is_instance_valid(fish_ring):
            var rs := 1.0 + fmod(elapsed * 0.8, 1.6)
            fish_ring.scale = Vector3(rs, 1.0, rs)
        if elapsed >= fish_bite_at:
            fish_state = "strike"
            fish_window_end = elapsed + 1.1
            notify("Strike! Press Interact now!")
            _play_tone(980.0, 0.12)
    elif fish_state == "strike":
        if fish_ring != null and is_instance_valid(fish_ring):
            var left := clampf((fish_window_end - elapsed) / 1.1, 0.0, 1.0)
            var ss := 0.6 + left * 1.8
            fish_ring.scale = Vector3(ss, 1.0, ss)
        if fish_bobber != null and is_instance_valid(fish_bobber):
            fish_bobber.position.y += delta * 0.35
        if elapsed > fish_window_end:
            fish_state = ""
            if fish_bobber != null:
                fish_bobber.visible = false
            if fish_ring != null:
                fish_ring.visible = false
            notify("It got away...")

func _resolve_fishing() -> void:
    var remaining := clampf((fish_window_end - elapsed) / 1.1, 0.0, 1.0)
    var precision := 1.0 - remaining
    fish_state = ""
    if fish_bobber != null:
        fish_bobber.visible = false
    if fish_ring != null:
        fish_ring.visible = false
    if precision > 0.7:
        _add_item("fish", 2)
        _gain_xp(15)
        notify("Perfect catch! +2 fish.")
        _unlock_achievement("perfect_catch", "Perfect Catch")
    elif precision > 0.35:
        _add_item("fish", 1)
        _gain_xp(10)
        notify("Caught a fish!")
    else:
        _add_item("fish", 1)
        _gain_xp(6)
        notify("Barely hooked it - caught a fish.")
    _play_tone(880.0, 0.14)
    _update_hud(true)

func _seg_dist(px: float, py: float, ax: float, ay: float, bx: float, by: float) -> float:
    var vx := bx - ax
    var vy := by - ay
    var wx := px - ax
    var wy := py - ay
    var len2 := vx * vx + vy * vy
    var t := 0.0
    if len2 > 0.001:
        t = clampf((wx * vx + wy * vy) / len2, 0.0, 1.0)
    var cx := ax + vx * t
    var cy := ay + vy * t
    return Vector2(px - cx, py - cy).length()

func _in_poly(px: float, py: float, verts: Array) -> bool:
    var inside := false
    var n := verts.size()
    for i in range(n):
        var a: Vector2 = verts[i]
        var b: Vector2 = verts[(i + 1) % n]
        if (a.y > py) != (b.y > py):
            var xint := a.x + (py - a.y) / (b.y - a.y) * (b.x - a.x)
            if px < xint:
                inside = not inside
    return inside

func _hud_icon_hit(kind: String, x: float, y: float) -> bool:
    match kind:
        "heart":
            if Vector2(x - 11.0, y - 12.0).length() < 5.5:
                return true
            if Vector2(x - 21.0, y - 12.0).length() < 5.5:
                return true
            return y >= 12.0 and y <= 26.0 and absf(x - 16.0) <= (26.0 - y) * 0.62
        "bolt":
            return _in_poly(x, y, [Vector2(19, 3), Vector2(9, 18), Vector2(15, 18), Vector2(12, 29), Vector2(24, 13), Vector2(17, 13)])
        "droplet":
            if Vector2(x - 16.0, y - 20.0).length() < 7.0:
                return true
            return y >= 4.0 and y <= 20.0 and absf(x - 16.0) <= (y - 4.0) / 16.0 * 7.0
        "apple":
            if Vector2(x - 16.0, y - 19.0).length() < 8.0:
                return true
            if x >= 15.0 and x <= 17.0 and y >= 6.0 and y <= 12.0:
                return true
            return pow((x - 20.0) / 4.0, 2.0) + pow((y - 8.0) / 2.0, 2.0) <= 1.0 and x >= 16.0
        "thermo":
            if x >= 13.5 and x <= 18.5 and y >= 5.0 and y <= 21.0:
                return true
            return Vector2(x - 16.0, y - 24.0).length() < 5.0
        "cross":
            return (x >= 13.5 and x <= 18.5 and y >= 6.0 and y <= 26.0) or (y >= 13.5 and y <= 18.5 and x >= 6.0 and x <= 26.0)
        "axe":
            if _seg_dist(x, y, 10.0, 26.0, 20.0, 8.0) < 2.2:
                return true
            return _in_poly(x, y, [Vector2(8, 3), Vector2(24, 5), Vector2(22, 13), Vector2(10, 11)])
        "pick":
            var d := Vector2(x - 16.0, y - 24.0).length()
            if d > 9.5 and d < 13.5 and y < 19.0:
                return true
            return absf(x - 16.0) <= 1.6 and y >= 13.0 and y <= 28.0
        "bow":
            var d2 := Vector2(x - 23.0, y - 16.0).length()
            if d2 > 9.5 and d2 < 12.5 and x < 23.0:
                return true
            return x >= 21.5 and x <= 22.5 and y >= 6.0 and y <= 26.0
        "rifle":
            if x >= 3.0 and x <= 29.0 and y >= 13.0 and y <= 16.0:
                return true
            if x >= 6.0 and x <= 20.0 and y >= 16.0 and y <= 20.0:
                return true
            if x >= 14.0 and x <= 17.0 and y >= 20.0 and y <= 26.0:
                return true
            return _in_poly(x, y, [Vector2(3, 13), Vector2(8, 13), Vector2(8, 21), Vector2(4, 22)])
        "coat":
            return _in_poly(x, y, [Vector2(11, 5), Vector2(21, 5), Vector2(24, 12), Vector2(21, 12), Vector2(22, 28), Vector2(10, 28), Vector2(11, 12), Vector2(8, 12)])
        "flashlight":
            if _in_poly(x, y, [Vector2(9, 6), Vector2(23, 6), Vector2(21, 14), Vector2(11, 14)]):
                return true
            return x >= 14.0 and x <= 18.0 and y >= 14.0 and y <= 27.0
        "bandage":
            if not (x >= 6.0 and x <= 26.0 and y >= 11.0 and y <= 21.0):
                return false
            var in_hole := (x >= 14.0 and x <= 18.0 and y >= 14.0 and y <= 18.0)
            return not in_hole
        "meat":
            if pow((x - 15.0) / 9.0, 2.0) + pow((y - 17.0) / 6.0, 2.0) <= 1.0:
                return true
            if Vector2(x - 24.0, y - 10.0).length() < 3.5:
                return true
            return _seg_dist(x, y, 20.0, 14.0, 24.0, 10.0) < 1.8
    return false

func _hud_icon_texture(kind: String) -> ImageTexture:
    if hud_icons.has(kind):
        return hud_icons[kind] as ImageTexture
    var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
    for y in range(32):
        for x in range(32):
            if _hud_icon_hit(kind, float(x) + 0.5, float(y) + 0.5):
                img.set_pixel(x, y, Color(1.0, 1.0, 1.0, 1.0))
            else:
                img.set_pixel(x, y, Color(1.0, 1.0, 1.0, 0.0))
    var tex := ImageTexture.create_from_image(img)
    hud_icons[kind] = tex
    return tex

func _slot_style(selected: bool) -> StyleBoxFlat:
    var st := StyleBoxFlat.new()
    if selected:
        st.bg_color = Color(0.35, 0.28, 0.10, 0.62)
        st.border_color = Color(1.0, 0.85, 0.30, 1.0)
        st.set_border_width_all(2)
    else:
        st.bg_color = Color(0.04, 0.07, 0.10, 0.55)
        st.border_color = Color(0.92, 0.96, 1.0, 0.80)
        st.set_border_width_all(1)
    st.set_corner_radius_all(3)
    return st

func _hotbar_kind_count(kind: String) -> int:
    match kind:
        "axe":
            return 1 if bool(equipment.get("axe", false)) else 0
        "pickaxe":
            return 1 if bool(equipment.get("pickaxe", false)) else 0
        "bow":
            return _item_count("arrows") if bool(equipment.get("bow", false)) else 0
        "rifle":
            return _item_count("ammo") if bool(equipment.get("rifle", false)) else 0
        "coat":
            return 1 if bool(equipment.get("coat", false)) else 0
        "flashlight":
            return 1 if bool(equipment.get("flashlight", false)) else 0
        "bandage":
            return _item_count("bandage")
        "cooked_meat":
            return _item_count("cooked_meat")
    return 0

func _select_hotbar_slot(idx: int) -> void:
    hotbar_selected = clampi(idx, 0, 7)
    for j in range(hotbar_slots.size()):
        var slot: Dictionary = hotbar_slots[j]
        var btn: Button = slot["button"]
        var st := _slot_style(j == hotbar_selected)
        btn.add_theme_stylebox_override("normal", st)
        btn.add_theme_stylebox_override("hover", st)
        btn.add_theme_stylebox_override("pressed", st)
    hud_cache.erase("ammo")
    if str(hotbar_slots[hotbar_selected].get("kind", "")) == "bandage" and _item_count("bandage") > 0:
        use_bandage()

func _bearing_degrees(from_pos: Vector3, to_pos: Vector3) -> float:
    var dx := to_pos.x - from_pos.x
    var dz := to_pos.z - from_pos.z
    var desired_yaw := atan2(-dx, -dz)
    return rad_to_deg(fposmod(-desired_yaw, TAU))

func _create_hud_redesign() -> void:
    if minimap_panel != null:
        var mm_tap := Button.new()
        mm_tap.set_anchors_preset(Control.PRESET_FULL_RECT)
        var empty_style := StyleBoxEmpty.new()
        mm_tap.add_theme_stylebox_override("normal", empty_style)
        mm_tap.add_theme_stylebox_override("hover", empty_style)
        mm_tap.add_theme_stylebox_override("pressed", empty_style)
        mm_tap.focus_mode = Control.FOCUS_NONE
        mm_tap.pressed.connect(func() -> void: _open_worldmap())
        minimap_panel.add_child(mm_tap)
    objective_pin_btn = Button.new()
    objective_pin_btn.text = "◆"
    objective_pin_btn.position = Vector2(318.0, 262.0)
    objective_pin_btn.size = Vector2(26.0, 26.0)
    objective_pin_btn.focus_mode = Control.FOCUS_NONE
    objective_pin_btn.pressed.connect(func() -> void: _toggle_objective_pin())
    ui_layer.add_child(objective_pin_btn)
    compass_line = ColorRect.new()
    compass_line.color = Color(1.0, 1.0, 1.0, 0.75)
    compass_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
    ui_layer.add_child(compass_line)
    compass_center_tick = ColorRect.new()
    compass_center_tick.color = Color(1.0, 1.0, 1.0, 0.95)
    compass_center_tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
    ui_layer.add_child(compass_center_tick)
    for letter in ["N", "E", "S", "W"]:
        var lbl := Label.new()
        lbl.text = _compass_letter(str(letter))
        lbl.size = Vector2(24.0, 20.0)
        lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        lbl.add_theme_font_size_override("font_size", 16)
        lbl.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0, 0.95))
        lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
        ui_layer.add_child(lbl)
        compass_letters[letter] = lbl
    compass_obj_marker = ColorRect.new()
    compass_obj_marker.size = Vector2(13.0, 13.0)
    compass_obj_marker.pivot_offset = Vector2(6.5, 6.5)
    compass_obj_marker.rotation = PI * 0.25
    compass_obj_marker.color = Color(1.0, 0.85, 0.30, 1.0)
    compass_obj_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
    ui_layer.add_child(compass_obj_marker)
    compass_wp_marker = ColorRect.new()
    compass_wp_marker.size = Vector2(13.0, 13.0)
    compass_wp_marker.pivot_offset = Vector2(6.5, 6.5)
    compass_wp_marker.rotation = PI * 0.25
    compass_wp_marker.color = Color(0.45, 1.0, 0.55, 1.0)
    compass_wp_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
    compass_wp_marker.visible = false
    ui_layer.add_child(compass_wp_marker)
    for zone_v in zones:
        var zone: Dictionary = zone_v
        var zm := ColorRect.new()
        zm.size = Vector2(7.0, 7.0)
        zm.pivot_offset = Vector2(3.5, 3.5)
        zm.rotation = PI * 0.25
        var zc := Color(0.20, 0.55, 0.88, 0.9)
        match str(zone["id"]):
            "glade": zc = Color(0.95, 0.55, 0.22, 0.9)
            "bone_cave": zc = Color(0.55, 0.55, 0.60, 0.9)
            "nomad": zc = Color(0.35, 0.68, 0.38, 0.9)
            "meteor": zc = Color(0.25, 0.78, 0.92, 0.9)
            "tower": zc = Color(0.92, 0.30, 0.25, 0.9)
        zm.color = zc
        zm.mouse_filter = Control.MOUSE_FILTER_IGNORE
        zm.visible = false
        ui_layer.add_child(zm)
        compass_zone_markers[str(zone["id"])] = zm
    hud_clock_label = _make_label(ui_layer, "08:00", Vector2(656.0, 14.0), Vector2(72.0, 24.0), 16, Color(0.95, 0.98, 1.0, 0.95))
    hud_clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    hud_fps_label = _make_label(ui_layer, "FPS --", Vector2(656.0, 38.0), Vector2(72.0, 20.0), 13, Color(0.80, 0.90, 1.0, 0.90))
    hud_fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    hud_temp_label = _make_label(ui_layer, "", Vector2(0.0, 0.0), Vector2(64.0, 18.0), 13, Color(0.85, 0.93, 1.0, 0.95))
    hud_temp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    var diamond_kinds := [["temp", "thermo"], ["hp", "heart"], ["stam", "bolt"], ["food", "apple"], ["water", "droplet"], ["status", "cross"]]
    for entry_v in diamond_kinds:
        var entry: Array = entry_v
        var outer := ColorRect.new()
        outer.color = Color(0.95, 0.97, 1.0, 0.9)
        outer.pivot_offset = Vector2(21.0, 21.0)
        outer.rotation = PI * 0.25
        outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
        ui_layer.add_child(outer)
        var fill := ColorRect.new()
        fill.color = Color(0.4, 0.4, 0.45, 0.9)
        fill.pivot_offset = Vector2(17.5, 17.5)
        fill.rotation = PI * 0.25
        fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
        ui_layer.add_child(fill)
        var icon := TextureRect.new()
        icon.texture = _hud_icon_texture(str(entry[1]))
        icon.stretch_mode = TextureRect.STRETCH_SCALE
        icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
        ui_layer.add_child(icon)
        hud_diamonds[str(entry[0])] = {"outer": outer, "fill": fill, "icon": icon}
    var slot_kinds := ["axe", "pickaxe", "bow", "rifle", "coat", "flashlight", "bandage", "cooked_meat"]
    var slot_icons := ["axe", "pick", "bow", "rifle", "coat", "flashlight", "bandage", "meat"]
    for i in range(8):
        var btn := Button.new()
        btn.text = ""
        btn.focus_mode = Control.FOCUS_NONE
        var st0 := _slot_style(i == 0)
        btn.add_theme_stylebox_override("normal", st0)
        btn.add_theme_stylebox_override("hover", st0)
        btn.add_theme_stylebox_override("pressed", st0)
        ui_layer.add_child(btn)
        var sicon := TextureRect.new()
        sicon.texture = _hud_icon_texture(slot_icons[i])
        sicon.stretch_mode = TextureRect.STRETCH_SCALE
        sicon.mouse_filter = Control.MOUSE_FILTER_IGNORE
        btn.add_child(sicon)
        var num_lbl := Label.new()
        num_lbl.text = str(i + 1)
        num_lbl.add_theme_font_size_override("font_size", 10)
        num_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.85))
        num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
        btn.add_child(num_lbl)
        var cnt_lbl := Label.new()
        cnt_lbl.add_theme_font_size_override("font_size", 11)
        cnt_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.95))
        cnt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
        cnt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
        btn.add_child(cnt_lbl)
        var slot_idx := i
        btn.pressed.connect(func() -> void: _select_hotbar_slot(slot_idx))
        hotbar_slots.append({"kind": slot_kinds[i], "button": btn, "icon": sicon, "num": num_lbl, "count": cnt_lbl})
    hud_ammo_label = _make_label(ui_layer, "", Vector2(0.0, 0.0), Vector2(150.0, 22.0), 15, Color(0.95, 0.98, 1.0, 0.95))
    hud_ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    if compass_label != null:
        compass_label.visible = false
    if hotbar_label != null:
        hotbar_label.visible = false
    if OS.has_feature("pc"):
        for tc_v in touch_controls:
            var tc := tc_v as Control
            if tc != null and is_instance_valid(tc):
                tc.visible = false
    if not get_viewport().size_changed.is_connected(_layout_hud):
        get_viewport().size_changed.connect(_layout_hud)
    _layout_hud()
    _select_hotbar_slot(0)

func _layout_hud() -> void:
    if compass_line == null or hud_diamonds.is_empty():
        return
    var vp := get_viewport().get_visible_rect().size
    if vp.x <= 0.0:
        vp = Vector2(960.0, 540.0)
    _position_center_boxes()
    if cutscene_bar_top != null:
        cutscene_bar_top.size = Vector2(vp.x, 56.0)
    if cutscene_bar_bottom != null:
        cutscene_bar_bottom.size = Vector2(vp.x, 56.0)
        cutscene_bar_bottom.position = Vector2(0.0, vp.y - 56.0)
    if panel != null:
        panel.position = ((vp - panel.size) * 0.5).round()
    if radial_panel != null:
        radial_panel.position = ((vp - radial_panel.size) * 0.5).round()
    if worldmap_panel != null:
        worldmap_panel.position = ((vp - worldmap_panel.size) * 0.5).round()
    if overlay != null:
        overlay.position = ((vp - overlay.size) * 0.5).round()
    hud_scale = clampf(minf(vp.x / 960.0, vp.y / 540.0), 0.8, 1.25)
    var top_y := 14.0 + hud_safe_top
    var cw := clampf(vp.x * 0.36, 280.0, 460.0)
    compass_line.position = Vector2((vp.x - cw) * 0.5, top_y + 16.0)
    compass_line.size = Vector2(cw, 2.0)
    compass_center_tick.position = Vector2(vp.x * 0.5 - 1.0, top_y + 9.0)
    compass_center_tick.size = Vector2(2.0, 16.0)
    for letter_v in compass_letters.values():
        var ll := letter_v as Label
        ll.position.y = top_y + 20.0
    if hud_clock_label != null:
        hud_clock_label.position = Vector2(vp.x - 88.0, top_y)
    if hud_fps_label != null:
        hud_fps_label.position = Vector2(vp.x - 150.0, top_y + 24.0)
        hud_fps_label.size = Vector2(134.0, 20.0)
    if hud_top_buttons != null:
        var tb_w := 3.0 * 44.0 + 2.0 * 6.0
        hud_top_buttons.position = Vector2(vp.x - 16.0 - 72.0 - 10.0 - tb_w, top_y + 2.0)
    var btn_col_h := 4.0 * 52.0 + 3.0 * 8.0
    var btn_bottom := maxf(top_y + 74.0, vp.y - 100.0 - btn_col_h)
    if hud_actions_right != null:
        hud_actions_right.position = Vector2(vp.x - 16.0 - 52.0, btn_bottom)
    if hud_actions_left != null:
        hud_actions_left.position = Vector2(vp.x - 16.0 - 52.0 - 12.0 - 52.0, btn_bottom)
    if hint_label != null:
        hint_label.position = Vector2((vp.x - 520.0) * 0.5, vp.y - 140.0)
        hint_label.size = Vector2(520.0, 34.0)
        hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    if message_label != null:
        message_label.position = Vector2((vp.x - 560.0) * 0.5, vp.y - 92.0)
        message_label.size = Vector2(560.0, 28.0)
    var od := 36.0 * hud_scale
    var fd := 30.0 * hud_scale
    var isz := 23.0 * hud_scale
    var cy := vp.y - 42.0
    var start_x := 34.0
    var spacing := 42.0 * hud_scale
    var d_idx := 0
    for key_v in ["temp", "hp", "stam", "food", "water", "status"]:
        var d: Dictionary = hud_diamonds[key_v]
        var cx := start_x + float(d_idx) * spacing
        var outer: ColorRect = d["outer"]
        outer.size = Vector2(od, od)
        outer.pivot_offset = Vector2(od * 0.5, od * 0.5)
        outer.position = Vector2(cx - od * 0.5, cy - od * 0.5)
        var fill: ColorRect = d["fill"]
        fill.size = Vector2(fd, fd)
        fill.pivot_offset = Vector2(fd * 0.5, fd * 0.5)
        fill.position = Vector2(cx - fd * 0.5, cy - fd * 0.5)
        var icon: TextureRect = d["icon"]
        icon.size = Vector2(isz, isz)
        icon.position = Vector2(cx - isz * 0.5, cy - isz * 0.5)
        d_idx += 1
    if hud_temp_label != null:
        hud_temp_label.position = Vector2(start_x - 32.0, cy - 52.0 * hud_scale)
    var slot := 46.0 * hud_scale
    var gap := 6.0 * hud_scale
    var total_w := 8.0 * slot + 7.0 * gap
    var sx := vp.x - 16.0 - total_w
    var sy := vp.y - 16.0 - slot
    for i in range(hotbar_slots.size()):
        var sdata: Dictionary = hotbar_slots[i]
        var btn: Button = sdata["button"]
        btn.position = Vector2(sx + float(i) * (slot + gap), sy)
        btn.size = Vector2(slot, slot)
        var sicon: TextureRect = sdata["icon"]
        var isz2 := 32.0 * hud_scale
        sicon.size = Vector2(isz2, isz2)
        sicon.position = Vector2((slot - isz2) * 0.5, (slot - isz2) * 0.5 - 1.0)
        var num_lbl: Label = sdata["num"]
        num_lbl.position = Vector2(3.0, 1.0)
        num_lbl.size = Vector2(14.0, 12.0)
        var cnt_lbl: Label = sdata["count"]
        cnt_lbl.position = Vector2(slot - 34.0 * hud_scale - 3.0, slot - 16.0 * hud_scale)
        cnt_lbl.size = Vector2(34.0 * hud_scale, 14.0 * hud_scale)
    if hud_ammo_label != null:
        hud_ammo_label.position = Vector2(vp.x - 178.0, sy - 26.0)

func _update_compass() -> void:
    if compass_line == null or player == null:
        return
    if panel != null and panel.visible:
        return
    var vp := get_viewport().get_visible_rect().size
    if vp.x <= 0.0:
        vp = Vector2(960.0, 540.0)
    var heading := rad_to_deg(fposmod(-camera_yaw, TAU))
    var cx := vp.x * 0.5
    var ppd := compass_line.size.x / 247.0
    var angles := {"N": 0.0, "E": 90.0, "S": 180.0, "W": 270.0}
    for letter_v in compass_letters.keys():
        var lbl: Label = compass_letters[letter_v]
        var rel := wrapf(float(angles[letter_v]) - heading, -180.0, 180.0)
        lbl.visible = absf(rel) < 123.0
        lbl.position.x = cx + rel * ppd - 12.0
    var my := compass_line.position.y - 5.0
    var zone_id := _objective_zone_id()
    if zone_id != "":
        var zpos := _zone_pos(zone_id)
        var orel := wrapf(_bearing_degrees(player.position, zpos) - heading, -180.0, 180.0)
        compass_obj_marker.visible = absf(orel) < 123.0 and Vector2(zpos.x - player.position.x, zpos.z - player.position.z).length() > 2.0
        compass_obj_marker.position = Vector2(cx + orel * ppd - 6.5, my)
    else:
        compass_obj_marker.visible = false
    if waypoint_on:
        var wrel := wrapf(_bearing_degrees(player.position, waypoint_pos) - heading, -180.0, 180.0)
        compass_wp_marker.visible = absf(wrel) < 123.0
        compass_wp_marker.position = Vector2(cx + wrel * ppd - 6.5, my)
    else:
        compass_wp_marker.visible = false
    for zone_v in zones:
        var zone: Dictionary = zone_v
        var zm: ColorRect = compass_zone_markers.get(str(zone["id"]), null)
        if zm == null:
            continue
        if not bool(zone["discovered"]):
            zm.visible = false
            continue
        var zrel := wrapf(_bearing_degrees(player.position, zone["pos"]) - heading, -180.0, 180.0)
        zm.visible = absf(zrel) < 123.0
        zm.position = Vector2(cx + zrel * ppd - 3.5, my + 2.0)

func _update_hud_redesign() -> void:
    if hud_diamonds.is_empty():
        return
    var d := hud_delta
    for key_v in ["hp", "stam", "food", "water"]:
        var target := 0.0
        match str(key_v):
            "hp": target = health
            "stam": target = stamina
            "food": target = hunger
            "water": target = thirst
        var cur := float(hud_smooth.get(key_v, target))
        cur = lerpf(cur, target, minf(1.0, d * 6.0)) if d > 0.0 else target
        if absf(cur - target) < 0.05:
            cur = target
        hud_smooth[key_v] = cur
    var amb := _ambient_temperature()
    var temp_col: Color
    if amb < -15.0:
        temp_col = Color(0.25, 0.50, 0.98, 0.92)
    elif amb < 0.0:
        temp_col = Color(0.45, 0.70, 1.0, 0.92)
    else:
        temp_col = Color(0.95, 0.75, 0.45, 0.92)
    (hud_diamonds["temp"]["fill"] as ColorRect).color = temp_col
    var temp_txt := _tr("hud_temp_pair") % [int(round(amb)), int(round(_feels_like_temperature()))]
    if str(hud_cache.get("temp", "")) != temp_txt:
        hud_cache["temp"] = temp_txt
        hud_temp_label.text = temp_txt
    var hp_c := Color(0.45, 0.10, 0.10, 0.92).lerp(Color(0.92, 0.28, 0.22, 0.92), clampf(float(hud_smooth["hp"]) / 100.0, 0.0, 1.0))
    if bleed_timer > 0.0:
        hp_c = hp_c.lerp(Color.WHITE, 0.18 + 0.14 * sin(elapsed * 6.0))
    (hud_diamonds["hp"]["fill"] as ColorRect).color = hp_c
    (hud_diamonds["stam"]["fill"] as ColorRect).color = Color(0.30, 0.25, 0.10, 0.92).lerp(Color(1.0, 0.82, 0.28, 0.92), clampf(float(hud_smooth["stam"]) / 100.0, 0.0, 1.0))
    (hud_diamonds["food"]["fill"] as ColorRect).color = Color(0.32, 0.20, 0.10, 0.92).lerp(Color(0.95, 0.58, 0.22, 0.92), clampf(float(hud_smooth["food"]) / 100.0, 0.0, 1.0))
    (hud_diamonds["water"]["fill"] as ColorRect).color = Color(0.10, 0.20, 0.35, 0.92).lerp(Color(0.28, 0.62, 1.0, 0.92), clampf(float(hud_smooth["water"]) / 100.0, 0.0, 1.0))
    var st_kind := "cross"
    var st_col := Color(0.30, 0.32, 0.38, 0.92)
    if bleed_timer > 0.0:
        st_kind = "droplet"
        st_col = Color(0.85, 0.20, 0.18, 0.95)
    elif sick_timer > 0.0:
        st_kind = "cross"
        st_col = Color(0.35, 0.80, 0.35, 0.95)
    elif sprain_timer > 0.0:
        st_kind = "bolt"
        st_col = Color(0.95, 0.60, 0.20, 0.95)
    elif wetness > 60.0:
        st_kind = "droplet"
        st_col = Color(0.30, 0.60, 1.0, 0.95)
    elif oxygen < 40.0 or hypothermia_tier >= 2:
        st_kind = "thermo"
        st_col = Color(0.45, 0.85, 1.0, 0.95)
    (hud_diamonds["status"]["fill"] as ColorRect).color = st_col
    if st_kind != hud_status_kind:
        hud_status_kind = st_kind
        (hud_diamonds["status"]["icon"] as TextureRect).texture = _hud_icon_texture(st_kind)
    var clock_txt := _format_time()
    if str(hud_cache.get("clock", "")) != clock_txt:
        hud_cache["clock"] = clock_txt
        hud_clock_label.text = clock_txt
    hud_fps_t += d
    if hud_fps_t >= 0.5:
        hud_fps_t = 0.0
        var fps_txt := "FPS %d %s %d%%" % [Engine.get_frames_per_second(), quality.to_upper(), int(round(render_scale * 100.0))]
        if str(hud_cache.get("fps", "")) != fps_txt:
            hud_cache["fps"] = fps_txt
            hud_fps_label.text = fps_txt
    for i in range(hotbar_slots.size()):
        var sdata2: Dictionary = hotbar_slots[i]
        var cNow := _hotbar_kind_count(str(sdata2["kind"]))
        var cache_key := "slot%d" % i
        if int(hud_cache.get(cache_key, -1)) != cNow:
            hud_cache[cache_key] = cNow
            var cnt_lbl2: Label = sdata2["count"]
            var k2 := str(sdata2["kind"])
            cnt_lbl2.text = str(cNow) if k2 in ["bow", "rifle", "bandage", "cooked_meat"] and cNow > 0 else ""
            (sdata2["icon"] as TextureRect).visible = cNow > 0
    var sel_kind2 := str(hotbar_slots[hotbar_selected]["kind"]) if hotbar_slots.size() > hotbar_selected else ""
    var ammo_val := _item_count("ammo") if sel_kind2 == "rifle" else _item_count("arrows")
    var ammo_txt := "AMMO %d" % ammo_val
    if str(hud_cache.get("ammo", "")) != ammo_txt:
        hud_cache["ammo"] = ammo_txt
        hud_ammo_label.text = ammo_txt
    if absf(camera_yaw - hud_last_yaw) > 0.0005:
        hud_last_yaw = camera_yaw
        _update_compass()

func _enter_downed_solo() -> void:
    downed_pending = true
    downed_timer = 30.0
    health = 0.0
    player_vel = Vector3.ZERO
    overlay_title.text = _tr("downed_title")
    overlay_body.text = _tr("downed_body")
    overlay_resume_button.text = _tr("downed_respawn")
    overlay_resume_button.visible = true
    overlay.visible = true
    _play_tone(180.0, 0.3)

func _respawn_at_glade() -> void:
    if not downed_pending:
        return
    downed_pending = false
    downed_timer = 0.0
    overlay.visible = false
    game_state = "playing"
    health = 45.0
    hunger = maxf(hunger, 40.0)
    thirst = maxf(thirst, 40.0)
    bleed_timer = 0.0
    sick_timer = 0.0
    jump_y = 0.0
    jump_vy = 0.0
    grounded = true
    var glade_c := _zone_pos("glade")
    player.position = Vector3(glade_c.x, ground_y(glade_c.x, glade_c.z), glade_c.z)
    player_vel = Vector3.ZERO
    notify(_tr("respawned_glade"))
    _play_tone(520.0, 0.16)
    _update_hud(true)

const TRANSLATIONS := {
    "menu_subtitle": {"id": "Bertahan hidup di salju yang tak kenal ampun", "en": "Survive the merciless snow"},
    "menu_continue": {"id": "Lanjutkan", "en": "Continue"},
    "menu_new": {"id": "Survival Baru", "en": "New Survival"},
    "menu_host": {"id": "Host LAN", "en": "Host LAN"},
    "menu_join": {"id": "Gabung LAN", "en": "Join LAN"},
    "menu_settings": {"id": "Pengaturan", "en": "Settings"},
    "menu_credits": {"id": "Kredit", "en": "Credits"},
    "credits_body": {"id": "FROSTBOUND 3D - game bertahan hidup salju orisinal.\n\nAset: Kenney, Quaternius, Poly Haven (CC0) - lihat docs/ASSET_LICENSES.md.\nDibangun dengan Godot Engine.", "en": "FROSTBOUND 3D - an original snow survival game.\n\nAssets: Kenney, Quaternius, Poly Haven (CC0) - see docs/ASSET_LICENSES.md.\nBuilt with the Godot Engine."},
    "menu_exit": {"id": "Keluar", "en": "Exit"},
    "lobby_start": {"id": "Mulai Game", "en": "Start Game"},
    "load_terrain": {"id": "Memuat terrain...", "en": "Loading terrain..."},
    "load_scenery": {"id": "Menumbuhkan hutan...", "en": "Growing the forest..."},
    "load_zones": {"id": "Membangun lokasi...", "en": "Building locations..."},
    "load_world_events": {"id": "Menyiapkan dunia...", "en": "Preparing the world..."},
    "load_resources": {"id": "Menyebar sumber daya...", "en": "Scattering resources..."},
    "load_characters": {"id": "Memuat karakter & satwa...", "en": "Loading characters & wildlife..."},
    "load_ui": {"id": "Menyiapkan antarmuka...", "en": "Preparing interface..."},
    "load_audio": {"id": "Memuat audio...", "en": "Loading audio..."},
    "load_tip": {"id": "Tips: buat api unggun sebelum malam tiba.", "en": "Tip: build a campfire before nightfall."},
    "load_abort": {"id": "Batal", "en": "Abort"},
    "load_aborted": {"id": "Pemuatan dibatalkan. Mulai ulang game untuk mencoba lagi.", "en": "Loading aborted. Restart the game to try again."},
    "load_shadows": {"id": "Mengoptimalkan bayangan...", "en": "Optimizing shadows..."},
    "load_menus": {"id": "Menyiapkan menu & simpanan...", "en": "Preparing menus & saves..."},
    "load_ready": {"id": "Siap.", "en": "Ready."},
    "set_render_scale": {"id": "Resolusi 3D: %d%%", "en": "3D Resolution: %d%%"},
    "set_quality_line": {"id": "Kualitas: %s", "en": "Quality: %s"},
    "set_quality_note": {"id": "Rendah: resolusi 3D 75%, tanpa bayangan matahari, vegetasi 92 m. Sedang: bayangan 55 m, vegetasi 112 m. Tinggi: bayangan 75 m, vegetasi 135 m. Skala render menyesuaikan FPS.", "en": "Low: 75% 3D resolution, no sun shadows, vegetation 92 m. Medium: 55 m shadows, vegetation 112 m. High: 75 m shadows, vegetation 135 m. Render scale adapts to FPS."},
    "mp_offline": {"id": "Offline. Buat game atau gabung di LAN (port 4242).", "en": "Offline. Host a game or join one on LAN (port 4242)."},
    "mp_device_addr": {"id": "Alamat perangkat ini: %s", "en": "This device address: %s"},
    "mp_hosting": {"id": "Host di port 4242. Alamat: %s", "en": "Hosting on port 4242. Address: %s"},
    "mp_connected": {"id": "Terhubung ke host di %s:4242", "en": "Connected to host at %s:4242"},
    "mp_you": {"id": "Kamu: %s (%s) %s", "en": "You: %s (%s) %s"},
    "mp_peer": {"id": "%s (%s) %s", "en": "%s (%s) %s"},
    "mp_sleepvotes": {"id": "Vote tidur: %d", "en": "Sleep votes: %d"},
    "mp_down_line": {"id": "KAMU TUMBANG - rekan bisa menghidupkanmu dari dekat.", "en": "YOU ARE DOWN - a partner can revive you up close."},
    "mp_join_ip": {"id": "Gabung ke IP: %s", "en": "Join IP: %s"},
    "mp_host_fail": {"id": "Gagal membuat host di port 4242 (kode %d).", "en": "Could not host on port 4242 (code %d)."},
    "mp_join_fail": {"id": "Gagal bergabung ke %s.", "en": "Could not join %s."},
    "mp_no_lan": {"id": "Wi-Fi tidak terdeteksi. Sambungkan ke jaringan LAN untuk bermain bersama.", "en": "No Wi-Fi detected. Connect to a LAN to play together."},
    "mp_ip_hint": {"id": "Masukkan IP host, mis. 192.168.1.10", "en": "Enter host IP, e.g. 192.168.1.10"},
    "mp_joining": {"id": "Menyambung ke %s:4242...", "en": "Joining %s:4242..."},
    "mp_stopped": {"id": "Multiplayer dihentikan.", "en": "Multiplayer stopped."},
    "mp_ready_word": {"id": "SIAP", "en": "READY"},
    "mp_not_ready": {"id": "belum siap", "en": "not ready"},
    "mp_join_ip_btn": {"id": "Gabung ke IP", "en": "Join by IP"},
    "radial_title": {"id": "MENU RADIAL", "en": "RADIAL MENU"},
    "radial_gather": {"id": "Kumpulkan / Interaksi", "en": "Gather / Interact"},
    "radial_fire": {"id": "Bangun Api Unggun", "en": "Build Campfire"},
    "radial_light": {"id": "Senter", "en": "Flashlight"},
    "radial_return": {"id": "Kembali ke Hunter's Glade", "en": "Return to Hunter's Glade"},
    "radial_dog": {"id": "Anjing Mengintai", "en": "Dog Scout"},
    "radial_eat": {"id": "Makan", "en": "Eat Food"},
    "radial_shelter": {"id": "Bangun Shelter", "en": "Build Shelter"},
    "menu_hint": {"id": "Pilih sistem. Penanda peta terbuka dengan eksplorasi.", "en": "Choose a system. Map markers unlock by exploration."},
    "build_hint": {"id": "Struktur dibangun di depan pemain.", "en": "Structures are placed ahead of the player."},
    "map_hint": {"id": "Perjalanan cepat butuh lokasi ditemukan, tidak ada musuh dekat, dan bukan badai.", "en": "Fast travel needs discovery, no nearby combat, and no storm."},
    "pause_title": {"id": "Jeda", "en": "Paused"},
    "pause_body": {"id": "Tarik napas. Dingin menunggu di luar.", "en": "Take a breath. The cold waits outside."},
    "end_win_title": {"id": "Shelter Siap", "en": "Shelter Ready"},
    "end_lose_title": {"id": "Dingin Menang", "en": "The Cold Won"},
    "end_body_win": {"id": "Kamu memperbaiki sinyal, membangun shelter, dan melewati badai.\n\nStatistik sesi:\nHari bertahan: %d\nBadai dilewati: %d\nSumber daya dikumpulkan: %d\nMusuh dikalahkan: %d\nJarak ditempuh: %dm\nWaktu main: %d mnt", "en": "You repaired the signal, built shelter, and survived the storm.\n\nRun statistics:\nDays survived: %d\nStorms survived: %d\nResources gathered: %d\nEnemies defeated: %d\nDistance travelled: %dm\nPlaytime: %d min"},
    "end_body_lose": {"id": "Panas atau makanan habis. Mulai lagi dan kumpulkan lebih awal.\n\nStatistik sesi:\nHari bertahan: %d\nBadai dilewati: %d\nSumber daya dikumpulkan: %d\nMusuh dikalahkan: %d\nJarak ditempuh: %dm\nWaktu main: %d mnt", "en": "Heat or food ran out. Restart and gather earlier.\n\nRun statistics:\nDays survived: %d\nStorms survived: %d\nResources gathered: %d\nEnemies defeated: %d\nDistance travelled: %dm\nPlaytime: %d min"},
    "resume": {"id": "Lanjutkan", "en": "Resume"},
    "restart": {"id": "Mulai Ulang", "en": "Restart"},
    "settings_title": {"id": "Pengaturan", "en": "Settings"},
    "grp_display": {"id": "TAMPILAN", "en": "DISPLAY"},
    "grp_graphics": {"id": "GRAFIS", "en": "GRAPHICS"},
    "grp_audio": {"id": "AUDIO", "en": "AUDIO"},
    "grp_controls": {"id": "KONTROL", "en": "CONTROLS"},
    "grp_gameplay": {"id": "GAMEPLAY", "en": "GAMEPLAY"},
    "grp_accessibility": {"id": "AKSESIBILITAS", "en": "ACCESSIBILITY"},
    "grp_language": {"id": "BAHASA", "en": "LANGUAGE"},
    "grp_multiplayer": {"id": "MULTIPLAYER", "en": "MULTIPLAYER"},
    "grp_data": {"id": "DATA & SIMPANAN", "en": "DATA & SAVE"},
    "set_apply": {"id": "Terapkan & Simpan", "en": "Apply & Save"},
    "set_reset_all": {"id": "Pulihkan Semua Default", "en": "Restore All Defaults"},
    "set_saved": {"id": "Pengaturan diterapkan & disimpan.", "en": "Settings applied & saved."},
    "lang_name": {"id": "Bahasa", "en": "Language"},
    "downed_title": {"id": "Tumbang", "en": "Downed"},
    "downed_body": {"id": "Kamu tumbang di salju. Tanpa rekan, pilihanmu hanya kembali ke shelter terdekat.", "en": "You are down in the snow. Alone, your only choice is to return to shelter."},
    "downed_respawn": {"id": "Kembali ke Glade", "en": "Return to Glade"},
    "respawned_glade": {"id": "Kamu terbangun di Glade, lemah.", "en": "You woke at Glade, weakened."},
    "cut_1": {"id": "Salju turun tanpa henti di White Hollow.", "en": "Snow falls without end over White Hollow."},
    "cut_2": {"id": "Sinyal daruratmu padam sejak badai pertama.", "en": "Your emergency signal died with the first storm."},
    "cut_3": {"id": "Bertahanlah. Bangun api. Pulihkan sinyalnya.", "en": "Survive. Build a fire. Restore the signal."},
    "skip": {"id": "Lewati >>", "en": "Skip >>"},
    "worldmap_title": {"id": "Peta Dunia", "en": "World Map"},
    "map_legend": {"id": "Pemain + Misi + Shelter + Team; hutan, pegunungan, lembah, danau, lahan, salju; area gelap = belum dijelajahi", "en": "Player + Mission + Shelter + Team; forest, mountains, valleys, lakes, plains, snow; dark = unexplored"},
    "map_scale": {"id": "Skala +/- zoom, seret untuk pan", "en": "Scale +/- zoom, drag to pan"},
    "map_personal": {"id": "Fog pribadi + marker tim", "en": "Personal Fog + team markers"},
    "fast_travel": {"id": "Perjalanan Cepat", "en": "Fast Travel"},
    "zoom_in": {"id": "Perbesar", "en": "Zoom In"},
    "zoom_out": {"id": "Perkecil", "en": "Zoom Out"},
    "reset_view": {"id": "Atur Ulang", "en": "Reset View"},
    "close": {"id": "Tutup", "en": "Close"},
    "back": {"id": "Kembali", "en": "Back"},
    "yes": {"id": "ADA", "en": "YES"},
    "no": {"id": "TIDAK", "en": "NO"},
    "inv_all": {"id": "Semua: ", "en": "All: "},
    "bag_empty": {"id": "Tas kosong.", "en": "Bag empty."},
    "inspect_hint": {"id": "Pilih barang untuk melihat detailnya.", "en": "Choose an item to inspect it."},
    "interact_hint": {"id": "[%s] Kumpulkan / Interaksi", "en": "[%s] Gather / Interact"},
    "title_menu": {"id": "Menu", "en": "Menu"},
    "title_craft": {"id": "Kerajinan", "en": "Crafting"},
    "title_build": {"id": "Bangunan", "en": "Building"},
    "title_map": {"id": "Peta", "en": "Map"},
    "title_journal": {"id": "Jurnal", "en": "Journal"},
    "title_trading": {"id": "Pos Dagang", "en": "Trading Post"},
    "title_chest": {"id": "Peti Penyimpanan", "en": "Storage Chest"},
    "title_inspect": {"id": "Periksa Item", "en": "Inspect Items"},
    "title_character": {"id": "Karakter & Penampilan", "en": "Character & Outfit"},
    "title_skills": {"id": "Keahlian", "en": "Skills"},
    "title_lobby": {"id": "Lobi Multiplayer", "en": "Multiplayer Lobby"},
    "btn_craftline": {"id": "Kerajinan / Cetak Biru", "en": "Crafting / Blueprints"},
    "btn_building": {"id": "Bangunan", "en": "Building"},
    "btn_mapft": {"id": "Peta / Perjalanan Cepat", "en": "Map / Fast Travel"},
    "btn_journal": {"id": "Jurnal / Misi", "en": "Journal / Quests"},
    "btn_skills": {"id": "Keahlian (%d poin)", "en": "Skills (%d points)"},
    "btn_trading": {"id": "Pos Dagang", "en": "Trading Post"},
    "btn_chest": {"id": "Peti Penyimpanan", "en": "Storage Chest"},
    "btn_lobby": {"id": "Lobi Multiplayer", "en": "Multiplayer Lobby"},
    "btn_inspect": {"id": "Periksa Item", "en": "Inspect Items"},
    "btn_settings_save": {"id": "Pengaturan / Simpan", "en": "Settings / Save"},
    "btn_bandage": {"id": "Gunakan Perban", "en": "Use Bandage"},
    "btn_buy": {"id": "Beli %s (%d scrap)", "en": "Buy %s (%d scrap)"},
    "btn_sell": {"id": "Jual %s (x%d)", "en": "Sell %s (x%d)"},
    "btn_deposit": {"id": "Setor Semua (kayu/batu/scrap/kain)", "en": "Deposit All (wood/stone/scrap/cloth)"},
    "btn_withdraw": {"id": "Ambil Semua", "en": "Withdraw All"},
    "btn_tint": {"id": "Ganti Warna: %s", "en": "Change Tint: %s"},
    "btn_train": {"id": "Latih %s (+)", "en": "Train %s (+)"},
    "mp_host_game": {"id": "Buat Game (Host)", "en": "Host Game"},
    "mp_join_local": {"id": "Gabung 127.0.0.1 (tes perangkat sama)", "en": "Join 127.0.0.1 (same device test)"},
    "mp_ready_toggle": {"id": "Siap / Belum Siap", "en": "Toggle Ready"},
    "mp_character_change": {"id": "Karakter: %s (ganti)", "en": "Character: %s (change)"},
    "mp_vote_sleep": {"id": "Vote Tidur", "en": "Vote Sleep"},
    "mp_voted": {"id": " (sudah vote)", "en": " (voted)"},
    "mp_reconnect": {"id": "Sambung Ulang", "en": "Reconnect"},
    "mp_kick": {"id": "Tendang %s", "en": "Kick %s"},
    "mp_stop": {"id": "Hentikan Multiplayer", "en": "Stop Multiplayer"},
    "set_quality_low": {"id": "Kualitas: Rendah (4 GB)", "en": "Quality: Low (4 GB)"},
    "set_quality_med": {"id": "Kualitas: Sedang", "en": "Quality: Medium"},
    "set_quality_high": {"id": "Kualitas: Tinggi", "en": "Quality: High"},
    "undiscovered_zone": {"id": "[belum ditemukan]", "en": "[undiscovered]"},
    "craft_station_hint": {"id": "Akses meja kerja/memasak bergantung pada stasiun di dekatmu.", "en": "Workbench/cooking access depends on nearby stations."},
    "craft_near": {"id": "[dekat %s]", "en": "[near %s]"},
    "journal_current": {"id": "Saat ini: %s", "en": "Current: %s"},
    "journal_recording": {"id": "Rekaman ditemukan: %s", "en": "Recording found: %s"},
    "journal_radio": {"id": "Radio Glade diperbaiki: %s", "en": "Glade radio repaired: %s"},
    "journal_tower": {"id": "Menara Radio diperbaiki: %s", "en": "Radio Tower repaired: %s"},
    "journal_storms": {"id": "Badai dilewati: %d", "en": "Storms survived: %d"},
    "journal_shelters": {"id": "Shelter dibangun: %d", "en": "Shelters built: %d"},
    "journal_bounty": {"id": "Bounty: %s %d/%d", "en": "Bounty: %s %d/%d"},
    "journal_stats": {"id": "Waktu main: %d mnt | Jarak: %dm | Dikumpulkan: %d | Bunuh: %d", "en": "Playtime: %d min | Distance: %dm | Gathered: %d | Kills: %d"},
    "journal_ach": {"id": "Pencapaian: %d", "en": "Achievements: %d"},
    "journal_codex_empty": {"id": "Codex: belum ada penemuan", "en": "Codex: nothing discovered yet"},
    "journal_codex": {"id": "Codex: %s", "en": "Codex: %s"},
    "journal_battery": {"id": "Baterai senter: %d%%", "en": "Flashlight battery: %d%%"},
    "journal_zone": {"id": "%s: %s", "en": "%s: %s"},
    "hud_map_label": {"id": "PETA", "en": "MAP"},
    "hud_temp_pair": {"id": "%d°C terasa %d", "en": "%d°C feels %d"},
    "hud_line1": {"id": "Hari %d  %s  %s  %dC", "en": "Day %d  %s  %s  %dC"},
    "hud_line2": {"id": "Nyawa %d  Panas %d  Lapar %d  Stam %d  Air %d", "en": "HP %d  Heat %d  Food %d  Stam %d  Wtr %d"},
    "hud_line3": {"id": "Lv %d XP %d Poin %d | Kayu %d Batu %d Scrap %d Brt %d", "en": "Lv %d XP %d Sk %d | Wood %d Stone %d Scrap %d Wt %d"},
    "hud_line4": {"id": "FPS %d  Ping %dms", "en": "FPS %d  Ping %dms"},
    "hud_hotbar": {"id": "Kapak %s | Beliung %s | Busur %s (%d) | Senapan %s (%d) | Mantel %s", "en": "Axe %s | Pick %s | Bow %s (%d) | Rifle %s (%d) | Coat %s"},
    "hud_on": {"id": "AKTIF", "en": "ON"},
    "hud_off": {"id": "MATI", "en": "OFF"},
    "weather_clear": {"id": "CERAH", "en": "CLEAR"},
    "weather_storm": {"id": "BADAI", "en": "STORM"},
    "weather_cloudy": {"id": "BERAWAN", "en": "CLOUDY"},
    "weather_light_snow": {"id": "SALJU RINGAN", "en": "LIGHT SNOW"},
    "weather_snow": {"id": "SALJU", "en": "SNOW"},
    "weather_local_fog": {"id": "KABUT LOKAL", "en": "LOCAL FOG"},
    "weather_wind": {"id": "ANGIN KENCANG", "en": "WINDY"},
    "weather_change": {"id": "Cuaca berubah: %s", "en": "Weather changes: %s"},
    "st_cold": {"id": "DINGIN MENUSUK TULANG", "en": "BONE-CHILLING COLD"},
    "st_hungry": {"id": "LAPAR", "en": "HUNGRY"},
    "st_injured": {"id": "TERLUKA", "en": "INJURED"},
    "st_thirsty": {"id": "HAUS", "en": "THIRSTY"},
    "st_bleeding": {"id": "BERDARAH", "en": "BLEEDING"},
    "st_sick": {"id": "SAKIT", "en": "SICK"},
    "st_sprained": {"id": "KESELEO", "en": "SPRAINED"},
    "st_soaked": {"id": "BASAH", "en": "SOAKED"},
    "st_low_oxygen": {"id": "OKSIGEN RENDAH", "en": "LOW O2"},
    "st_storm": {"id": "BADAI", "en": "STORM"},
    "st_warmth": {"id": "HANGAT", "en": "WARMTH"},
    "st_bandage": {"id": "Perban x%d", "en": "Bandage x%d"},
    "notice_codex": {"id": "Codex ditemukan: %s", "en": "Codex discovered: %s"},
    "notice_ach": {"id": "Pencapaian terbuka: %s", "en": "Achievement unlocked: %s"},
    "zone_discovered": {"id": "ditemukan", "en": "discovered"},
    "zone_unknown": {"id": "belum diketahui", "en": "unknown"},
    "merchant_intro": {"id": "Scrap adalah mata uang di sini. Harga berubah tiap hari.", "en": "Scrap is currency here. Prices shift daily."},
    "merchant_buy": {"id": "Beli %s: %d scrap", "en": "Buy %s: %d scrap"},
    "merchant_visit": {"id": "Kunjungi pos dagang di Hunter's Glade.", "en": "Visit the trading post at Hunter's Glade."},
    "chest_empty": {"id": "Peti kosong.", "en": "Chest is empty."},
    "char_preview": {"id": "Pratinjau: penyintasmu terlihat di belakang panel ini.", "en": "Preview: your survivor in the third-person view behind this panel."},
    "char_tint": {"id": "Warna pakaian: %s (syal)", "en": "Outfit tint: %s (scarf)"},
    "char_dog_trust": {"id": "Kepercayaan anjing: %d", "en": "Dog trust: %d"},
    "char_equipment": {"id": "Perlengkapan:", "en": "Equipment:"},
    "char_equipped": {"id": "terpasang", "en": "equipped"},
    "char_missing": {"id": "belum ada", "en": "missing"},
    "char_change_tint": {"id": "Ganti Warna: %s", "en": "Change Tint: %s"},
    "skills_header": {"id": "Poin skill: %d\nBertahan Hidup %d | Pelacak %d | Pembangun %d | Penembak %d", "en": "Skill points: %d\nSurvival %d | Tracker %d | Builder %d | Marksman %d"},
    "set_autoperf": {"id": "Performa Otomatis: ", "en": "Auto Performance: "},
    "title_update": {"id": "Pembaruan Tersedia", "en": "Update Available"},
    "btn_update_now": {"id": "Unduh Pembaruan", "en": "Download Update"},
    "btn_update_later": {"id": "Nanti Saja", "en": "Later"},
    "btn_check_update": {"id": "Periksa Pembaruan", "en": "Check for Updates"},
    "set_auto_update": {"id": "Periksa Pembaruan Otomatis: ", "en": "Auto-check for Updates: "},
    "update_status_line": {"id": "Pembaruan: %s", "en": "Update: %s"},
    "update_status_not_checked": {"id": "belum diperiksa", "en": "not checked yet"},
    "update_status_checking": {"id": "sedang memeriksa…", "en": "checking…"},
    "update_status_up_to_date": {"id": "sudah terbaru (v%s)", "en": "up to date (v%s)"},
    "update_status_available": {"id": "update v%s tersedia", "en": "update v%s available"},
    "update_status_failed": {"id": "gagal memeriksa (offline?)", "en": "check failed (offline?)"},
    "update_available_body": {"id": "Versi baru v%s tersedia. Versi yang berjalan: v%s.", "en": "A new version v%s is available. Running version: v%s."},
    "update_available_notify": {"id": "Update v%s tersedia — buka Pengaturan untuk mengunduh.", "en": "Update v%s available — open Settings to download it."},
    "update_checking_notify": {"id": "Memeriksa pembaruan…", "en": "Checking for updates…"},
    "update_up_to_date_notify": {"id": "Sudah versi terbaru (v%s).", "en": "You are on the latest version (v%s)."},
    "update_failed_notify": {"id": "Tidak dapat memeriksa pembaruan. Periksa koneksi internet.", "en": "Could not check for updates. Check your internet connection."},
    "update_opening_browser": {"id": "Membuka halaman unduhan di browser…", "en": "Opening the download page in your browser…"},
    "set_musicvol": {"id": "Volume Musik: %d dB", "en": "Music Volume: %d dB"},
    "set_sfxvol": {"id": "Volume SFX: %d dB", "en": "SFX Volume: %d dB"},
    "set_dynamic": {"id": "Musik Dinamis: ", "en": "Dynamic Music: "},
    "set_sensitivity": {"id": "Sensitivitas: %.1f", "en": "Sensitivity: %.1f"},
    "set_invert": {"id": "Balik Y: ", "en": "Invert Y: "},
    "set_haptics": {"id": "Getaran: ", "en": "Haptics: "},
    "set_autosave": {"id": "Autosave: ", "en": "Autosave: "},
    "set_tips": {"id": "Tips Tutorial: ", "en": "Tutorial Tips: "},
    "set_contrast": {"id": "Kontras Tinggi: ", "en": "High Contrast: "},
    "set_bigtouch": {"id": "Tombol Sentuh Besar: ", "en": "Big Touch Buttons: "},
    "set_flash": {"id": "Kurangi Kedipan: ", "en": "Reduce Flashing: "},
    "set_on": {"id": "ON", "en": "ON"},
    "set_off": {"id": "OFF", "en": "OFF"},
    "set_reset_graphics": {"id": "Atur Ulang Grafis", "en": "Reset Graphics"},
    "set_reset_audio": {"id": "Atur Ulang Audio", "en": "Reset Audio"},
    "set_reset_controls": {"id": "Atur Ulang Kontrol", "en": "Reset Controls"},
    "set_reset_gameplay": {"id": "Atur Ulang Gameplay", "en": "Reset Gameplay"},
    "set_reset_accessibility": {"id": "Atur Ulang Aksesibilitas", "en": "Reset Accessibility"},
    "btn_open_lobby": {"id": "Buka Lobi", "en": "Open Lobby"},
    "btn_save": {"id": "Simpan Game", "en": "Save Game"},
    "btn_load": {"id": "Muat Game", "en": "Load Game"},
    "btn_pause": {"id": "Jeda", "en": "Pause"},
    "quest_0": {"id": "Bangun api unggun: %d kayu + %d batu. Kumpulkan di dekat sini.", "en": "Build a campfire: %d wood + %d stone. Gather nearby."},
    "quest_1": {"id": "Temukan rekaman di Bone Cave - %dm", "en": "Find the recording in Bone Cave - %dm"},
    "quest_2": {"id": "Kembali ke radio Hunter's Glade - %dm", "en": "Return to Hunter's Glade radio - %dm"},
    "quest_3": {"id": "Sinyal Badai: shelter %d/1 | badai selamat %d/1", "en": "Storm Signal: shelter %d/1 | storms survived %d/1"},
    "quest_4": {"id": "Perbaiki Radio Tower (5 scrap) - %dm", "en": "Repair Radio Tower (5 scrap) - %dm"},
    "quest_5": {"id": "Jaringan shelter lengkap. Kamu selamat dari dingin.", "en": "Shelter network complete. You outlasted the cold."},
    "quest_adv1": {"id": "Misi: Temukan rekaman di Bone Cave.", "en": "Quest: Find the recording in Bone Cave."},
    "quest_adv2": {"id": "Misi: Kembali ke radio Hunter's Glade.", "en": "Quest: Return to Hunter's Glade radio."},
    "quest_adv3": {"id": "Misi: Sinyal Badai - bangun shelter dan selamatkan badai.", "en": "Quest: Storm Signal - build a shelter and survive a storm."},
    "quest_adv4": {"id": "Misi: Malam Panjang - perbaiki Radio Tower.", "en": "Quest: The Long Night - repair the Radio Tower."},
    "hint_bandage": {"id": "HP rendah - makan makanan atau buat perban di api unggun.", "en": "Low health - eat food or craft a bandage at a campfire."},
    "hint_gather": {"id": "Kumpulkan kayu dan batu: dekati lalu tekan Interaksi.", "en": "Gather wood and stone: walk up and press Interact."},
    "hint_axe": {"id": "Buat Stone Axe di Workbench (Radial > Craft).", "en": "Craft a Stone Axe at a Workbench (Radial > Craft)."},
    "hint_cave": {"id": "Cari rekaman di Bone Cave (barat laut).", "en": "Search the Bone Cave (north-west) for the recording."},
    "hint_radio_return": {"id": "Bawa rekaman ke radio Glade lalu perbaiki.", "en": "Take the recording to the Glade radio and repair it."},
    "hint_radio_repair": {"id": "Perbaiki radio Glade dengan scrap.", "en": "Repair the Glade radio with scrap."},
    "hint_shelter_build": {"id": "Bangun shelter sebelum badai datang.", "en": "Build a shelter before the storm hits."},
    "hint_storm_wait": {"id": "Badai datang - tetap dekat kehangatan shelter sampai lewat.", "en": "Storm coming - stay near shelter warmth until it passes."},
    "hint_tower": {"id": "Perbaiki Radio Tower (barat daya) untuk menang.", "en": "Repair the Radio Tower (south-west) to win."},
    "hint_herb": {"id": "Sakit? Tekan R untuk memakai herbal.", "en": "Sick? Press R to use an herb."},
    "hint_shelter1": {"id": "Bangun Shelter sebelum malam untuk kehangatan dan tidur.", "en": "Build a Shelter before nightfall for warmth and sleep."},
    "hint_controls": {"id": "WASD gerak | Interaksi kumpulkan | Tab kunci musuh | G ping | V waypoint | C emote", "en": "WASD move | Interact gather | Tab lock-on | G ping | V waypoint | C emote"},
    "cut_storm1": {"id": "Badai mengumpul di atas punggung bukit.", "en": "A storm gathers over the ridge."},
    "cut_storm2": {"id": "Tanpa shelter, malam ini akan menghabisimu.", "en": "Without shelter, tonight will finish you."},
    "cut_night1": {"id": "Kini hanya satu sinyal yang tersisa untuk diperbaiki.", "en": "Now only one signal remains to repair."},
    "cut_night2": {"id": "Radio Tower, di bawah bulan retak.", "en": "The Radio Tower, beneath the cracked moon."},
    "cut_end1": {"id": "Sinyalmu menembus badai.", "en": "Your signal pierces the storm."},
    "cut_end2": {"id": "Kamu selamat dari malam yang panjang.", "en": "You outlasted the long night."},
}

func _tr(key: String) -> String:
    var entry: Dictionary = TRANSLATIONS.get(key, {})
    if entry.is_empty():
        return key
    return str(entry.get(set_language, entry.get("en", key)))

const NOTICE_ID := {
    "A barricade was smashed!": "Barikade dihancurkan!",
    "Already crafted.": "Sudah dibuat.",
    "Arrived.": "Tiba.",
    "A wild fox watches you. Offer raw meat or fish.": "Rubah liar mengawasimu. Beri daging mentah atau ikan.",
    "Barely hooked it - caught a fish.": "Nyaris lepas - dapat seekor ikan.",
    "Bed already placed nearby in this run.": "Tempat tidur sudah ada di dekat sini pada sesi ini.",
    "Bleeding! Use a bandage.": "Berdarah! Pakai perban.",
    "Bone-chilling cold is making you sick...": "Dingin menusuk tulang membuatmu sakit...",
    "Caught a fish!": "Dapat ikan!",
    "Chest operation sent to host.": "Operasi peti dikirim ke host.",
    "Chopping needs a stone axe.": "Menebang butuh kapak batu.",
    "Climbing - W up, S down. Interact to step off.": "Memanjat - W naik, S turun. Interaksi untuk turun.",
    "Connected! Waiting for host sync...": "Terhubung! Menunggu sinkronisasi host...",
    "Connection failed.": "Koneksi gagal.",
    "Craft bow/rifle and ammo first.": "Buat busur/senapan dan amunisi dulu.",
    "Dirty water - you feel sick...": "Air kotor - kamu merasa mual...",
    "Disconnected from host. Reconnecting...": "Terputus dari host. Menyambung ulang...",
    "Dodged!": "Menghindar!",
    "Dog brought back wood.": "Anjing membawa kayu.",
    "Dog found nothing nearby.": "Anjing tidak menemukan apa-apa.",
    "Dog is resting briefly.": "Anjing istirahat sebentar.",
    "Dog scouts a nearby threat.": "Anjing mengintai ancaman di dekat sini.",
    "Dog warns: hostile nearby.": "Anjing memperingatkan: musuh di dekat sini.",
    "Door opened.": "Pintu dibuka.",
    "Drank clean water.": "Minum air bersih.",
    "Drank melted snow water.": "Minum air salju leleh.",
    "Enemy hacks at your barricade!": "Musuh menghantam barikademu!",
    "Find open water - the frozen lake or a fish trap.": "Cari air terbuka - danau beku atau perangkap ikan.",
    "Fishing abandoned (too far).": "Memancing dibatalkan (terlalu jauh).",
    "Fishing... watch the bobber!": "Memancing... awasi pelampungnya!",
    "Fish trap caught a fish.": "Perangkap ikan menangkap ikan.",
    "Flashlight battery died. Charge it at a workbench.": "Baterai senter habis. Cas di meja kerja.",
    "Flashlight charged.": "Senter terisi.",
    "Flashlight on.": "Senter menyala.",
    "Furnace blueprint learned! Smelt ore at a furnace.": "Blueprint tungku dipelajari! Lebur bijih di tungku.",
    "Game loaded.": "Game dimuat.",
    "Game saved.": "Game disimpan.",
    "Glade south | Bone Cave north-west | Meteorites south-east | Radio Tower south-west.": "Glade selatan | Gua Tulang barat laut | Meteorit tenggara | Menara Radio barat daya.",
    "Ground slam! Roll or jump away.": "Hantaman tanah! Berguling atau lompat.",
    "Hard landing!": "Mendarat keras!",
    "Harvested herbs and greens.": "Memetik herba dan sayuran.",
    "Health restored. Bleeding stopped.": "Nyawa pulih. Pendarahan berhenti.",
    "Herbal cure worked. Sickness gone.": "Obat herbal bekerja. Sakit hilang.",
    "Herb eaten. Slightly refreshed.": "Herba dimakan. Sedikit segar.",
    "It got away...": "Kabur...",
    "Kicked a player.": "Menendang pemain.",
    "Level up: skill point available in Skills.": "Naik level: poin skill tersedia di Skills.",
    "Lock-on released.": "Kunci target dilepas.",
    "Loot collected.": "Jarahan diambil.",
    "Melt collector gathered water.": "Penampung salju mengumpulkan air.",
    "New run started.": "Sesi baru dimulai.",
    "Night wolves are gathering...": "Serigala malam berkumpul...",
    "No bandage crafted.": "Tidak ada perban dibuat.",
    "No food. Hunt or scavenge.": "Tidak ada makanan. Berburu atau cari.",
    "No herbs. Pick them from farm plots or nests.": "Tidak ada herba. Petik dari lahan atau sarang.",
    "No saved game found.": "Tidak ada save game.",
    "No target in reach.": "Tidak ada target dalam jangkauan.",
    "No target to lock.": "Tidak ada target untuk dikunci.",
    "Not enough materials.": "Material tidak cukup.",
    "Not enough scrap.": "Scrap tidak cukup.",
    "Nothing nearby. Move closer to resources or a station.": "Tidak ada apa-apa. Dekati sumber daya atau stasiun.",
    "Nothing to sell.": "Tidak ada yang bisa dijual.",
    "No water. Melt snow at a cooking pot.": "Tidak ada air. Lelehkan salju di panci masak.",
    "Outfit tint updated.": "Warna pakaian diperbarui.",
    "Partner pinged a spot.": "Rekan menandai lokasi.",
    "Partner revived!": "Rekan dihidupkan!",
    "Path cleared! +3 wood.": "Jalur bersih! +3 kayu.",
    "Perfect catch! +2 fish.": "Tangkapan sempurna! +2 ikan.",
    "Perfect parry!": "Tangkisan sempurna!",
    "Photo mode on - P to exit": "Mode foto aktif - P untuk keluar",
    "Ping placed.": "Ping dipasang.",
    "Player left.": "Pemain keluar.",
    "Radio: no signal yet. Find the Bone Cave recording.": "Radio: belum ada sinyal. Cari rekaman Gua Tulang.",
    "Radio repaired. Rifle blueprint unlocked at a workbench.": "Radio diperbaiki. Blueprint senapan terbuka di meja kerja.",
    "Radio Tower repaired. Meteorites mapped.": "Menara Radio diperbaiki. Meteorit dipetakan.",
    "Recording found. Return to the Glade radio.": "Rekaman ditemukan. Kembali ke radio Glade.",
    "Repair needs 2 wood.": "Perbaikan butuh 2 kayu.",
    "Repair the Glade radio first.": "Perbaiki radio Glade dulu.",
    "Repair the radio first.": "Perbaiki radio dulu.",
    "Reviving partner... stay close!": "Menghidupkan rekan... tetap dekat!",
    "Rich vein! Double yield.": "Urat kaya! Hasil dua kali.",
    "Rockslide! Mind the falling stones!": "Longsor batu! Awas batu jatuh!",
    "Roof needs a foundation or shelter nearby.": "Atap butuh fondasi atau shelter di dekat sini.",
    "Save failed.": "Gagal menyimpan.",
    "Scavenged the nest: herb and fat.": "Menggeledah sarang: herba dan lemak.",
    "Shelter claimed as your respawn point.": "Shelter dijadikan titik respawn.",
    "Shot fired. No target hit.": "Tembakan dilepas. Tidak kena.",
    "Sleep vote sent.": "Vote tidur dikirim.",
    "Slipped free of the snowdrift.": "Lepas dari tumpukan salju.",
    "Snowstorm incoming. Fast travel disabled.": "Badai salju datang. Perjalanan cepat dimatikan.",
    "Something huge stirs at the Meteorites...": "Sesuatu besar bergerak di Meteorit...",
    "Stepped off the ladder.": "Turun dari tangga.",
    "Storm passed. Travel restored if safe.": "Badai lewat. Perjalanan pulih jika aman.",
    "Strike! Press Interact now!": "Serang! Tekan Interaksi sekarang!",
    "Struck by falling rock!": "Kejatuhan batu!",
    "Superior quality craft!": "Crafting kualitas unggul!",
    "Target down. Walk over the loot parcel.": "Target tumbang. Ambil paket jarahan.",
    "That meat was spoiled...": "Daging itu sudah basi...",
    "That wood is soaked. Dry it at a campfire.": "Kayu itu basah. Keringkan di api unggun.",
    "The fox trusts you now! It will follow you.": "Rubah kini percaya! Ia akan mengikutimu.",
    "The nest is empty for now.": "Sarang kosong untuk sekarang.",
    "The pack howls back!": "Kawanan membalas lolongan!",
    "Too close to an existing shelter.": "Terlalu dekat dengan shelter lain.",
    "Tools repaired.": "Alat diperbaiki.",
    "Tower repair needs 5 scrap.": "Perbaikan menara butuh 5 scrap.",
    "Tower signal restored.": "Sinyal menara pulih.",
    "Varied diet bonus.": "Bonus pola makan beragam.",
    "Visit the trading post at Hunter's Glade first.": "Kunjungi pos dagang di Hunter's Glade dulu.",
    "Wait for the ripple...": "Tunggu riaknya...",
    "Waypoint beacon set. Follow the arrow.": "Penanda arah dipasang. Ikuti panah.",
    "Waypoint cleared.": "Penanda dibersihkan.",
    "Withdrew everything from the chest.": "Semua isi peti diambil.",
    "You are DOWN! A partner must stay close for 3s to revive you.": "Kamu TUMBANG! Rekan harus dekat 3 detik untuk menghidupkanmu.",
    "You leapt clear of the slam!": "Kamu melompat lolos dari hantaman!",
    "You were revived by your partner!": "Kamu dihidupkan oleh rekanmu!",
    "You woke at your totem, weakened.": "Kamu terbangun di totem, lemah.",
    "Fast travel unavailable during a snowstorm.": "Perjalanan cepat tidak tersedia saat badai salju.",
    "Cannot fast travel during combat.": "Tidak bisa perjalanan cepat saat bertarung.",
    "Location not discovered.": "Lokasi belum ditemukan.",
    "Deposited supplies into the chest.": "Supply disimpan ke peti.",
    "Flashlight off.": "Senter padam.",
    "Photo mode off": "Mode foto padam.",
    "Door closed.": "Pintu ditutup.",
}

const NOTICE_RULES := [
    ["^Crops still growing \\((\\d+)/3\\)\\.$", "Tanaman masih tumbuh ({1}/3)."],
    ["^Day (\\d+) survived\\.$", "Hari {1} bertahan."],
    ["^Cave lock released \\((\\d+)/3\\)\\.$", "Kunci gua terbuka ({1}/3)."],
    ["^Chopping\\.\\.\\. \\((\\d+) hits left\\)$", "Menebang... ({1} pukulan lagi)"],
    ["^Barricade repaired \\((\\d+)/80\\)\\.(.*)$", "Barikade diperbaiki ({1}/80).{2}"],
    ["^Bought (.+) for (\\d+) scrap\\.$", "Membeli {1} seharga {2} scrap."],
    ["^Sold (.+) for (\\d+) scrap\\.$", "Menjual {1} seharga {2} scrap."],
    ["^Bounty complete! \\+(\\d+) scrap\\.$", "Bounty selesai! +{1} scrap."],
    ["^A fox snatched your (.+)!$", "Rubah mencuri {1}-mu!"],
    ["^Alarm bell: (.+) approaching base!$", "Lonceng alarm: {1} mendekati basis!"],
    ["^Player joined \\(id (\\d+)\\)\\.$", "Pemain bergabung (id {1})."],
    ["^Reconnecting\\.\\.\\. \\((\\d+) tries left\\)$", "Menyambung ulang... ({1} percobaan lagi)"],
    ["^Sleep vote: (\\d+) player\\(s\\) ready\\.$", "Vote tidur: {1} pemain siap."],
    ["^Spike trap hit a (.+)\\.$", "Perangkap duri mengenai {1}."],
    ["^The storm destroyed a (.+)\\.$", "Badai menghancurkan {1}."],
    ["^Some (.+) spoiled\\.$", "Sebagian {1} basi."],
    ["^Your (.+) broke! Repair it at a workbench\\.$", "{1}-mu rusak! Perbaiki di meja kerja."],
    ["^The fox edges closer\\.\\.\\. trust (\\d+)/100\\.$", "Rubah mendekat... kepercayaan {1}/100."],
    ["^You fed your dog\\. Trust: (\\d+)$", "Kamu memberi makan anjing. Kepercayaan: {1}"],
    ["^You slept until morning \\((.+)\\)\\.$", "Kamu tidur sampai pagi ({1})."],
    ["^You step (.+) the cave gate\\.$", "Kamu {1} gerbang gua."],
    ["^Hit by (.+)$", "Terkena {1}"],
    ["^Need the (.+) blueprint \\(search the Meteorites\\)\\.$", "Butuh blueprint {1} (cari di Meteorit)."],
    ["^Need a (.+)$", "Butuh {1}"],
    ["^Dog scouts (.+)\\.$", "Anjing mengintai {1}."],
    ["^You were kicked: (.+)$", "Kamu dikeluarkan: {1}"],
    ["^Fast traveled to (.+)\\.$", "Perjalanan cepat ke {1}."],
    ["^Discovered: (.+)$", "Ditemukan: {1}"],
    ["^Built: (.+)$", "Dibangun: {1}"],
    ["^Crafted: (.+)$", "Dibuat: {1}"],
    ["^Crafting queued: (.+)$", "Antrean crafting: {1}"],
    ["^Collected (.+)\\.$", "Mengumpulkan {1}."],
    ["^Character: (.+)$", "Karakter: {1}"],
    ["^Skill increased: (.+)$", "Skill meningkat: {1}"],
    ["^Setting updated: (.+)$", "Pengaturan diperbarui: {1}"],
    ["^Language: (.+)$", "Bahasa: {1}"],
    ["^Locked: (.+)$", "Terkunci: {1}"],
    ["^Weather changes: (.+)$", "Cuaca berubah: {1}"],
]

func _compass_letter(key: String) -> String:
    if set_language != "id":
        return key
    return str({"N": "U", "E": "T", "S": "S", "W": "B"}.get(key, key))

func _localize_notice(text: String) -> String:
    if set_language != "id":
        return text
    if NOTICE_ID.has(text):
        return str(NOTICE_ID[text])
    for rule_v in NOTICE_RULES:
        var rule: Array = rule_v
        var re := RegEx.new()
        if re.compile(str(rule[0])) != OK:
            continue
        var m := re.search(text)
        if m == null:
            continue
        var out: String = str(rule[1])
        for gi in range(1, m.get_group_count() + 1):
            out = out.replace("{%d}" % gi, m.get_string(gi))
        return out
    return text

func _show_loading_overlay() -> void:
    loading_layer = CanvasLayer.new()
    loading_layer.layer = 9
    add_child(loading_layer)
    var dim := ColorRect.new()
    dim.color = Color(0.04, 0.07, 0.11, 1.0)
    dim.set_anchors_preset(Control.PRESET_FULL_RECT)
    dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
    loading_layer.add_child(dim)
    var load_box := _make_center_box(loading_layer)
    var title := _make_label(load_box, "FROSTBOUND 3D", Vector2(180.0, 150.0), Vector2(600.0, 60.0), 40, Color(0.92, 0.96, 1.0))
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    loading_phase_label = _make_label(load_box, _tr("load_terrain"), Vector2(280.0, 300.0), Vector2(400.0, 30.0), 17, Color(0.85, 0.92, 1.0))
    loading_phase_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    loading_bar = ProgressBar.new()
    loading_bar.position = Vector2(280.0, 345.0)
    loading_bar.size = Vector2(400.0, 18.0)
    loading_bar.min_value = 0.0
    loading_bar.max_value = 100.0
    loading_bar.value = 0.0
    loading_bar.show_percentage = false
    load_box.add_child(loading_bar)
    var tip := _make_label(load_box, _tr("load_tip"), Vector2(180.0, 470.0), Vector2(600.0, 24.0), 14, Color(0.70, 0.82, 0.95, 0.9))
    tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    var abort_btn := _make_button(_tr("load_abort"), load_box, Vector2(110.0, 36.0))
    abort_btn.position = Vector2(425.0, 395.0)
    abort_btn.pressed.connect(func() -> void: loading_abort = true)

func _hide_loading_overlay() -> void:
    if loading_layer != null:
        loading_layer.queue_free()
        loading_layer = null

func _create_flow_ui() -> void:
    cutscene_layer = CanvasLayer.new()
    cutscene_layer.layer = 7
    add_child(cutscene_layer)
    cutscene_bar_top = ColorRect.new()
    cutscene_bar_top.color = Color(0.0, 0.0, 0.0, 1.0)
    cutscene_bar_top.position = Vector2(0.0, 0.0)
    cutscene_bar_top.size = Vector2(960.0, 56.0)
    cutscene_bar_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
    cutscene_layer.add_child(cutscene_bar_top)
    cutscene_bar_bottom = ColorRect.new()
    cutscene_bar_bottom.color = Color(0.0, 0.0, 0.0, 1.0)
    cutscene_bar_bottom.position = Vector2(0.0, 484.0)
    cutscene_bar_bottom.size = Vector2(960.0, 56.0)
    cutscene_bar_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
    cutscene_layer.add_child(cutscene_bar_bottom)
    var cut_box := _make_center_box(cutscene_layer)
    cutscene_subtitle = _make_label(cut_box, "", Vector2(130.0, 498.0), Vector2(700.0, 30.0), 17, Color(0.95, 0.97, 1.0))
    cutscene_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    var skip_btn := _make_button(_tr("skip"), cut_box, Vector2(100.0, 34.0))
    skip_btn.position = Vector2(838.0, 496.0)
    skip_btn.pressed.connect(func() -> void: _end_cutscene())
    cutscene_layer.visible = false
    menu_layer = CanvasLayer.new()
    menu_layer.layer = 8
    add_child(menu_layer)
    var dim := ColorRect.new()
    dim.color = Color(0.03, 0.05, 0.09, 0.68)
    dim.set_anchors_preset(Control.PRESET_FULL_RECT)
    menu_layer.add_child(dim)
    var menu_box := _make_center_box(menu_layer)
    var title := _make_label(menu_box, "FROSTBOUND 3D", Vector2(180.0, 84.0), Vector2(600.0, 56.0), 38, Color(0.94, 0.97, 1.0))
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    var subtitle := _make_label(menu_box, _tr("menu_subtitle"), Vector2(280.0, 142.0), Vector2(400.0, 24.0), 15, Color(0.78, 0.88, 0.98, 0.95))
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    var menu_vbox := VBoxContainer.new()
    menu_vbox.position = Vector2(380.0, 196.0)
    menu_vbox.add_theme_constant_override("separation", 10)
    menu_box.add_child(menu_vbox)
    menu_continue_btn = _make_button(_tr("menu_continue"), menu_vbox, Vector2(200.0, 46.0))
    menu_continue_btn.pressed.connect(func() -> void: _menu_continue())
    var new_btn := _make_button(_tr("menu_new"), menu_vbox, Vector2(200.0, 46.0))
    new_btn.pressed.connect(func() -> void: _menu_new_survival())
    var host_btn := _make_button(_tr("menu_host"), menu_vbox, Vector2(200.0, 46.0))
    host_btn.pressed.connect(func() -> void: _menu_host())
    var join_btn := _make_button(_tr("menu_join"), menu_vbox, Vector2(200.0, 46.0))
    join_btn.pressed.connect(func() -> void: _menu_join())
    var settings_btn := _make_button(_tr("menu_settings"), menu_vbox, Vector2(200.0, 46.0))
    settings_btn.pressed.connect(func() -> void: _menu_settings())
    var credits_btn := _make_button(_tr("menu_credits"), menu_vbox, Vector2(200.0, 46.0))
    credits_btn.pressed.connect(func() -> void: _menu_credits())
    var exit_btn := _make_button(_tr("menu_exit"), menu_vbox, Vector2(200.0, 46.0))
    exit_btn.pressed.connect(func() -> void: get_tree().quit())
    _refresh_main_menu()

func _refresh_main_menu() -> void:
    if menu_continue_btn != null:
        menu_continue_btn.visible = FileAccess.file_exists("user://frostbound3d.cfg")

func _enter_main_menu() -> void:
    hide_panel()
    _player_drive_anim("Idle")
    flow_state = "menu"
    game_state = "menu"
    if ui_layer != null:
        ui_layer.visible = false
    if menu_layer != null:
        menu_layer.visible = true
    _refresh_main_menu()

func _enter_gameplay() -> void:
    flow_state = "gameplay"
    if menu_layer != null:
        menu_layer.visible = false
    if ui_layer != null:
        ui_layer.visible = true
    game_state = "playing"

func _menu_new_survival() -> void:
    _reset_run()
    _enter_gameplay()
    if not seen_intro:
        _start_cutscene()

func _menu_continue() -> void:
    if load_game():
        _enter_gameplay()

func _menu_host() -> void:
    if _mp_host():
        _open_lobby()

func _menu_join() -> void:
    _open_lobby()

func _menu_settings() -> void:
    if menu_layer != null:
        menu_layer.visible = false
    if ui_layer != null:
        ui_layer.visible = true
    show_panel("settings")

func _menu_credits() -> void:
    if menu_layer != null:
        menu_layer.visible = false
    if ui_layer != null:
        ui_layer.visible = true
    show_panel("credits")

func _open_lobby() -> void:
    flow_state = "lobby"
    if menu_layer != null:
        menu_layer.visible = false
    if ui_layer != null:
        ui_layer.visible = true
    show_panel("mp")

func _back_to_main_menu() -> void:
    if mp_mode != "off":
        _mp_stop()
    _enter_main_menu()

func _mp_host_start() -> void:
    _rpc_force_start.rpc()
    _enter_gameplay()

@rpc("any_peer", "reliable")
func _rpc_force_start() -> void:
    _enter_gameplay()

func _start_cutscene(custom_lines: Array = [], chapter_id: String = "intro") -> void:
    if bool(cutscene_seen.get(chapter_id, false)):
        if chapter_id == "ending" and pending_win:
            pending_win = false
            _show_end(true)
        return
    cutscene_active = true
    cutscene_chapter_id = chapter_id
    cutscene_lines = custom_lines if not custom_lines.is_empty() else ["cut_1", "cut_2", "cut_3"]
    cutscene_idx = 0
    cutscene_t = 0.0
    if cutscene_layer != null:
        cutscene_layer.visible = true
    if cutscene_subtitle != null:
        cutscene_subtitle.text = _tr(str(cutscene_lines[0]))

func _end_cutscene() -> void:
    if not cutscene_active:
        return
    cutscene_active = false
    if cutscene_chapter_id == "intro":
        seen_intro = true
    if cutscene_chapter_id != "":
        cutscene_seen[cutscene_chapter_id] = true
    if cutscene_layer != null:
        cutscene_layer.visible = false
    _save_settings()
    if pending_win:
        pending_win = false
        _show_end(true)

func _update_cutscene(delta: float) -> void:
    if not cutscene_active:
        return
    cutscene_t += delta
    var skip_now := Input.is_key_pressed(KEY_E)
    if skip_now and not cutscene_key_prev:
        _end_cutscene()
        return
    cutscene_key_prev = skip_now
    if cutscene_t >= 4.0:
        cutscene_t = 0.0
        cutscene_idx += 1
        if cutscene_idx >= cutscene_lines.size():
            _end_cutscene()
        elif cutscene_subtitle != null:
            cutscene_subtitle.text = _tr(str(cutscene_lines[cutscene_idx]))

func _create_worldmap_ui() -> void:
    worldmap_viewport = SubViewport.new()
    worldmap_viewport.size = Vector2i(700, 380)
    worldmap_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
    add_child(worldmap_viewport)
    worldmap_camera = Camera3D.new()
    worldmap_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    worldmap_camera.far = 300.0
    worldmap_camera.current = true
    worldmap_viewport.add_child(worldmap_camera)
    worldmap_panel = _panel_style(ui_layer, Vector2(100.0, 64.0), Vector2(760.0, 506.0))
    worldmap_panel.visible = false
    var vbox := VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 8)
    worldmap_panel.add_child(vbox)
    var title := Label.new()
    title.text = _tr("worldmap_title")
    title.add_theme_font_size_override("font_size", 20)
    title.add_theme_color_override("font_color", COL_TEXT)
    vbox.add_child(title)
    wm_map_control = Control.new()
    wm_map_control.custom_minimum_size = Vector2(736.0, 380.0)
    wm_map_control.size = Vector2(736.0, 380.0)
    vbox.add_child(wm_map_control)
    var map_tex := TextureRect.new()
    map_tex.texture = worldmap_viewport.get_texture()
    map_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
    map_tex.stretch_mode = TextureRect.STRETCH_SCALE
    map_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
    wm_map_control.add_child(map_tex)
    wm_map_control.gui_input.connect(_on_worldmap_input)
    var map_info_row := HBoxContainer.new()
    map_info_row.add_theme_constant_override("separation", 8)
    vbox.add_child(map_info_row)
    var legend := Label.new()
    legend.text = _tr("map_legend")
    legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    legend.add_theme_font_size_override("font_size", 12)
    map_info_row.add_child(legend)
    var scale_label := Label.new()
    scale_label.name = "MapScaleLabel"
    scale_label.text = _tr("map_scale")
    scale_label.add_theme_font_size_override("font_size", 12)
    map_info_row.add_child(scale_label)
    var map_mode_label := Label.new()
    map_mode_label.text = _tr("map_personal")
    map_mode_label.add_theme_font_size_override("font_size", 12)
    map_info_row.add_child(map_mode_label)
    var btn_row := HBoxContainer.new()
    btn_row.add_theme_constant_override("separation", 8)
    vbox.add_child(btn_row)
    var zoom_in_btn := _make_button(_tr("zoom_in"), btn_row, Vector2(120.0, 38.0))
    zoom_in_btn.pressed.connect(func() -> void: wm_zoom = clampf(wm_zoom * 0.75, 24.0, float(WORLD_WIDTH_X)))
    var zoom_out_btn := _make_button(_tr("zoom_out"), btn_row, Vector2(120.0, 38.0))
    zoom_out_btn.pressed.connect(func() -> void: wm_zoom = clampf(wm_zoom * 1.3, 24.0, float(WORLD_WIDTH_X)))
    var reset_btn := _make_button(_tr("reset_view"), btn_row, Vector2(120.0, 38.0))
    reset_btn.pressed.connect(func() -> void: wm_center = Vector2(player.position.x, player.position.z); wm_zoom = 70.0)
    var travel_btn := _make_button(_tr("fast_travel"), btn_row, Vector2(150.0, 38.0))
    travel_btn.pressed.connect(func() -> void: _close_worldmap(); show_panel("map"))
    var close_btn := _make_button(_tr("close"), btn_row, Vector2(120.0, 38.0))
    close_btn.pressed.connect(func() -> void: _close_worldmap())

func _worldmap_marker(key: String, color: Color, sz: float) -> ColorRect:
    if wm_markers.has(key):
        return wm_markers[key] as ColorRect
    var m := ColorRect.new()
    m.size = Vector2(sz, sz)
    m.pivot_offset = Vector2(sz * 0.5, sz * 0.5)
    m.rotation = PI * 0.25
    m.color = color
    m.mouse_filter = Control.MOUSE_FILTER_IGNORE
    wm_map_control.add_child(m)
    wm_markers[key] = m
    return m

func _open_worldmap() -> void:
    if flow_state != "gameplay" or player == null:
        return
    worldmap_open = true
    wm_center = Vector2(player.position.x, player.position.z)
    wm_zoom = 70.0
    worldmap_panel.visible = true
    _reveal_explored_around(player.position)
    _update_worldmap()

func _close_worldmap() -> void:
    worldmap_open = false
    if worldmap_panel != null:
        worldmap_panel.visible = false

func _on_worldmap_input(event: InputEvent) -> void:
    var scale_w := wm_zoom / 380.0
    if event is InputEventMouseMotion:
        var mm := event as InputEventMouseMotion
        if mm.button_mask & MOUSE_BUTTON_MASK_LEFT:
            wm_center.x = clampf(wm_center.x - mm.relative.x * scale_w, WORLD_MIN_X, WORLD_MAX_X)
            wm_center.y = clampf(wm_center.y - mm.relative.y * scale_w, WORLD_MIN_Z, WORLD_MAX_Z)
    elif event is InputEventScreenDrag:
        var sd := event as InputEventScreenDrag
        if sd.finger_id == 0 or sd.index == 0:
            wm_center.x = clampf(wm_center.x - sd.relative.x * scale_w, WORLD_MIN_X, WORLD_MAX_X)
            wm_center.y = clampf(wm_center.y - sd.relative.y * scale_w, WORLD_MIN_Z, WORLD_MAX_Z)
    elif event is InputEventMouseButton:
        var mb := event as InputEventMouseButton
        if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
            wm_zoom = clampf(wm_zoom * 0.82, 24.0, float(WORLD_WIDTH_X))
        elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            wm_zoom = clampf(wm_zoom * 1.22, 24.0, float(WORLD_WIDTH_X))
    elif event is InputEventMagnifyGesture:
        var mg := event as InputEventMagnifyGesture
        wm_zoom = clampf(wm_zoom / maxf(0.1, mg.factor), 24.0, float(WORLD_WIDTH_X))
    elif event is InputEventPanGesture:
        var pg := event as InputEventPanGesture
        wm_center.x = clampf(wm_center.x - pg.delta.x * scale_w, WORLD_MIN_X, WORLD_MAX_X)
        wm_center.y = clampf(wm_center.y - pg.delta.y * scale_w, WORLD_MIN_Z, WORLD_MAX_Z)

func _fog_cell_coord(pos_xz: Vector2) -> Vector2i:
    var u := clampf((pos_xz.x - WORLD_MIN_X) / WORLD_WIDTH_X, 0.0, 0.99999)
    var v := clampf((pos_xz.y - WORLD_MIN_Z) / WORLD_WIDTH_Z, 0.0, 0.99999)
    return Vector2i(floori(u * MAP_FOG_COLS), floori(v * MAP_FOG_ROWS))

func _fog_cell_key(cell: Vector2i) -> String:
    return "%d_%d" % [cell.x, cell.y]

func _is_explored_world_pos(pos_xz: Vector2) -> bool:
    if pos_xz.x < WORLD_MIN_X or pos_xz.x > WORLD_MAX_X or pos_xz.y < WORLD_MIN_Z or pos_xz.y > WORLD_MAX_Z:
        return false
    return explored_cells.has(_fog_cell_key(_fog_cell_coord(pos_xz)))

func _reveal_explored_around(location: Vector3) -> void:
    var p2 := Vector2(location.x, location.z)
    var moved := explored_last_reveal_pos.distance_to(location) > 12.0
    if not moved:
        return
    explored_last_reveal_pos = location
    # Reveal cells overlapping a circle; samples make partial cells reveal gradually enough, no hidden secrets auto-revealed.
    var samples := 16
    var cell_w := WORLD_WIDTH_X / float(MAP_FOG_COLS)
    var cell_h := WORLD_WIDTH_Z / float(MAP_FOG_ROWS)
    var scan_r := maxf(map_reveal_radius_m, minf(cell_w, cell_h))
    var cell_radius_x := int(ceil(scan_r / cell_w)) + 1
    var cell_radius_z := int(ceil(scan_r / cell_h)) + 1
    var center_cell := _fog_cell_coord(p2)
    for iz in range(maxi(0, center_cell.y - cell_radius_z), mini(MAP_FOG_ROWS - 1, center_cell.y + cell_radius_z) + 1):
        for ix in range(maxi(0, center_cell.x - cell_radius_x), mini(MAP_FOG_COLS - 1, center_cell.x + cell_radius_x) + 1):
            var cell_min := Vector2(WORLD_MIN_X + cell_w * float(ix), WORLD_MIN_Z + cell_h * float(iz))
            var cell_center := cell_min + Vector2(cell_w, cell_h) * 0.5
            if cell_center.distance_to(p2) > map_reveal_radius_m + minf(cell_w, cell_h) * 0.35:
                continue
            explored_cells[_fog_cell_key(Vector2i(ix, iz))] = true
    explored_cells[_fog_cell_key(center_cell)] = true

func _map_biome_color(p2: Vector2) -> Color:
    match _biome_at(p2.x, p2.y):
        "snowy_forest": return Color(0.23, 0.38, 0.36)
        "open_snow": return Color(0.82, 0.88, 0.95)
        "mountain": return Color(0.50, 0.55, 0.65)
        "valley": return Color(0.54, 0.66, 0.75)
        "frozen_lake": return Color(0.42, 0.68, 0.92)
        "windy_plains": return Color(0.88, 0.90, 0.96)
        _: return Color(0.75, 0.82, 0.90)

func _render_world_map(rect_w: int, rect_h: int) -> Texture2D:
    var img := Image.create(rect_w, rect_h, false, Image.FORMAT_RGB8)
    var view_w: float = wm_zoom * (float(rect_w) / float(rect_h))
    var view_h: float = wm_zoom
    var world_center_x := clampf(wm_center.x, WORLD_MIN_X, WORLD_MAX_X)
    var world_center_z := clampf(wm_center.y, WORLD_MIN_Z, WORLD_MAX_Z)
    var left := world_center_x - view_w * 0.5
    var top := world_center_z - view_h * 0.5
    var inside_world_color := Color(0.05, 0.09, 0.13)
    for py in range(rect_h):
        for px in range(rect_w):
            var wx := left + (float(px) + 0.5) / float(rect_w) * view_w
            var wz := top + (float(py) + 0.5) / float(rect_h) * view_h
            var p2 := Vector2(wx, wz)
            var output_color := inside_world_color
            if wx >= WORLD_MIN_X and wx <= WORLD_MAX_X and wz >= WORLD_MIN_Z and wz <= WORLD_MAX_Z:
                if _is_explored_world_pos(p2):
                    output_color = _map_biome_color(p2)
                    # Relief shading from real ground_y, not decorative invented terrain.
                    var east_h := ground_y(minf(WORLD_MAX_X, wx + 4.0), wz)
                    var west_h := ground_y(maxf(WORLD_MIN_X, wx - 4.0), wz)
                    var north_h := ground_y(wx, maxf(WORLD_MIN_Z, wz - 4.0))
                    var south_h := ground_y(wx, minf(WORLD_MAX_Z, wz + 4.0))
                    var relief := clampf(0.5 + ((west_h - east_h) + (north_h - south_h)) * 0.18, 0.45, 1.25)
                    output_color = output_color * relief
                    # Water / frozen water and roads / paths from actual world rules where inexpensive.
                    if _biome_at(wx, wz) == "frozen_lake":
                        output_color = output_color.lerp(Color(0.55, 0.78, 0.95), 0.45)
                    var path_pairs := [[Vector2(0.0, 4.0), Vector2(-49.0, -41.0)], [Vector2(0.0, 4.0), Vector2(49.0, -35.0)], [Vector2(0.0, 4.0), Vector2(41.0, 49.0)], [Vector2(0.0, 4.0), Vector2(-44.0, 44.0)]]
                    for pair_v in path_pairs:
                        var pair: Array = pair_v
                        if _distance_to_segment(p2, pair[0], pair[1]) < maxf(1.8, view_w / float(rect_w) * 0.35):
                            output_color = output_color.lerp(Color(0.55, 0.58, 0.62), 0.55)
                    # Built map data: known buildings only; do not reveal unknown/secret content.
                    for built_v in built_objects:
                        var built: Dictionary = built_v
                        var bpos: Vector3 = built["pos"]
                        if Vector2(bpos.x - wx, bpos.z - wz).length() < maxf(2.0, view_w / float(rect_w) * 1.5):
                            output_color = output_color.lerp(Color(0.95, 0.55, 0.22), 0.65)
                else:
                    output_color = inside_world_color
            img.set_pixel(px, py, output_color)
    return ImageTexture.create_from_image(img)

func _update_worldmap() -> void:
    if not worldmap_open or wm_map_control == null or player == null:
        return
    var rect_w := 736
    var rect_h := 380
    var view_w: float = wm_zoom * (float(rect_w) / float(rect_h))
    var view_h: float = wm_zoom
    var left := wm_center.x - view_w * 0.5
    var top := wm_center.y - view_h * 0.5
    var entries: Array = []
    entries.append({"key": "player", "x": player.position.x, "z": player.position.z, "color": Color(0.95, 0.30, 0.22), "size": 13.0, "kind": "personal", "label": "player", "stale": false})
    for zone_v in zones:
        var zone: Dictionary = zone_v
        var zpos: Vector3 = zone["pos"]
        var zid := str(zone["id"])
        if bool(zone["discovered"]) and _is_explored_world_pos(Vector2(zpos.x, zpos.z)):
            entries.append({"key": "zone_" + zid, "x": zpos.x, "z": zpos.z, "color": Color(0.95, 0.55, 0.22), "size": 10.0, "kind": "mission", "label": _zone_name(zid, str(zone["name"])), "stale": false})
    var obj_zone := _objective_zone_id()
    if obj_zone != "":
        var op: Vector3 = _zone_pos(obj_zone)
        var obj_zone_discovered := false
        for zone_check_v in zones:
            var zone_check: Dictionary = zone_check_v
            if str(zone_check["id"]) == obj_zone and bool(zone_check["discovered"]):
                obj_zone_discovered = true
        if obj_zone_discovered and _is_explored_world_pos(Vector2(op.x, op.z)):
            entries.append({"key": "objective", "x": op.x, "z": op.z, "color": Color(1.0, 0.85, 0.30), "size": 13.0, "kind": "mission", "label": _tr("objective"), "stale": false})
    if waypoint_on:
        entries.append({"key": "waypoint", "x": waypoint_pos.x, "z": waypoint_pos.z, "color": Color(0.45, 1.0, 0.55), "size": 11.0, "kind": "personal", "label": _tr("waypoint"), "stale": false})
    var shelter_i := 0
    for built_v in built_objects:
        var built_s: Dictionary = built_v
        if str(built_s.get("id", "")) == "shelter":
            var sp2: Vector3 = built_s["pos"]
            entries.append({"key": "shelter_%d" % shelter_i, "x": sp2.x, "z": sp2.z, "color": Color(0.35, 0.75, 1.0), "size": 10.0, "kind": "personal", "label": _tr("title_shelter") if TRANSLATIONS.has("title_shelter") else "Shelter", "stale": false})
            shelter_i += 1
    for ping_v in ping_markers:
        var ping: Dictionary = ping_v
        var pnode: Node3D = ping["node"]
        if pnode != null and is_instance_valid(pnode):
            entries.append({"key": "ping_%d" % entries.size(), "x": pnode.position.x, "z": pnode.position.z, "color": Color(0.55, 0.90, 1.0), "size": 9.0, "kind": "team", "label": _tr("ping_placed") if TRANSLATIONS.has("ping_placed") else "Ping", "stale": false})
    # Remote partner marker + honest stale/disconnected state; disjoint areas aren't required to render each other's scenery.
    if remote_peer_id != 0 or (remote_avatar != null and is_instance_valid(remote_avatar) and remote_avatar.visible):
        var rx := remote_pos.x
        var rz := remote_pos.z
        if remote_avatar != null and is_instance_valid(remote_avatar):
            rx = remote_avatar.position.x
            rz = remote_avatar.position.z
        entries.append({"key": "remote_partner", "x": rx, "z": rz, "color": Color(0.65, 0.95, 1.0), "size": 12.0, "kind": "team", "label": "Player 2", "stale": remote_down or not bool(remote_peer_id), "stale_frames": 0})
    if wm_map_control.get_child_count() > 0 and wm_map_control.get_child(0) is TextureRect:
        (wm_map_control.get_child(0) as TextureRect).texture = _render_world_map(rect_w, rect_h)
    for e_v in entries:
        var e: Dictionary = e_v
        var mk := _worldmap_marker(str(e["key"]), e["color"], float(e["size"]))
        var mx := (float(e["x"]) - left) / view_w * rect_w
        var mz := (float(e["z"]) - top) / view_h * rect_h
        var msize := float(e["size"])
        var inside := mx >= -20.0 and mx <= rect_w + 20.0 and mz >= -20.0 and mz <= rect_h + 20.0
        mk.position = Vector2(mx - msize * 0.5, mz - msize * 0.5)
        mk.visible = inside
        if mk is ColorRect and bool(e.get("stale", false)):
            (mk as ColorRect).modulate = Color(1.0, 1.0, 1.0, 0.45)
        elif mk is ColorRect:
            (mk as ColorRect).modulate = Color(1.0, 1.0, 1.0, 1.0)
    # Hide stale markers created by previous frames whose entries disappeared.
    var live_keys := {}
    for e_v2 in entries:
        var e2: Dictionary = e_v2
        live_keys[str(e2["key"])] = true
    for marker_key in wm_markers.keys():
        if not live_keys.has(str(marker_key)) and str(marker_key) != "player":
            var stale_mk: Control = wm_markers[marker_key]
            if stale_mk != null and is_instance_valid(stale_mk):
                stale_mk.visible = false


func _point_in_ui_exclusive(pos: Vector2) -> bool:
    if panel != null and panel.visible and panel.get_global_rect().has_point(pos):
        return true
    if worldmap_open and worldmap_panel != null and worldmap_panel.get_global_rect().has_point(pos):
        return true
    if radial_panel != null and radial_panel.visible and radial_panel.get_global_rect().has_point(pos):
        return true
    for tc_v in touch_controls:
        var tc := tc_v as Control
        if tc != null and is_instance_valid(tc) and tc.visible and tc.get_global_rect().has_point(pos):
            return true
    for slot_v in hotbar_slots:
        var btn: Button = slot_v["button"]
        if btn != null and is_instance_valid(btn) and btn.get_global_rect().has_point(pos):
            return true
    if minimap_panel != null and minimap_panel.get_global_rect().has_point(pos):
        return true
    return false

func _setup_audio_buses() -> void:
    for bus_name in ["Music", "SFX"]:
        if AudioServer.get_bus_index(bus_name) == -1:
            AudioServer.add_bus()
            AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)

func _apply_audio_volumes() -> void:
    if audio_player != null:
        audio_player.volume_db = -14.0 + set_sfx_vol_db

func _cycle_language() -> void:
    set_language = "en" if set_language == "id" else "id"
    _save_settings()
    _apply_language_live()
    notify("Language: " + set_language.to_upper())

func _apply_language_live() -> void:
    if menu_layer != null:
        _retranslate_static(menu_layer)
    for letter_v in compass_letters.keys():
        var lbl := compass_letters[letter_v] as Label
        if lbl != null:
            lbl.text = _compass_letter(str(letter_v))
    if world != null:
        for regional_label_v in world.find_children("RegionalLandmarkLabel_*", "Label3D", true, false):
            var regional_label := regional_label_v as Label3D
            if regional_label == null:
                continue
            var landmark_id := regional_label.name.substr("RegionalLandmarkLabel_".length())
            var landmark_name := ""
            for landmark_v in REGIONAL_LANDMARKS:
                var landmark: Dictionary = landmark_v
                if str(landmark["id"]) == landmark_id:
                    landmark_name = str(landmark["name"])
                    break
            regional_label.text = _regional_name(landmark_id, landmark_name)
    if cutscene_layer != null and cutscene_active:
        _retranslate_static(cutscene_layer)
        if cutscene_subtitle != null and cutscene_idx < cutscene_lines.size():
            cutscene_subtitle.text = _tr(str(cutscene_lines[cutscene_idx]))
    if panel != null and panel.visible:
        refresh_panel()
    if message_label != null and message_timer > 0.0 and last_notice_raw != "":
        message_label.text = _localize_notice(last_notice_raw)
    _update_hud(true)

func _retranslate_static(root: Node) -> void:
    for child in root.get_children():
        if child is Button or child is Label:
            var txt := str((child as Control).get("text"))
            for key_v in TRANSLATIONS.keys():
                var entry: Dictionary = TRANSLATIONS[key_v]
                if str(entry.get("en", "")) == txt or str(entry.get("id", "")) == txt:
                    (child as Control).set("text", _tr(str(key_v)))
                    break
        _retranslate_static(child)

func _add_group_header(text: String) -> void:
    var hdr := _add_panel_button(text, func() -> void: pass, true)
    hdr.modulate = Color(0.72, 0.84, 1.0, 0.95)

func _cycle_music_vol() -> void:
    set_music_vol_db = -6.0 if set_music_vol_db == 0.0 else (-12.0 if set_music_vol_db == -6.0 else 0.0)
    _save_settings()
    if panel != null and panel.visible:
        refresh_panel()

func _cycle_sfx_vol() -> void:
    set_sfx_vol_db = -6.0 if set_sfx_vol_db == 0.0 else (-12.0 if set_sfx_vol_db == -6.0 else 0.0)
    _apply_audio_volumes()
    _save_settings()
    if panel != null and panel.visible:
        refresh_panel()

func _settings_back() -> void:
    if flow_state == "gameplay":
        show_panel("menu")
    else:
        _back_to_main_menu()

func _reset_settings_category(cat: String) -> void:
    match cat:
        "graphics":
            _set_quality("low" if OS.has_feature("android") else "medium")
            set_auto_perf = true
        "audio":
            set_music_vol_db = 0.0
            set_sfx_vol_db = 0.0
            set_dynamic_music = true
            _apply_audio_volumes()
        "controls":
            set_sensitivity = 1.0
            set_invert_y = false
            set_haptics = true
        "gameplay":
            set_tips_enabled = true
            set_autosave_enabled = true
        "accessibility":
            set_high_contrast = false
            set_big_touch = false
            set_reduce_flashing = false
        "display":
            set_language = "id"
        "all":
            _reset_settings_category("graphics")
            _reset_settings_category("audio")
            _reset_settings_category("controls")
            _reset_settings_category("gameplay")
            _reset_settings_category("accessibility")
            _reset_settings_category("display")
    _save_settings()
    _apply_accessibility()
    notify(_tr("set_saved"))
    if panel != null and panel.visible:
        refresh_panel()

func _toggle_objective_pin() -> void:
    objective_pinned = not objective_pinned
    if objective_panel_node != null:
        objective_panel_node.visible = objective_pinned

func _optimize_shadows() -> void:
    var keep_roots: Array = []
    if player != null:
        keep_roots.append(player)
    if dog != null:
        keep_roots.append(dog)
    for e_v in enemies:
        keep_roots.append(e_v["node"])
    for w_v in wildlife:
        var wnode_keep: Node3D = w_v["node"]
        if is_instance_valid(wnode_keep):
            keep_roots.append(wnode_keep)
    var stack_s: Array = [world]
    while not stack_s.is_empty():
        var n: Node = stack_s.pop_back()
        for c in n.get_children():
            stack_s.append(c)
        if n is MeshInstance3D:
            var mi := n as MeshInstance3D
            if str(n.name).begins_with("SnowTerrain"):
                mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                continue
            var keep := false
            var anc: Node = n
            while anc != null and not keep:
                if keep_roots.has(anc):
                    keep = true
                    break
                anc = anc.get_parent()
            if keep or mi.mesh == null:
                continue
            var aabb := mi.mesh.get_aabb()
            if maxf(aabb.size.x, maxf(aabb.size.y, aabb.size.z)) < 1.5:
                mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _update_highlight() -> void:
    if highlight_ring == null:
        highlight_ring = MeshInstance3D.new()
        var tm := TorusMesh.new()
        tm.inner_radius = 0.42
        tm.outer_radius = 0.56
        tm.rings = 24
        tm.ring_segments = 8
        tm.material = material_for(Color(1.0, 0.78, 0.30), 0.4, 0.0, 1.8)
        highlight_ring.mesh = tm
        highlight_ring.visible = false
        world.add_child(highlight_ring)
    var best_pos := Vector3.ZERO
    var best_d := 2.6
    var found := false
    for res_v in resources:
        var res: Dictionary = res_v
        if not bool(res["active"]):
            continue
        var rp: Vector3 = res["pos"]
        var rd := player.position.distance_to(rp)
        if rd < best_d:
            best_d = rd
            best_pos = rp
            found = true
    highlight_ring.visible = found and game_state == "playing"
    if found:
        var pulse := 1.0 + sin(elapsed * 6.0) * 0.12
        highlight_ring.scale = Vector3(pulse, 1.0, pulse)
        highlight_ring.position = Vector3(best_pos.x, ground_y(best_pos.x, best_pos.z) + 0.08, best_pos.z)

func _update_preview() -> void:
    if preview_viewport == null or preview_camera == null or player == null:
        return
    var active := panel != null and panel.visible and panel_mode == "character"
    preview_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if active else SubViewport.UPDATE_DISABLED
    if not active:
        return
    var cam_pos := player.position + player_facing * 4.3 + Vector3(0.0, 1.55 + jump_y, 0.0)
    cam_pos.y = maxf(cam_pos.y, ground_y(cam_pos.x, cam_pos.z) + 1.1)
    preview_camera.global_position = cam_pos
    preview_camera.look_at(player.position + Vector3(0.0, 1.35 + jump_y, 0.0), Vector3.UP)

func _update_social_fx(delta: float) -> void:
    # Per-client smooth remote rendering + stale/disconnected honesty; server filters relevance.
    for remote_key_v in remote_avatars.keys():
        var remote_key := str(remote_key_v)
        var remote_node: Node3D = remote_avatars[remote_key]
        if remote_node == null or not is_instance_valid(remote_node):
            remote_avatars.erase(remote_key)
            continue
        var rec: Dictionary = mp_remote_positions.get(remote_key, {})
        if rec.is_empty():
            continue
        var target_pos: Vector3 = rec.get("pos", remote_node.position)
        var render_pos := Vector3(target_pos.x, ground_y(target_pos.x, target_pos.z), target_pos.z)
        remote_node.position = remote_node.position.lerp(render_pos, minf(1.0, delta * 10.0))
        var anim_name := str(rec.get("anim", "Idle"))
        if anim_name == "Walk" or anim_name == "Run":
            remote_node.position.y = render_pos.y + absf(sin(elapsed * (12.0 if anim_name == "Run" else 8.0))) * 0.045
        else:
            remote_node.position.y = render_pos.y
        var face_v: Vector3 = rec.get("facing", Vector3(0.0,0.0,-1.0))
        if face_v.length() > 0.05:
            remote_node.rotation.y = lerp_angle(remote_node.rotation.y, atan2(face_v.x, face_v.z), minf(1.0, delta * 10.0))
        rec["stale"] = elapsed - float(rec.get("last_update", elapsed)) > 3.0
        remote_node.modulate = Color(1.0,1.0,1.0,0.45) if bool(rec.get("stale", false)) else Color(1.0,1.0,1.0,1.0)
        mp_remote_positions[remote_key] = rec
    for ping_v in ping_markers.duplicate():
        var ping: Dictionary = ping_v
        var pnode: Node3D = ping["node"]
        if not is_instance_valid(pnode):
            ping_markers.erase(ping_v)
            continue
        pnode.rotation.y += delta * 1.2
        if elapsed - float(ping["born"]) > 8.0:
            pnode.queue_free()
            ping_markers.erase(ping_v)
    if waypoint_on and waypoint_beacon != null and is_instance_valid(waypoint_beacon):
        waypoint_beacon.rotation.y = elapsed * 0.8
    if chat_bubble != null and is_instance_valid(chat_bubble):
        chat_bubble.visible = elapsed < chat_until and player != null
        if player != null:
            chat_bubble.position = player.position + Vector3(0.0, 2.45 + jump_y, 0.0)
            chat_bubble.rotation.y = camera_yaw + PI
    _update_highlight()
    _update_held_items()

func _update_held_items() -> void:
    if player == null:
        return
    if held_axe == null:
        held_axe = Node3D.new()
        held_axe.name = "HeldAxe"
        world.add_child(held_axe)
        var axe_scene := load_model_scene("weapon_axe")
        if axe_scene != null:
            var axe_model := axe_scene.instantiate() as Node3D
            axe_model.scale = Vector3.ONE * 0.22
            axe_model.position = Vector3(0.0, -0.15, 0.0)
            axe_model.rotation = Vector3(0.35, 0.0, 0.15)
            held_axe.add_child(axe_model)
    if held_ranged == null:
        held_ranged = Node3D.new()
        held_ranged.name = "HeldRanged"
        world.add_child(held_ranged)
        var bow_scene := load_model_scene("weapon_bow")
        if bow_scene != null:
            held_bow_node = bow_scene.instantiate() as Node3D
            held_bow_node.scale = Vector3.ONE * 0.26
            held_bow_node.rotation = Vector3(0.0, 0.0, 0.08)
            held_ranged.add_child(held_bow_node)
        var rifle_scene := load_model_scene("weapon_rifle")
        if rifle_scene != null:
            held_rifle_node = rifle_scene.instantiate() as Node3D
            held_rifle_node.scale = Vector3.ONE * 0.5
            held_rifle_node.rotation = Vector3(0.0, -PI * 0.5, 0.0)
            held_rifle_node.position = Vector3(0.0, 0.02, 0.18)
            held_ranged.add_child(held_rifle_node)
    var sel_kind := ""
    if hotbar_slots.size() > hotbar_selected:
        sel_kind = str(hotbar_slots[hotbar_selected].get("kind", ""))
    var show_rifle := sel_kind == "rifle" and bool(equipment.get("rifle", false))
    var show_bow := sel_kind == "bow" and bool(equipment.get("bow", false)) and not show_rifle
    var show_axe := bool(equipment.get("axe", false)) and not show_rifle and not show_bow
    var playing_now := game_state == "playing"
    held_axe.visible = show_axe and playing_now
    held_ranged.visible = (show_rifle or show_bow) and playing_now
    if held_bow_node != null:
        held_bow_node.visible = show_bow
    if held_rifle_node != null:
        held_rifle_node.visible = show_rifle
    var right_v: Vector3 = player_facing.cross(Vector3.UP).normalized()
    var target_node := held_ranged if (show_rifle or show_bow) else held_axe
    target_node.position = player.position + right_v * 0.48 + player_facing * 0.25 + Vector3(0.0, 1.02 + jump_y, 0.0)
    target_node.rotation.y = atan2(player_facing.x, player_facing.z)
    if show_axe and elapsed - harvest_anim_time < 0.45:
        target_node.rotation.x = -0.9 + sin(elapsed * 22.0) * 0.4
    else:
        target_node.rotation.x = lerpf(target_node.rotation.x, 0.0, 0.4)

func _mp_setup_signals() -> void:
    if not multiplayer.peer_connected.is_connected(_mp_on_peer_connected):
        multiplayer.peer_connected.connect(_mp_on_peer_connected)
    if not multiplayer.peer_disconnected.is_connected(_mp_on_peer_disconnected):
        multiplayer.peer_disconnected.connect(_mp_on_peer_disconnected)
    if not multiplayer.connected_to_server.is_connected(_mp_on_connected_to_server):
        multiplayer.connected_to_server.connect(_mp_on_connected_to_server)
    if not multiplayer.connection_failed.is_connected(_mp_on_connection_failed):
        multiplayer.connection_failed.connect(_mp_on_connection_failed)
    if not multiplayer.server_disconnected.is_connected(_mp_on_server_disconnected):
        multiplayer.server_disconnected.connect(_mp_on_server_disconnected)

func _mp_host(port := 4242) -> bool:
    mp_last_error = ""
    if mp_mode != "off":
        _mp_stop(true)
    var peer := ENetMultiplayerPeer.new()
    var err := peer.create_server(port, 8)
    if err != OK:
        mp_last_error = _tr("mp_host_fail") % err
        notify(mp_last_error)
        if panel != null and panel.visible:
            refresh_panel()
        return false
    multiplayer.multiplayer_peer = peer
    mp_mode = "host"
    mp_my_name = "Host"
    mp_host_addr = _mp_local_address()
    print("MP_HOST_OK id=", multiplayer.get_unique_id(), " addr=", mp_host_addr)
    notify(_tr("mp_hosting") % mp_host_addr)
    if panel != null and panel.visible:
        refresh_panel()
    return true

func _mp_join(address: String) -> bool:
    mp_last_error = ""
    var target := address.strip_edges()
    if target.is_empty():
        mp_last_error = _tr("mp_ip_hint")
        notify(mp_last_error)
        return false
    if mp_mode != "off":
        _mp_stop(true)
    var peer := ENetMultiplayerPeer.new()
    var err := peer.create_client(target, 4242)
    if err != OK:
        mp_last_error = _tr("mp_join_fail") % target
        notify(mp_last_error)
        if panel != null and panel.visible:
            refresh_panel()
        return false
    multiplayer.multiplayer_peer = peer
    mp_mode = "client"
    mp_my_name = "Guest"
    mp_address = target
    notify(_tr("mp_joining") % target)
    if panel != null and panel.visible:
        refresh_panel()
    return true

func _mp_stop(silent := false) -> void:
    if multiplayer.multiplayer_peer != null:
        multiplayer.multiplayer_peer.close()
        multiplayer.multiplayer_peer = null
    mp_mode = "off"
    mp_host_addr = ""
    mp_peers.clear()
    mp_chunk_subscriptions.clear()
    mp_remote_positions.clear()
    for avatar_key in remote_avatars.keys():
        var avatar_node: Node3D = remote_avatars[avatar_key]
        if avatar_node != null and is_instance_valid(avatar_node):
            avatar_node.queue_free()
    remote_avatars.clear()
    mp_down = false
    mp_revive_progress = 0.0
    if remote_avatar != null and is_instance_valid(remote_avatar):
        remote_avatar.visible = false
    if not silent:
        notify(_tr("mp_stopped"))
    if panel != null and panel.visible and panel_mode == "mp":
        refresh_panel()

func _mp_local_address() -> String:
    var fallback := ""
    for addr_v in IP.get_local_addresses():
        var a := str(addr_v)
        if not a.contains(".") or a.begins_with("127.") or a.begins_with("169.254."):
            continue
        if a.begins_with("192.168.") or a.begins_with("10.") or a.begins_with("172."):
            return a
        if fallback.is_empty():
            fallback = a
    return fallback if not fallback.is_empty() else "127.0.0.1"

func _mp_join_from_field() -> void:
    var typed := mp_ip_input.text if mp_ip_input != null else ""
    _mp_join(typed)

func _mp_on_peer_connected(id: int) -> void:
    print("MP_PEER_CONNECTED id=", id)
    if mp_mode == "host":
        notify("Player joined (id %d)." % id)
        _mp_send_roster()
        _rpc_chest_state.rpc_id(id, _mp_chest_serialize())
        _rpc_weather.rpc_id(id, time_hours, weather, day, weather_intensity, wind_speed, wind_direction, humidity, next_storm_in, storm_timer, day_length_seconds)

func _mp_on_peer_disconnected(id: int) -> void:
    print("MP_PEER_DISCONNECTED id=", id)
    mp_peers.erase(id)
    mp_sleep_votes.erase(id)
    mp_tx_last.erase(id)
    mp_chunk_subscriptions.erase(str(id))
    mp_remote_positions.erase(str(id))
    var disconnected_avatar: Node3D = remote_avatars.get(str(id), null)
    if disconnected_avatar != null and is_instance_valid(disconnected_avatar):
        disconnected_avatar.queue_free()
    remote_avatars.erase(str(id))
    if remote_peer_id == id:
        remote_peer_id = 0
        remote_down = false
        if remote_avatar != null and is_instance_valid(remote_avatar):
            remote_avatar.visible = false
    if mp_mode == "host":
        _mp_send_roster()
    notify("Player left.")

func _mp_on_connected_to_server() -> void:
    print("MP_CLIENT_OK id=", multiplayer.get_unique_id())
    mp_reconnect_tries = 0
    notify("Connected! Waiting for host sync...")
    _rpc_lobby.rpc(mp_my_name, mp_ready, char_tint_idx)
    _rpc_request_state.rpc_id(1)

func _mp_on_connection_failed() -> void:
    notify("Connection failed.")
    if mp_mode == "client":
        mp_reconnect_tries = 5
        mp_reconnect_timer = 0.5

func _mp_on_server_disconnected() -> void:
    print("MP_SERVER_DISCONNECTED")
    notify("Disconnected from host. Reconnecting...")
    mp_mode = "client"
    mp_reconnect_tries = 5
    mp_reconnect_timer = 1.0
    if remote_avatar != null and is_instance_valid(remote_avatar):
        remote_avatar.visible = false

func _mp_peer_position(peer_id: int) -> Vector3:
    if peer_id == 1:
        return player.position if player != null else Vector3.ZERO
    var rec: Dictionary = mp_remote_positions.get(str(peer_id), {})
    var p: Variant = rec.get("pos", Vector3.ZERO)
    return p if p is Vector3 else Vector3.ZERO

func _mp_chunk_id_for_pos(pos: Vector3) -> String:
    var ux := clampi(floori((clampf(pos.x, WORLD_MIN_X, WORLD_MAX_X - 0.001) - WORLD_MIN_X) / CHUNK_SIZE_M), 0, _terrain_chunk_cols() - 1)
    var uz := clampi(floori((clampf(pos.z, WORLD_MIN_Z, WORLD_MAX_Z - 0.001) - WORLD_MIN_Z) / CHUNK_SIZE_M), 0, _terrain_chunk_rows() - 1)
    return _terrain_chunk_id(ux, uz)

func _mp_should_send(sender: int, target: int, pos: Vector3, kind := "player") -> bool:
    if sender == target or target == 1:
        return false
    var target_pos := _mp_peer_position(target)
    var in_range := target_pos.distance_to(pos) < mp_interest_radius_m
    if in_range:
        return true
    var chunks: Array = mp_chunk_subscriptions.get(str(target), [])
    var chunk_id := _mp_chunk_id_for_pos(pos)
    if chunks.has(chunk_id):
        return true
    if kind in ["mission", "world", "team_marker", "ownership", "shared_object"]:
        return true
    if target_pos.distance_to(pos) < mp_interest_radius_m * 1.25:
        return true
    return false

@rpc("any_peer", "unreliable")
func _rpc_snapshot(pos: Vector3, facing: Vector3, anim: String, hp: float, downed: bool) -> void:
    var sender := multiplayer.get_remote_sender_id()
    if sender == multiplayer.get_unique_id():
        return
    remote_peer_id = sender
    remote_pos = pos
    remote_facing = facing
    remote_anim_state = anim
    remote_hp = hp
    remote_down = downed
    if remote_avatar == null:
        remote_avatar = Node3D.new()
        remote_avatar.position = pos
        world.add_child(remote_avatar)
        _make_bot(remote_avatar)
        remote_label = _label3d(remote_avatar, "Player 2", Vector3(0.0, 2.5, 0.0), Color(0.65, 0.95, 1.0))
        remote_label.font_size = 44
        remote_avatar.visible = true
        print("MP_SNAPSHOT_RX from=", sender)
    remote_avatar.position = Vector3(pos.x, ground_y(pos.x, pos.z), pos.z)
    if pos.distance_to(player.position) > 0.1:
        remote_avatar.rotation.y = atan2(facing.x, facing.z)
    mp_remote_positions[str(sender)] = {"id": sender, "pos": pos, "facing": facing, "anim": anim, "hp": hp, "downed": downed, "last_update": elapsed, "stale": false}
    if mp_mode == "host" and sender != 1:
        for peer_v in multiplayer.get_peers():
            var target := int(peer_v)
            if target == sender or target == 1:
                continue
            if _mp_should_send(sender, target, pos):
                _rpc_remote_snapshot.rpc_id(target, sender, pos, facing, anim, hp, downed)
                mp_net_stats["sent"] = int(mp_net_stats.get("sent", 0)) + 1
                mp_net_stats["bytes_estimate"] = int(mp_net_stats.get("bytes_estimate", 0)) + 48
            else:
                mp_net_stats["filtered"] = int(mp_net_stats.get("filtered", 0)) + 1

@rpc("any_peer", "reliable")
func _rpc_lobby(p_name: String, ready: bool, character: int) -> void:
    var sender := multiplayer.get_remote_sender_id()
    if mp_mode == "host" and mp_banned_names.has(p_name):
        _rpc_kicked.rpc_id(sender, "Banned from this lobby.")
        multiplayer.disconnect_peer(sender)
        return
    mp_peers[sender] = {"name": p_name, "ready": ready, "character": character}
    var rlabel: Label3D = remote_label
    if rlabel != null and is_instance_valid(rlabel):
        rlabel.text = p_name
    if mp_mode == "host":
        _mp_send_roster()
    if panel != null and panel.visible and panel_mode == "mp":
        refresh_panel()

@rpc("any_peer", "unreliable")
func _rpc_roster(entries: Array) -> void:
    mp_peers.clear()
    for e_v in entries:
        var parts := str(e_v).split("|")
        if parts.size() >= 4:
            mp_peers[int(parts[0])] = {"name": parts[1], "ready": parts[2] == "1", "character": int(parts[3])}
    if panel != null and panel.visible and panel_mode == "mp":
        refresh_panel()

@rpc("any_peer", "reliable")
func _rpc_weather(t: float, w: String, d: int, intensity: float = -1.0, wind: float = -1.0, wind_dir: float = -1.0, humid: float = -1.0, next_change: float = -1.0, current_storm_timer: float = -1.0, day_len: float = -1.0) -> void:
    var remote_sender := multiplayer.get_remote_sender_id()
    if remote_sender != -1 and mp_mode == "client" and remote_sender != 1:
        return  # server-authoritative weather/time; reject client-originated authoritative state
    time_hours = t
    weather = w if w in WEATHER_TYPES else "clear"
    day = d
    if intensity >= 0.0:
        weather_intensity = intensity
    if wind >= 0.0:
        wind_speed = wind
    if wind_dir >= 0.0:
        wind_direction = wind_dir
        wind_angle = wind_dir
    if humid >= 0.0:
        humidity = humid
    if next_change >= 0.0:
        next_storm_in = next_change
    if current_storm_timer >= 0.0:
        storm_timer = current_storm_timer
    if day_len > 0.0:
        day_length_seconds = day_len

@rpc("any_peer", "unreliable")
func _rpc_remote_snapshot(remote_id: int, pos: Vector3, facing: Vector3, anim: String, hp: float, downed: bool) -> void:
    var key := str(remote_id)
    var previous: Dictionary = mp_remote_positions.get(key, {})
    mp_remote_positions[key] = {"id": remote_id, "pos": pos, "facing": facing, "anim": anim, "hp": hp, "downed": downed, "last_update": elapsed, "prev_pos": previous.get("pos", pos), "stale": false}
    var avatar := _remote_avatar_for(remote_id)
    if avatar != null:
        avatar.visible = true
        avatar.position = Vector3(pos.x, ground_y(pos.x, pos.z), pos.z)
        if facing.length() > 0.05:
            avatar.rotation.y = atan2(facing.x, facing.z)
    mp_net_stats["received"] = int(mp_net_stats.get("received", 0)) + 1

func _remote_avatar_for(id: int) -> Node3D:
    var key := str(id)
    if remote_avatars.has(key):
        var existing: Node3D = remote_avatars[key]
        if existing != null and is_instance_valid(existing):
            return existing
    if world == null:
        return null
    var avatar := Node3D.new()
    avatar.name = "RemotePlayer_%d" % id
    world.add_child(avatar)
    _make_bot(avatar)
    var remote_label := _label3d(avatar, "Player", Vector3(0.0, 2.5, 0.0), Color(0.65, 0.95, 1.0))
    remote_label.font_size = 44
    avatar.visible = true
    remote_avatars[key] = avatar
    return avatar

@rpc("any_peer", "reliable")
func _rpc_chunk_subscribe(chunk_ids: Array, generator_version_check: int = WORLD_GENERATOR_VERSION, seed_check: int = WORLD_SEED) -> void:
    var sender := multiplayer.get_remote_sender_id()
    if sender == -1:
        return
    if generator_version_check != world_generator_version or seed_check != world_seed:
        print("MP_CHUNK_SYNC mismatch peer=", sender, " generator=", generator_version_check, " seed=", seed_check, " expected_generator=", world_generator_version, " expected_seed=", world_seed)
    var cleaned: Array[String] = []
    for chunk_id_v in chunk_ids.slice(0, 256):
        cleaned.append(str(chunk_id_v))
    mp_chunk_subscriptions[sender] = cleaned
    mp_net_stats["received"] = int(mp_net_stats.get("received", 0)) + 1

@rpc("any_peer", "reliable")
func _rpc_request_state() -> void:
    var sender := multiplayer.get_remote_sender_id()
    if mp_mode == "host":
        _rpc_chest_state.rpc_id(sender, _mp_chest_serialize())
        _rpc_weather.rpc_id(sender, time_hours, weather, day, weather_intensity, wind_speed, wind_direction, humidity, next_storm_in, storm_timer, day_length_seconds)
        _mp_send_roster()

@rpc("any_peer", "reliable")
func _rpc_emote_idx(idx: int) -> void:
    _do_emote_remote(idx)

@rpc("any_peer", "reliable")
func _rpc_ping_place(pos: Vector3) -> void:
    var node := Node3D.new()
    node.position = Vector3(pos.x, ground_y(pos.x, pos.z), pos.z)
    world.add_child(node)
    add_cylinder(node, 0.04, 0.04, 2.2, Vector3(0.0, 1.1, 0.0), Color(1.0, 0.75, 0.20))
    var orb2 := add_sphere(node, 0.20, Vector3(0.0, 2.35, 0.0), Color(1.0, 0.75, 0.20), Vector3(1.0, 1.25, 1.0))
    orb2.material_override = material_for(Color(1.0, 0.75, 0.20), 0.3, 0.0, 1.6)
    ping_markers.append({"node": node, "born": elapsed})
    notify("Partner pinged a spot.")
    _play_tone(990.0, 0.10)

@rpc("any_peer", "reliable")
func _rpc_sleep_vote(want: bool) -> void:
    var sender := multiplayer.get_remote_sender_id()
    mp_sleep_votes[sender] = want
    notify("Sleep vote: %d player(s) ready." % mp_sleep_votes.size())
    if mp_mode == "host":
        var total := 1 + mp_peers.size()
        var votes := 1 if mp_sleep_vote else 0
        for v in mp_sleep_votes.values():
            if bool(v):
                votes += 1
        if votes >= total and total > 1:
            _rpc_force_sleep.rpc()
            _sleep_at_bed()
            mp_sleep_votes.clear()
            mp_sleep_vote = false

@rpc("any_peer", "reliable")
func _rpc_force_sleep() -> void:
    _sleep_at_bed()

@rpc("any_peer", "reliable")
func _rpc_chest_op(op: String, seq: int) -> void:
    if mp_mode != "host":
        return
    var sender := multiplayer.get_remote_sender_id()
    if seq <= int(mp_tx_last.get(sender, 0)):
        return
    mp_tx_last[sender] = seq
    if op == "deposit":
        _chest_deposit_all()
    elif op == "withdraw":
        _chest_withdraw_all()
    _rpc_chest_state.rpc(_mp_chest_serialize())

@rpc("any_peer", "reliable")
func _rpc_chest_state(entries: Array) -> void:
    chest_storage.clear()
    for e_v in entries:
        var parts := str(e_v).split("=")
        if parts.size() == 2:
            chest_storage[parts[0]] = int(parts[1])
    if panel != null and panel.visible and panel_mode == "chest":
        refresh_panel()

@rpc("any_peer", "reliable")
func _rpc_revived() -> void:
    if mp_down:
        mp_down = false
        health = 45.0
        hunger = maxf(hunger, 40.0)
        thirst = maxf(thirst, 40.0)
        bleed_timer = 0.0
        sick_timer = 0.0
        mp_revive_progress = 0.0
        notify("You were revived by your partner!")
        _play_tone(880.0, 0.2)
        _update_hud(true)

@rpc("any_peer", "reliable")
func _rpc_kicked(reason: String) -> void:
    notify("You were kicked: " + reason)
    _mp_stop()

func _do_emote_remote(idx: int) -> void:
    var phrases := ["Hello!", "Help!", "Nice!", "Go!", "Wait!", "Thanks!"]
    emote_idx = posmod(idx, phrases.size())
    emote_until = elapsed + 0.9
    if chat_bubble == null:
        chat_bubble = _label3d(world, "", Vector3.ZERO, COL_TEXT)
        chat_bubble.font_size = 44
        chat_bubble.pixel_size = 0.009
    chat_bubble.text = phrases[emote_idx]
    chat_until = elapsed + 2.6
    _play_tone(760.0 + float(emote_idx) * 40.0, 0.10)

func _rpc_emote(idx: int) -> void:
    if mp_mode == "off":
        return
    _rpc_emote_idx.rpc(idx)

func _mp_send_roster() -> void:
    if mp_mode != "host":
        return
    var entries: Array = []
    entries.append("%d|%s|%d|%d" % [1, mp_my_name, 1 if mp_ready else 0, char_tint_idx])
    for pid_v in mp_peers.keys():
        var pinfo: Dictionary = mp_peers[pid_v]
        entries.append("%d|%s|%d|%d" % [int(pid_v), str(pinfo.get("name", "Guest")), 1 if bool(pinfo.get("ready", false)) else 0, int(pinfo.get("character", 0))])
    _rpc_roster.rpc(entries)

func _mp_chest_serialize() -> Array:
    var entries: Array = []
    for key_v in chest_storage.keys():
        entries.append("%s=%d" % [str(key_v), int(chest_storage[key_v])])
    return entries

func _mp_kick(peer_id: int) -> void:
    if mp_mode != "host":
        return
    var pinfo: Dictionary = mp_peers.get(peer_id, {})
    var pname := str(pinfo.get("name", ""))
    if pname != "":
        mp_banned_names.append(pname)
    _rpc_kicked.rpc_id(peer_id, "Removed by host.")
    multiplayer.disconnect_peer(peer_id)
    mp_peers.erase(peer_id)
    _mp_send_roster()
    notify("Kicked a player.")

func _mp_set_character(idx: int) -> void:
    char_tint_idx = posmod(idx, 4)
    _apply_char_tint(false)
    if mp_mode != "off":
        _rpc_lobby.rpc(mp_my_name, mp_ready, char_tint_idx)
    notify("Character: " + _class_name(char_tint_idx))
    if panel != null and panel.visible:
        refresh_panel()

func _mp_toggle_ready() -> void:
    mp_ready = not mp_ready
    if mp_mode != "off":
        _rpc_lobby.rpc(mp_my_name, mp_ready, char_tint_idx)
    if panel != null and panel.visible:
        refresh_panel()

func _update_multiplayer(delta: float) -> void:
    if mp_mode == "off":
        return
    if mp_down:
        health = 0.0
    if mp_mode == "client" and multiplayer.multiplayer_peer == null and mp_reconnect_tries > 0:
        mp_reconnect_timer -= delta
        if mp_reconnect_timer <= 0.0:
            mp_reconnect_tries -= 1
            mp_reconnect_timer = 2.0
            notify("Reconnecting... (%d tries left)" % mp_reconnect_tries)
            _mp_join(mp_address)
    mp_snapshot_timer -= delta
    if mp_snapshot_timer <= 0.0 and multiplayer.multiplayer_peer != null:
        mp_snapshot_timer = 0.15
        var anim := player_anim_state if player_anim_state != "" else "Idle"
        _rpc_snapshot.rpc(player.position, player_facing, anim, 0.0 if mp_down else health, mp_down)
        if mp_mode == "host":
            _rpc_weather.rpc(time_hours, weather, day, weather_intensity, wind_speed, wind_direction, humidity, next_storm_in, storm_timer, day_length_seconds)
            _mp_send_roster()
    net_ping_ms = 0
    if is_instance_valid(remote_avatar) and not mp_down and remote_down:
        if player.position.distance_to(remote_avatar.position) < 3.0:
            mp_revive_progress += delta
            if mp_revive_progress > 0.1 and mp_revive_progress < 0.3:
                notify("Reviving partner... stay close!")
            if mp_revive_progress >= 3.0:
                mp_revive_progress = 0.0
                remote_down = false
                _rpc_revived.rpc()
                notify("Partner revived!")
        else:
            mp_revive_progress = 0.0

func _weather_config(w: String) -> Dictionary:
    var key := w if WEATHER_CONFIG.has(w) else "clear"
    return (WEATHER_CONFIG[key] as Dictionary).duplicate()

func _weather_target_intensity(w: String) -> float:
    return float(_weather_config(w).get("intensity", 0.0))

func _weather_condition_duration(w: String) -> float:
    var base := float(_weather_config(w).get("duration", 60.0))
    return rng.randf_range(base * 0.75, base * 1.25)

func _pick_next_weather() -> String:
    var biome := "snowy_forest"
    if player != null:
        biome = _biome_at(player.position.x, player.position.z)
    var current := weather
    # Conditional probabilities per biome; shared-server output remains one world weather state.
    var weights := {"clear": 3.0, "cloudy": 2.0, "light_snow": 2.0, "snow": 1.5, "storm": 0.6, "local_fog": 0.8, "wind": 0.8}
    match biome:
        "mountain": weights = {"clear": 2.0, "cloudy": 2.2, "light_snow": 2.4, "snow": 2.2, "storm": 1.2, "local_fog": 0.8, "wind": 1.5}
        "frozen_lake": weights = {"clear": 2.4, "cloudy": 2.0, "light_snow": 2.2, "snow": 1.4, "storm": 0.8, "local_fog": 1.6, "wind": 0.8}
        "windy_plains": weights = {"clear": 2.2, "cloudy": 1.4, "light_snow": 1.0, "snow": 0.6, "storm": 0.5, "local_fog": 0.4, "wind": 2.4}
        "valley": weights = {"clear": 2.2, "cloudy": 1.8, "light_snow": 1.4, "snow": 0.8, "storm": 0.5, "local_fog": 1.8, "wind": 0.5}
        "open_snow": weights = {"clear": 2.8, "cloudy": 1.8, "light_snow": 1.5, "snow": 1.0, "storm": 0.5, "local_fog": 0.7, "wind": 1.0}
    if current != "" and weights.has(current):
        weights[current] = float(weights[current]) * 0.15  # avoid immediate repetition; transitions remain configurable
    var total := 0.0
    for key_v in WEATHER_TYPES:
        total += float(weights.get(str(key_v), 1.0))
    var roll := rng.randf_range(0.0, total)
    for key_v in WEATHER_TYPES:
        var key := str(key_v)
        roll -= float(weights.get(key, 1.0))
        if roll <= 0.0:
            return key
    return "clear"

func _weather_display_name(w: String) -> String:
    var keys := {"clear": "weather_clear", "cloudy": "weather_cloudy", "light_snow": "weather_light_snow", "snow": "weather_snow", "storm": "weather_storm", "local_fog": "weather_local_fog", "wind": "weather_wind"}
    if keys.has(w):
        return _tr(str(keys[w]))
    return w.capitalize()

func _dynamic_fog_targets(daylight: float) -> Dictionary:
    var location := player.position if player != null else Vector3.ZERO
    var biome := _biome_at(location.x, location.z)
    var night_fog := clampf(1.0 - daylight, 0.0, 1.0)
    var early_morning := clampf(1.0 - absf(time_hours - 6.5) / 3.5, 0.0, 1.0)
    var late_evening := clampf(1.0 - absf(time_hours - 18.0) / 3.0, 0.0, 1.0)
    var density := 0.0032 + night_fog * 0.0024 + early_morning * humidity * 0.0024 + late_evening * humidity * 0.0014
    var fog_end := 165.0
    var fog_begin := 10.0
    match biome:
        "snowy_forest":
            density *= 1.30
            fog_end = 125.0
        "valley":
            density *= 1.45 + early_morning * 0.35
            fog_end = 105.0
        "frozen_lake":
            density *= 1.35 + early_morning * 0.30
            fog_end = 110.0
        "mountain":
            density *= 0.72
            fog_end = 190.0
            fog_begin = 14.0
        "windy_plains":
            density *= 0.82
            fog_end = 180.0
        "open_snow":
            density *= 0.90
            fog_end = 150.0
    match weather:
        "cloudy":
            density *= 1.08 + weather_intensity * 0.12
            fog_end *= 1.0 - weather_intensity * 0.08
        "light_snow":
            density *= 1.15 + weather_intensity * 0.20
            fog_end *= 1.0 - weather_intensity * 0.12
        "snow":
            density *= 1.25 + weather_intensity * 0.35
            fog_end *= 1.0 - weather_intensity * 0.20
        "storm":
            density *= 1.45 + weather_intensity * 0.55
            fog_end *= 1.0 - weather_intensity * 0.45
            fog_begin = 4.0
        "local_fog":
            density *= 1.55 + weather_intensity * 0.65
            fog_end *= 1.0 - weather_intensity * 0.30
            fog_begin = 5.0
        "wind":
            density *= 1.0 - clampf(wind_speed / 5.0, 0.0, 0.5) * weather_intensity
            fog_end *= 1.0 + clampf(wind_speed / 5.0, 0.0, 0.5) * 0.20
    density *= 0.85 + humidity * 0.35
    density *= 1.0 - clampf(wind_speed / 12.0, 0.0, 0.35) * (1.0 if weather != "storm" else 0.4)
    var elevation := maxf(0.0, ground_y(location.x, location.z))
    density *= clampf(1.0 - elevation * 0.025, 0.55, 1.1)
    fog_end *= clampf(1.0 + elevation * 0.02, 0.9, 1.25)
    if _is_sheltered_at(location):
        density *= 0.55
        fog_end *= 1.25
        fog_begin = maxf(3.0, fog_begin - 2.0)
    # Safety: gameplay-critical near field remains readable; no full white screen-overlay.
    fog_begin = maxf(3.0, fog_begin)
    fog_end = maxf(fog_begin + 32.0, fog_end)
    var base_color := Color(0.78, 0.85, 0.96)
    if night_fog > 0.5:
        base_color = base_color.lerp(Color(0.32, 0.42, 0.62), 0.55)
    elif early_morning > 0.3:
        base_color = base_color.lerp(Color(0.88, 0.91, 0.96), 0.45)
    match weather:
        "storm": base_color = base_color.lerp(Color(0.58, 0.68, 0.80), 0.55 * weather_intensity)
        "snow", "light_snow": base_color = base_color.lerp(Color(0.92, 0.95, 1.0), 0.45 * weather_intensity)
        "local_fog": base_color = base_color.lerp(Color(0.82, 0.87, 0.94), 0.45 * weather_intensity)
        "cloudy": base_color = base_color.lerp(Color(0.72, 0.78, 0.88), 0.30 * weather_intensity)
    var profile_multiplier := 1.12 if quality == "low" else (1.0 if quality == "medium" else 0.82)
    density = clampf(density * profile_multiplier, 0.0008, 0.030)
    return {"density": density, "begin": fog_begin, "end": maxf(fog_end, 48.0), "color": base_color, "sky_affect": 0.25 + weather_intensity * 0.25}

func _update_time_and_weather(delta: float) -> void:
    var server_driven := mp_mode == "client"
    if not server_driven:
        var weather_cfg := _weather_config(weather)
        var transition_k := clampf(delta / maxf(0.1, weather_transition_duration), 0.0, 1.0)
        weather_intensity = lerpf(weather_intensity, float(weather_cfg.get("intensity", 0.0)), transition_k)
        humidity = lerpf(humidity, float(weather_cfg.get("humidity", humidity)), transition_k)
        var target_wind := float(weather_cfg.get("wind", 0.2)) * 5.0
        wind_speed = lerpf(wind_speed, target_wind, transition_k)
        wind_direction = wind_angle
        time_hours += delta * 24.0 / maxf(1.0, day_length_seconds)
        if time_hours >= 24.0:
            time_hours -= 24.0
            day += 1
            notify("Day %d survived." % day)
            _roll_bounty()
            _roll_merchant_stock()
            if day >= 3:
                _unlock_achievement("survived_3_days", "Three Days")
        var previous_weather := weather
        next_storm_in -= delta
        storm_timer = next_storm_in
        if next_storm_in <= 0.0:
            weather = _pick_next_weather()
            var condition_duration := _weather_condition_duration(weather)
            storm_timer = condition_duration
            next_storm_in = condition_duration
            if previous_weather == "storm" and weather != "storm":
                storms_survived += 1
                _unlock_achievement("first_storm", "Storm Survivor")
                _codex_add("storm", "Snowstorm")
                _check_quests()
            if weather == "storm":
                notify("Snowstorm incoming. Fast travel disabled.")
            elif previous_weather == "storm":
                notify("Storm passed. Travel restored if safe.")
            else:
                notify("Weather changes: " + _weather_display_name(weather))
    if time_hours >= 16.0 and time_hours < 19.0:
        snow_dusk_factor = lerpf(0.7, 1.25, (time_hours - 16.0) / 3.0)
    elif time_hours >= 19.0 or time_hours < 5.0:
        snow_dusk_factor = 1.1
    else:
        snow_dusk_factor = 0.85
    var sun_angle := (time_hours - 6.0) / 12.0 * PI
    var daylight := clampf(sin(sun_angle), 0.0, 1.0)
    sun.rotation = Vector3(-sun_angle + 0.35, -0.65, 0.0)
    sun.light_energy = lerpf(0.18, 0.98, daylight)
    sun.shadow_opacity = 0.65
    if weather == "storm":
        sun.light_energy *= 0.45
    sun.light_color = Color(1.0, 0.84, 0.58).lerp(Color(0.72, 0.84, 1.0), 1.0 - daylight)
    if sky_material != null:
        sky_material.sky_top_color = Color(0.04, 0.08, 0.20).lerp(Color(0.32, 0.48, 0.78), daylight)
        sky_material.sky_horizon_color = Color(0.28, 0.40, 0.58).lerp(Color(0.84, 0.90, 0.98), daylight)
        sky_material.ground_horizon_color = Color(0.42, 0.54, 0.70).lerp(Color(0.90, 0.94, 0.99), daylight)
        sky_material.sky_energy_multiplier = lerpf(0.35, 1.18, daylight)
        if weather == "storm":
            sky_material.sky_horizon_color = sky_material.sky_horizon_color.lerp(Color(0.58, 0.68, 0.80), 0.55)
    environment.ambient_light_energy = lerpf(0.34, 0.62, daylight)
    environment.tonemap_exposure = lerpf(0.82, 1.06, daylight) * (0.92 if weather == "storm" else 1.0)
    if moon_light != null:
        moon_light.light_energy = (1.0 - daylight) * 0.30 * (0.4 if weather == "storm" else 1.0)
    var fog_targets := _dynamic_fog_targets(daylight)
    var fog_k := clampf(delta / 5.0, 0.02, 0.25)  # smooth, stable transitions; no popping/flicker
    environment.fog_density = lerpf(environment.fog_density, float(fog_targets["density"]), fog_k)
    environment.fog_depth_end = lerpf(environment.fog_depth_end, float(fog_targets["end"]), fog_k)
    environment.fog_depth_begin = lerpf(environment.fog_depth_begin, float(fog_targets["begin"]), fog_k)
    environment.fog_light_color = (environment.fog_light_color as Color).lerp(fog_targets["color"], fog_k)
    environment.fog_sky_affect = lerpf(environment.fog_sky_affect, float(fog_targets.get("sky_affect", 0.35)), fog_k)

func _objective_zone_id() -> String:
    match quest_index:
        1: return "bone_cave"
        2: return "glade"
        4: return "tower"
        _: return ""

func _objective_arrow() -> String:
    if player == null:
        return ""
    var zone_id := _objective_zone_id()
    if waypoint_on:
        var wdx := waypoint_pos.x - player.position.x
        var wdz := waypoint_pos.z - player.position.z
        if Vector2(wdx, wdz).length() < 2.0:
            return " ◆"
        var w_rel := wrapf(atan2(-wdx, -wdz) - camera_yaw, -PI, PI)
        if absf(w_rel) < 0.35:
            return " ↑"
        if w_rel >= 0.35 and w_rel < 1.25:
            return " ←"
        if w_rel <= -0.35 and w_rel > -1.25:
            return " →"
        if w_rel >= 1.25:
            return " ↙"
        return " ↘"
    if zone_id == "":
        return ""
    var center := _zone_pos(zone_id)
    var dx := center.x - player.position.x
    var dz := center.z - player.position.z
    if Vector2(dx, dz).length() < 2.0:
        return ""
    var desired_yaw := atan2(-dx, -dz)
    var relative := wrapf(desired_yaw - camera_yaw, -PI, PI)
    if absf(relative) < 0.35:
        return " ↑"
    if relative >= 0.35 and relative < 1.25:
        return " ←"
    if relative <= -0.35 and relative > -1.25:
        return " →"
    if relative >= 1.25:
        return " ↙"
    return " ↘"

func _update_camera(delta: float) -> void:
    if camera == null or player == null:
        return
    if flow_state == "menu" or flow_state == "lobby":
        camera_yaw += delta * 0.06
    if not lock_target.is_empty() and bool(lock_target.get("active", false)):
        var lt_pos: Vector3 = lock_target["pos"]
        var ldx := lt_pos.x - player.position.x
        var ldz := lt_pos.z - player.position.z
        if Vector2(ldx, ldz).length() > 0.5:
            var want_yaw := atan2(-ldx, -ldz)
            camera_yaw = lerp_angle(camera_yaw, want_yaw, minf(1.0, delta * 8.0))
    var yaw_basis := Basis(Vector3.UP, camera_yaw)
    var cam_forward := -yaw_basis.z
    cam_forward.y = 0.0
    cam_forward = cam_forward.normalized()
    var cam_right := yaw_basis.x
    cam_right.y = 0.0
    cam_right = cam_right.normalized()
    var bob_y := sin(walk_phase * 2.0) * 0.045 if player_vel.length() > 0.6 and grounded else 0.0
    var shake_amt := 0.0
    if elapsed - shake_time < 0.4:
        shake_amt = (0.4 - (elapsed - shake_time)) * 0.35
    if weather == "storm" and not _near_heat_source():
        shake_amt = maxf(shake_amt, 0.045 + 0.02 * sin(elapsed * 2.3))
    var shake_off := Vector3(sin(elapsed * 71.0) * shake_amt, cos(elapsed * 63.0) * shake_amt, sin(elapsed * 55.0) * shake_amt)
    var target := player.position + Vector3(0.0, 2.15 - (0.45 if crouching else 0.0) + bob_y, 0.0) + cam_forward * 0.2 + cam_right * 2.0 + shake_off
    var pitch_basis := Basis(Vector3.RIGHT, -camera_pitch)
    var offset := yaw_basis * pitch_basis * Vector3(0.0, 0.0, 4.0)
    var desired := target + offset
    desired.y = maxf(desired.y, ground_y(desired.x, desired.z) + 0.8)
    if camera.global_position == Vector3.ZERO:
        camera.global_position = desired
    else:
        camera.global_position = camera.global_position.lerp(desired, minf(1.0, delta * 7.0))
    camera.look_at(target, Vector3.UP)
    var compass := ""
    var degrees := rad_to_deg(fposmod(-camera_yaw, TAU))
    var meteor_c := _zone_pos("meteor")
    if Vector2(player.position.x - meteor_c.x, player.position.z - meteor_c.z).length() < 13.0:
        degrees += sin(elapsed * 11.0) * 9.0
    if degrees < 22.5 or degrees >= 337.5:
        compass = "N"
    elif degrees < 67.5:
        compass = "NE"
    elif degrees < 112.5:
        compass = "E"
    elif degrees < 157.5:
        compass = "SE"
    elif degrees < 202.5:
        compass = "S"
    elif degrees < 247.5:
        compass = "SW"
    elif degrees < 292.5:
        compass = "W"
    else:
        compass = "NW"
    if compass_label != null:
        compass_label.text = compass + _objective_arrow()

func _read_keyboard() -> void:
    keyboard_move = Vector2.ZERO
    if worldmap_open or cutscene_active or downed_pending:
        return
    if Input.is_key_pressed(KEY_W):
        keyboard_move.y -= 1.0
    if Input.is_key_pressed(KEY_S):
        keyboard_move.y += 1.0
    if Input.is_key_pressed(KEY_A):
        keyboard_move.x -= 1.0
    if Input.is_key_pressed(KEY_D):
        keyboard_move.x += 1.0
    if Input.is_key_pressed(KEY_LEFT):
        camera_yaw += 0.035
    if Input.is_key_pressed(KEY_RIGHT):
        camera_yaw -= 0.035
    if Input.is_key_pressed(KEY_UP):
        camera_pitch = clampf(camera_pitch - 0.015, -0.12, 0.80)
    if Input.is_key_pressed(KEY_DOWN):
        camera_pitch = clampf(camera_pitch + 0.015, -0.12, 0.80)

func _notification(what: int) -> void:
    match what:
        NOTIFICATION_APPLICATION_PAUSED:
            if game_state == "playing" and not photo_mode:
                save_game(true)
            if game_state == "playing":
                pause_game()
        NOTIFICATION_APPLICATION_RESUMED:
            _apply_safe_area()
            _layout_hud()
            _apply_render_scale()
            _update_hud(true)
        NOTIFICATION_APPLICATION_FOCUS_IN:
            _apply_safe_area()
            _layout_hud()
        NOTIFICATION_EXIT_TREE:
            if game_state == "playing":
                save_game(true)

func _process(delta: float) -> void:
    elapsed += delta
    hud_delta = delta
    _update_terrain_chunk_streaming(player.position if player != null else Vector3.ZERO)
    if game_state == "playing" and player != null:
        _reveal_explored_around(player.position)
    if Time.get_ticks_msec() < hitstop_until_ms:
        Engine.time_scale = 0.05
    elif photo_mode:
        Engine.time_scale = 0.25
    else:
        Engine.time_scale = 1.0
    _process_craft_queue()
    _tick_producers()
    for sway_v in swaying_trees:
        var sway_node: Node3D = sway_v["node"]
        if is_instance_valid(sway_node):
            sway_node.rotation.z = float(sway_v["base"]) + sin(elapsed * 0.9 + float(sway_v["phase"])) * (0.012 + (0.018 if weather == "storm" else 0.0) + 0.006 * (0.5 + 0.5 * sin(elapsed * 0.23)))
    for flag_i in range(flag_pivots.size()):
        var flag_seg: Node3D = flag_pivots[flag_i]
        if is_instance_valid(flag_seg):
            flag_seg.rotation.y = sin(elapsed * 3.2 - float(flag_i) * 0.7) * 0.35
    if vignette_rect != null:
        var hp_ratio := clampf((35.0 - health) / 35.0, 0.0, 1.0)
        var target_a := hp_ratio * 0.55 * (1.0 if set_reduce_flashing else (0.85 + 0.15 * sin(elapsed * 5.0))) if hp_ratio > 0.0 else 0.0
        vignette_rect.modulate.a = lerpf(vignette_rect.modulate.a, target_a, minf(1.0, delta * 6.0))
    if health < last_hp - 0.5 and set_haptics:
        Input.vibrate_handheld(45)
    last_hp = health
    var photo_now := Input.is_key_pressed(KEY_P)
    if photo_now and not photo_key_prev:
        _toggle_photo_mode()
    photo_key_prev = photo_now
    var zoom_now := Input.is_key_pressed(KEY_B)
    if zoom_now and not zoom_key_prev:
        zoom_active = not zoom_active
    zoom_key_prev = zoom_now
    var lock_now := Input.is_key_pressed(KEY_TAB)
    if lock_now and not lock_key_prev and game_state == "playing":
        _toggle_lockon()
    lock_key_prev = lock_now
    var g_now := Input.is_key_pressed(KEY_G)
    if g_now and not prev_g and game_state == "playing":
        _place_ping()
    prev_g = g_now
    var v_now := Input.is_key_pressed(KEY_V)
    if v_now and not prev_v and game_state == "playing":
        _place_waypoint()
    prev_v = v_now
    var c_now := Input.is_key_pressed(KEY_C)
    if c_now and not prev_c and game_state == "playing":
        _do_emote(emote_idx + 1)
    prev_c = c_now
    var r_now := Input.is_key_pressed(KEY_R)
    if r_now and not prev_r and game_state == "playing":
        _use_herb()
    prev_r = r_now
    var digit_keys := [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8]
    var digit_now := -1
    for di in range(8):
        if Input.is_key_pressed(digit_keys[di]):
            digit_now = di
            break
    if digit_now >= 0 and digit_now != hotbar_key_prev and game_state == "playing":
        _select_hotbar_slot(digit_now)
    hotbar_key_prev = digit_now
    if camera != null:
        var target_fov := 24.0 if zoom_active else (48.0 if photo_mode else 62.0)
        camera.fov = move_toward(camera.fov, target_fov, 120.0 * delta)
    if lightning_light != null:
        if weather == "storm" and elapsed > next_lightning and not set_reduce_flashing:
            next_lightning = elapsed + randf_range(6.0, 18.0)
            lightning_light.light_energy = 3.5
        lightning_light.light_energy = lerpf(lightning_light.light_energy, 0.0, minf(1.0, delta * 7.0))
    if snow_process != null:
        var wind_scale := clampf(wind_speed / 5.0, 0.1, 1.3)
        snow_process.direction = Vector3(sin(wind_angle) * wind_scale, -1.0, cos(wind_angle) * wind_scale * 0.45)
    if snow_particles != null:
        var weather_particle := float(_weather_config(weather).get("particle", 0.0))
        var profile_particle := 0.55 if quality == "low" else (1.0 if quality == "medium" else 1.15)
        snow_particles.amount_ratio = clampf(weather_particle * profile_particle * snow_dusk_factor * (0.85 + weather_intensity * 0.25), 0.0, 1.0)
    perf_elapsed += delta
    perf_total += float(Engine.get_frames_per_second())
    perf_frames += 1
    if set_auto_perf and perf_elapsed >= 6.0 and elapsed > 14.0:
        var avg_fps := perf_total / maxf(1.0, float(perf_frames))
        var max_scale := 0.85 if quality == "low" else 1.0
        if avg_fps > 29.3:
            perf_good_windows += 1
        else:
            perf_good_windows = 0
        if avg_fps < 26.0 and perf_index > 0:
            _set_quality(["low", "medium", "high"][perf_index - 1], false)
        elif avg_fps > 29.3 and perf_good_windows >= 2 and render_scale < max_scale:
            render_scale = minf(max_scale, render_scale + 0.05)
            _apply_render_scale()
        elif avg_fps < 26.0 and render_scale > 0.55:
            render_scale = maxf(0.55, render_scale - 0.05)
            _apply_render_scale()
        elif avg_fps < 23.0 and render_scale > 0.5:
            render_scale = maxf(0.5, render_scale - 0.1)
            _apply_render_scale()
        perf_elapsed = 0.0
        perf_total = 0.0
        perf_frames = 0
    if game_state == "playing" and not photo_mode and (keyboard_move + joystick_input).length() > 0.08:
        if player.position.distance_to(stuck_last_pos) < 0.03:
            stuck_timer += delta
            if stuck_timer > 2.5:
                stuck_timer = 0.0
                _unstuck_player()
        else:
            stuck_timer = 0.0
    stuck_last_pos = player.position if player != null else stuck_last_pos
    for fp_v in dyn_footprints.duplicate():
        var fp_node: MeshInstance3D = fp_v["node"]
        if not is_instance_valid(fp_node):
            dyn_footprints.erase(fp_v)
            continue
        var fp_age := elapsed - float(fp_v["born"])
        if fp_age > 25.0:
            fp_node.queue_free()
            dyn_footprints.erase(fp_v)
        elif fp_age > 18.0:
            var fp_f := 1.0 - (fp_age - 18.0) / 7.0
            fp_node.scale = Vector3(1.0, 0.22, 1.5) * fp_f
    for ball_v in snowballs.duplicate():
        if elapsed - float(ball_v["born"]) > 6.0:
            var ball_node: Node = ball_v["node"]
            if is_instance_valid(ball_node):
                ball_node.queue_free()
            snowballs.erase(ball_v)
    if message_timer > 0.0:
        message_timer -= delta
        if message_timer <= 0.0 and message_label != null:
            message_label.text = ""
    if dog_cooldown > 0.0:
        dog_cooldown -= delta
    for tracer_v in tracers.duplicate():
        var tracer: Dictionary = tracer_v
        tracer["life"] = float(tracer["life"]) - delta
        if float(tracer["life"]) <= 0.0:
            var tracer_node: Node = tracer["node"]
            if is_instance_valid(tracer_node):
                tracer_node.queue_free()
            tracers.erase(tracer_v)
    for resource_v in resources:
        var resource: Dictionary = resource_v
        if not bool(resource["active"]) and float(resource["respawn"]) > 0.0:
            resource["respawn"] = float(resource["respawn"]) - delta
            if float(resource["respawn"]) <= 0.0:
                resource["active"] = true
                var res_node: Node3D = resource["node"]
                res_node.visible = true
    if snow_particles != null and player != null:
        snow_particles.global_position = player.position + Vector3(0.0, 4.5, 0.0)
    _read_keyboard()
    if game_state == "playing":
        _update_player(delta)
        _update_ride(delta)
        _update_dog(delta)
        _update_enemies(delta)
        _update_wildlife(delta)
        _update_defenses(delta)
        _update_night_spawner(delta)
        _update_combat_fx(delta)
        _update_world_events(delta)
        _update_social_fx(delta)
        _update_fishing(delta)
        _update_music(delta)
        if worldmap_open:
            _update_worldmap()
        if cutscene_active:
            _update_cutscene(delta)
        if downed_pending:
            downed_timer -= delta
            if downed_timer <= 0.0:
                _respawn_at_glade()
        autosave_timer += delta
        if set_autosave_enabled and autosave_timer >= 45.0:
            autosave_timer = 0.0
            save_game(true)
        _update_survival(delta)
        _update_time_and_weather(delta)
        for zone_v in zones:
            var zone: Dictionary = zone_v
            var center: Vector3 = zone["pos"]
            var zone_dist := Vector2(player.position.x - center.x, player.position.z - center.z).length()
            if zone.has("label"):
                var zone_label: Label3D = zone["label"]
                if is_instance_valid(zone_label):
                    zone_label.visible = zone_dist < 24.0
            if zone_dist < 7.0:
                _discover_zone(str(zone["id"]))
    _update_ghost_preview()
    _update_preview()
    _update_multiplayer(delta)
    _update_camera(delta)
    _update_hud(false)
    _update_minimap()
    if player_arm_right != null and game_state == "playing":
        player_arm_right.rotation.x = lerpf(player_arm_right.rotation.x, 0.0, minf(1.0, delta * 5.0))

func _weather_name() -> String:
    return _weather_display_name(weather)

func _format_time() -> String:
    var hour := int(time_hours)
    var minute := int((time_hours - floor(time_hours)) * 60.0)
    return "%02d:%02d" % [hour, minute]

func _update_hud(force: bool) -> void:
    if stats_label == null:
        return
    var bandage_count := int(inventory.get("bandage", 0))
    var text := _tr("hud_line1") % [day, _format_time(), _weather_name(), int(round(_ambient_temperature()))] + "\n" \
        + _tr("hud_line2") % [int(round(health)), int(round(body_temp)), int(round(hunger)), int(round(stamina)), int(round(thirst))] + "\n" \
        + _tr("hud_line3") % [level, xp, skill_points, _item_count("wood"), _item_count("stone"), _item_count("scrap"), int(round(_total_weight()))] + "\n" \
        + _tr("hud_line4") % [Engine.get_frames_per_second(), net_ping_ms]
    var status_parts: Array[String] = []
    if body_temp < 25.0:
        status_parts.append(_tr("st_cold"))
    if hunger < 25.0:
        status_parts.append(_tr("st_hungry"))
    if health < 35.0:
        status_parts.append(_tr("st_injured"))
    if thirst < 25.0:
        status_parts.append(_tr("st_thirsty"))
    if bleed_timer > 0.0:
        status_parts.append(_tr("st_bleeding"))
    if sick_timer > 0.0:
        status_parts.append(_tr("st_sick"))
    if sprain_timer > 0.0:
        status_parts.append(_tr("st_sprained"))
    if wetness > 60.0:
        status_parts.append(_tr("st_soaked"))
    if oxygen < 40.0:
        status_parts.append(_tr("st_low_oxygen"))
    if weather == "storm":
        status_parts.append(_tr("st_storm"))
    if _near_heat_source():
        status_parts.append(_tr("st_warmth"))
    if bandage_count > 0:
        status_parts.append(_tr("st_bandage") % bandage_count)
    var status_text := "  |  ".join(status_parts)
    if force or text != last_hud_text or status_label.text != status_text:
        stats_label.text = text
        status_label.text = status_text
        last_hud_text = text
    var objective := _quest_text()
    if objective_label.text != objective:
        objective_label.text = objective
    var hotbar := _tr("hud_hotbar") % [
        _tr("hud_on") if bool(equipment["axe"]) else _tr("hud_off"), _tr("hud_on") if bool(equipment["pickaxe"]) else _tr("hud_off"),
        _tr("hud_on") if bool(equipment["bow"]) else _tr("hud_off"), _item_count("arrows"),
        _tr("hud_on") if bool(equipment["rifle"]) else _tr("hud_off"), _item_count("ammo"),
        _tr("hud_on") if bool(equipment["coat"]) else _tr("hud_off")]
    if hotbar_label.text != hotbar:
        hotbar_label.text = hotbar
    if crosshair_label != null:
        crosshair_label.visible = bool(equipment.get("rifle", false)) or bool(equipment.get("bow", false))
    _update_hint()
    _update_hud_redesign()

func _world_to_minimap(pos: Vector3) -> Vector2:
    var size := Vector2(132.0, 132.0)
    var u := clampf((pos.x - WORLD_MIN_X) / WORLD_WIDTH_X, 0.0, 1.0)
    var v := clampf((pos.z - WORLD_MIN_Z) / WORLD_WIDTH_Z, 0.0, 1.0)
    return Vector2(u * (size.x - 16.0) + 8.0, v * (size.y - 16.0) + 8.0)

func _update_minimap() -> void:
    if minimap_panel == null:
        return
    for zone_v in zones:
        var zone: Dictionary = zone_v
        var marker: ColorRect = minimap_markers.get(str(zone["id"]), null)
        if marker != null:
            var p := _world_to_minimap(zone["pos"])
            marker.position = p - marker.size * 0.5
            marker.visible = bool(zone["discovered"])
    if player_marker != null and player != null:
        player_marker.position = _world_to_minimap(player.position) - player_marker.size * 0.5
    if minimap_camera != null and player != null:
        var need_refresh := minimap_last_pos.distance_to(player.position) > 3.0 or elapsed - minimap_last_t > 2.5
        if need_refresh:
            minimap_last_pos = player.position
            minimap_last_t = elapsed
            minimap_camera.global_position = player.position + Vector3(0.0, 38.0, 0.001)
            minimap_camera.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
            if minimap_viewport != null:
                minimap_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

func toggle_hud() -> void:
    hud_hidden = not hud_hidden
    if ui_layer != null:
        ui_layer.visible = not hud_hidden

func toggle_radial() -> void:
    if radial_panel == null:
        return
    radial_panel.visible = not radial_panel.visible
    if radial_panel.visible:
        hide_panel()

func hide_radial() -> void:
    if radial_panel != null:
        radial_panel.visible = false

func _set_compass_visible(v: bool) -> void:
    if compass_line != null:
        compass_line.visible = v
    if compass_center_tick != null:
        compass_center_tick.visible = v
    for letter_v in compass_letters.values():
        var lbl := letter_v as Label
        if lbl != null:
            lbl.visible = v
    if compass_obj_marker != null:
        compass_obj_marker.visible = v
    if compass_wp_marker != null:
        compass_wp_marker.visible = v and waypoint_on

func show_panel(mode: String) -> void:
    panel_mode = mode
    hide_radial()
    panel.visible = true
    _set_compass_visible(false)
    refresh_panel()

func hide_panel() -> void:
    if panel != null:
        panel.visible = false
    _set_compass_visible(true)

func _clear_panel_buttons() -> void:
    for child in panel_buttons.get_children():
        if child == preview_rect:
            panel_buttons.remove_child(child)
        else:
            child.queue_free()

func _add_panel_button(text: String, callback: Callable, disabled := false) -> Button:
    var button := _make_button(text, panel_buttons, Vector2(348.0, 46.0) * (1.35 if set_big_touch else 1.0))
    button.disabled = disabled
    button.pressed.connect(callback)
    return button

func refresh_panel() -> void:
    if panel == null or not panel.visible:
        return
    _clear_panel_buttons()
    var inv_parts: Array[String] = []
    var sorted_keys: Array = inventory.keys()
    sorted_keys.sort()
    for sk in sorted_keys:
        if _item_count(str(sk)) > 0:
            inv_parts.append("%s %d" % [_item_label(str(sk)), _item_count(str(sk))])
    if recording_found:
        inv_parts.append("%s 1" % _item_label("recording"))
    var inv_text := " | ".join(inv_parts) if not inv_parts.is_empty() else _tr("bag_empty")
    var sorted_inv := inv_text
    match panel_mode:
        "menu":
            panel_title.text = _tr("title_menu")
            panel_body.text = inv_text + "\n\n" + _tr("menu_hint")
            _add_panel_button(_tr("btn_craftline"), func() -> void: show_panel("craft"))
            _add_panel_button(_tr("btn_building"), func() -> void: show_panel("build"))
            _add_panel_button(_tr("btn_mapft"), func() -> void: show_panel("map"))
            _add_panel_button(_tr("btn_journal"), func() -> void: show_panel("journal"))
            _add_panel_button(_tr("btn_skills") % skill_points, func() -> void: show_panel("skills"))
            _add_panel_button(_tr("btn_trading"), func() -> void: show_panel("merchant"))
            _add_panel_button(_tr("btn_chest"), func() -> void: show_panel("chest"))
            _add_panel_button(_tr("btn_lobby"), func() -> void: show_panel("mp"))
            _add_panel_button(_tr("btn_inspect"), func() -> void: show_panel("inspect"))
            _add_panel_button(_tr("btn_settings_save"), func() -> void: show_panel("settings"))
            _add_panel_button(_tr("btn_bandage"), func() -> void: use_bandage())

        "craft":
            panel_title.text = _tr("title_craft")
            panel_body.text = inv_text + "\n\n" + _tr("craft_station_hint")
            for recipe_v2 in _recipes():
                var recipe: Dictionary = recipe_v2
                var rid := str(recipe["id"])
                var label := _craft_name(str(recipe["name"])) + " - " + _cost_text(recipe["cost"])
                var disabled := not _can_afford(recipe["cost"])
                if str(recipe.get("station", "")) != "" and not _near_station(str(recipe["station"])):
                    disabled = true
                    label += " " + _tr("craft_near") % _station_name(str(recipe["station"]))
                _add_panel_button(label, func() -> void: craft_item(rid), disabled)
            _add_panel_button(_tr("back"), func() -> void: show_panel("menu"))
        "build":
            panel_title.text = _tr("title_build")
            panel_body.text = inv_text + "\n\n" + _tr("build_hint")
            for def_v2 in _build_definitions():
                var def: Dictionary = def_v2
                var bid := str(def["id"])
                var label2 := _craft_name(str(def["name"])) + " - " + _cost_text(def["cost"])
                _add_panel_button(label2, func() -> void: build_item(bid), not _can_afford(def["cost"]))
            _add_panel_button(_tr("back"), func() -> void: show_panel("menu"))
        "map":
            panel_title.text = _tr("title_map")
            panel_body.text = _tr("map_hint")
            for zone_v2 in zones:
                var zone2: Dictionary = zone_v2
                var zid := str(zone2["id"])
                var zname := _zone_name(zid, str(zone2["name"]))
                var discovered := bool(zone2["discovered"])
                _add_panel_button(zname + ("" if discovered else " " + _tr("undiscovered_zone")), func() -> void: fast_travel(zid), not discovered)
            _add_panel_button(_tr("back"), func() -> void: show_panel("menu"))
        "journal":
            panel_title.text = _tr("title_journal")
            var lines: Array[String] = []
            lines.append(_tr("journal_current") % _quest_text())
            lines.append(_tr("journal_recording") % _tr("yes" if recording_found else "no"))
            lines.append(_tr("journal_radio") % _tr("yes" if radio_repaired else "no"))
            lines.append(_tr("journal_tower") % _tr("yes" if tower_repaired else "no"))
            lines.append(_tr("journal_storms") % storms_survived)
            lines.append(_tr("journal_shelters") % _built_count("shelter"))
            lines.append(_tr("journal_bounty") % [_item_label(str(bounty.get("item", "-"))), int(bounty.get("progress", 0)), int(bounty.get("need", 0))])
            lines.append(_tr("journal_stats") % [int(elapsed / 60.0), int(stats_distance), stats_gathered, stats_kills])
            lines.append(_tr("journal_ach") % achievements_done.size())
            for ach_key in achievements_done.keys():
                lines.append("  - " + _ach_name(str(ach_key)))
            if codex.is_empty():
                lines.append(_tr("journal_codex_empty"))
            for cod_key in codex.keys():
                lines.append(_tr("journal_codex") % _codex_name(str(cod_key), str(codex[cod_key])))
            lines.append(_tr("journal_battery") % int(round(flashlight_battery)))
            for zone_v3 in zones:
                var zone3: Dictionary = zone_v3
                lines.append(_tr("journal_zone") % [_zone_name(str(zone3["id"]), str(zone3["name"])), _tr("zone_discovered" if bool(zone3["discovered"]) else "zone_unknown")])
            panel_body.text = "\n".join(lines)
            _add_panel_button(_tr("back"), func() -> void: show_panel("menu"))
        "merchant":
            panel_title.text = _tr("title_trading")
            if merchant_prices.is_empty():
                _roll_merchant_stock()
            var merch_lines: Array[String] = [_tr("merchant_intro")]
            for sell_item in merchant_prices.keys():
                merch_lines.append(_tr("merchant_buy") % [_item_label(str(sell_item)), int(merchant_prices[sell_item])])
            panel_body.text = "\n".join(merch_lines)
            if not _near_station("merchant"):
                panel_body.text += "\n\n" + _tr("merchant_visit")
            for buy_item in merchant_prices.keys():
                var bi := str(buy_item)
                _add_panel_button(_tr("btn_buy") % [_item_label(bi), int(merchant_prices[bi])], func() -> void: _merchant_buy(bi), _item_count("scrap") < int(merchant_prices[bi]))
            for sell_item2 in ["pelt", "ingot", "fat"]:
                var si := str(sell_item2)
                _add_panel_button(_tr("btn_sell") % [_item_label(si), _item_count(si)], func() -> void: _merchant_sell(si), _item_count(si) <= 0)
            _add_panel_button(_tr("back"), func() -> void: show_panel("menu"))
        "chest":
            panel_title.text = _tr("title_chest")
            var chest_lines: Array[String] = []
            if chest_storage.is_empty():
                chest_lines.append(_tr("chest_empty"))
            for citem in chest_storage.keys():
                chest_lines.append("%s: %d" % [_item_label(str(citem)), int(chest_storage[citem])])
            panel_body.text = "\n".join(chest_lines)
            _add_panel_button(_tr("btn_deposit"), func() -> void: _chest_deposit_all())
            _add_panel_button(_tr("btn_withdraw"), func() -> void: _chest_withdraw_all(), chest_storage.is_empty())
            _add_panel_button(_tr("back"), func() -> void: show_panel("menu"))
        "inspect":
            panel_title.text = _tr("title_inspect")
            panel_body.text = _tr("inspect_hint")
            for ikey in inventory.keys():
                var ik := str(ikey)
                if _item_count(ik) > 0:
                    _add_panel_button("%s x%d" % [_item_label(ik), _item_count(ik)], func() -> void: notify(_item_desc(ik)))
            _add_panel_button(_tr("back"), func() -> void: show_panel("menu"))
        "character":
            panel_title.text = _tr("title_character")
            var char_lines: Array[String] = [_tr("char_preview"), _tr("char_tint") % _tint_name(char_tint_idx), _tr("char_dog_trust") % dog_trust, "", _tr("char_equipment")]
            for eq_key in ["axe", "pickaxe", "coat", "bow", "rifle", "flashlight"]:
                char_lines.append("%s: %s" % [_item_label(eq_key), _tr("char_equipped" if bool(equipment.get(eq_key, false)) else "char_missing")])
            panel_body.text = "\n".join(char_lines)
            if preview_rect != null:
                if preview_rect.get_parent() != panel_buttons:
                    panel_buttons.add_child(preview_rect)
                preview_rect.visible = true
            _add_panel_button(_tr("char_change_tint") % _tint_name(char_tint_idx), func() -> void: _apply_char_tint(true))
            _add_panel_button(_tr("back"), func() -> void: show_panel("menu"))
        "mp":
            panel_title.text = _tr("title_lobby")
            var mp_lines: Array[String] = []
            if mp_mode == "off":
                mp_lines.append(_tr("mp_offline"))
                mp_lines.append(_tr("mp_device_addr") % _mp_local_address())
            elif mp_mode == "host":
                mp_lines.append(_tr("mp_hosting") % _mp_local_address())
            else:
                mp_lines.append(_tr("mp_connected") % mp_address)
            if not mp_last_error.is_empty():
                mp_lines.append(mp_last_error)
            mp_lines.append(_tr("mp_you") % [mp_my_name, _class_name(char_tint_idx), _tr("mp_ready_word") if mp_ready else _tr("mp_not_ready")])
            for pid_v in mp_peers.keys():
                var pinfo2: Dictionary = mp_peers[pid_v]
                mp_lines.append(_tr("mp_peer") % [str(pinfo2.get("name", "Guest")), _class_name(int(pinfo2.get("character", 0))), _tr("mp_ready_word") if bool(pinfo2.get("ready", false)) else _tr("mp_not_ready")])
            mp_lines.append(_tr("mp_sleepvotes") % mp_sleep_votes.size())
            if mp_mode == "client":
                mp_lines.append(_tr("mp_ip_hint"))
            if mp_down:
                mp_lines.append(_tr("mp_down_line"))
            panel_body.text = "\n".join(mp_lines)
            if mp_mode == "off":
                mp_ip_input = LineEdit.new()
                mp_ip_input.placeholder_text = _tr("mp_ip_hint")
                mp_ip_input.text = ""
                mp_ip_input.custom_minimum_size = Vector2(348.0, 44.0)
                mp_ip_input.add_theme_font_size_override("font_size", 16)
                mp_ip_input.text_submitted.connect(func(_t: String) -> void: _mp_join_from_field())
                panel_buttons.add_child(mp_ip_input)
                _add_panel_button(_tr("mp_host_game"), func() -> void: _mp_host())
                _add_panel_button(_tr("mp_join_ip_btn"), func() -> void: _mp_join_from_field())
            else:
                _add_panel_button(_tr("mp_ready_toggle"), func() -> void: _mp_toggle_ready())
                _add_panel_button(_tr("mp_character_change") % _class_name(char_tint_idx), func() -> void: _mp_set_character(char_tint_idx + 1))
                _add_panel_button(_tr("mp_vote_sleep") + (_tr("mp_voted") if mp_sleep_vote else ""), func() -> void:
                    mp_sleep_vote = not mp_sleep_vote
                    if mp_mode != "off":
                        _rpc_sleep_vote.rpc(mp_sleep_vote)
                    notify("Sleep vote sent."))
                if mp_mode == "client":
                    _add_panel_button(_tr("mp_reconnect"), func() -> void: _mp_join(mp_address))
                if mp_mode == "host":
                    for pid2_v in mp_peers.keys():
                        var pid2 := int(pid2_v)
                        var pname2 := str((mp_peers[pid2_v] as Dictionary).get("name", "Guest"))
                        _add_panel_button(_tr("mp_kick") % pname2, func() -> void: _mp_kick(pid2))
                if mp_mode == "host":
                    _add_panel_button(_tr("lobby_start"), func() -> void: _mp_host_start())
                _add_panel_button(_tr("mp_stop"), func() -> void: _mp_stop())
            _add_panel_button(_tr("back"), func() -> void: show_panel("menu"))
        "skills":
            panel_title.text = _tr("title_skills")
            panel_body.text = _tr("skills_header") % [skill_points, int(skills["survival"]), int(skills["tracker"]), int(skills["builder"]), int(skills["marksman"])]
            for skill_key in ["survival", "tracker", "builder", "marksman"]:
                var sk := str(skill_key)
                _add_panel_button(_tr("btn_train") % _skill_name(sk), func() -> void: train_skill(sk), skill_points <= 0)
            _add_panel_button(_tr("back"), func() -> void: show_panel("menu"))
        "settings":
            panel_title.text = _tr("settings_title")
            panel_body.text = inv_text + "\n\n" + _tr("set_quality_line") % quality.to_upper() + "\n" + _tr("set_quality_note") + "\n" + _tr("update_status_line") % _update_status_text()
            _add_group_header(_tr("grp_display"))
            _add_panel_button(_tr("lang_name") + ": " + set_language.to_upper(), func() -> void: _cycle_language())
            _add_group_header(_tr("grp_graphics"))
            _add_panel_button(_tr("set_quality_low"), func() -> void: _set_quality("low"); _save_settings())
            _add_panel_button(_tr("set_quality_med"), func() -> void: _set_quality("medium"); _save_settings())
            _add_panel_button(_tr("set_quality_high"), func() -> void: _set_quality("high"); _save_settings())
            _add_panel_button(_tr("set_render_scale") % int(round(render_scale * 100.0)), func() -> void: _cycle_render_scale())
            _add_panel_button(_tr("set_autoperf") + (_tr("set_on") if set_auto_perf else _tr("set_off")), func() -> void: _toggle_setting("auto_perf"))
            _add_panel_button(_tr("set_reset_graphics"), func() -> void: _reset_settings_category("graphics"))
            _add_group_header(_tr("grp_audio"))
            _add_panel_button(_tr("set_musicvol") % int(set_music_vol_db), func() -> void: _cycle_music_vol())
            _add_panel_button(_tr("set_sfxvol") % int(set_sfx_vol_db), func() -> void: _cycle_sfx_vol())
            _add_panel_button(_tr("set_dynamic") + (_tr("set_on") if set_dynamic_music else _tr("set_off")), func() -> void: _toggle_setting("dynamic_music"))
            _add_panel_button(_tr("set_reset_audio"), func() -> void: _reset_settings_category("audio"))
            _add_group_header(_tr("grp_controls"))
            _add_panel_button(_tr("set_sensitivity") % set_sensitivity, func() -> void: _toggle_setting("sensitivity"))
            _add_panel_button(_tr("set_invert") + (_tr("set_on") if set_invert_y else _tr("set_off")), func() -> void: _toggle_setting("invert_y"))
            _add_panel_button(_tr("set_haptics") + (_tr("set_on") if set_haptics else _tr("set_off")), func() -> void: _toggle_setting("haptics"))
            _add_panel_button(_tr("set_reset_controls"), func() -> void: _reset_settings_category("controls"))
            _add_group_header(_tr("grp_gameplay"))
            _add_panel_button(_tr("set_autosave") + (_tr("set_on") if set_autosave_enabled else _tr("set_off")), func() -> void: _toggle_setting("autosave_enabled"))
            _add_panel_button(_tr("set_tips") + (_tr("set_on") if set_tips_enabled else _tr("set_off")), func() -> void: _toggle_setting("tips_enabled"))
            _add_panel_button(_tr("set_reset_gameplay"), func() -> void: _reset_settings_category("gameplay"))
            _add_group_header(_tr("grp_accessibility"))
            _add_panel_button(_tr("set_contrast") + (_tr("set_on") if set_high_contrast else _tr("set_off")), func() -> void: _toggle_setting("high_contrast"))
            _add_panel_button(_tr("set_bigtouch") + (_tr("set_on") if set_big_touch else _tr("set_off")), func() -> void: _toggle_setting("big_touch"))
            _add_panel_button(_tr("set_flash") + (_tr("set_on") if set_reduce_flashing else _tr("set_off")), func() -> void: _toggle_setting("reduce_flashing"))
            _add_panel_button(_tr("set_reset_accessibility"), func() -> void: _reset_settings_category("accessibility"))
            _add_group_header(_tr("grp_multiplayer"))
            _add_panel_button(_tr("btn_open_lobby"), func() -> void: show_panel("mp"))
            _add_group_header(_tr("grp_data"))
            _add_panel_button(_tr("btn_save"), func() -> void: save_game())
            _add_panel_button(_tr("btn_load"), func() -> void: load_game())
            _add_panel_button(_tr("set_auto_update") + (_tr("set_on") if set_auto_update_check else _tr("set_off")), func() -> void: _toggle_setting("auto_update"))
            _add_panel_button(_tr("btn_check_update"), func() -> void: _check_for_updates(true), update_checking)
            if update_available:
                _add_panel_button(_tr("btn_update_now") + " (v" + update_latest_version + ")", func() -> void: _open_update_url())
            _add_panel_button(_tr("set_apply"), func() -> void: _save_settings(); notify(_tr("set_saved")))
            _add_panel_button(_tr("set_reset_all"), func() -> void: _reset_settings_category("all"))
            _add_panel_button(_tr("btn_pause"), func() -> void: pause_game())
            _add_panel_button(_tr("back"), func() -> void: _settings_back())
        "credits":
            panel_title.text = _tr("menu_credits")
            panel_body.text = _tr("credits_body")
            _add_panel_button(_tr("back"), func() -> void: _settings_back())
        "update":
            panel_title.text = _tr("title_update")
            if update_available:
                panel_body.text = _tr("update_available_body") % [update_latest_version, _current_version_name()]
                if update_release_notes.strip_edges() != "":
                    panel_body.text += "\n\n" + update_release_notes
            elif update_checking:
                panel_body.text = _tr("update_status_checking")
            else:
                panel_body.text = _update_status_text()
            if update_available:
                _add_panel_button(_tr("btn_update_now"), func() -> void: _open_update_url())
            _add_panel_button(_tr("btn_check_update"), func() -> void: _check_for_updates(true), update_checking)
            _add_panel_button(_tr("btn_update_later"), func() -> void: _update_back())
        _:
            panel_title.text = _tr("title_menu")
            panel_body.text = inv_text
    _fit_panel_to_content()
    call_deferred("_fit_panel_to_content")

func _fit_panel_to_content() -> void:
    if panel == null or panel_vbox == null or panel_scroll == null:
        return
    var vp := get_viewport().get_visible_rect().size
    if vp.y <= 0.0:
        vp = Vector2(960.0, 540.0)
    var buttons_h := panel_buttons.get_combined_minimum_size().y if panel_buttons != null else 0.0
    var scroll_h := panel_scroll.get_combined_minimum_size().y
    var need := panel_vbox.get_combined_minimum_size().y + maxf(0.0, buttons_h - scroll_h) + 26.0
    var max_h := maxf(200.0, vp.y - 48.0)
    var target := clampf(need, 200.0, max_h)
    panel.custom_minimum_size = Vector2(366.0, target)
    panel.size = Vector2(366.0, target)
    panel.position = ((vp - panel.size) * 0.5).round()

func train_skill(skill: String) -> bool:
    if skill_points <= 0 or not skills.has(skill):
        return false
    skills[skill] = int(skills[skill]) + 1
    skill_points -= 1
    if skill == "builder":
        _gain_xp(4)
    notify("Skill increased: " + _skill_name(skill))
    _update_hud(true)
    if panel.visible:
        refresh_panel()
    return true

func pause_game() -> void:
    if game_state != "playing":
        return
    game_state = "paused"
    overlay_title.text = _tr("pause_title")
    overlay_body.text = _tr("pause_body")
    overlay_resume_button.visible = true
    overlay.visible = true
    hide_panel()
    hide_radial()

func _show_end(won: bool) -> void:
    overlay_title.text = _tr("end_win_title") if won else _tr("end_lose_title")
    overlay_body.text = _tr("end_body_win" if won else "end_body_lose") % [day, storms_survived, stats_gathered, stats_kills, int(stats_distance), int(elapsed / 60.0)]
    overlay_resume_button.visible = false
    overlay.visible = true
    hide_panel()
    hide_radial()
    _play_tone(523.0 if won else 196.0, 0.25)

func save_game(silent := false) -> bool:
    var cfg := ConfigFile.new()
    cfg.set_value("run", "inventory", inventory)
    cfg.set_value("run", "skills", skills)
    cfg.set_value("run", "equipment", equipment)
    cfg.set_value("run", "health", health)
    cfg.set_value("run", "hunger", hunger)
    cfg.set_value("run", "thirst", thirst)
    cfg.set_value("run", "wetness", wetness)
    cfg.set_value("run", "calories", calories)
    cfg.set_value("run", "tool_durability", tool_durability)
    cfg.set_value("run", "tools_crafted", tools_crafted)
    cfg.set_value("run", "chest_storage", chest_storage)
    cfg.set_value("run", "blueprints", blueprints)
    _save_settings()
    cfg.set_value("run", "body_temp", body_temp)
    cfg.set_value("run", "stamina", stamina)
    cfg.set_value("run", "xp", xp)
    cfg.set_value("run", "level", level)
    cfg.set_value("run", "skill_points", skill_points)
    cfg.set_value("run", "quest_index", quest_index)
    cfg.set_value("run", "recording_found", recording_found)
    cfg.set_value("run", "radio_repaired", radio_repaired)
    cfg.set_value("run", "tower_repaired", tower_repaired)
    cfg.set_value("run", "storms_survived", storms_survived)
    cfg.set_value("run", "time_hours", time_hours)
    cfg.set_value("run", "day", day)
    cfg.set_value("run", "weather", weather)
    cfg.set_value("run", "storm_timer", storm_timer)
    cfg.set_value("run", "next_storm_in", next_storm_in)
    cfg.set_value("run", "weather_intensity", weather_intensity)
    cfg.set_value("run", "wind_speed", wind_speed)
    cfg.set_value("run", "wind_direction", wind_direction)
    cfg.set_value("run", "humidity", humidity)
    cfg.set_value("run", "day_length_seconds", day_length_seconds)
    cfg.set_value("run", "world_seed", world_seed)
    cfg.set_value("run", "generator_version", world_generator_version)
    cfg.set_value("format", "version", 1)
    cfg.set_value("run", "quality", quality)
    var explored_keys: Array[String] = []
    for explored_key in explored_cells.keys():
        if bool(explored_cells[explored_key]):
            explored_keys.append(str(explored_key))
    explored_keys.sort()
    cfg.set_value("run", "explored_cells", explored_keys)
    cfg.set_value("run", "map_exploration_mode", map_exploration_mode)
    cfg.set_value("run", "map_reveal_radius_m", map_reveal_radius_m)
    cfg.set_value("run", "player_pos", player.position)
    cfg.set_value("run", "player_facing", player_facing)
    var discovered: Array[String] = []
    for zone_v in zones:
        var zone: Dictionary = zone_v
        if bool(zone["discovered"]):
            discovered.append(str(zone["id"]))
    cfg.set_value("run", "discovered", discovered)
    var built_data: Array = []
    for built_v in built_objects:
        var built: Dictionary = built_v
        built_data.append({"id": str(built["id"]), "pos": built["pos"], "rot_y": float(built["rot_y"])})
    cfg.set_value("run", "built_objects", built_data)
    var active_flags: Array = []
    for resource_v in resources:
        var resource: Dictionary = resource_v
        active_flags.append(1 if bool(resource["active"]) else 0)
    cfg.set_value("run", "resource_active", active_flags)
    cfg.set_value("run", "respawn_point", respawn_point)
    var queue_data: Array = []
    for qv in craft_queue:
        var qd: Dictionary = qv
        queue_data.append({"id": str(qd["id"]), "remain": maxf(0.0, float(qd["finish"]) - elapsed)})
    cfg.set_value("run", "craft_queue", queue_data)
    var err := cfg.save("user://frostbound3d.cfg")
    if err == OK:
        if not silent:
            notify("Game saved.")
        return true
    if not silent:
        notify("Save failed.")
    return false

func load_game() -> bool:
    var cfg := ConfigFile.new()
    var err := cfg.load("user://frostbound3d.cfg")
    if err != OK:
        notify("No saved game found.")
        return false
    _reset_run()
    var saved_inventory: Dictionary = cfg.get_value("run", "inventory", {})
    for key_v in inventory.keys():
        var key := str(key_v)
        if saved_inventory.has(key):
            inventory[key] = int(saved_inventory[key])
    inventory["bandage"] = int(saved_inventory.get("bandage", 0))
    var saved_skills: Dictionary = cfg.get_value("run", "skills", {})
    for key_v in skills.keys():
        var key2 := str(key_v)
        if saved_skills.has(key2):
            skills[key2] = int(saved_skills[key2])
    var saved_equipment: Dictionary = cfg.get_value("run", "equipment", {})
    for key_v2 in equipment.keys():
        var key3 := str(key_v2)
        if saved_equipment.has(key3):
            equipment[key3] = bool(saved_equipment[key3])
    health = float(cfg.get_value("run", "health", 100.0))
    hunger = float(cfg.get_value("run", "hunger", 82.0))
    thirst = float(cfg.get_value("run", "thirst", 85.0))
    wetness = float(cfg.get_value("run", "wetness", 0.0))
    calories = float(cfg.get_value("run", "calories", 1600.0))
    var saved_dur: Dictionary = cfg.get_value("run", "tool_durability", {})
    for dur_key in tool_durability.keys():
        if saved_dur.has(dur_key):
            tool_durability[dur_key] = float(saved_dur[dur_key])
    tools_crafted = cfg.get_value("run", "tools_crafted", {})
    chest_storage = cfg.get_value("run", "chest_storage", {})
    blueprints = cfg.get_value("run", "blueprints", {})
    respawn_point = cfg.get_value("run", "respawn_point", Vector3(9999.0, 0.0, 9999.0))
    var saved_queue: Array = cfg.get_value("run", "craft_queue", [])
    craft_queue.clear()
    for qv in saved_queue:
        var qd2: Dictionary = qv
        craft_queue.append({"id": str(qd2.get("id", "")), "finish": elapsed + float(qd2.get("remain", 0.0))})
    body_temp = float(cfg.get_value("run", "body_temp", 86.0))
    stamina = float(cfg.get_value("run", "stamina", 100.0))
    xp = int(cfg.get_value("run", "xp", 0))
    level = int(cfg.get_value("run", "level", 1))
    skill_points = int(cfg.get_value("run", "skill_points", 0))
    quest_index = int(cfg.get_value("run", "quest_index", 0))
    recording_found = bool(cfg.get_value("run", "recording_found", false))
    radio_repaired = bool(cfg.get_value("run", "radio_repaired", false))
    tower_repaired = bool(cfg.get_value("run", "tower_repaired", false))
    storms_survived = int(cfg.get_value("run", "storms_survived", 0))
    time_hours = float(cfg.get_value("run", "time_hours", 8.0))
    day = int(cfg.get_value("run", "day", 1))
    weather = str(cfg.get_value("run", "weather", "clear"))
    if weather not in WEATHER_TYPES:
        weather = "clear"
    storm_timer = float(cfg.get_value("run", "storm_timer", 0.0))
    next_storm_in = float(cfg.get_value("run", "next_storm_in", storm_timer if storm_timer > 0.0 else 95.0))
    weather_intensity = float(cfg.get_value("run", "weather_intensity", _weather_target_intensity(weather)))
    wind_speed = float(cfg.get_value("run", "wind_speed", 0.15))
    wind_direction = float(cfg.get_value("run", "wind_direction", 0.0))
    humidity = float(cfg.get_value("run", "humidity", 0.55))
    day_length_seconds = float(cfg.get_value("run", "day_length_seconds", DAY_LENGTH))
    explored_cells.clear()
    for explored_key_v in (cfg.get_value("run", "explored_cells", []) as Array):
        explored_cells[str(explored_key_v)] = true
    var saved_map_mode := str(cfg.get_value("run", "map_exploration_mode", "personal"))
    if saved_map_mode in ["personal", "team"]:
        map_exploration_mode = saved_map_mode
    map_reveal_radius_m = float(cfg.get_value("run", "map_reveal_radius_m", 95.0))
    # v5.3/v5.4 saves without these fields keep defaults; no save wipe or forced migration failure.
    _set_quality(str(cfg.get_value("run", "quality", "medium")))
    var saved_pos: Vector3 = cfg.get_value("run", "player_pos", player.position)
    player.position = Vector3(saved_pos.x, ground_y(saved_pos.x, saved_pos.z), saved_pos.z)
    player_facing = cfg.get_value("run", "player_facing", Vector3(0.0, 0.0, -1.0))
    var discovered_arr: Array = cfg.get_value("run", "discovered", ["glade"])
    for zone_v2 in zones:
        var zone2: Dictionary = zone_v2
        zone2["discovered"] = discovered_arr.has(str(zone2["id"]))
    var built_saved: Array = cfg.get_value("run", "built_objects", [])
    for built_v2 in built_saved:
        var built2: Dictionary = built_v2
        _spawn_built_object(str(built2["id"]), built2["pos"], float(built2.get("rot_y", 0.0)), true)
    var active_saved: Array = cfg.get_value("run", "resource_active", [])
    for i in range(mini(active_saved.size(), resources.size())):
        var resource2: Dictionary = resources[i]
        resource2["active"] = int(active_saved[i]) == 1
        var res_node2: Node3D = resource2["node"]
        res_node2.visible = bool(resource2["active"])
    if flashlight != null:
        flashlight.visible = bool(equipment.get("flashlight", false))
    game_state = "playing"
    overlay.visible = false
    notify("Game loaded.")
    _update_hud(true)
    return true

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        var key_event := event as InputEventKey
        match key_event.keycode:
            KEY_ESCAPE:
                if cutscene_active:
                    _end_cutscene()
                elif worldmap_open:
                    _close_worldmap()
                elif radial_panel != null and radial_panel.visible:
                    hide_radial()
                elif panel.visible:
                    hide_panel()
                elif game_state == "playing":
                    pause_game()
                elif game_state == "paused":
                    resume_game()
            KEY_Q:
                toggle_radial()
            KEY_H:
                toggle_hud()
            KEY_SPACE:
                perform_interact()
            KEY_F:
                perform_melee()
            KEY_G:
                perform_ranged()
            KEY_C:
                show_panel("craft")
            KEY_B:
                show_panel("build")
            KEY_M:
                if worldmap_open:
                    _close_worldmap()
                else:
                    _open_worldmap()
            KEY_L:
                toggle_flashlight()
            KEY_R:
                if game_state != "playing":
                    restart_run()
    if event is InputEventScreenTouch:
        var touch := event as InputEventScreenTouch
        if touch.pressed:
            if touch.position.x < 430.0 and touch.position.y > 150.0 and joystick_id == -1:
                joystick_id = touch.index
                joystick_origin = touch.position
                joystick_input = Vector2.ZERO
                _show_joystick(touch.position, touch.position)
            elif touch.position.x > 470.0 and touch.position.y < 430.0 and camera_touch_id == -1 and not _point_in_ui_exclusive(touch.position):
                camera_touch_id = touch.index
                camera_last = touch.position
        else:
            if touch.index == joystick_id:
                joystick_id = -1
                joystick_input = Vector2.ZERO
                joystick_base.visible = false
                joystick_knob.visible = false
            if touch.index == camera_touch_id:
                camera_touch_id = -1
    elif event is InputEventScreenDrag:
        var drag := event as InputEventScreenDrag
        if drag.index == joystick_id:
            var offset: Vector2 = drag.position - joystick_origin
            if offset.length() > 56.0:
                offset = offset.normalized() * 56.0
            joystick_input = offset / 56.0
            _show_joystick(joystick_origin, joystick_origin + offset)
        elif drag.index == camera_touch_id:
            var delta_pos: Vector2 = drag.position - camera_last
            camera_last = drag.position
            camera_yaw -= delta_pos.x * 0.006 * set_sensitivity
            camera_pitch = clampf(camera_pitch + delta_pos.y * 0.004 * set_sensitivity * (-1.0 if set_invert_y else 1.0), -0.12, 0.80)
    elif event is InputEventMouseButton:
        var mouse_button := event as InputEventMouseButton
        if mouse_button.button_index == MOUSE_BUTTON_RIGHT:
            mouse_camera_drag = mouse_button.pressed and not _point_in_ui_exclusive(mouse_button.position)
            if mouse_camera_drag:
                camera_last = mouse_button.position
    elif event is InputEventMouseMotion and mouse_camera_drag:
        var motion := event as InputEventMouseMotion
        var delta_pos2: Vector2 = motion.position - camera_last
        camera_last = motion.position
        camera_yaw -= delta_pos2.x * 0.006 * set_sensitivity
        camera_pitch = clampf(camera_pitch + delta_pos2.y * 0.004 * set_sensitivity * (-1.0 if set_invert_y else 1.0), -0.12, 0.80)

func _show_joystick(origin: Vector2, knob_pos: Vector2) -> void:
    joystick_base.visible = true
    joystick_knob.visible = true
    joystick_base.position = origin - joystick_base.size * 0.5
    joystick_knob.position = knob_pos - joystick_knob.size * 0.5
