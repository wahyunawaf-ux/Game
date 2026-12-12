extends SceneTree

func _init() -> void:
    call_deferred("run")

const CHUNK_SIZE_M := 125.0
const WORLD_MIN_X := -1600.0
const WORLD_MAX_X := 1600.0
const WORLD_MIN_Z := -1562.5
const WORLD_MAX_Z := 1562.5
const FULL_STEPS := 25

func percentile(sorted_vals: Array, p: float) -> float:
    if sorted_vals.is_empty(): return 0.0
    var idx := clampi(int(ceil(float(sorted_vals.size()) * p)) - 1, 0, sorted_vals.size() - 1)
    return float(sorted_vals[idx])

func process_cpu_seconds() -> float:
    if not FileAccess.file_exists("/proc/self/stat"): return -1.0
    var f := FileAccess.open("/proc/self/stat", FileAccess.READ)
    if f == null: return -1.0
    var raw := f.get_buffer(8192).get_string_from_utf8(); f.close()
    var rest_pos := raw.rfind(")")
    if rest_pos < 0: return -1.0
    var fields := raw.substr(rest_pos + 2).split(" ")
    if fields.size() < 13: return -1.0
    var ticks_per_second := 100.0
    return (float(fields[11]) + float(fields[12])) / ticks_per_second

func stats(vals: Array) -> Dictionary:
    var sorted_vals := vals.duplicate(); sorted_vals.sort()
    var total := 0.0
    for v in vals: total += float(v)
    return {"median_us": percentile(sorted_vals, 0.5), "p95_us": percentile(sorted_vals, 0.95), "mean_us": total / maxi(1, vals.size()), "min_us": sorted_vals[0], "max_us": sorted_vals[-1], "samples": vals.size()}

func prepare(ix: int, iz: int, lod: int) -> Dictionary:
    var ox := WORLD_MIN_X + float(ix) * CHUNK_SIZE_M
    var oz := WORLD_MIN_Z + float(iz) * CHUNK_SIZE_M
    var w := minf(CHUNK_SIZE_M, WORLD_MAX_X - ox)
    var h := minf(CHUNK_SIZE_M, WORLD_MAX_Z - oz)
    var full_step := CHUNK_SIZE_M / float(FULL_STEPS)
    var detail_divisor := 1.0 if lod == 3 else (2.0 if lod == 2 else 4.0)
    var n_x := maxi(1, int(ceil(w / (full_step * detail_divisor))))
    var n_z := maxi(1, int(ceil(h / (full_step * detail_divisor))))
    return {"x0": ox, "z0": oz, "w": w, "h": h, "n_x": n_x, "n_z": n_z, "step_x": w / float(n_x), "step_z": h / float(n_z), "lod": lod}

func mesh_fingerprint(m: ArrayMesh) -> Dictionary:
    var arrays := m.surface_get_arrays(0)
    var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
    var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
    var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
    var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
    var checksum := 0.0
    for i in range(verts.size()):
        checksum += verts[i].length() + normals[i].length() + colors[i].r + colors[i].g + colors[i].b + uvs[i].length()
        checksum += float(i % 97) * 1e-6
    return {"vertex_count": verts.size(), "checksum": checksum}

func output_difference(a: ArrayMesh, b: ArrayMesh) -> float:
    var aa := a.surface_get_arrays(0); var bb := b.surface_get_arrays(0)
    var av: PackedVector3Array = aa[Mesh.ARRAY_VERTEX]; var bv: PackedVector3Array = bb[Mesh.ARRAY_VERTEX]
    if av.size() != bv.size(): return 1e9
    var an: PackedVector3Array = aa[Mesh.ARRAY_NORMAL]; var bn: PackedVector3Array = bb[Mesh.ARRAY_NORMAL]
    var ac: PackedColorArray = aa[Mesh.ARRAY_COLOR]; var bc: PackedColorArray = bb[Mesh.ARRAY_COLOR]
    var au: PackedVector2Array = aa[Mesh.ARRAY_TEX_UV]; var bu: PackedVector2Array = bb[Mesh.ARRAY_TEX_UV]
    var max_diff := 0.0
    for i in range(av.size()):
        max_diff = maxf(max_diff, av[i].distance_to(bv[i])); max_diff = maxf(max_diff, an[i].distance_to(bn[i]))
        max_diff = maxf(max_diff, au[i].distance_to(bu[i])); max_diff = maxf(max_diff, absf(ac[i].r - bc[i].r)); max_diff = maxf(max_diff, absf(ac[i].g - bc[i].g)); max_diff = maxf(max_diff, absf(ac[i].b - bc[i].b))
    return max_diff

