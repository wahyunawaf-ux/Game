# V51 Baseline Audit (read-only audit of v5.0 source before changes)

Method: source inspection of `main.gd` (8,030 lines at audit start),
project settings, export presets, and prior reports. Claims in older docs
were treated as hypotheses and re-checked against code.

## Verified actual structure
- Single scene `main.tscn`, monolith `main.gd`; Godot 4.3, mobile renderer,
  960x540 base, physics 30 Hz, `Engine.max_fps = 30`.
- World: `WORLD_HALF = 88` (176x176 m), analytic `ground_y()` shared by
  visual terrain, heightmap collision, and character placement.
- HUD (v3.7 redesign): compass strip bound to `camera_yaw`, 6 survival
  diamonds fed by real survival vars, 8-slot hotbar bound to
  `equipment`/`inventory`, minimap SubViewport, objective arrow + waypoint.
- Flow before this pass: game started directly in gameplay (no main menu,
  no loading screen) — spec #01/#02 were genuinely missing.
- Settings: single flat panel (quality + toggles), persisted via
  `user://settings.cfg`; save/load via `user://frostbound3d.cfg`.
- Multiplayer: ENet host/join (port 4242), snapshots, lobby ready/character,
  host weather sync, chest ops with sequence anti-duplication, revive,
  vote-sleep, kick/ban, reconnect — previously verified only by
  two-process loopback on one machine.
- Quest chain (pre-pass): 0 campfire → 1 recording → 2 radio → 3 tower+
  shelter+storm → win. Save format: ConfigFile `quest_index`.

## Discrepancies found between docs and code
1. HUD redesign report claimed mission tracker at top-center; spec target
   (left) was not yet implemented → fixed this pass.
2. Minimap still had a visible "MAP" label and bordered panel → fixed.
3. Action buttons were text-labelled and visible on PC → icon-only +
   PC-hidden this pass (PC hiding existed but buttons were still created
   text-labelled; screenshots showed them).
4. `docs/V40_REPORT.md` FPS numbers were VM-relative only — kept, plus
   new draw-call measurements this pass.
5. An earlier batch of layout edits (objective move, diamond shrink,
   icon buttons) was once lost before being written to disk; detected by
   screenshot review and re-applied with grep verification this pass.

## Baseline measurements carried into this pass
Draw calls (same 150-frame walk segment, 960x540, VM): baseline 2318 →
782 → 446 after MultiMesh conversions. Smoke 217 checks, module audit
200/200, fidelity 86/100 at pass start.
