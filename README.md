# Frostbound 3D

Original third-person 3D survival game inspired by frozen post-apocalyptic survival. This is **not** a clone, port, or redistribution of Permafrost. No original source code, models, textures, maps, UI artwork, music, logos, character names, long text, or protected expression from Permafrost are used.

## Design target

Target: approximately 80% feature coverage of the high-level Permafrost structure for a mobile adaptation. This is a design-coverage target, not a measured pixel likeness score and not a legal clone claim.

High-level systems included:

- 3D snow terrain, frozen lake, mountains, pine forest, rocks, paths
- third-person follow camera
- day/night cycle and snowstorms
- body heat, hunger, health, stamina, cold effects
- flashlight
- scavenging wood, stone, scrap, cloth, food, fat, pelt
- crafting: stone axe, stone pickaxe, warm coat, bow, rifle, arrows, ammo, cooked meat, bandage
- building: campfire, brazier, workbench, cooking pot, bed, shelter
- workbench and cooking stations
- campfire/brazier/shelter warmth zones, fuel burn-down
- HUD with day/time/weather, health/heat/food/stamina, level/XP/skill points
- hotbar equipment status
- menu panels: Inventory, Blueprints/Crafting, Building, Map, Journal, Skills, Settings
- minimap and fast travel between discovered locations
- discovered zones: Hunter's Glade, Bone Cave, Nomad Camp, Meteorites, Radio Tower
- quest chain: build fire, find recording, repair Glade radio, repair Radio Tower, build shelter and survive a storm
- dog companion that follows, scouts resources/threats, warns, and can fetch wood
- wolves and hostile bots, melee and ranged combat, loot
- XP, levels, skill points, 4 trainable skills
- save/load in `user://frostbound3d.cfg`
- pause, restart, win/lose states
- touch joystick, camera drag, action buttons, keyboard desktop controls

## Assets and licenses

Downloaded replacement assets are from Kenney and are CC0:

- Kenney Nature Kit: CC0. Selected pine trees, rocks, cliff block, campfire logs, bed.
- Kenney Holiday Kit: CC0. Selected snowy trees, cabin walls/corners/doorway/window, snowy floor, roof/chimney modules, lantern, fence, cabin roof pieces.

License files are included under `assets/kenney_nature/License.txt` and `assets/kenney_holiday/License.txt`. Kenney notes CC0 attribution is not required; credit to Kenney is included here.

Additional downloaded assets (from their original public sources, not from any Sandyakala project files):

- Quaternius Ultimate Animated Animals — Husky (CC0 1.0), downloaded from the pack's GitHub mirror (Tekh-ops/Ultimate-Animated-Animals-July-2021, glTF/Husky.gltf). Used as the player dog companion with its native Idle/Walk animations.
- Soldier model from the three.js repository examples (models/gltf/Soldier.glb, Mixamo-sourced rigged soldier with Idle/Walk/Run clips), downloaded from github.com/mrdoob/three.js. Used as the player character with project-made pack, beanie, and rifle accessories. Included at the project owner's direction for personal play.
- Poly Haven snow terrain textures (CC0 1.0, snow_01 diffuse + normal GL, 1K JPGs from polyhaven.org). Used for the snow ground material with vertex-color mottling on top.

Terrain, wolves, bots, props, UI, code, quests, names, and text are original to this project. The player character body and dog body are the downloaded models above with project-made accessories.

## Controls

### Android touch

- Left virtual joystick: move
- Drag right side: rotate camera
- **Gather**: interact/collect/use nearby station
- **Attack**: melee/tool attack
- **Shoot**: bow/rifle attack when crafted and loaded
- **Dog Scout**: send dog to a nearby threat or resource
- **Craft**, **Build**, **Eat**, **Light**: quick actions
- **Menu / Map**: open systems and fast-travel locations

### Desktop check

- WASD: move
- Arrow keys: camera
- Right mouse drag: camera
- Space: interact
- F: melee
- G: shoot
- C: crafting
- B: building
- M: map
- L: flashlight
- Esc: panel/pause
- R: restart after ending

## Build

Godot 4.3, Android export templates, Android SDK, JDK, and debug keystore are required.

```bash
godot --headless --editor --quit --path .
godot --headless --path . --export-debug Android exports/Frostbound3D-debug.apk
```

