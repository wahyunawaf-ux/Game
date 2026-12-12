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
    var err := image.save_png(path)
    if err != OK:
        printerr("SHOT_FAIL save ", path, " ", err)
        return
    print("SHOT_OK ", path, " ", image.get_width(), "x", image.get_height())

func run() -> void:
    var packed := load("res://main.tscn") as PackedScene
    var game := packed.instantiate()
    root.add_child(game)
    var wait_i := 0
    while str(game.get("flow_state")) != "menu" and wait_i < 4000:
        await process_frame
        wait_i += 1
    var vp: Vector2 = root.get_visible_rect().size
    print("SHOT_VP ", vp, " window ", root.size, " csf ", root.content_scale_factor)
    game.call("_enter_gameplay")
    for i in range(90):
        await process_frame
    game.call("show_panel", "build")
    for i in range(10):
        await process_frame
    await save_shot("/data/tmp/opencode/shots/hud_build_%d.png" % int(root.size.x))
    game.call("show_panel", "mp")
    for i in range(10):
        await process_frame
    await save_shot("/data/tmp/opencode/shots/hud_lobby_%d.png" % int(root.size.x))
    game.call("hide_panel")
    game.set("keyboard_move", Vector2(0.2, -1.0))
    for i in range(60):
        await process_frame
    game.set("keyboard_move", Vector2.ZERO)
    await save_shot("/data/tmp/opencode/shots/hud_play_%d.png" % int(root.size.x))
    for tc_v in (game.get("touch_controls") as Array):
        var tc := tc_v as Control
        if tc != null:
            tc.visible = true
    for i in range(5):
        await process_frame
    await save_shot("/data/tmp/opencode/shots/hud_touch_%d.png" % int(root.size.x))
    quit(0)
