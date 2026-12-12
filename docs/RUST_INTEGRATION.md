# Frostbound Rust GDExtension Integration

## Scope

Frostbound remains **one Godot 4.3 project**. `extensions/frostbound_rust/` adds a `godot-rust` `GDExtension`, not a separate game/benchmark project. The original GDScript world, scenes, gameplay, multiplayer, saves, HUD, localization, streaming, and rendering are preserved. Rust currently takes over **only terrain chunk mesh data generation** for `_build_terrain_chunk_mesh`; it does not replace GDScript wholesale, AI, world simulation, rendering, multiplayer, or saves.

## Environment verification

- Godot **4.3.stable.official** (`Godot_v4.3-stable_linux.x86_64`); project renderer `mobile`; test rendering on VM `gl_compatibility`, not a physical Android claim.
- `godot-rust` crate **`godot` 0.5.6**; feature `api-4-3`, `default-features=false`, `__codegen-full` disabled; Rust **1.99.0**; API target **4.3** verified with `cargo info godot@0.5.6` + runtime `Initialize godot-rust (API v4.3.stable.official, runtime v4.3.stable.official...)`.
- Android ARM64 **NOT BUILD**: no Android NDK, no `cargo-ndk`, no `aarch64-linux-android` target; `rustup target list --installed` only `x86_64-unknown-linux-gnu`. Windows/macOS **NOT BUILD**.
- Disk constraints documented; build performed with `CARGO_HOME` + `CARGO_TARGET_DIR` outside repo; repo receives source + Linux x86_64 `.so`. 

## Layout

```
extensions/frostbound_rust/
  Cargo.toml
  frostbound_rust.gdextension.desktop
  libfrostbound_rust.so        # Linux x86_64 release build
  src/lib.rs
```

`.gdextension.desktop` source; desktop runtime copies it to `user://frostbound_rust.gdextension`:
```
[configuration]
entry_symbol = "gdext_rust_init"
compatibility_minimum = 4.3
reloadable = true

[libraries]
linux.x86_64 = "res://extensions/frostbound_rust/libfrostbound_rust.so"
linux.debug.x86_64 = "res://extensions/frostbound_rust/libfrostbound_rust.so"
linux.release.x86_64 = "res://extensions/frostbound_rust/libfrostbound_rust.so"
```
No Android `arm64` library key. Commented platform gaps documented. Android skips `_load_optional_rust_extension`; GDScript checks `ClassDB.class_exists("FrostboundRustTerrain")`. Desktop `_ready` runtime-loads verified `.gdextension.desktop` config copied to `user://frostbound_rust.gdextension`. Unsupported platforms must not crash.

## API compatibility + data

`FrostboundRustTerrain extends RefCounted`, `#[class(init)]`, `#[gdextension] unsafe impl ExtensionLibrary`.
`#[func] hash01`, `biome_at`, `build_terrain_chunk_mesh`. 

`build_terrain_chunk_mesh(x0, z0, step_x, step_z, n_x, n_z, zone_pos: PackedVector3Array, zone_base_y: PackedFloat32Array) -> Dictionary`.
Returns `vertices: PackedVector3Array`, `normals`, `colors`, `uvs`, `n_x`, `n_z`, matching Godot `Mesh.ARRAY_*`. 

The Rust code reproduces **only called, verified logic** for `_hash01`, `_distance_to_segment`, `_ground_y` + zone flattening, `_biome_at`, `_biome_tint`, `_terrain_vertex_color`, `_terrain_normal`, shared terrain grid `[0,1,2,0,2,3]`, chunk-local `x0,z0,step`, per-vertex `ground_y`, `_terrain_normal`, `_terrain_vertex_color`, UV `p2/10`, normals, color, and Godot `Vector2` f32 component conversion. **Ground_y rectangular-bound edge issue not altered**; output parity targets current GDScript, not a gameplay redesign. 

**GDScript fallback:** `use_rust_terrain=true` by default but `_rust_terrain_available()` checks `ClassDB.class_exists`. `_build_terrain_chunk_mesh` uses Rust only when available; **same GDScript original pipeline remains intact when unavailable**. No GDScript scripts deleted. `_set_quality`, streaming, scene tree mesh creation, material, physics, rendering, persistence all still GDScript. Android can run fallback if no native ARM64 library. 

**Flag rollback:** `use_rust_terrain=false`, or remove `.gdextension.desktop`, or remove `.so`, restores GDScript. Rust source retained; no migration; save/load unchanged; world output parity checked.

## Benchmark method + results (real Frostbound chunks; no synthetic unrelated microbench)