The preset exports ARM64 only to `exports/Frostbound3D-debug.apk`. Godot CLI export can produce an unsigned APK; create a debug-signed copy for sideload testing:

```bash
cp exports/Frostbound3D-debug.apk exports/Frostbound3D-debug-signed.apk
apksigner sign --ks /data/home/.android/debug.keystore \
  --ks-pass env:KS_PASS --key-pass env:KS_PASS \
  --ks-key-alias androiddebugkey exports/Frostbound3D-debug-signed.apk
```

Set `KS_PASS` in the shell environment; do not commit it.

## Optimization for 4 GB Android phones

- Mobile renderer; ETC2/ASTC import enabled
- 30 FPS cap and 30 physics ticks/sec
- render scale defaults to 0.85, Low quality to 0.72
- directional shadow maps, subtle bloom, snowfall particles, fog, downloaded rigged models for player/dog plus procedural actors
- one terrain mesh (94 x 94 grid) with heightmap static collision for physics props, shared materials, limited lights
- rigid-body crates/barrels and throwable snowballs; quality presets reduce camera far plane and adjust fog density
- quality presets reduce camera far plane and adjust fog density

## Physical 4 GB Android test checklist

No physical-device result is claimed by this README. Test on an Android ARM64 phone with 4 GB RAM:

- Install signed debug APK and launch in landscape
- Confirm no clipping/overflow, readable HUD/panels, safe areas/cutouts
- Test joystick, camera drag, Gather, Attack, Shoot, Dog Scout, Craft, Build, Eat, Light, Menu/Map
- Complete: gather, campfire, recording, radio repair, tower repair, shelter, storm, win path
- Test lose path by heat/hunger, restart and pause/resume
- Sample FPS, process memory, battery, thermals at start/middle/end
- Test 30+ minutes with normal background apps, low storage, weaker Wi-Fi/mobile data irrelevant offline play
- Check fast travel blocked in storm/combat, save/load persistence, audio prompts, crashes/ANRs
- Repeat on the lowest-tier target phone, not only flagship/emulator

## Verification status

