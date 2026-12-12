# Frostbound 3D fidelity checklist

This checklist measures **reference-structure fidelity**: whether the public Permafrost structure (third-person cold survival, shelter network, dog companion, scavenging/crafting/building, quests/radio, weather, map/fast travel, inventory/journal/skills flow) is present in this original mobile implementation.

It does **not** measure pixel identity, photorealistic rendering, or legal permission to copy proprietary assets. No original source, models, textures, maps, UI artwork, music, logos, or long text from Permafrost are used. Downloaded replacement assets are CC0 Kenney assets; terrain, code, quests, UI text, and procedural props are original to this project.

## Scoring rule

- Threshold: **80 / 100**
- Full points: feature is implemented and verified by code, smoke test, APK check, or desktop screenshot.
- Partial points: feature is present but simplified/stylized, cropped, abbreviated, or not equivalent to the full proprietary implementation.
- Automated evidence: `python3 tests/fidelity_check.py` checks the implementation patterns in `main.gd` and prints the score. Gameplay logic is additionally covered by `tests/smoke_test.gd` (46 checks before the radial/compass additions; see delivery report for the latest run).

## Visuals and world presentation — 24 / 35

| ID | Check | Max | Award | Evidence |
|---|---|---:|---:|---|
| V1 | Third-person over-shoulder camera | 4 | 4 | `_update_camera` uses camera-relative forward/right offset and a 4.0 m follow distance; screenshot shows player in foreground. |
| V2 | Bright snow terrain, sky, and fog | 4 | 4 | Procedural sky, bright snow vertex colors, low fog density; screenshot shows bright blue-white snowfield. |
| V3 | Snow forest, rocks, and snow mounds | 4 | 2 | Kenney snow/pine trees, rocks, and snow mounds are present, but trees are stylized low-poly rather than photoreal. |
| V4 | Readable log shelter/cabin with snowy roof | 5 | 3 | Log cabin with solid walls, snow foundation/roof slabs, door, lit windows, chimney, lantern, and bed; simplified low-poly construction. |
| V5 | Distant ruined skyline and spire landmark | 4 | 2 | Skyline towers and spire are present on the horizon, but heavily fogged/washed in the mobile render. |
| V6 | Cracked moon in sky | 3 | 1 | Moon prop is present and visible near the top-right in desktop preview, but can be cropped by UI depending on camera pitch. |
| V7 | Snowfall and storm atmosphere | 4 | 4 | GPU snowfall particles follow the player; storm increases fog and changes light/sky. |
| V8 | Winter player silhouette: coat, backpack, rifle | 3 | 2 | Light coat, beanie/scarf, large backpack with canisters, and held rifle are modeled from primitives. |
| V9 | Visible dog companion: tan/black shepherd-like model | 4 | 2 | Dog model with dark saddle/ears/snout and pack is present beside the player, but boxy/low-poly. |

Subtotal: **24 / 35**

## UI — 19 / 20

| ID | Check | Max | Award | Evidence |
|---|---|---:|---:|---|
| U1 | HUD day/time/weather/temperature/stats | 4 | 4 | Stats label shows day, time, weather, ambient temperature, HP/heat/food/stamina, level/XP/skill points, and core resources. |
| U2 | Quest tracker with objective distance | 4 | 4 | `_quest_text` and `_distance_to_zone` show current objective and metres to target zone. |
| U3 | Compass with objective arrow | 3 | 3 | Compass direction plus relative objective arrow are updated from camera yaw in `_objective_arrow`. |
| U4 | Radial quick-action menu | 4 | 3 | Radial panel contains Gather, Build Campfire, Flashlight, Return to Hunter's Glade, Dog Scout, Eat, Build Shelter, Close; it is a panel-style radial/quick menu rather than a circular hold-wheel. |
| U5 | Inventory, Blueprints, Journal, Skills, Map, Settings flow | 3 | 3 | Menu panel routes to Crafting/Blueprints, Building, Map/Fast Travel, Journal/Quests, Skills, and Settings. |
| U6 | Touch controls, hotbar, and minimap | 2 | 2 | Virtual joystick, camera drag, action buttons, equipment hotbar, and minimap are implemented. |

Subtotal: **19 / 20**

## Map and world — 14 / 15

| ID | Check | Max | Award | Evidence |
|---|---|---:|---:|---|
| M1 | Five named zones | 5 | 5 | Hunter's Glade, Bone Cave, Nomad Camp, Meteorites, and Radio Tower are defined in `ZONE_DEFS`. |
| M2 | Paths and landmarks | 4 | 3 | Terrain paths connect zones; frozen lake, meteorites, radio tower, tents, wrecks, skyline, and moon are present. World is compact rather than a full open world. |
| M3 | Minimap with zone/player markers | 3 | 3 | `_world_to_minimap` positions discovered/undiscovered zone markers and the red player marker. |
| M4 | Discovery and restricted fast travel | 3 | 3 | Zones are discovered by proximity; fast travel is blocked by storm or nearby combat. |

Subtotal: **14 / 15**

## Mechanics — 29 / 30

| ID | Check | Max | Award | Evidence |
|---|---|---:|---:|---|
| G1 | Heat, hunger, health, stamina, ambient temperature | 5 | 5 | `_update_survival` and `_ambient_temperature` drive body heat, hunger drain, cold damage, stamina, and status effects. |
| G2 | Gather, craft, build, workbench, and cooking | 7 | 7 | Resource nodes feed recipes and buildings; workbench/cooking station proximity is enforced; campfire, brazier, workbench, cooking pot, bed, and shelter can be built. |
| G3 | Dog follow, scout, warn, and fetch | 4 | 4 | Dog follows, scouts enemies/resources, warns, and brings back wood after a resource scout. |
| G4 | Melee/ranged combat, enemies, and loot | 5 | 5 | Wolves and bots chase/attack; melee and bow/rifle attacks damage them and award loot/XP. |
| G5 | Day/night cycle, storms, and travel restrictions | 4 | 4 | Time/weather update changes sun, sky, fog, temperature, storm state, and fast-travel availability. |
| G6 | Quest chain: recording, radios, shelter, storm, win | 3 | 2 | Full loop is playable, but story/content is abbreviated compared with the proprietary campaign. |
| G7 | XP, skills, save/load, and quality presets | 2 | 2 | XP/levels/skill points, four skills, ConfigFile save/load, and Low/Medium quality presets are implemented. |

Subtotal: **29 / 30**

## Total

**86 / 100**

Threshold: **80 / 100 — met for reference-structure fidelity.**

Not claimed: photorealistic pixel similarity, proprietary asset/map/UI copying, full multiplayer/co-op, full-length campaign, or physical 4 GB device performance. Those require original source/assets/permission and physical-device testing.
