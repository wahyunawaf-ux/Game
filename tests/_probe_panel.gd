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
    game.call("_enter_gameplay")
    for i in range(60):
        await process_frame
    game.call("show_panel", "mp")
    for i in range(20):
        await process_frame
    var panel: Control = game.get("panel")
    var vbox: VBoxContainer = game.get("panel_vbox")
    var scroll: ScrollContainer = game.get("panel_scroll")
    var buttons: VBoxContainer = game.get("panel_buttons")
    var title: Label = game.get("panel_title")
    var body: Label = game.get("panel_body")
    print("GLOBAL panel=", panel.get_global_rect(), " scroll=", scroll.get_global_rect(), " buttons=", buttons.get_global_rect())
    print("POS panel=", panel.position, " title=", title.position, title.size, " scroll=", scroll.position, scroll.size, " buttons=", buttons.position, buttons.size, " body=", body.position, body.size, " panel_min=", panel.get_combined_minimum_size())
    print("PANEL size=", panel.size, " vbox_min=", vbox.get_combined_minimum_size(), " title_min=", title.get_combined_minimum_size(), " body_min=", body.get_combined_minimum_size(), " scroll_min=", scroll.get_combined_minimum_size(), " buttons_min=", buttons.get_combined_minimum_size(), " scroll_size=", scroll.size, " child_count=", buttons.get_child_count())
    quit(0)
