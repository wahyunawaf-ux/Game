extends SceneTree
func _init() -> void:
    call_deferred("run")

func save_shot(path: String) -> void:
    await RenderingServer.frame_post_draw
    await RenderingServer.frame_post_draw
    var image := root.get_texture().get_image()
    if image == null or image.is_empty():
        printerr("SHOT_FAIL empty ", path)
        return
    if image.save_png(path) != OK:
        printerr("SHOT_FAIL save ", path)
        return
    print("SHOT_OK ", path, " ", image.get_width(), "x", image.get_height())

func run() -> void:
    var packed := load("res://main.tscn") as PackedScene
    var game := packed.instantiate(); root.add_child(game)
    var w := 0
    while str(game.get("flow_state")) != "menu" and w < 4000:
        await process_frame; w += 1
    game.call("_enter_gameplay"); game.set("game_state","playing")
    for i in range(45): await process_frame
    var player: Node3D = game.get("player")
    var out_dir := "/data/tmp/opencode/shots_world10km2"; DirAccess.make_dir_recursive_absolute(out_dir)
    # Condition screenshots + world map + regions; pixel verification intentionally separate.
    var scenarios := [
        ["morning_clear", 6.5, "clear", 0.0, Vector3(0,0,4)],
        ["noon_clear", 13.0, "clear", 0.0, Vector3(0,0,4)],
        ["night_clear", 23.0, "clear", 0.0, Vector3(0,0,4)],
        ["local_fog", 7.0, "local_fog", 0.8, Vector3(-1370,0,-140)],
        ["snow", 12.0, "snow", 0.7, Vector3(0,0,4)],
        ["storm", 12.0, "storm", 1.0, Vector3(0,0,4)],
        ["forest", 7.0, "cloudy", 0.3, Vector3(-1180,0,-1080)],
        ["valley", 7.0, "local_fog", 0.5, Vector3(-1370,0,-140)],
        ["mountain", 13.0, "clear", 0.0, Vector3(1370,0,120)],
        ["lake", 7.0, "local_fog", 0.4, Vector3(80,0,-1320)],
        ["plains", 13.0, "wind", 0.5, Vector3(-160,0,1260)],
    ]
    for sc_v in scenarios:
        var sc: Array = sc_v
        var name := str(sc[0]); var hour: float = sc[1]; var wx := str(sc[2]); var intensity: float = sc[3]; var pos: Vector3 = sc[4]
        game.set("time_hours",hour); game.set("weather",wx); game.set("weather_intensity",intensity); game.set("humidity",0.75); game.set("wind_speed",1.5)
        player.position = Vector3(pos.x, float(game.call("ground_y",pos.x,pos.z)), pos.z)
        for i in range(18): await process_frame
        game.call("_update_hud",true); game.call("_update_terrain_chunk_streaming", player.position, true)
        for i in range(12): await process_frame
        await save_shot(out_dir.path_join("world10km2_" + name + ".png"))
    # World map full/pan/zoom screenshot + minimap + language switches
    game.set("time_hours",12.0); game.set("weather","clear"); game.set("weather_intensity",0.0); player.position=Vector3.ZERO
    game.call("_reveal_explored_around", player.position)
    for i in range(12): await process_frame
    await save_shot(out_dir.path_join("world10km2_minimap.png"))
    game.call("_open_worldmap"); for i in range(12): await process_frame
    await save_shot(out_dir.path_join("world10km2_worldmap.png"))
    var wm_center: Vector2 = game.get("wm_center"); wm_center.x = 1100.0; wm_center.y = 900.0; game.set("wm_center",wm_center); game.set("wm_zoom",700.0)
    for i in range(12): await process_frame; game.call("_update_worldmap")
    await save_shot(out_dir.path_join("world10km2_worldmap_pan_zoom.png"))
    game.set("set_language","id"); game.call("_apply_language_live"); for i in range(8): await process_frame
    await save_shot(out_dir.path_join("world10km2_worldmap_id.png"))
    quit(0)
