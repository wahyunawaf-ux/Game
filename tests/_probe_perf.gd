extends SceneTree

func _init() -> void:
    call_deferred("run")

func run() -> void:
    var packed := load("res://main.tscn") as PackedScene
    var t0 := Time.get_ticks_msec()
    var game := packed.instantiate()
    root.add_child(game)
    var wait_i := 0
    while str(game.get("flow_state")) != "menu" and wait_i < 4000:
        await process_frame
        wait_i += 1
    print("BUILD_MS=", Time.get_ticks_msec() - t0, " frames=", wait_i)
    var total_nodes := 0
    var mesh_nodes := 0
    var mm_nodes := 0
    var stack: Array = [game]
    while not stack.is_empty():
        var n: Node = stack.pop_back()
        total_nodes += 1
        if n is MeshInstance3D:
            mesh_nodes += 1
        elif n is MultiMeshInstance3D:
            mm_nodes += 1
        for c in n.get_children():
            stack.append(c)
    print("NODES total=", total_nodes, " mesh=", mesh_nodes, " multimesh=", mm_nodes)
    game.set("seen_intro", true)
    game.call("_menu_new_survival")
    for f in range(40):
        await process_frame
    var player: Node3D = game.get("player")
    print("quality=", str(game.get("quality")), " vp=", root.get_visible_rect().size, " scale3d=", root.scaling_3d_scale, " csf=", root.content_scale_factor)
    player.position = Vector3(0.0, float(game.call("ground_y", 0.0, 2.0)), 2.0)
    for f in range(30):
        await process_frame
    for i in range(6):
        var acc_fps := 0.0
        var acc_proc := 0.0
        var acc_phys := 0.0
        var acc_draw := 0.0
        var acc_prim := 0.0
        var n := 60
        for f in range(n):
            await process_frame
            acc_fps += Performance.get_monitor(Performance.TIME_FPS)
            acc_proc += Performance.get_monitor(Performance.TIME_PROCESS)
            acc_phys += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
            acc_draw += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
            acc_prim += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
        print("SEC", i, " fps=", snappedf(acc_fps / n, 0.1), " proc_ms=", snappedf(acc_proc / n * 1000.0, 0.2), " phys_ms=", snappedf(acc_phys / n * 1000.0, 0.2), " draws=", snappedf(acc_draw / n, 1.0), " prims=", int(acc_prim / n))
    quit(0)
