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

func set_lang(game: Node, lang: String) -> void:
    game.set("set_language", lang)
    game.call("_apply_language_live")
    for i in range(6):
        await process_frame

func snap_panels(game: Node, lang: String, tag: String) -> void:
    for mode in ["journal", "craft", "build", "skills", "character", "merchant", "inspect", "map", "settings", "mp"]:
        game.call("show_panel", mode)
        for i in range(8):
            await process_frame
        await save_shot("/data/tmp/opencode/shots/l10n_%s_%s.png" % [tag, mode])
    game.call("hide_panel")
    for i in range(4):
        await process_frame

func run() -> void:
    var packed := load("res://main.tscn") as PackedScene
    var game := packed.instantiate()
    root.add_child(game)
    var wait_i := 0
    while str(game.get("flow_state")) != "menu" and wait_i < 4000:
        await process_frame
        wait_i += 1
    game.call("_enter_gameplay")
    for i in range(60):
        await process_frame
    game.set("recording_found", true)
    game.set("radio_repaired", true)
    game.set("tower_repaired", true)
    game.set("skill_points", 3)
    var inv: Dictionary = game.get("inventory")
    inv["wood"] = 6
    inv["stone"] = 4
    inv["scrap"] = 12
    inv["pelt"] = 2
    var ach: Dictionary = game.get("achievements_done")
    ach["first_craft"] = true
    ach["first_trade"] = true
    var codex: Dictionary = game.get("codex")
    codex["storm"] = "Snowstorm"
    codex["boss"] = "Meteor Horror awakened"
    game.call("_update_hud", true)
    for i in range(10):
        await process_frame
    await set_lang(game, "en")
    await save_shot("/data/tmp/opencode/shots/l10n_en_hud.png")
    await snap_panels(game, "en", "en")
    await set_lang(game, "id")
    await save_shot("/data/tmp/opencode/shots/l10n_id_hud.png")
    await snap_panels(game, "id", "id")
    # live switch back to EN while a panel is open
    game.call("show_panel", "journal")
    for i in range(6):
        await process_frame
    await set_lang(game, "en")
    await save_shot("/data/tmp/opencode/shots/l10n_switch_live_en.png")
    await set_lang(game, "id")
    await save_shot("/data/tmp/opencode/shots/l10n_switch_live_id.png")
    quit(0)
