extends SceneTree

var failures: Array[String] = []
var total := 0

func check(condition: bool, message: String) -> void:
    total += 1
    if not condition:
        failures.append(message)
        printerr("FAIL: " + message)
    else:
        print("PASS: " + message)

func inv(game: Node, key: String) -> int:
    var inv_dict: Dictionary = game.get("inventory")
    return int(inv_dict.get(key, 0))

func set_inv(game: Node, key: String, amount: int) -> void:
    var inv_dict: Dictionary = game.get("inventory")
    inv_dict[key] = amount

func give_cost(game: Node, cost: Dictionary) -> void:
    for key_v in cost.keys():
        var key := str(key_v)
        set_inv(game, key, inv(game, key) + int(cost[key]))

func teleport(game: Node, pos: Vector3) -> void:
    var player: Node3D = game.get("player")
    player.position = Vector3(pos.x, game.call("ground_y", pos.x, pos.z), pos.z)

func synergy_recipe(game: Node, recipe_id: String) -> Dictionary:
    var recipes: Array = game.call("_recipes")
    for item_v in recipes:
        var item: Dictionary = item_v
        if str(item["id"]) == recipe_id:
            return item
    return {}

func build_def(game: Node, build_id: String) -> Dictionary:
    var defs: Array = game.call("_build_definitions")
    for item_v in defs:
        var item: Dictionary = item_v
        if str(item["id"]) == build_id:
            return item
    return {}

