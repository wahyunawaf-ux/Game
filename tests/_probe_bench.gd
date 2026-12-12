extends SceneTree

func _init() -> void:
    call_deferred("run")

func count(node: Node, kinds: Dictionary) -> void:
    var stack: Array = [node]
    while not stack.is_empty():
        var n: Node = stack.pop_back()
        for k in kinds.keys():
            if n.is_class(k):
                kinds[k] = int(kinds[k]) + 1
        if n is GPUParticles3D:
            kinds["particle_amount"] = int(kinds["particle_amount"]) + int((n as GPUParticles3D).amount)
        for c in n.get_children():
            stack.append(c)

func run() -> void:
    var packed := load("res://main.tscn") as PackedScene
    var t0 := Time.get_ticks_msec()
    var game := packed.instantiate()
    root.add_child(game)
    var wait_i := 0
    while str(game.get("flow_state")) != "menu" and wait_i < 6000:
        await process_frame
        wait_i += 1
    print("BENCH BUILD_MS=", Time.get_ticks_msec() - t0, " frames=", wait_i)
    var kinds := {"Node3D": 0, "MeshInstance3D": 0, "MultiMeshInstance3D": 0, "StaticBody3D": 0, "CollisionShape3D": 0, "CharacterBody3D": 0, "Label3D": 0, "Sprite3D": 0, "particle_amount": 0}
    count(game, kinds)
    print("BENCH NODES ", kinds)
    print("BENCH MEM static=", snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1), "MB tex=", snappedf(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, 0.1), "MB")
    game.set("seen_intro", true)
    game.set("set_auto_perf", false)
    game.call("_menu_new_survival")
    for f in range(40):
        await process_frame
    var player: Node3D = game.get("player")
    player.position = Vector3(0.0, float(game.call("ground_y", 0.0, 2.0)), 2.0)
    for f in range(30):
        await process_frame
    print("BENCH QUALITY=", str(game.get("quality")), " scale3d=", root.scaling_3d_scale)
    for q_v in [["low", 0.75], ["medium", 1.0], ["high", 1.0]]:
        var q: String = q_v[0]
        game.call("_set_quality", q)
        game.set("render_scale", q_v[1])
        game.call("_apply_render_scale")
        for f in range(12):
            await process_frame
        for i in range(3):
            var acc_fps := 0.0
            var acc_proc := 0.0
            var acc_phys := 0.0
            var acc_draw := 0.0
            var acc_prim := 0.0
            var n2 := 45
            for f in range(n2):
                await process_frame
                acc_fps += Performance.get_monitor(Performance.TIME_FPS)
                acc_proc += Performance.get_monitor(Performance.TIME_PROCESS)
                acc_phys += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
                acc_draw += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
                acc_prim += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
            print("BENCH Q=", q, " SEC", i, " fps=", snappedf(acc_fps / n2, 0.1), " proc_ms=", snappedf(acc_proc / n2 * 1000.0, 0.2), " phys_ms=", snappedf(acc_phys / n2 * 1000.0, 0.2), " draws=", snappedf(acc_draw / n2, 1.0), " prims=", int(acc_prim / n2), " scale=", root.scaling_3d_scale)
    print("BENCH FINAL mem=", snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1), "MB")
    quit(0)
