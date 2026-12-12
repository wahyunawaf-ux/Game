extends SceneTree

func check(cond: bool, msg: String, failures: Array) -> void:
    if cond:
        print("PASS: ", msg)
    else:
        failures.append(msg)
        printerr("FAIL: ", msg)

func run() -> void:
    var failures: Array = []
    var packed := load("res://main.tscn") as PackedScene
    var game := packed.instantiate()
    root.add_child(game)
    var wait_i := 0
    while str(game.get("flow_state")) != "menu" and wait_i < 4000:
        await process_frame
        wait_i += 1
    var width_x := float(game.get("WORLD_MAX_X")) - float(game.get("WORLD_MIN_X"))
    var width_z := float(game.get("WORLD_MAX_Z")) - float(game.get("WORLD_MIN_Z"))
    check(width_x == 3200.0, "world X extent 3200 m", failures)
    check(width_z == 3125.0, "world Z extent 3125 m", failures)
    check(width_x * width_z == 10000000.0, "bounding rectangle area exactly 10,000,000 m2", failures)
    check(int(game.call("_terrain_chunk_cols")) == 26, "chunk columns 26", failures)
    check(int(game.call("_terrain_chunk_rows")) == 25, "chunk rows 25", failures)
    check(int(game.call("_terrain_chunk_count")) == 650, "650 total chunks incl partial edges", failures)
    print("WORLD_DIMENSIONS x=", width_x, " z=", width_z, " area=", width_x * width_z, " chunks=", int(game.call("_terrain_chunk_count")))
    quit(1 if not failures.is_empty() else 0)

func _init() -> void:
    call_deferred("run")
