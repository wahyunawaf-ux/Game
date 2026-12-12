use godot::prelude::*;

#[gdextension]
unsafe impl ExtensionLibrary for FrostboundRustTerrain {}

#[derive(GodotClass)]
#[class(base = RefCounted, init)]
struct FrostboundRustTerrain;

#[derive(Clone, Copy)]
struct ZoneSample {
    x: f64,
    z: f64,
    base_y: f64,
}

#[derive(Clone, Copy)]
struct V2(f64, f64);

impl V2 {
    fn dot(self, other: Self) -> f64 { self.0 * other.0 + self.1 * other.1 }
    fn len_sq(self) -> f64 { self.dot(self) }
    fn len(self) -> f64 { self.len_sq().sqrt() }
    fn distance_to(self, other: Self) -> f64 { (self.0 - other.0).hypot(self.1 - other.1) }
}

fn clampf(value: f64, lo: f64, hi: f64) -> f64 { value.max(lo).min(hi) }
fn lerpf(a: f64, b: f64, t: f64) -> f64 { a + (b - a) * t }
fn smoothstep(edge0: f64, edge1: f64, x: f64) -> f64 {
    let t = clampf((x - edge0) / (edge1 - edge0), 0.0, 1.0);
    t * t * (3.0 - 2.0 * t)
}
fn hash01(x: f64, z: f64) -> f64 {
    let v = (x * 12.9898 + z * 78.233).sin() * 43758.5453;
    v - v.floor()
}
fn distance_to_segment(p: V2, a: V2, b: V2) -> f64 {
    let ab = V2(b.0 - a.0, b.1 - a.1);
    let ap = V2(p.0 - a.0, p.1 - a.1);
    let t = clampf(ap.dot(ab) / ab.len_sq().max(0.001), 0.0, 1.0);
    p.distance_to(V2(a.0 + ab.0 * t, a.1 + ab.1 * t))
}

const WORLD_MIN_X: f64 = -1600.0;
const WORLD_MAX_X: f64 = 1600.0;
const WORLD_MIN_Z: f64 = -1562.5;
const WORLD_MAX_Z: f64 = 1562.5;
const WORLD_WIDTH_X: f64 = WORLD_MAX_X - WORLD_MIN_X;
const WORLD_WIDTH_Z: f64 = WORLD_MAX_Z - WORLD_MIN_Z;

const COL_SNOW: Color = Color { r: 0.90, g: 0.94, b: 0.99, a: 1.0 };

fn color32_round(c: f32) -> f32 { ((c.clamp(0.0, 1.0) * 255.0).floor()) / 255.0 }

fn color_lerp(a: Color, b: Color, t: f64) -> Color {
    let t = t as f32;
    Color {
        r: a.r + (b.r - a.r) * t,
        g: a.g + (b.g - a.g) * t,
        b: a.b + (b.b - a.b) * t,
        a: a.a + (b.a - a.a) * t,
    }
}

fn biome_at(x: f64, z: f64) -> &'static str {
    let nx = (x - WORLD_MIN_X) / WORLD_WIDTH_X;
    let nz = (z - WORLD_MIN_Z) / WORLD_WIDTH_Z;
    let field = (nx * std::f64::consts::TAU * 1.55).sin() * (nz * std::f64::consts::TAU * 1.25).cos()
        + (((nx + nz) * std::f64::consts::TAU * 0.85).sin() * 0.45)
        + hash01((nx * 12.0).floor(), (nz * 12.0).floor()) * 0.18 - 0.09;
    let elevation = (x * 0.0017).sin() * (z * 0.0014).cos() * 0.3;
    if field + elevation > 0.88 { return "mountain"; }
    if field + elevation < -0.78 { return "valley"; }
    if (x * 0.0041 + z * 0.0013).sin() < -0.72 && field < -0.2 { return "frozen_lake"; }
    if ((nx * std::f64::consts::TAU * 3.0 + 0.4).sin()) > 0.58 && ((nz * std::f64::consts::TAU * 2.0 - 0.3).sin()) > 0.45 {
        return "windy_plains";
    }
    if field < -0.15 { return "open_snow"; }
    if field > 0.42 { return "snowy_forest"; }
    if hash01((x / 300.0).floor(), (z / 300.0).floor()) > 0.28 { "snowy_forest" } else { "open_snow" }
}

fn biome_tint(base_color: Color, p2: V2) -> Color {
    match biome_at(p2.0, p2.1) {
        "snowy_forest" => color_lerp(base_color, Color { r: 0.62, g: 0.72, b: 0.86, a: 1.0 }, 0.12),
        "open_snow" => color_lerp(base_color, Color { r: 0.98, g: 0.99, b: 1.0, a: 1.0 }, 0.14),
        "mountain" => color_lerp(base_color, Color { r: 0.58, g: 0.66, b: 0.82, a: 1.0 }, 0.18),
        "valley" => color_lerp(base_color, Color { r: 0.72, g: 0.82, b: 0.92, a: 1.0 }, 0.12),
        "frozen_lake" => color_lerp(base_color, Color { r: 0.55, g: 0.72, b: 0.95, a: 1.0 }, 0.20),
        "windy_plains" => color_lerp(base_color, Color { r: 0.94, g: 0.96, b: 1.0, a: 1.0 }, 0.10),
        _ => base_color,
    }
}

