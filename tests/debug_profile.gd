extends SceneTree

func _init() -> void:
    call_deferred("run")

func run() -> void:
    var packed := load("res://main.tscn") as PackedScene
    var game := packed.instantiate()
    root.add_child(game)
    await process_frame
    await process_frame
    var wait_i := 0
    while str(game.get("flow_state")) != "menu" and wait_i < 300:
        await process_frame
        wait_i += 1
    game.set("seen_intro", true)
    game.call("_menu_new_survival")
    for f in range(30):
        await process_frame
    var player: Node3D = game.get("player")
    player.position = Vector3(0.0, float(game.call("ground_y", 0.0, 2.0)), 2.0)
    for f in range(15):
        await process_frame
    var world: Node3D = game.get("world")
    var buckets := {}
    var total_visible := 0
    var total_all := 0
    var shadow_casters := 0
    var stack: Array = []
    for c in world.get_children():
        stack.append(c)
    while not stack.is_empty():
        var n: Node = stack.pop_back()
        for c in n.get_children():
            stack.append(c)
        if not (n is MeshInstance3D or n is MultiMeshInstance3D):
            continue
        total_all += 1
        var mi := n as GeometryInstance3D
        if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
            shadow_casters += 1
        if not mi.is_visible_in_tree():
            continue
        if mi.global_position.distance_to(player.position) > 60.0:
            continue
        total_visible += 1
        var top: Node = n
        while top.get_parent() != null and top.get_parent() != world:
            top = top.get_parent()
        var key := str(top.name)
        if key.begins_with("@") or key == "":
            key = top.get_class()
        buckets[key] = int(buckets.get(key, 0)) + 1
    var sorted_keys: Array = buckets.keys()
    sorted_keys.sort_custom(func(a, b) -> bool: return int(buckets[a]) > int(buckets[b]))
    print("PROFILE total_mesh_nodes=", total_all, " visible_within_60m=", total_visible, " shadow_casters=", shadow_casters)
    for k in sorted_keys.slice(0, 16):
        print("BUCKET ", k, " = ", buckets[k])
    quit(0)
