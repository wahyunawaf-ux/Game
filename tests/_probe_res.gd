extends SceneTree

func _init() -> void:
    call_deferred("run")

func run() -> void:
    var packed := load("res://main.tscn") as PackedScene
    var game := packed.instantiate()
    root.add_child(game)
    var wait_i := 0
    while str(game.get("flow_state")) != "menu" and wait_i < 4000:
        await process_frame
        wait_i += 1
    for f in range(5):
        await process_frame
    print("WINDOW=", root.size, " VISIBLE=", root.get_visible_rect().size, " CSF=", root.content_scale_factor, " TEX=", root.get_texture().get_image().get_size(), " SCALING3D=", root.scaling_3d_scale)
    quit(0)
