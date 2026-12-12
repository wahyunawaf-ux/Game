# Matched-angle fidelity score

Rubric: `docs/MATCHED_ANGLE_RUBRIC.md` (defined before scoring)

Inputs:

- Reference: public Steam screenshot for Permafrost (app 2254990), first screenshot, resized to 960x540.
- Game: Frostbound 3D matched-angle capture v3, 960x540, HUD hidden for scene composition.
- Side-by-side: `/data/tmp/opencode/frostbound-previews/side-by-side-matched-v3.png`
- Normal HUD evidence: prior gameplay preview with stats/objective/compass/buttons/hotbar.

Palette metric (160x90 mean-RGB comparison, reference vs game v3):

- Reference mean RGB: `[126.3, 139.3, 167.2]`
- Game mean RGB: `[141.0, 163.1, 185.9]`
- Mean absolute RGB difference: `56.61 / 255`
- Palette similarity metric: `77.8%`

## Independent QA score

Scored by a QA tester subagent from the side-by-side image and implementation evidence:

| Category | Score | Notes |
|---|---:|---|
| Composition | 21/25 | Over-shoulder camera 7/8; player large in foreground 5/6; horizon/sky/ground bands 5/6; depth layers 4/5. |
| Subjects | 19/25 | Player silhouette/backpack/rifle readable 6/8; dog visible 4/5; shelter/props readable 5/6; forest/snow environment 4/6. |
| Palette/Lighting | 14/15 | Sky gradient 4/4; snow/fog response 4/5; exposure 3/3; accents balanced 3/3. |
| UI | 8/10 | HUD groups readable 3/4; objective/compass/map cues 3/3; touch/hotbar framing 2/3. |
| Map Landmarks | 10/10 | Ruined skyline direction 4/4; cracked moon 3/3; forest/lake/tower/meteor landmarks 3/3. |
| Mechanics Evidence | 14/15 | Survival stats 3/3; gather/craft/build/cooking 4/4; dog systems 3/3; combat/quest/travel/save-load 4/5. |
| **Total** | **86/100** | **PASS against the predefined 80/100 threshold.** |

This score evidences matched-angle composition, subjects, palette, UI, landmarks, and mechanics presence. It does not claim pixel identity, photorealistic equivalence, or copied proprietary assets. No original Permafrost source, models, textures, maps, UI artwork, music, logos, or long text are used.
