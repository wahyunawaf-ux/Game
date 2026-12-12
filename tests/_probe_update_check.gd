extends SceneTree

func _init() -> void:
    call_deferred("run")

func run() -> void:
    var packed := load("res://main.tscn") as PackedScene
    var game := packed.instantiate()
    root.add_child(game)
    var w := 0
    while str(game.get("flow_state")) != "menu" and w < 4000:
        await process_frame
        w += 1
    print("UPDATEPROBE flow=", game.get("flow_state"), " version=", game.call("_current_version_name"))
    # 1) Simulated newer release -> available + panel opens at menu
    var fake_new := JSON.stringify({
        "tag_name": "frostbound3d-v9.9",
        "name": "Frostbound 9.9 Test",
        "body": "Test notes line",
        "assets": [{"name": "Frostbound3D-v9.9.apk", "browser_download_url": "https://example.invalid/Frostbound3D-v9.9.apk"}],
    })
    game.call("_on_update_request_completed", HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), fake_new.to_utf8_buffer())
    print("UPDATEPROBE newer available=", game.get("update_available"), " latest=", game.get("update_latest_version"), " url=", game.get("update_download_url"), " panel=", game.get("panel_mode"), " panel_visible=", (game.get("panel") as Control).visible)
    game.call("_update_back")
    for i in range(5):
        await process_frame
    print("UPDATEPROBE after_back flow=", game.get("flow_state"), " menu_visible=", (game.get("menu_layer") as CanvasLayer).visible, " panel_visible=", (game.get("panel") as Control).visible)
    # 2) Simulated current release -> up to date, panel must not auto-open from handler
    var fake_cur := JSON.stringify({"tag_name": "frostbound3d-v5.4", "name": "Current", "body": "", "assets": []})
    game.call("_on_update_request_completed", HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), fake_cur.to_utf8_buffer())
    print("UPDATEPROBE current state=", game.get("update_status_state"), " available=", game.get("update_available"), " status=", game.call("_update_status_text"))
    # 3) Real network check (manual path from menu origin)
    game.set("update_checked_once", false)
    game.set("update_status_state", "not_checked")
    game.call("_check_for_updates", true)
    var waited := 0
    while bool(game.get("update_checking")) and waited < 1200:
        await process_frame
        waited += 1
    print("UPDATEPROBE real waited_frames=", waited, " state=", game.get("update_status_state"), " available=", game.get("update_available"), " latest=", game.get("update_latest_version"), " status=", game.call("_update_status_text"))
    quit(0)
