extends SceneTree

func _init() -> void:
    call_deferred("run")

func merged_aabb(node: Node) -> AABB:
    var result := AABB()
    var first := true
    if node is MeshInstance3D:
        var mesh_instance := node as MeshInstance3D
        if mesh_instance.mesh != null:
            result = mesh_instance.global_transform * mesh_instance.get_aabb()
            first = false
    for child in node.get_children():
        var child_aabb := merged_aabb(child)
        if child_aabb.size != Vector3.ZERO:
            if first:
                result = child_aabb
                first = false
            else:
                result = result.merge(child_aabb)
    return result

func run() -> void:
    var paths := [
        "res://assets/kenney_holiday/Models/GLB format/floor-wood-snow.glb",
        "res://assets/kenney_holiday/Models/GLB format/cabin-wall.glb",
        "res://assets/kenney_holiday/Models/GLB format/cabin-corner-logs.glb",
        "res://assets/kenney_holiday/Models/GLB format/cabin-doorway.glb",
        "res://assets/kenney_holiday/Models/GLB format/cabin-window-large.glb",
        "res://assets/kenney_holiday/Models/GLB format/cabin-roof-snow.glb",
        "res://assets/kenney_holiday/Models/GLB format/cabin-roof-snow-corner.glb",
        "res://assets/kenney_holiday/Models/GLB format/cabin-roof-snow-point.glb",
        "res://assets/kenney_holiday/Models/GLB format/cabin-roof-top.glb",
        "res://assets/kenney_holiday/Models/GLB format/cabin-roof-snow-chimney.glb",
        "res://assets/kenney_holiday/Models/GLB format/tree-snow-a.glb",
        "res://assets/kenney_nature/Models/GLTF format/tree_pineTallA.glb",
        "res://assets/kenney_nature/Models/GLTF format/rock_largeA.glb",
        "res://assets/kenney_nature/Models/GLTF format/campfire_logs.glb",
        "res://assets/kenney_nature/Models/GLTF format/cliff_block_rock.glb",
        "res://assets/kenney_nature/Models/GLTF format/bed.glb",
    ]
    for path in paths:
        var scene := load(path) as PackedScene
        if scene == null:
            print(path.get_file(), " LOAD_NULL")
            continue
        var instance := scene.instantiate() as Node3D
        root.add_child(instance)
        await process_frame
        var box := merged_aabb(instance)
        print(path.get_file(), " size=", box.size, " pos=", box.position, " end=", box.end)
        instance.queue_free()
        await process_frame
    quit()
