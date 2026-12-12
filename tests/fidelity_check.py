#!/usr/bin/env python3
"""Verify Frostbound 3D fidelity-checklist evidence in main.gd.

The points below mirror docs/FIDELITY_CHECKLIST.md. Full points require the
listed implementation patterns. Partial points are conservative awards for
stylized/abbreviated implementations; this script verifies that the partial
feature is present, not that it is photorealistic or pixel-identical.
"""

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = (ROOT / "main.gd").read_text(encoding="utf-8")

ITEMS = [
    # id, category, max, awarded, [required patterns]
    ("V1", "Visual", 4, 4, ["cam_forward * 0.2", "cam_right * 2.0", "Vector3(0.0, 0.0, 4.0)"]),
    ("V2", "Visual", 4, 4, ["ProceduralSkyMaterial", "const COL_SNOW", "environment.fog_density"]),
    ("V3", "Visual", 4, 2, ["tree_snow_a", "SnowMound", "rock_large_a"]),
    ("V4", "Visual", 5, 3, ["_build_cabin_visual", "snow_tint", "add_cylinder(cabin", "win_mat"]),
    ("V5", "Visual", 4, 2, ["tower_color", "spire_x", "add_cone(world, 2.4, 8.0"]),
    ("V6", "Visual", 3, 1, ["CrackedMoon", "moon_pos"]),
    ("V7", "Visual", 4, 4, ["GPUParticles3D", "Snowfall", "weather == \"storm\""]),
    ("V8", "Visual", 3, 2, ["HeldRifle", "0.54, 0.82, 0.32"]),
    ("V9", "Visual", 4, 2, ["DogCompanion", "dog_dark", "Dog Scout"]),
    ("U1", "UI", 4, 4, ["_format_time", "_ambient_temperature", "Day %d"]),
    ("U2", "UI", 4, 4, ["_distance_to_zone", "func _quest_text"]),
    ("U3", "UI", 3, 3, ["_objective_arrow", "compass_label.text = compass + _objective_arrow()"]),
    ("U4", "UI", 4, 3, ["RADIAL MENU", "toggle_radial", "Return to Hunter's Glade"]),
    ("U5", "UI", 3, 3, ["Crafting / Blueprints", "Journal / Quests", "Skills (%d points)", "Map / Fast Travel", "Settings / Save"]),
    ("U6", "UI", 2, 2, ["joystick_id", "hotbar_label", "minimap_panel"]),
    ("M1", "Map", 5, 5, ["Hunter's Glade", "Bone Cave", "Nomad Camp", "Meteorites", "Radio Tower"]),
    ("M2", "Map", 4, 3, ["FrozenLake", "_make_wreck", "Meteorites"]),
    ("M3", "Map", 3, 3, ["_world_to_minimap", "minimap_markers", "player_marker"]),
    ("M4", "Map", 3, 3, ["_discover_zone", "Fast travel unavailable during a snowstorm", "Cannot fast travel during combat"]),
    ("G1", "Mechanics", 5, 5, ["_update_survival", "_ambient_temperature", "body_temp", "hunger"]),
    ("G2", "Mechanics", 7, 7, ["func _recipes", "func _build_definitions", "func craft_item", "func build_item", "Workbench", "Cooking Pot"]),
    ("G3", "Mechanics", 4, 4, ["func scout_with_dog", "Dog brought back wood", "Dog warns"]),
    ("G4", "Mechanics", 5, 5, ["func perform_melee", "func perform_ranged", "func _spawn_enemy", "loot parcel"]),
    ("G5", "Mechanics", 4, 4, ["func _update_time_and_weather", "storms_survived", "Day %d survived"]),
    ("G6", "Mechanics", 3, 2, ["recording_found", "radio_repaired", "tower_repaired", "func _check_quests"]),
    ("G7", "Mechanics", 2, 2, ["func save_game", "func load_game", "func train_skill", "func _set_quality"]),
]

categories = ["Visual", "UI", "Map", "Mechanics"]
cat_max = {c: 0 for c in categories}
cat_awarded = {c: 0 for c in categories}
failures = []

print("Frostbound 3D fidelity checklist evidence")
print("=" * 72)
for item_id, category, maximum, awarded, patterns in ITEMS:
    cat_max[category] += maximum
    missing = [p for p in patterns if p not in MAIN]
    if missing:
        failures.append((item_id, missing))
        print(f"FAIL {item_id} {category}: missing {missing}")
    else:
        cat_awarded[category] += awarded
        print(f"PASS {item_id} {category}: {awarded}/{maximum}")

total_awarded = sum(cat_awarded.values())
total_max = sum(cat_max.values())
print("-" * 72)
for category in categories:
    print(f"{category}: {cat_awarded[category]}/{cat_max[category]}")
print(f"TOTAL: {total_awarded}/{total_max}")
print(f"THRESHOLD: {'PASS' if total_awarded >= 80 and not failures else 'FAIL'} (>=80 and all evidence present)")

raise SystemExit(1 if failures or total_awarded < 80 else 0)
