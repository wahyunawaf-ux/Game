extends SceneTree

func _init() -> void:
    call_deferred("run")

func run() -> void:
    var mode := "host"
    var ip := "127.0.0.1"
    for a in OS.get_cmdline_user_args():
        if a == "--client":
            mode = "client"
        elif a.begins_with("--ip="):
            ip = a.substr(5)
    var packed := load("res://main.tscn") as PackedScene
    var game := packed.instantiate()
    root.add_child(game)
    var wait_i := 0
    while str(game.get("flow_state")) != "menu" and wait_i < 4000:
        await process_frame
        wait_i += 1
    if mode == "host":
        var ok: bool = game.call("_mp_host")
        print("MP_TEST host_ok=", ok, " addr=", game.call("_mp_local_address"), " mode=", game.get("mp_mode"))
        var t := 0
        while t < 900:
            await process_frame
            if game.get("mp_peers").size() > 0:
                print("MP_TEST host_saw_peer=", game.get("mp_peers").keys())
                break
            t += 1
        print("MP_TEST host_peers=", game.get("mp_peers").size())
    else:
        var ok2: bool = game.call("_mp_join", ip)
        print("MP_TEST join_ok=", ok2, " ip=", ip)
        var t2 := 0
        var connected := false
        while t2 < 900:
            await process_frame
            var mpapi: MultiplayerAPI = game.multiplayer
            if mpapi.multiplayer_peer != null and mpapi.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
                connected = true
                break
            t2 += 1
        print("MP_TEST client_connected=", connected, " id=", game.multiplayer.get_unique_id())
    quit(0)