- Godot 4.3 editor import/parse passed.
- Headless desktop smoke test: 50 passed, 0 failed. Coverage included scene load, resource pickup, campfire quest, workbench crafting, shelter build, recording/radio/tower quest flow, melee/ranged combat, eat/bandage/flashlight, storm fast-travel block, safe fast travel, keyboard movement, touch joystick press/drag/release, radial menu toggle/hide, objective arrow, Glade fast travel, Low quality, save/load, and win condition.
- Fidelity checklist: `python3 tests/fidelity_check.py` reports Visual 24/35, UI 19/20, Map 14/15, Mechanics 29/30, for a total of 86/100 against the 80-point reference-structure threshold defined in `docs/FIDELITY_CHECKLIST.md`.
- Matched-angle QA scoring: a QA tester scored the predefined rubric in `docs/MATCHED_ANGLE_RUBRIC.md` against the side-by-side capture in `docs/MATCHED_ANGLE_SCORE.md`: Composition 21/25, Subjects 19/25, Palette/Lighting 14/15, UI 8/10, Map Landmarks 10/10, Mechanics Evidence 14/15, for a total of 86/100. Palette mean-RGB similarity on the v3 capture measured 77.8%.
- Strict visual-detail rescore: after foreground/contrast/detail iteration, a QA tester scored the stricter rubric in `docs/STRICT_VISUAL_RUBRIC.md` at Player 15/20, Dog 13/15, Terrain/Forest 13/20, Skyline/Moon 11/15, Palette/Lighting 13/15, Composition 15/15, for a total of 80/100 (exactly at threshold; see `docs/STRICT_VISUAL_SCORE.md`). Palette mean-RGB similarity on the v5 capture measured 79.7%.
- Strict visual-detail v6 rescore: after stronger player/dog silhouettes, terrain texture/forest detail, darker skyline, and clearer cracked-moon iteration, the QA rescore reported Player 19/20, Dog 15/15, Terrain/Forest 14/20, Skyline/Moon 14/15, Palette/Lighting 13/15, Composition 15/15, for a total of 90/100. Palette mean-RGB similarity on the v6 capture measured 77.3%, with mean gradient 5.55 vs reference 5.44.
- Strict visual-detail v8 rescore: after shifting the skyline to the left horizon, enlarging the cracked moon, cleaning the spawn corridor, and moving the dog to a clearer foreground position, the main agent scored the directly inspected side-by-side with reproducible image metrics (`tests/visual_metrics.py`): Player 17/20, Dog 12/15, Terrain/Forest 14/20, Skyline/Moon 13/15, Palette/Lighting 12/15, Composition 15/15, for a total of 83/100. Palette similarity measured 79.1% and gradient ratio 0.95 on the v8 capture (see `docs/STRICT_VISUAL_SCORE.md`).
- Blind strict rescoring v21-v72: independent scorers who viewed the side-by-side captures directly scored 68.5, 61, 57, 66, 62, 64, 69, 67, 61, 64, 67, 64, 69, 73, 75, 69, 67, 63, 70, 65, 67, 72, 75, 62, 68, 64, 60.5, 65/100 (best: 75/100 achieved twice — v53, and v57's third scorer; v65 free-asset experiment with downloaded Quaternius Soldier/Husky + Poly Haven snow scored 64 and was reverted; v71 permanent re-integration of the same direct-source assets scored 60.5 and was retained at owner direction; v72 adds user-provided implementation-pack systems (ice sliding, dynamic footprints, low-HP vignette, photo mode/binoculars, haptics, storm lightning, auto-performance, unstuck) scoring 65; v73 implements all 200 implementation-pack modules (production chain, combat/AI/life, building/world events, minimal LAN multiplayer) and blind-scored 32.5 from a scorer using a different reference framing (steam-1 large cropped foreground subjects) — an outlier below the cluster, recorded as-is in `docs/STRICT_VISUAL_SCORE.md`; overall median 65.5) — all below the strict rubric's 80 threshold, mainly on photoreal detail sub-credits. This includes a major asset overhaul (smooth high-segment primitives, 512px procedural camo/pack/fur/facade textures, rebuilt player/dog geometry with procedural walk/trot animation, visible cabin, fog banks, snow normal map, layered pines, heightmap physics ground with rigid-body props, snowball throwing, tree sway, waving flag); inter-scorer variance is about ±6 points on identical captures. These viewed-image scores supersede the earlier v5/v6/v8 scores above (which relied partly on metrics/descriptions). Feature-structure fidelity remains 86/100; see the blind-rescoring section in `docs/STRICT_VISUAL_SCORE.md`.
- Non-headless OpenGL desktop run started without the dummy-renderer mesh errors seen in headless mode.
- v5.3 fixes the defects found in the user phone recording (letterbox bars, HUD overlap, missing INTERNET permission, hardcoded English, camera pitch, hint legibility, duplicate Close, panel dead space): see `docs/V53_VIDEO_FIX_REPORT.md`. In-app LAN now declares INTERNET/ACCESS_NETWORK_STATE and was re-verified with two Godot processes on loopback; two-phone Wi-Fi is still not verified.
- Android ARM64 debug APK exported.
- Signed APK: `exports/Frostbound3D-v88-debug-signed.apk` (v5.3)
- Signed APK size: 44,236,596 bytes
- Signed APK SHA-256: `2b8539c44801a9ca5fca2b92512115b68615cf4560d37109dbb75a364727329f`
- Visual/UI pass completed after repeated desktop screenshot review: over-shoulder camera, brighter snow/sky, solid log cabin walls, visible player/dog, snowfall, distant ruined skyline and spire, cracked moon, wreck props, zone-label distance culling, objective distance plus compass arrow, temperature readout, radial quick menu, weapon crosshair, minimap markers, and non-overlapping top HUD buttons.
- The roughly 80% figure is a high-level systems/design coverage target (3D survival loop, UI flow, zones, dog, crafting/building, quests, weather, combat, map/fast travel, skills, save/load). It is not a measured pixel-similarity score against the proprietary original, and no original assets/source were copied.
- `unzip -t` passed and `apksigner verify` returned success.
- No physical Android phone, Android GUI click-through, FPS measurement, peak-RAM measurement, battery/thermal test, safe-area test, or 4 GB runtime verification was performed. Desktop/Godot logic tests do not prove physical 4 GB Android performance.