func run() -> void:
    var packed := load("res://main.tscn") as PackedScene
    var game := packed.instantiate(); root.add_child(game)
    var w := 0
    while str(game.get("flow_state")) != "menu" and w < 4000:
        await process_frame; w += 1
    if not ClassDB.class_exists("FrostboundRustTerrain"):
        print("RUSTBENCH unavailable"); quit(1); return
    print("RUSTBENCH engine=", Engine.get_version_info(), "godot_rust=0.5.6 api=4.3")
    var chunks := [[12,12,3],[13,12,3],[12,13,3],[19,18,1],[5,5,3],[20,20,3],[0,0,3],[25,24,3],[1,1,1],[24,23,2]]
    var iterations := int(OS.get_environment("RUST_BENCH_ITERS")) if OS.get_environment("RUST_BENCH_ITERS") != "" else 30
    var cases: Array = []
    for c in chunks:
        var p: Dictionary = prepare(int(c[0]), int(c[1]), int(c[2])); cases.append(p)
    var gdscript_times: Array = []; var rust_times: Array = []; var output_diffs: Array = []; var output_counts: Array = []
    var mem_before := Performance.get_monitor(Performance.MEMORY_STATIC)
    for case_v in cases:
        var p: Dictionary = case_v
        # warm up + output equality on identical real chunks
        game.set("use_rust_terrain", false)
        var gd_mesh: ArrayMesh = game.call("_build_terrain_chunk_mesh", p["x0"], p["z0"], p["w"], p["h"], p["n_x"], p["n_z"], p["step_x"], p["step_z"], p["lod"])
        game.set("use_rust_terrain", true)
        var rs_mesh: ArrayMesh = game.call("_build_terrain_chunk_mesh", p["x0"], p["z0"], p["w"], p["h"], p["n_x"], p["n_z"], p["step_x"], p["step_z"], p["lod"])
        var case_diff := output_difference(gd_mesh, rs_mesh); output_diffs.append(case_diff); output_counts.append(mesh_fingerprint(rs_mesh)["vertex_count"]); print("RUSTBENCH_OUTPUT_CASE diff=", case_diff, " chunk=", p)
        for impl in [false, true]:
            game.set("use_rust_terrain", impl)
            for i in range(3): game.call("_build_terrain_chunk_mesh", p["x0"], p["z0"], p["w"], p["h"], p["n_x"], p["n_z"], p["step_x"], p["step_z"], p["lod"])
            var samples: Array = []
            var cpu_start := process_cpu_seconds()
            var wall_start_us := Time.get_ticks_usec()
            for i in range(iterations):
                var t0 := Time.get_ticks_usec()
                game.call("_build_terrain_chunk_mesh", p["x0"], p["z0"], p["w"], p["h"], p["n_x"], p["n_z"], p["step_x"], p["step_z"], p["lod"])
                samples.append(Time.get_ticks_usec() - t0)
            var cpu_elapsed := process_cpu_seconds() - cpu_start
            var wall_elapsed_us := Time.get_ticks_usec() - wall_start_us
            var s: Dictionary = stats(samples); s["chunk"] = p; s["fingerprint"] = mesh_fingerprint(rs_mesh if impl else gd_mesh); s["cpu_seconds"] = cpu_elapsed; s["wall_seconds"] = wall_elapsed_us / 1000000.0; s["cpu_percent"] = (cpu_elapsed / maxf(0.000001, wall_elapsed_us / 1000000.0)) * 100.0
            if impl: rust_times.append_array(samples); print("RUSTBENCH_CASE_RUST ", s)
            else: gdscript_times.append_array(samples); print("RUSTBENCH_CASE_GDSCRIPT ", s)
    var gd_summary: Dictionary = stats(gdscript_times); var rust_summary: Dictionary = stats(rust_times)  # per-case medians
    print("RUSTBENCH_SUMMARY_GDSCRIPT_ALL_SAMPLES ", gd_summary)
    print("RUSTBENCH_SUMMARY_RUST_ALL_SAMPLES ", rust_summary)
    print("RUSTBENCH_OUTPUT max_diff=", output_diffs.max(), "vertex_counts=", output_counts)
    print("RUSTBENCH_MEM static_before=", mem_before, "static_after=", Performance.get_monitor(Performance.MEMORY_STATIC))
    quit(0)