Probe `tests/_probe_rust_terrain.gd`, added inside existing project. `RUST_BENCH_ITERS=30`. **10 actual 125m chunks** from world regions + LOD 1/2/3, including partial edge chunks; same `x0,z0,w,h,n_x,n_z,step_x,step_z,lod`, zones; warmups; per-call `Time.get_ticks_usec`; repeated 30 samples per implementation; **median**, **p95**, mean, min, max; output element + numeric checks; RAM. `CPU` via `/proc/self/stat` user+system ticks; wall. **FPS/frame-time** full-game checks via `tests/_probe_bench.gd`, auto-perf disabled, `1280x720`, same scene/camera, rendered llvmpipe VM, LOW/MEDIUM/HIGH, GDScript vs Rust, **not physical**. 

### Component: `_build_terrain_chunk_mesh`, 300 samples per implementation
- **GDScript median ~41.2-41.3 ms; p95 ~42.3-42.9 ms**; Rust **median ~1.92 ms; p95 ~2.00 ms**; **median speedup ~21x; p95 ~21x**. 
- Output **`max_diff ~0.0000363`** (float32 rounding; many chunks exactly 0); **vertex counts match**; colors/normals/UVs/positions checked. 
- **CPU-seconds sampled**, 300 chunks total across 10 chunks ×30: GDScript **~8.77 s CPU** + **~8.76 s wall**; Rust **~0.40 s CPU** + **~0.412 s wall**. CPU percentage ~**100%** both (CPU-bound); per-chunk CPU ~**29.2 ms GDScript** vs **~1.33 ms Rust**. Both `CPU~99-100%`, no idle improvement. 
- **RAM** component `Performance.MEMORY_STATIC` before/after ~**86.3→86.3 MiB** GDScript; Rust ~**86.3→86.3** (small run noise); process max RSS separate runs ~**145.8 MiB GDScript**, ~**145.4 MiB Rust**; no proof no transient allocation; no leak test. 
- Raw log `docs/RUST_EVIDENCE/rust_component_benchmark.log`. 

### Full game, rendered VM, SEC1 per profile (not frame percentiles)
| Profile | GDScript FPS | Rust FPS | GDScript proc_ms | Rust proc_ms | GDScript draws/prims | Rust draws/prims |
|---|---:|---:|---:|---:|---|---|
| LOW | 17.8 | 17.7 | 62.6 | 66.8 | 482 / 233950 | 481 / 233810 |
| MEDIUM | 7.8 | 7.8 | 144.2 | 142.6 | 740 / 377011 | 743 / 375805 |
| HIGH | 8.0 | 6.7 | 135.2 | 161.0 | 768 / 401002 | 750 / 395353 |

- Build ms ~**4909 GDScript**, **4603 Rust**; memory ~**65.5MB GDScript**, **65.5MB Rust**; texture ~47.4MB; CPU process `235%` GDScript vs `244%` Rust; RSS ~**684 MiB GDScript**, ~**680 MiB Rust**. 
- **No claim full-game FPS improvement.** Component acceleration exists; end-to-end rendered FPS not improved materially in this rendering-bound VM. HIGH sample noise shown, not hidden. **No stutter percentiles / physical thermal / target FPS / Android FPS**. 

## What Rust must not change

Chunk output tolerance `~3.6e-5`; stable ids; 125m chunking; shared normals; partial edges; generated scenery; `ground_y`; material; physical collision; `save_game`/`load_game`; Fog; weather; map; multiplayer `_rpc_chunk_subscribe` `world_seed`, `world_generator_version`; ID/EN; quality flags; physical verification limits. Save format unchanged. 

## Build PC

```
cd extensions/frostbound_rust
CARGO_TARGET_DIR=/tmp/frostbound-rust-target cargo build --release
cp /tmp/frostbound-rust-target/release/libfrostbound_rust.so ./libfrostbound_rust.so
```
Run Godot `--editor --quit`, parser; `tests/smoke_test.gd`, `tests/world10km2_check.gd`, `tests/module_evidence_check.py`, `tests/fidelity_check.py`, `tests/_probe_rust_terrain.gd`, `tests/_probe_lan.gd`; **safe fallback test** `use_rust_terrain=false`. 

## Build Android ARM64 (blocked, not claimed)

Requirements: Android NDK + `cargo-ndk` + `rustup target add aarch64-linux-android`, build `aarch64-linux-android`, package `.so` as e.g. `android.arm64`/`android.arm64-v8a`, key `android.arm64 = "res://...so"`, **native libraries per target**; signed APK/AAB; physical test. No Android build attempted to completion because toolchain absent. 

## Release artifacts

Source ZIP + PC `.so`; updated Linux APK **fallback build** if Android no ARM64 native; **APK does not contain Rust ARM64**; output artifacts + SHA-256. Source ZIP `extensions/frostbound_rust`, no `.godot`, no build temporary caches. **No mass migration.** 