fn ground_y(x: f64, z: f64, zones: &[ZoneSample]) -> f64 {
    let mut h = (x * 0.11).sin() * (z * 0.09).cos() * 0.85 + ((x + z) * 0.045).sin() * 0.65;
    h += hash01(x * 0.37, z * 0.41) * 0.22;
    let edge = smoothstep(42.0, 58.0, x.abs().max(z.abs()));
    h += edge * 5.0;
    for zone in zones {
        let d = V2(x - zone.x, z - zone.z).len();
        let mix_value = smoothstep(4.0, 12.0, d);
        h = lerpf(zone.base_y, h, mix_value);
    }
    h
}

fn terrain_normal(x: f64, z: f64, zones: &[ZoneSample]) -> Vector3 {
    let e = 0.75;
    let hl = ground_y(x - e, z, zones);
    let hr = ground_y(x + e, z, zones);
    let hd = ground_y(x, z - e, zones);
    let hu = ground_y(x, z + e, zones);
    let v = Vector3::new((hl - hr) as f32, (2.0 * e) as f32, (hd - hu) as f32);
    let len = ((hl - hr).powi(2) + (2.0 * e).powi(2) + (hd - hu).powi(2)).sqrt();
    if len <= 0.0 { return Vector3::ZERO; }
    Vector3::new(v.x / len as f32, v.y / len as f32, v.z / len as f32)
}

fn terrain_vertex_color(p2: V2) -> Color {
    let shade = hash01(p2.0 * 0.35, p2.1 * 0.35);
    let mut color = color_lerp(COL_SNOW, Color { r: 0.45, g: 0.58, b: 0.82, a: 1.0 }, shade * 1.0);
    if shade > 0.86 { color = Color { r: 1.0, g: 1.0, b: 1.0, a: 1.0 }; }
    color = biome_tint(color, p2);
    let path_pairs = [
        (V2(0.0, 4.0), V2(-49.0, -41.0)),
        (V2(0.0, 4.0), V2(49.0, -35.0)),
        (V2(0.0, 4.0), V2(41.0, 49.0)),
        (V2(0.0, 4.0), V2(-44.0, 44.0)),
    ];
    for (a, b) in path_pairs {
        if distance_to_segment(p2, a, b) < 1.9 {
            color = Color { r: 0.38, g: 0.41, b: 0.47, a: 1.0 };
        }
    }
    Color { r: color32_round(color.r), g: color32_round(color.g), b: color32_round(color.b), a: color32_round(color.a) }
}

#[godot_api]
impl FrostboundRustTerrain {
    #[func]
    fn hash01(&self, x: f64, z: f64) -> f64 { hash01(x, z) }

    #[func]
    fn biome_at(&self, x: f64, z: f64) -> GString { GString::from(biome_at(x, z)) }

    #[func]
    fn build_terrain_chunk_mesh(
        &self,
        x0: f64,
        z0: f64,
        step_x: f64,
        step_z: f64,
        n_x: i64,
        n_z: i64,
        zone_pos: PackedVector3Array,
        zone_base_y: PackedFloat32Array,
    ) -> Dictionary<Variant, Variant> {
        let mut zones = Vec::with_capacity(zone_pos.len());
        for i in 0..zone_pos.len() {
            let p = zone_pos.get(i).unwrap();
            zones.push(ZoneSample { x: p.x as f64, z: p.z as f64, base_y: zone_base_y.get(i).unwrap_or(0.0) as f64 });
        }
        let mut vertices = PackedVector3Array::new();
        let mut normals = PackedVector3Array::new();
        let mut colors = PackedColorArray::new();
        let mut uvs = PackedVector2Array::new();
        let tris = [0, 1, 2, 0, 2, 3];
        for ix2 in 0..n_x.max(1) {
            for iz2 in 0..n_z.max(1) {
                let local_x0 = x0 + ix2 as f64 * step_x;
                let local_z0 = z0 + iz2 as f64 * step_z;
                // Match Godot Vector2 component conversion for this 32-bit build.
                let f = |v: f64| -> f64 { (v as f32) as f64 };
                let corners = [
                    V2(f(local_x0), f(local_z0)),
                    V2(f(local_x0 + step_x), f(local_z0)),
                    V2(f(local_x0 + step_x), f(local_z0 + step_z)),
                    V2(f(local_x0), f(local_z0 + step_z)),
                ];
                for idx in tris {
                    let p2 = corners[idx as usize];
                    let shade_uv = Vector2::new((p2.0 / 10.0) as f32, (p2.1 / 10.0) as f32);
                    uvs.push(shade_uv);
                    colors.push(terrain_vertex_color(p2));
                    normals.push(terrain_normal(p2.0, p2.1, &zones));
                    let h = ground_y(p2.0, p2.1, &zones);
                    vertices.push(Vector3::new(p2.0 as f32, h as f32, p2.1 as f32));
                }
            }
        }
        let mut out = Dictionary::<Variant, Variant>::new();
        let _ = out.insert("vertices", &vertices);
        let _ = out.insert("normals", &normals);
        let _ = out.insert("colors", &colors);
        let _ = out.insert("uvs", &uvs);
        let _ = out.insert("n_x", n_x.max(1));
        let _ = out.insert("n_z", n_z.max(1));
        out
    }
}
