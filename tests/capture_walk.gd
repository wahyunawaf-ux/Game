extends SceneTree

func _init() -> void:
    call_deferred("run")

func _hide_labels(node: Node) -> void:
    if node is Label3D:
        (node as Label3D).visible = false
    for child in node.get_children():
        _hide_labels(child)

func run() -> void:
    var packed := load("res://main.tscn") as PackedScene
    if packed == null:
        printerr("capture walk failed: main scene did not load")
        quit(1)
        return
    var game := packed.instantiate()
    root.add_child(game)
    print("CAPTURE_STAGE scene_added")
    for i in range(60):
        await process_frame
    print("CAPTURE_STAGE settled")
    game.set("keyboard_move", Vector2(0.0, -1.0))
    for i in range(150):
        await process_frame
    print("CAPTURE_STAGE walked")
    game.set("keyboard_move", Vector2.ZERO)
    game.set("camera_yaw", 0.05)
    game.set("camera_pitch", -0.04)
    game.call("_update_camera", 0.016)
    game.set("game_state", "paused")
    var ui_layer: CanvasLayer = game.get("ui_layer")
    if ui_layer != null:
        ui_layer.visible = false
    _hide_labels(game)
    print("CAPTURE_STAGE ui_hidden")
    await RenderingServer.frame_post_draw
    await RenderingServer.frame_post_draw
    var image := root.get_texture().get_image()
    if image == null or image.is_empty():
        printerr("capture walk failed: empty viewport image")
        quit(1)
        return
    var path := "/data/tmp/opencode/frostbound-previews/matched-game-walk.png"
    var err := image.save_png(path)
    if err != OK:
        printerr("capture walk failed to save: ", err)
        quit(1)
        return
    print("CAPTURE_OK ", path, " ", image.get_width(), "x", image.get_height())
    quit(0)
