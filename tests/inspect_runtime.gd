extends SceneTree

func _init() -> void:
    call_deferred("run")

func visit(node: Node, path: String) -> void:
    if node is MeshInstance3D:
        var mi := node as MeshInstance3D
        if mi.mesh == null:
            print("NULL_MESH ", path, "/", node.name)
    for child in node.get_children():
        visit(child, path + "/" + node.name)

func run() -> void:
    var packed := load("res://main.tscn") as PackedScene
    var instance := packed.instantiate()
    root.add_child(instance)
    await process_frame
    visit(instance, "")
    print("RUNTIME_INSPECT_DONE")
    quit()
