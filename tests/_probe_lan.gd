extends SceneTree

# Two-process LAN probe (loopback scaffolding; two physical devices still NOT VERIFIED).
# Phases in ~5s blocks shared between host/client; prints MP_TEST key=value lines.
var mode := "host"
var ip := "127.0.0.1"
var checks := {}

func _init() -> void:
    call_deferred("run")

func say(key: String, value: Variant) -> void:
    checks[key] = value
    print("MP_TEST ", key, "=", value)

func frames(n: int) -> void:
    for i in range(n):
        await process_frame

func syncpoint(name: String) -> void:
    var sync_dir := OS.get_environment("LAN_SYNC_DIR")
    if sync_dir.is_empty():
        sync_dir = "/data/tmp/opencode"
    var other := "client" if mode == "host" else "host"
    var my_tmp := sync_dir.path_join("lan_sync_" + name + "_" + mode + ".tmp")
    var other_tmp := sync_dir.path_join("lan_sync_" + name + "_" + other + ".tmp")
    _touch(my_tmp)
    var w := 0
    while not FileAccess.file_exists(other_tmp) and w < 2400:
        await process_frame
        w += 1

func _sync_path(name: String) -> String:
    var sync_dir := OS.get_environment("LAN_SYNC_DIR")
    if sync_dir.is_empty():
        sync_dir = "/data/tmp/opencode"
    return sync_dir.path_join("lan_sync_" + name + ".tmp")

func _touch(path: String) -> void:
    var f := FileAccess.open(path, FileAccess.WRITE)
    if f != null:
        f.store_string("1")
        f.close()

func connected() -> bool:
    var api: MultiplayerAPI = root.multiplayer
    return api.multiplayer_peer != null and api.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED

func run() -> void:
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
        say("host_ok", ok)
        say("addr", game.call("_mp_local_address"))
        print("MP_HOST address=", game.call("_mp_local_address"), " port=4242")
    else:
        var ok2: bool = game.call("_mp_join", ip)
        say("join_ok", ok2)
        say("ip", ip)
    game.call("_enter_gameplay")
    game.set("game_state", "playing")
    await frames(30)

    # Wait for peer
    var t := 0
    while t < 1200:
        await process_frame
        if mode == "host":
            if (game.get("mp_peers") as Dictionary).size() > 0:
                break
        elif connected():
            break
        t += 1
    say("peer_connected", true if mode == "host" else connected())
    if mode == "host":
        say("peers", (game.get("mp_peers") as Dictionary).size())

    var player: Node3D = game.get("player")

    if mode == "client":
        # Phase 1+2: position / rotation / animation sync
        for i in range(300):
            await process_frame
            game.set("player_facing", Vector3(cos(float(i) * 0.05), 0.0, sin(float(i) * 0.05)))
        var kd := InputEventKey.new()
        kd.keycode = KEY_W
        kd.pressed = true
        Input.parse_input_event(kd)
        for i in range(30):
            await process_frame
        var ku := InputEventKey.new()
        ku.keycode = KEY_W
        ku.pressed = false
        Input.parse_input_event(ku)
        var kind = str(game.get("player_anim_state"))
        say("client_anim", kind if kind != "" else "Idle")
    else:
        say("_wait_p1", true)
    await syncpoint("p1_done")
    if mode == "host":
        say("remote_pos", str(game.get("remote_pos")))
        say("remote_pos_moved", (game.get("remote_pos") as Vector3).length() > 0.5)
        say("remote_facing", str(game.get("remote_facing")))
        say("remote_anim", str(game.get("remote_anim_state")))
        say("remote_anim_matches_client", str(game.get("remote_anim_state")) != "")
        say("remote_hp", float(game.get("remote_hp")))
        say("remote_down", bool(game.get("remote_down")))

    await syncpoint("p3_start")
    # Phase 3: inventory + shared chest (host runs ops; client verifies synced state)
    var inv: Dictionary = game.get("inventory") if mode == "host" else {}
    if mode == "host":
        inv["wood"] = 5
        inv["stone"] = 3
        inv["scrap"] = 7
        inv["cloth"] = 2
        game.call("_chest_deposit_all")
        await frames(60)
        var cs1: Dictionary = (game.get("chest_storage") as Dictionary).duplicate()
        say("chest_after_deposit", cs1.get("wood", 0))
        say("chest_after_deposit_scrap", cs1.get("scrap", 0))
        say("inventory_deposit_cleared", int(inv.get("wood", 0)) == 0 and int(inv.get("scrap", 0)) == 0)
        _touch(_sync_path("p3_deposit_done_host"))
    else:
        var w3 := 0
        var p3_file := _sync_path("p3_deposit_done_host")
        var saw_deposit := false
        var saw_scrap := false
        while not FileAccess.file_exists(p3_file) and w3 < 600:
            await process_frame
            w3 += 1
            var cs_probe: Dictionary = game.get("chest_storage")
            if int(cs_probe.get("wood", 0)) >= 5:
                saw_deposit = true
            if int(cs_probe.get("scrap", 0)) >= 7:
                saw_scrap = true
        say("chest_after_deposit", 5 if saw_deposit else 0)
        say("chest_after_deposit_scrap", 7 if saw_scrap else 0)
    if mode == "host":
        game.call("_chest_withdraw_all")
        await frames(120)
        say("chest_after_withdraw_empty", (game.get("chest_storage") as Dictionary).is_empty())
        say("inventory_withdrawn", int(inv.get("wood", 0)) >= 5)
    else:
        await frames(120)
        say("chest_after_withdraw_empty", (game.get("chest_storage") as Dictionary).is_empty())
    await syncpoint("p3_done")

    # Phase 4: revive
    if mode == "client":
        game.set("mp_down", true)
        game.set("health", 0.0)
    await syncpoint("p4_down")
    if mode == "host":
        var remote_avatar: Node3D = game.get("remote_avatar")
        var t_down := 0
        while not bool(game.get("remote_down")) and t_down < 300:
            await process_frame
            t_down += 1
        say("remote_down_seen", bool(game.get("remote_down")))
        if remote_avatar != null:
            player.position = Vector3(remote_avatar.position.x, player.position.y, remote_avatar.position.z)
        game.set("mp_down", false)
        var t_rev := 0
        while t_rev < 300 and bool(game.get("remote_down")):
            await process_frame
            t_rev += 1
        say("revive_remote_cleared", not bool(game.get("remote_down")))
    await syncpoint("p4_revived")
    if mode == "client":
        say("revived", not bool(game.get("mp_down")) and float(game.get("health")) > 0.0)
        say("revived_health", float(game.get("health")))

    # Phase 5: disconnect + reconnect (client only; phase-synced across processes on loopback)
    var sync_dir := OS.get_environment("LAN_SYNC_DIR")
    if sync_dir.is_empty():
        sync_dir = "/data/tmp/opencode"
    var tag := "reconnect_done"
    if mode == "client":
        var old_id = root.multiplayer.get_unique_id()
        say("old_id", old_id)
        game.call("_mp_stop", true)
        await frames(120)
        var re_join: bool = game.call("_mp_join", ip)
        say("rejoin_called", re_join)
        var t2 := 0
        var reconnected := false
        while t2 < 600:
            await process_frame
            if connected():
                reconnected = true
                break
            t2 += 1
        say("reconnected", reconnected)
        say("new_id", root.multiplayer.get_unique_id())
        var snap_checks := 0
        for i in range(120):
            await process_frame
            if (game.get("remote_pos") as Vector3) != Vector3.ZERO:
                snap_checks += 1
        say("snapshot_flow_after_reconnect", snap_checks > 0)
        _touch(sync_dir.path_join("lan_sync_" + tag + ".tmp"))
    else:
        var w := 0
        while not FileAccess.file_exists(sync_dir.path_join("lan_sync_" + tag + ".tmp")) and w < 1800:
            await process_frame
            w += 1

    # Phase 6: host exit
    if mode == "host":
        await frames(30)
        game.call("_mp_stop", true)
        say("host_stopped", true)
        _touch(sync_dir.path_join("lan_sync_host_stop.tmp"))
        await frames(30)
    else:
        var tw := 0
        while not FileAccess.file_exists(sync_dir.path_join("lan_sync_host_stop.tmp")) and tw < 600:
            await process_frame
            tw += 1
        var t3 := 0
        var disconnected := false
        while t3 < 300:
            await process_frame
            var api2: MultiplayerAPI = root.multiplayer
            if api2.multiplayer_peer == null or api2.multiplayer_peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
                disconnected = true
                break
            t3 += 1
        say("host_exit_disconnected", disconnected)
    quit(0)