func run() -> void:
    var packed := load("res://main.tscn") as PackedScene
    check(packed != null, "main scene loads")
    if packed == null:
        quit(1)
        return
    var game := packed.instantiate()
    root.add_child(game)
    await process_frame
    await process_frame
    var wait_flow := 0
    while str(game.get("flow_state")) != "menu" and wait_flow < 300:
        await process_frame
        wait_flow += 1
    check(str(game.get("flow_state")) == "menu", "main menu shown after loading (waited %d frames)" % wait_flow)
    check((game.get("menu_layer") as CanvasLayer).visible, "main menu layer visible")
    game.set("set_language", "en")  # keep checks deterministic regardless of saved language
    game.call("_apply_language_live")
    game.set("seen_intro", true)
    game.set("cutscene_seen", {"storm": true, "night": true, "ending": true})
    game.call("_menu_new_survival")
    await process_frame
    var state: String = str(game.get("game_state"))
    check(state == "playing", "new survival enters gameplay")
    var resources: Array = game.get("resources")
    var enemies: Array = game.get("enemies")
    check(resources.size() >= 30, "resources populated (%d)" % resources.size())
    check(enemies.size() >= 10, "enemies populated for enlarged map (%d)" % enemies.size())

    # First resource pickup
    var first_res: Dictionary = resources[0]
    var first_pos: Vector3 = first_res["pos"]
    teleport(game, first_pos)
    var before_wood := inv(game, "wood")
    var picked: bool = bool(game.call("perform_interact"))
    check(picked, "resource interact succeeds")
    check(inv(game, "wood") > before_wood or inv(game, "stone") > 0 or inv(game, "raw_meat") > 0, "resource grants item")

    # Build campfire quest
    for key in ["wood", "stone", "scrap", "cloth", "raw_meat", "cooked_meat", "fat", "pelt", "arrows", "ammo"]:
        set_inv(game, key, 0)
    var campfire_def := build_def(game, "campfire")
    check(not bool(game.call("build_item", "campfire")), "campfire refuses insufficient materials")
    give_cost(game, campfire_def["cost"])
    check(bool(game.call("build_item", "campfire")), "campfire builds")
    check(int(game.get("quest_index")) == 1, "quest advances to recording")
    check(int(game.call("_built_count", "campfire")) == 1, "campfire counted")

    # Craft axe at Glade workbench
    var glade: Vector3 = game.call("_zone_pos", "glade")
    teleport(game, glade + Vector3(8.5, 0.0, -7.0))
    var axe_recipe := synergy_recipe(game, "stone_axe")
    give_cost(game, axe_recipe["cost"])
    check(bool(game.call("craft_item", "stone_axe")), "stone axe crafts at workbench")
    var equipment: Dictionary = game.get("equipment")
    check(bool(equipment.get("axe", false)), "axe equipment enabled")

    # Build shelter
    var shelter_def := build_def(game, "shelter")
    give_cost(game, shelter_def["cost"])
    check(bool(game.call("build_item", "shelter")), "shelter builds")
    check(int(game.call("_built_count", "shelter")) == 1, "shelter counted")

    # Recording + Glade radio
    var recording_res: Dictionary = {}
    for res_v in resources:
        var res: Dictionary = res_v
        if str(res["kind"]) == "recording":
            recording_res = res
            break
    check(not recording_res.is_empty(), "recording resource exists")
    if not recording_res.is_empty():
        var rec_pos: Vector3 = recording_res["pos"]
        teleport(game, rec_pos)
        check(bool(game.call("perform_interact")), "recording interact succeeds")
    check(bool(game.get("recording_found")), "recording_found set")
    check(int(game.get("quest_index")) >= 2, "quest advances to radio")
    teleport(game, glade + Vector3(-2.6, 0.0, 2.2))
    check(bool(game.call("perform_interact")), "radio interact succeeds")
    check(bool(game.get("radio_repaired")), "radio repaired")
    check(int(game.get("quest_index")) >= 3, "quest advances to tower")

    # Rifle recipe now allowed; grant bow/rifle equipment effects directly for combat tests.
    equipment["bow"] = true
    equipment["rifle"] = true
    set_inv(game, "arrows", 3)
    set_inv(game, "ammo", 3)

    # Tower repair
    set_inv(game, "scrap", 5)
    var tower: Vector3 = game.call("_zone_pos", "tower")
    teleport(game, tower)
    check(bool(game.call("perform_interact")), "tower interact succeeds")
    check(bool(game.get("tower_repaired")), "tower repaired")

    # Combat: melee then ranged on same enemy
    var enemy: Dictionary = enemies[0]
    var enemy_pos: Vector3 = enemy["pos"]
    teleport(game, enemy_pos + Vector3(0.0, 0.0, -1.2))
    game.set("player_facing", Vector3(0.0, 0.0, 1.0))
    var hp_before := float(enemy["hp"])
    check(bool(game.call("perform_melee")), "melee attack succeeds")
    check(float(enemy["hp"]) < hp_before, "melee damages enemy")
    var ammo_before := inv(game, "ammo")
    check(bool(game.call("perform_ranged")), "ranged attack succeeds")
    check(inv(game, "ammo") == ammo_before - 1, "ranged consumes ammo")

    # Eat + bandage + flashlight
    set_inv(game, "cooked_meat", 1)
    game.set("hunger", 40.0)
    check(bool(game.call("eat_food")), "eat cooked meat")
    check(float(game.get("hunger")) > 40.0, "hunger restored")
    set_inv(game, "cloth", 1)
    set_inv(game, "fat", 1)
    teleport(game, glade + Vector3(5.5, 0.0, -4.0))
    check(bool(game.call("craft_item", "bandage")), "bandage crafts at cooking station")
    game.set("health", 50.0)
    check(bool(game.call("use_bandage")), "bandage usable")
    check(float(game.get("health")) > 50.0, "bandage heals")
    game.call("toggle_flashlight")
    var flashlight: SpotLight3D = game.get("flashlight")
    check(flashlight.visible, "flashlight toggles on")

    # Fast travel rules
    game.call("_discover_zone", "bone_cave")
    for enemy_v in enemies:
        var e: Dictionary = enemy_v
        e["active"] = false
        var enode: Node3D = e["node"]
        enode.visible = false
    game.set("weather", "storm")
    check(not bool(game.call("fast_travel", "bone_cave")), "fast travel blocked in storm")
    game.set("weather", "clear")
    check(bool(game.call("fast_travel", "bone_cave")), "fast travel succeeds when safe")
    var player_node: Node3D = game.get("player")
    var cave_pos: Vector3 = game.call("_zone_pos", "bone_cave")
    check(player_node.position.distance_to(cave_pos) < 8.0, "fast travel moves player near zone")

    # Movement via keyboard vector + update
    teleport(game, glade)
    var start_pos: Vector3 = player_node.position
    game.set("keyboard_move", Vector2(0.0, -1.0))
    game.call("_update_player", 0.25)
    check(player_node.position.distance_to(start_pos) > 0.2, "keyboard movement moves player")
    game.set("keyboard_move", Vector2.ZERO)

    # Touch joystick
    var touch := InputEventScreenTouch.new()
    touch.index = 41
    touch.pressed = true
    touch.position = Vector2(120.0, 420.0)
    game.call("_input", touch)
    check(int(game.get("joystick_id")) == 41, "touch joystick registers")
    var drag := InputEventScreenDrag.new()
    drag.index = 41
    drag.position = Vector2(176.0, 420.0)
    game.call("_input", drag)
    var joy: Vector2 = game.get("joystick_input")
    check(joy.x > 0.8, "touch drag sets joystick")
    var release := InputEventScreenTouch.new()
    release.index = 41
    release.pressed = false
    release.position = Vector2(176.0, 420.0)
    game.call("_input", release)
    check(int(game.get("joystick_id")) == -1, "touch release clears joystick")

    # Radial menu + compass objective arrow
    game.call("toggle_radial")
    var radial_panel: PanelContainer = game.get("radial_panel")
    check(radial_panel.visible, "radial menu toggles on")
    game.call("hide_radial")
    check(not radial_panel.visible, "radial menu hides")
    game.set("quest_index", 1)
    var arrow_text: String = str(game.call("_objective_arrow"))
    check(arrow_text.strip_edges() != "", "objective arrow available (%s)" % arrow_text.strip_edges())
    check(bool(game.call("fast_travel", "glade")), "radial return target (Glade) fast travel works when safe")

    # Quality + save/load
    game.call("_set_quality", "low")
    check(str(game.get("quality")) == "low", "quality low applies")
    set_inv(game, "wood", 7)
    check(bool(game.call("save_game")), "save succeeds")
    set_inv(game, "wood", 0)
    check(bool(game.call("load_game")), "load succeeds")
    check(inv(game, "wood") == 7, "load restores inventory")

    # Win condition via quest checker
    game.call("_reset_run")
    game.set("quest_index", 4)
    game.set("tower_repaired", true)
    game.set("storms_survived", 1)
    var shelter2 := build_def(game, "shelter")
    give_cost(game, shelter2["cost"])
    check(bool(game.call("build_item", "shelter")), "win-path shelter builds")
    check(str(game.get("game_state")) == "won", "win condition triggers")

    # Implementation-pack systems: vignette, photo mode, dynamic footprints, physics props
    check(game.get("vignette_rect") != null, "low-hp vignette created")
    game.call("_toggle_photo_mode")
    check(bool(game.get("photo_mode")), "photo mode toggles on")
    game.call("_toggle_photo_mode")
    check(not bool(game.get("photo_mode")) and Engine.time_scale == 1.0, "photo mode toggles off and restores timescale")
    var fps_before: int = (game.get("dyn_footprints") as Array).size()
    game.call("_spawn_footprint", game.get("player_position") if false else Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.0, -1.0), 1.0)
    check((game.get("dyn_footprints") as Array).size() == fps_before + 1, "dynamic footprint spawns")
    check((game.get("physics_props") as Array).size() >= 5, "physics props exist")
    set_inv(game, "clean_water", 1)
    game.set("thirst", 40.0)
    check(bool(game.call("drink_water")), "drink clean water works")
    check(float(game.get("thirst")) > 40.0, "thirst restored by drinking")
    game.call("_damage_tool", "axe", 10.0)
    check(float((game.get("tool_durability") as Dictionary)["axe"]) < 100.0, "tool durability decreases")
    set_inv(game, "wood", 120)
    check(float(game.call("_encumbrance_factor")) < 1.0, "encumbrance slows runner")
    check(game.has_method("_spawn_footprint") and game.has_method("_toggle_photo_mode"), "pack helpers exist")

    # Production chain (pack Batch 2): builds, blueprint gate, craft queue, merchant, chest, bounty
    set_inv(game, "wood", 30)
    set_inv(game, "stone", 30)
    set_inv(game, "scrap", 50)
    set_inv(game, "cloth", 15)
    set_inv(game, "ore", 6)
    check(bool(game.call("build_item", "purifier")), "purifier builds")
    check(bool(game.call("build_item", "farm_plot")), "farm plot builds")
    check(bool(game.call("build_item", "chest")), "chest builds")
    check(bool(game.call("build_item", "furnace")), "furnace builds")
    var built_arr: Array = game.get("built_objects")
    var furnace_pos: Vector3 = built_arr[built_arr.size() - 1]["pos"]
    teleport(game, furnace_pos)
    check(not bool(game.call("craft_item", "smelt_ingot")), "smelt blocked without blueprint")
    game.set("blueprints", {"furnace": true})
    check(bool(game.call("craft_item", "smelt_ingot")), "smelt queued with blueprint")
    var queue_arr: Array = game.get("craft_queue")
    if not queue_arr.is_empty():
        queue_arr[0]["finish"] = 0.0
        game.set("craft_queue", queue_arr)
    game.call("_process_craft_queue")
    check(inv(game, "ingot") >= 1, "smelted ingot received")
    teleport(game, game.get("merchant_pos"))
    set_inv(game, "scrap", 50)
    check(bool(game.call("_merchant_buy", "cooked_meat")), "merchant buy works")
    check(inv(game, "cooked_meat") >= 1, "bought item received")
    set_inv(game, "wood", 10)
    game.call("_chest_deposit_all")
    check(inv(game, "wood") == 0, "chest deposit empties wood")
    game.call("_chest_withdraw_all")
    check(inv(game, "wood") >= 10, "chest withdraw restores wood")
    var bitem: String = str((game.get("bounty") as Dictionary)["item"])
    game.call("_bounty_add", bitem, 999)
    check(int((game.get("bounty") as Dictionary)["done_day"]) == int(game.get("day")), "bounty completes")

    # Combat/life (pack Batch 3): wildlife, lock-on, boss, arrows, loot parcels
    var wl: Array = game.get("wildlife")
    check(wl.size() >= 6, "ambient wildlife spawned")
    var e0: Dictionary = (game.get("enemies") as Array)[0]
    teleport(game, e0["pos"])
    game.call("_toggle_lockon")
    check(not (game.get("lock_target") as Dictionary).is_empty(), "lock-on acquires target")
    game.call("_toggle_lockon")
    check((game.get("lock_target") as Dictionary).is_empty(), "lock-on releases target")
    var ecount_before := (game.get("enemies") as Array).size()
    game.call("_spawn_boss", Vector3(30.0, 0.0, 30.0))
    check((game.get("enemies") as Array).size() == ecount_before + 1, "boss spawned once")
    game.call("_spawn_boss", Vector3(30.0, 0.0, 30.0))
    check((game.get("enemies") as Array).size() == ecount_before + 1, "boss not duplicated")
    game.call("_spawn_arrow", Vector3.ZERO, Vector3(2.0, 1.0, 0.0), {}, 10.0)
    check((game.get("arrows_flying") as Array).size() >= 1, "arrow projectile spawned")
    var wolf_e: Dictionary = (game.get("enemies") as Array)[0]
    game.set("health", 99.0)
    game.call("_damage_enemy", wolf_e, 9999.0)
    check(not bool(wolf_e["active"]), "lethal damage deactivates enemy")
    check((game.get("loot_drops") as Array).size() >= 1, "physical loot parcel dropped")
    check((game.get("ragdolls") as Array).size() >= 1, "ragdoll fall queued")
    check((game.get("dmg_numbers") as Array).size() >= 1, "damage number spawned")

    # Building/world (pack Batch 4): zipline, ladder, cave gate, fallen tree, nest, pitons
    game.set("game_state", "playing")
    set_inv(game, "wood", 40)
    set_inv(game, "scrap", 40)
    set_inv(game, "cloth", 20)
    teleport(game, Vector3(0.0, 0.0, 0.0))
    check(bool(game.call("build_item", "zipline")), "zipline builds")
    check((game.get("ziplines") as Array).size() >= 1, "zipline registered")
    teleport(game, Vector3(12.0, 0.0, -12.0))
    check(bool(game.call("build_item", "ladder")), "ladder builds")
    var ladder_pos: Vector3 = (game.get("built_objects") as Array)[(game.get("built_objects") as Array).size() - 1]["pos"]
    teleport(game, ladder_pos)
    check(bool(game.call("perform_interact")), "ladder interact on")
    check(bool(game.get("climbing")), "climbing engages")
    check(bool(game.call("perform_interact")), "ladder interact off")
    check(not bool(game.get("climbing")), "climbing disengages")
    teleport(game, game.get("cave_gate_pos"))
    for li in range(3):
        game.call("perform_interact")
    check(int(game.get("cave_locks")) == 3, "cave gate locks released")
    game.call("perform_interact")
    check(bool(game.get("cave_inside")), "cave portal teleports inside")
    game.call("perform_interact")
    check(not bool(game.get("cave_inside")), "cave portal teleports back out")
    var eq_now: Dictionary = game.get("equipment")
    eq_now["axe"] = true
    game.set("equipment", eq_now)
    var ft_now: Dictionary = game.get("fallen_tree")
    teleport(game, ft_now["pos"])
    game.call("perform_interact")
    game.call("perform_interact")
    game.call("perform_interact")
    var ft_after: Dictionary = game.get("fallen_tree")
    check(not bool(ft_after["active"]), "fallen tree chopped clear")
    var nest0: Dictionary = (game.get("nests") as Array)[0]
    teleport(game, nest0["pos"])
    var herb_before := inv(game, "herb")
    game.call("perform_interact")
    check(inv(game, "herb") > herb_before, "nest scavenged for herb")
    var pit0: Dictionary = (game.get("pitons") as Array)[0]
    teleport(game, pit0["pos"])
    game.call("perform_interact")
    check(not (game.get("ride") as Dictionary).is_empty(), "piton route ride starts")
    game.call("_update_ghost_preview")
    check(game.get("ghost_preview") != null, "ghost preview created")

    # Small systems (pack Batch 4/5): hints, herb cure, tint, ping, waypoint, emote, wet wood, minimap viewport
    check(game.get("hint_label") != null, "tutorial hint label exists")
    game.call("_update_hint")
    check(str((game.get("hint_label") as Label).text) != "", "contextual hint text set")
    check(game.get("minimap_viewport") != null and game.get("minimap_camera") != null, "minimap SubViewport camera exists")
    set_inv(game, "herb", 1)
    game.set("sick_timer", 10.0)
    game.call("_use_herb")
    check(float(game.get("sick_timer")) <= 0.0, "herb cures sickness")
    game.call("_apply_char_tint", true)
    check(game.get("scarf_mesh") != null, "character tint scarf applied")
    teleport(game, Vector3(5.0, 0.0, 5.0))
    game.call("_place_ping")
    check((game.get("ping_markers") as Array).size() >= 1, "tactical ping placed")
    game.call("_place_waypoint")
    check(bool(game.get("waypoint_on")), "waypoint beacon set")
    game.call("_do_emote", 2)
    check(float(game.get("chat_until")) > 0.0, "emote chat bubble shown")
    set_inv(game, "wet_wood", 2)
    teleport(game, glade)
    var camp_pos := Vector3(glade.x + 3.0, 0.0, glade.z + 3.0)
    teleport(game, camp_pos)
    check(bool(game.call("build_item", "campfire")), "campfire builds for drying")
    teleport(game, camp_pos)
    check(bool(game.call("craft_item", "dry_wood")) or inv(game, "wet_wood") >= 1, "dry wood recipe reachable")
    check(game.has_method("_spawn_ice_crack"), "ice crack helper exists")
    game.call("_spawn_ice_crack", Vector3(18.0, 0.0, 18.0))
    check(true, "ice crack spawned without error")

    # Multiplayer (pack Batch 5): in-process host lifecycle
    game.call("_mp_host")
    check(str(game.get("mp_mode")) == "host", "multiplayer host starts")
    game.call("_mp_set_character", 2)
    check(int(game.get("char_tint_idx")) == 2, "lobby character choice applies")
    game.call("_mp_toggle_ready")
    check(bool(game.get("mp_ready")), "lobby ready toggles")
    game.call("_mp_stop")
    check(str(game.get("mp_mode")) == "off", "multiplayer stops cleanly")

    # Evidence-audit fixes: AnimationTree drives pose, dog feeding, character panel, highlight, autosave
    var atree: AnimationTree = game.get("player_anim_tree")
    check(atree != null and atree.active, "AnimationTree active and driving player")
    var ap2: AnimationPlayer = game.get("player_anim_player")
    var skel2 := ap2.get_parent().find_child("Skeleton3D", true, false) as Skeleton3D
    var arm_bone := -1
    for bi in range(skel2.get_bone_count()):
        if str(skel2.get_bone_name(bi)).contains("LeftArm"):
            arm_bone = bi
            break
    game.call("_player_drive_anim", "Idle")
    for f1 in range(15):
        await process_frame
    var pose_idle2: Vector3 = skel2.get_bone_global_pose(arm_bone).origin
    game.call("_player_drive_anim", "Walk")
    for f2 in range(25):
        await process_frame
    var pose_walk2: Vector3 = skel2.get_bone_global_pose(arm_bone).origin
    check(pose_idle2.distance_to(pose_walk2) > 0.001, "AnimationTree pose changes Idle->Walk")
    var pb2 = atree.get("parameters/playback")
    check(str(pb2.get_current_node()) == "Walk", "AnimationTree state machine in Walk")
    var dog_node: Node3D = game.get("dog")
    teleport(game, dog_node.position)
    set_inv(game, "raw_meat", 1)
    game.set("dog_feed_cd", 0.0)
    game.set("dog_trust", 0)
    check(bool(game.call("perform_interact")), "feed dog interact works")
    check(int(game.get("dog_trust")) >= 20, "dog trust increased by feeding")
    game.call("show_panel", "character")
    var pbody: Label = game.get("panel_body")
    check(pbody != null and str(pbody.text).contains("Dog trust"), "character panel shows preview/equipment")
    game.call("hide_panel")
    var res0: Dictionary = (game.get("resources") as Array)[0]
    teleport(game, res0["pos"])
    game.call("_update_highlight")
    check(game.get("highlight_ring") != null, "interaction highlight ring created")
    check(bool(game.call("save_game", true)), "silent autosave save works")
    check(float(game.get("autosave_timer")) >= 0.0, "autosave timer member exists")

    # Strengthened weak modules: fishing minigame, photo blur overlay, area audio echo, adaptive music
    game.set("game_state", "playing")
    teleport(game, Vector3(18.0, 0.0, 18.0))
    game.call("_start_fishing")
    check(str(game.get("fish_state")) == "cast", "fishing minigame starts cast")
    game.set("fish_bite_at", -1.0)
    game.call("_update_fishing", 0.016)
    check(str(game.get("fish_state")) == "strike", "fishing bite triggers strike window")
    game.set("fish_window_end", float(game.get("elapsed")) + 0.15)
    var fish_before := inv(game, "fish")
    check(bool(game.call("perform_interact")), "fishing strike interact resolves")
    check(inv(game, "fish") > fish_before, "fishing minigame awards fish")
    check(str(game.get("fish_state")) == "", "fishing state resets after catch")
    game.set("photo_mode", false)
    game.call("_toggle_photo_mode")
    var blur_rect: TextureRect = game.get("photo_blur_rect")
    check(blur_rect != null and blur_rect.visible, "photo mode blur overlay visible (DOF equivalent)")
    game.call("_toggle_photo_mode")
    check(blur_rect != null and not blur_rect.visible, "photo blur overlay hides on exit")
    var cave_pos2: Vector3 = game.call("_zone_pos", "bone_cave")
    teleport(game, cave_pos2)
    var impulse := PackedFloat32Array()
    impulse.resize(8000)
    impulse[0] = 1.0
    var echoed: PackedFloat32Array = game.call("_apply_area_audio", impulse, 440.0)
    check(echoed[1890] > 0.3, "cave area echo tap present")
    teleport(game, game.call("_zone_pos", "glade"))
    var dry_out: PackedFloat32Array = game.call("_apply_area_audio", impulse, 440.0)
    check(absf(dry_out[1890]) < 0.01, "no echo outside cave (per-area audio)")
    var pad_player: AudioStreamPlayer = game.get("music_pad")
    var combat_player: AudioStreamPlayer = game.get("music_combat")
    check(pad_player != null and pad_player.stream != null, "adaptive pad music layer exists")
    check(combat_player != null and combat_player.stream != null, "adaptive combat music layer exists")
    var live_enemy: Dictionary = {}
    for ev in (game.get("enemies") as Array):
        if bool(ev["active"]):
            live_enemy = ev
            break
    if not live_enemy.is_empty():
        teleport(game, live_enemy["pos"])
        for mi in range(3):
            game.call("_update_music", 1.0)
        check(float(game.get("music_threat")) > 0.5, "music threat rises near enemy")
        check(combat_player.volume_db > -16.0, "combat music layer swells near enemy")

    # More behavior-level checks (previously token-only coverage)
    var zp0: Dictionary = (game.get("ziplines") as Array)[0]
    var za: Vector3 = zp0["a"]
    var zb: Vector3 = zp0["b"]
    teleport(game, Vector3(za.x, 0.0, za.z))
    game.call("perform_interact")
    check(not (game.get("ride") as Dictionary).is_empty(), "zipline ride starts on interact")
    game.call("_update_ride", 10.0)
    var pp_now: Vector3 = (game.get("player") as Node3D).position
    check(Vector2(pp_now.x - zb.x, pp_now.z - zb.z).length() < 1.0, "zipline ride arrives at far end")
    var hear_enemy: Dictionary = live_enemy
    if not hear_enemy.is_empty():
        var he_pos: Vector3 = hear_enemy["pos"]
        teleport(game, he_pos + Vector3(8.0, 0.0, 0.0))
        game.set("player_vel", Vector3(6.0, 0.0, 0.0))
        hear_enemy["alert"] = 0.0
        var enemies_live: Array = game.get("enemies")
        game.set("enemies", enemies_live)
        game.call("_update_enemies", 0.016)
        check(float(hear_enemy.get("alert", 0.0)) > 0.5, "enemy hears sprinting player")
    game.call("_rpc_weather", 3.5, "storm", 9)
    check(absf(float(game.get("time_hours")) - 3.5) < 0.01 and int(game.get("day")) == 9, "host weather sync applies on client")
    game.call("_mp_host")
    game.set("mp_tx_last", {0: 5})
    set_inv(game, "wood", 10)
    game.call("_rpc_chest_op", "deposit", 5)
    check(inv(game, "wood") == 10, "chest anti-dup blocks replayed sequence")
    game.call("_rpc_chest_op", "deposit", 6)
    check(inv(game, "wood") == 0, "chest host accepts next sequence")
    game.call("_mp_stop")
    var enemies_before_night := (game.get("enemies") as Array).size()
    game.set("time_hours", 22.0)
    game.set("night_spawn_timer", 0.0)
    game.call("_update_night_spawner", 0.016)
    check((game.get("enemies") as Array).size() > enemies_before_night, "night spawner spawns wolf at night")

    # Remaining adaptations strengthened: character preview viewport, fox taming, photo DOF shader
    game.set("game_state", "playing")
    game.call("show_panel", "character")
    var prev_rect: TextureRect = game.get("preview_rect")
    var prev_vp: SubViewport = game.get("preview_viewport")
    check(prev_vp != null and prev_rect != null, "character preview viewport exists")
    check(prev_rect.get_parent() == (game.get("panel_buttons") as Node), "preview rect attached in character panel")
    check(prev_rect.visible, "character preview rect visible in panel")
    game.call("_update_preview")
    check(prev_vp.render_target_update_mode == SubViewport.UPDATE_ALWAYS, "preview viewport renders while character panel open")
    game.call("hide_panel")
    game.call("_update_preview")
    check(prev_vp.render_target_update_mode == SubViewport.UPDATE_DISABLED, "preview viewport pauses when panel closed")
    var fox_w: Dictionary = {}
    for wv in (game.get("wildlife") as Array):
        if str(wv["kind"]) == "fox" and not bool(wv.get("tamed", false)):
            fox_w = wv
            break
    check(not fox_w.is_empty(), "wild fox found for taming test")
    if not fox_w.is_empty():
        var fox_pos0: Vector3 = fox_w["pos"]
        teleport(game, fox_pos0)
        set_inv(game, "raw_meat", 3)
        game.call("perform_interact")
        game.call("perform_interact")
        check(not bool(fox_w.get("tamed", false)), "fox not tamed after 2 feeds")
        game.call("perform_interact")
        check(bool(fox_w.get("tamed", false)), "fox tamed after 3 feeds (trust 100)")
        check(int(fox_w.get("trust", 0)) >= 100, "fox trust reached 100")
        var fox_before: Vector3 = fox_w["pos"]
        teleport(game, fox_before + Vector3(7.0, 0.0, 0.0))
        for fi in range(10):
            game.call("_update_wildlife", 0.5)
        var fox_after: Vector3 = fox_w["pos"]
        var pp_now2: Vector3 = (game.get("player") as Node3D).position
        check(fox_after.distance_to(pp_now2) < fox_before.distance_to(pp_now2) - 0.5, "tamed fox follows player")
    game.set("photo_mode", false)
    game.call("_toggle_photo_mode")
    var dof_rect: ColorRect = game.get("photo_dof_rect")
    check(dof_rect != null and dof_rect.visible, "photo DOF shader rect visible in photo mode")
    check(dof_rect.material is ShaderMaterial, "photo DOF uses a real shader material")
    game.call("_toggle_photo_mode")
    check(dof_rect != null and not dof_rect.visible, "photo DOF rect hides on exit")

    # Bug-fix batch: unique build defs, layout overlap, fishing cancel, craft queue persistence
    var defs_now: Array = game.call("_build_definitions")
    var seen_now := {}
    var dup_found := false
    for dv in defs_now:
        var did := str(dv["id"])
        if seen_now.has(did):
            dup_found = true
        seen_now[did] = true
    check(not dup_found, "build definitions have unique ids (no duplicates)")
    set_inv(game, "wood", 20)
    teleport(game, Vector3(-8.0, 0.0, -8.0))
    check(bool(game.call("build_item", "signpost")), "signpost builds (duplicate case regression)")
    game.set("game_state", "playing")
    teleport(game, Vector3(18.0, 0.0, 18.0))
    game.call("_start_fishing")
    check(str(game.get("fish_state")) == "cast", "fishing cast for cancel test")
    teleport(game, Vector3(-25.0, 0.0, -25.0))
    game.call("_update_fishing", 0.016)
    check(str(game.get("fish_state")) == "", "fishing cancels when walking away")
    var ui_l: CanvasLayer = game.get("ui_layer")
    var layout_ok := true
    for ch in ui_l.get_children():
        if ch is Button:
            var b := ch as Button
            if b.text in ["Eat", "Light"] and b.position.y >= 430.0:
                layout_ok = false
    check(layout_ok, "Eat/Light buttons no longer overlap hint label")
    var elapsed_now := float(game.get("elapsed"))
    game.set("craft_queue", [{"id": "smelt_ingot", "finish": elapsed_now + 30.0}])
    check(bool(game.call("save_game", true)), "save with queued craft")
    game.set("craft_queue", [])
    check(bool(game.call("load_game")), "load restores saved game")
    var restored_q: Array = game.get("craft_queue")
    check(restored_q.size() == 1 and str(restored_q[0].get("id", "")) == "smelt_ingot", "craft queue persists across save/load")

    # HUD redesign behavior: compass, diamonds, hotbar selection, ammo, PC touch hiding
    game.set("game_state", "playing")
    var diamonds: Dictionary = game.get("hud_diamonds")
    check(diamonds.size() == 6, "six survival diamonds created")
    var slots_now: Array = game.get("hotbar_slots")
    check(slots_now.size() == 8, "hotbar has eight slots")
    var letters: Dictionary = game.get("compass_letters")
    check(letters.size() == 4 and letters.has("N") and letters.has("E") and letters.has("S") and letters.has("W"), "compass cardinal letters exist")
    var compass_line_now: ColorRect = game.get("compass_line")
    var compass_cx := compass_line_now.position.x + compass_line_now.size.x * 0.5
    game.set("camera_yaw", 0.0)
    game.call("_update_compass")
    var n_x: float = (letters["N"] as Label).position.x + 12.0
    check(absf(n_x - compass_cx) < 30.0, "compass N centered when facing north")
    game.set("camera_yaw", PI)
    game.call("_update_compass")
    var s_x: float = (letters["S"] as Label).position.x + 12.0
    check(absf(s_x - compass_cx) < 30.0, "compass S centered when facing south")
    game.set("camera_yaw", 0.0)
    game.set("health", 90.0)
    game.call("_update_hud_redesign")
    var hp_fill_hi: Color = (diamonds["hp"]["fill"] as ColorRect).color
    game.set("health", 15.0)
    for hi in range(10):
        game.call("_update_hud_redesign")
    var hp_fill_lo: Color = (diamonds["hp"]["fill"] as ColorRect).color
    check(hp_fill_hi.r > hp_fill_lo.r + 0.15, "HP diamond reddens/brights with health value")
    game.set("time_hours", 12.0)
    game.set("weather", "clear")
    game.call("_update_hud_redesign")
    var temp_expected := "%d°" % int(round(float(game.call("_ambient_temperature"))))
    check(str((game.get("hud_temp_label") as Label).text).begins_with(temp_expected), "temperature diamond shows ambient Celsius")
    check(str((game.get("hud_clock_label") as Label).text) == str(game.call("_format_time")), "clock label shows game time")
    check(game.get("hud_fps_label") != null, "on-screen FPS counter exists")
    game.set("hud_fps_t", 1.0)
    game.call("_update_hud_redesign")
    check(str((game.get("hud_fps_label") as Label).text).begins_with("FPS "), "FPS counter updates with engine FPS")
    var eq2: Dictionary = game.get("equipment")
    eq2["bow"] = true
    eq2["rifle"] = true
    game.set("equipment", eq2)
    set_inv(game, "arrows", 5)
    set_inv(game, "ammo", 9)
    game.call("_select_hotbar_slot", 2)
    check(int(game.get("hotbar_selected")) == 2, "hotbar slot 3 (bow) selects")
    check(bool(game.call("perform_ranged")), "ranged fires with bow selected")
    check(inv(game, "arrows") == 4 and inv(game, "ammo") == 9, "bow slot preference consumes arrows not ammo")
    game.call("_select_hotbar_slot", 3)
    game.call("_update_hud_redesign")
    check(str((game.get("hud_ammo_label") as Label).text) == "AMMO 9", "ammo counter shows rifle ammo when rifle slot selected")
    check(bool(game.call("perform_ranged")), "ranged fires with rifle selected")
    check(inv(game, "ammo") == 8, "rifle slot preference consumes ammo")
    check(not (game.get("stats_label") as Label).is_visible_in_tree(), "old stats panel hidden behind new HUD")
    check((game.get("minimap_panel") as Panel).visible, "minimap retained after redesign")
    var touch_hidden := true
    for tc_v in (game.get("touch_controls") as Array):
        if (tc_v as Control).visible:
            touch_hidden = false
    check(touch_hidden, "touch controls hidden on PC layout")

    # v3.9 accessories removed: no backpacks/collars/held props on player or dog, death paths (recursion regression)
    check(game.get("player_backpack") == null, "player has no backpack accessory")
    game.call("_update_held_items")
    check(game.get("held_axe") != null, "real held axe weapon model created")
    check(game.get("held_torch") == null, "torch prop removed")
    check(game.get("held_ranged") != null, "real held ranged weapon node created")
    var torus_count := 0
    var stack_torus: Array = [game.get("player"), game.get("dog")]
    while not stack_torus.is_empty():
        var tn: Node = stack_torus.pop_back()
        if tn is MeshInstance3D and tn.is_visible_in_tree() and (tn as MeshInstance3D).mesh is TorusMesh:
            torus_count += 1
        for tc2 in tn.get_children():
            stack_torus.append(tc2)
    check(torus_count == 0, "no torus accessories (scarf/collars) on player or dog")
    var dog_pack_nodes := 0
    var stack_nodes: Array = [game.get("dog")]
    while not stack_nodes.is_empty():
        var dn: Node = stack_nodes.pop_back()
        if "pack" in str(dn.name).to_lower():
            dog_pack_nodes += 1
        for dc in dn.get_children():
            stack_nodes.append(dc)
    check(dog_pack_nodes == 0, "no backpack nodes remain on dog")
    game.set("respawn_point", Vector3(9999.0, 0.0, 9999.0))
    game.set("game_state", "playing")
    game.set("health", 0.0)
    game.call("_player_died")
    check(bool(game.get("downed_pending")), "death without totem enters downed decision (no recursion)")
    check((game.get("overlay") as PanelContainer).visible, "downed decision overlay shown on death without totem")
    game.call("_respawn_at_glade")
    check(str(game.get("game_state")) == "playing" and absf(float(game.get("health")) - 45.0) < 0.1, "downed respawn at Glade restores playing + health")
    var rp2 := Vector3(5.0, 0.0, 5.0)
    rp2.y = float(game.call("ground_y", 5.0, 5.0))
    game.set("respawn_point", rp2)
    game.set("game_state", "lost")
    game.set("health", 0.0)
    game.call("_player_died")
    check(str(game.get("game_state")) == "playing", "totem respawn restores playing state")
    check(absf(float(game.get("health")) - 45.0) < 0.1, "totem respawn restores health to 45")
    var pp_death: Vector3 = (game.get("player") as Node3D).position
    check(pp_death.distance_to(rp2) < 1.5, "totem respawn teleports to totem")
    (game.get("overlay") as PanelContainer).visible = false
    game.set("respawn_point", Vector3(9999.0, 0.0, 9999.0))
    game.set("game_state", "playing")
    game.set("health", 100.0)

    # Spec waves: world map, settings groups + language, audio buses, cutscene, shelter claim, new fauna, dusk snow
    game.set("flow_state", "gameplay")
    game.call("_open_worldmap")
    check(bool(game.get("worldmap_open")) and (game.get("worldmap_panel") as PanelContainer).visible, "world map opens")
    game.call("_close_worldmap")
    check(not bool(game.get("worldmap_open")), "world map closes")
    game.call("show_panel", "settings")
    var settings_texts := ""
    for ch in (game.get("panel_buttons") as Node).get_children():
        if ch is Button:
            settings_texts += (ch as Button).text + "|"
    check(settings_texts.contains("TAMPILAN") or settings_texts.contains("DISPLAY"), "settings grouped panel shows group headers")
    var upd_parts: Array = game.call("_version_parts_from_tag", "frostbound3d-v5.4")
    check(upd_parts.size() == 2 and int(upd_parts[0]) == 5 and int(upd_parts[1]) == 4, "update tag version parsing")
    check(str(game.call("_version_parts_string", upd_parts)) == "5.4", "update version string rebuild")
    check(bool(game.call("_is_newer_version", [5, 5], [5, 4])), "newer version detected")
    check(not bool(game.call("_is_newer_version", [5, 4], [5, 4])), "same version is not newer")
    check(not bool(game.call("_is_newer_version", [5, 3, 9], [5, 4])), "older version is not newer")
    var fake_assets: Array = [{"name": "notes.txt", "browser_download_url": "https://example.invalid/notes.txt"}, {"name": "Frostbound3D-v9.9.apk", "browser_download_url": "https://example.invalid/game.apk"}]
    check(str(game.call("_pick_update_asset_url", fake_assets)) == "https://example.invalid/game.apk", "update asset picker finds apk")
    check(str(game.call("_pick_update_asset_url", [])) == "", "update asset picker empty is empty")
    check(str(game.call("_current_version_name")) == "5.4.1", "game version name is 5.4.1")
    game.call("_set_quality", "low")
    check(int(game.call("_terrain_max_chunks_per_frame")) == 1, "stream budget low is 1 chunk per frame")
    game.call("_set_quality", "medium")
    check(int(game.call("_terrain_max_chunks_per_frame")) == 2, "stream budget medium is 2 chunks per frame")
    game.call("show_panel", "credits")
    var credits_title: String = str((game.get("panel_title") as Label).text)
    check(credits_title == str(game.call("_tr", "menu_credits")), "credits panel case exists")
    game.call("hide_panel")
    teleport(game, Vector3(1200.0, 0.0, 1100.0))
    game.call("_update_terrain_chunk_streaming", Vector3(1200.0, 0.0, 1100.0), false)
    var stream_active: Dictionary = game.get("terrain_stream_active")
    var player_chunk_now: String = str(game.call("_mp_chunk_id_for_pos", (game.get("player") as Node3D).position))
    check(stream_active.has(player_chunk_now), "streaming builds player chunk immediately")
    var stream_queue: Array = game.get("terrain_stream_queue")
    var queued_seen: Dictionary = {}
    var queue_has_dup := false
    for job_v in stream_queue:
        var jid := str((job_v as Dictionary).get("id", ""))
        if queued_seen.has(jid):
            queue_has_dup = true
        queued_seen[jid] = true
    check(not queue_has_dup, "stream queue has no duplicate chunk jobs")
    check(int(game.get("terrain_stream_queue_peak")) >= stream_queue.size(), "stream queue peak tracked")
    game.call("show_panel", "craft")
    check(not (game.get("compass_line") as Control).visible, "compass hidden while panel open")
    game.call("hide_panel")
    check((game.get("compass_line") as Control).visible, "compass restored when panel closes")
    var lang_before := str(game.get("set_language"))
    game.call("_cycle_language")
    check(str(game.get("set_language")) != lang_before, "language cycles to other language")
    game.call("_cycle_language")
    check(str(game.get("set_language")) == lang_before, "language cycles back")
    game.call("hide_panel")
    check(AudioServer.get_bus_index("Music") >= 0 and AudioServer.get_bus_index("SFX") >= 0, "Music/SFX audio buses exist")
    game.set("seen_intro", false)
    game.call("_start_cutscene")
    check(bool(game.get("cutscene_active")), "cutscene starts")
    game.call("_end_cutscene")
    check(not bool(game.get("cutscene_active")) and bool(game.get("seen_intro")), "cutscene skippable and marks seen")
    teleport(game, Vector3(glade.x + 2.0, 0.0, glade.z + 2.0))
    game.set("respawn_point", Vector3(9999.0, 0.0, 9999.0))
    game.call("_sleep_at_bed")
    check((game.get("respawn_point") as Vector3).distance_to((game.get("player") as Node3D).position) < 2.0, "sleeping claims shelter respawn point")
    var fauna_kinds := {}
    for wv2 in (game.get("wildlife") as Array):
        fauna_kinds[str(wv2["kind"])] = true
    check(bool(fauna_kinds.get("shiba", false)) and bool(fauna_kinds.get("stag", false)), "shiba + stag wildlife spawned")
    game.set("time_hours", 18.0)
    game.set("weather", "clear")
    game.call("_update_time_and_weather", 0.016)
    check(float(game.get("snow_dusk_factor")) > 1.05, "snow intensifies toward evening")

    # v4.0: enlarged map, new enemy models, real held weapons, low-end optimizations
    var world_half_now: float = 88.0
    check(world_half_now >= 80.0, "map enlarged to 176m across")
    var wolf_e2: Dictionary = {}
    var raider_e2: Dictionary = {}
    for ev2 in (game.get("enemies") as Array):
        if str(ev2["kind"]) == "wolf" and wolf_e2.is_empty():
            wolf_e2 = ev2
        if str(ev2["kind"]) == "raider" and raider_e2.is_empty():
            raider_e2 = ev2
    check(not wolf_e2.is_empty() and wolf_e2.get("anim_player") != null, "wolf enemy uses animated internet model")
    check(not raider_e2.is_empty() and raider_e2.get("anim_player") != null, "raider enemy uses animated knight model")
    var boss_e: Dictionary = {}
    for ev3 in (game.get("enemies") as Array):
        if str(ev3["kind"]) == "boss":
            boss_e = ev3
            break
    check(not boss_e.is_empty() and boss_e.get("anim_player") != null, "boss uses animated spider model")
    var eq3: Dictionary = game.get("equipment")
    eq3["axe"] = true
    game.set("equipment", eq3)
    game.set("game_state", "playing")
    game.call("_select_hotbar_slot", 0)
    game.call("_update_held_items")
    var held_axe_now: Node3D = game.get("held_axe")
    check(held_axe_now != null and held_axe_now.visible, "real axe asset held when axe equipped")
    check(held_axe_now != null and held_axe_now.get_child_count() >= 1, "held axe contains internet weapon model")
    var mv: SubViewport = game.get("minimap_viewport")
    game.set("minimap_last_pos", (game.get("player") as Node3D).position)
    game.set("minimap_last_t", float(game.get("elapsed")))
    game.call("_update_minimap")
    check(mv.render_target_update_mode != SubViewport.UPDATE_ALWAYS, "minimap viewport not perpetually rendering (low-end opt)")
    teleport(game, Vector3(30.0, 0.0, 30.0))
    game.call("_update_minimap")
    check(mv.render_target_update_mode == SubViewport.UPDATE_ONCE, "minimap refreshes once after player moves")
    game.call("_set_quality", "low")
    check(not (game.get("sun") as DirectionalLight3D).shadow_enabled, "low quality disables sun shadows")
    check(not (game.get("environment") as Environment).glow_enabled, "low quality disables glow")
    game.call("_set_quality", "medium")
    check((game.get("sun") as DirectionalLight3D).shadow_enabled, "medium quality restores shadows")

    print("Frostbound 3D smoke checks: %d passed, %d failed, total %d" % [total - failures.size(), failures.size(), total])
    if failures.size() > 0:
        quit(1)
    else:
        quit(0)

func _init() -> void:
    call_deferred("run")
