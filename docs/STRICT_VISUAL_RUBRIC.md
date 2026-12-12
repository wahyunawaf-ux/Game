# Strict matched-angle visual-detail rubric

Defined before capturing/scoring v4. This rubric is stricter than the previous feature checklist: points require visible detail in the matched-angle render, not merely code presence.

Inputs:

- Reference: public Steam screenshot for Permafrost (app 2254990), first screenshot, resized to 960x540.
- Game: Frostbound 3D matched-angle capture v4, 960x540, HUD and zone labels hidden for scene scoring.
- Side-by-side: `/data/tmp/opencode/frostbound-previews/side-by-side-matched-v4.png`

## Categories (100 points)

### Player detail — 20

- Large foreground back/over-shoulder silhouette: 0-5
- Winter coat layers, collar/scarf, camo/snow patches: 0-4
- Backpack with straps, pouches, and canisters: 0-5
- Held rifle/tool silhouette and gloves/hands: 0-3
- Beanie/hood and head silhouette: 0-3

### Dog detail — 15

- Dog is a clear foreground subject beside player: 0-4
- Shepherd-like head: upright ears, dark snout/forehead: 0-4
- Body saddle/back marking, legs/paws, raised tail: 0-4
- Pack/harness and snow dusting: 0-3

### Terrain and forest — 20

- Snow ground brightness and blue shadow response: 0-5
- Procedural snow texture/sparkle or surface variation: 0-4
- Layered snow pines in foreground/midground/background: 0-6
- Rocks, snow mounds, brushes/debris, and path variation: 0-5

### Skyline and moon — 15

- Ruined skyline silhouettes on the correct horizon side: 0-5
- Spire/antenna landmark detail: 0-3
- Cracked moon visible with orange crack detail: 0-4
- Mountains/fog depth layers behind the play area: 0-3

### Palette and lighting — 15

- Measured mean-RGB palette similarity: 0-6 (requires >=75% for full band credit)
- Sky gradient from deep blue to pale horizon: 0-4
- Sun/shadow/fog depth without washed-out exposure: 0-5

### Composition — 15

- Player placement comparable to reference foreground subject: 0-5
- Dog placement comparable to reference lower-right foreground: 0-4
- Horizon/sky allocation comparable to reference: 0-3
- No accidental foreground blocker or label clutter in capture: 0-3

Threshold: **80 / 100**. Photorealism is not required for full category credit, but missing visible detail loses points. This still does not claim pixel identity or copied proprietary assets.
