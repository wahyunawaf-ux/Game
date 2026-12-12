# Matched-angle fidelity rubric

Purpose: compare the current Frostbound 3D desktop render with a public Permafrost reference screenshot at the same output size and similar camera direction. This measures composition/subject/palette similarity of the rendered scene. It is not a claim of pixel identity, photorealism, or permission to copy proprietary assets.

## Inputs

- Reference: public Steam screenshot for Permafrost (Steam app 2254990), first screenshot, center-cropped/resized to 960x540.
- Game: Frostbound 3D desktop OpenGL render at 960x540, captured from the initial over-shoulder view with HUD hidden by the capture script for scene-composition scoring.
- Side-by-side file: `/data/tmp/opencode/frostbound-previews/side-by-side-matched.png`

## Predefined scoring (100 points)

### Composition — 25 points

- Camera is behind/over the player's shoulder and looks across a snowy vista: 0-8
- Player is a large foreground subject, not a tiny distant figure: 0-6
- Horizon, sky, forest, and ground bands are separated like the reference: 0-6
- Foreground dog/props and background landmarks create depth layers: 0-5

### Subjects — 25 points

- Player winter silhouette with backpack and held weapon/tool is readable: 0-8
- Dog companion is visible beside the player: 0-5
- Shelter/ruin/vehicle/props are readable as survival objects: 0-6
- Pine forest and snow terrain read as the same environment type: 0-6

### Palette and lighting — 15 points

- Blue sky to pale horizon gradient: 0-4
- Bright snow with blue shadow/fog response: 0-5
- Overall exposure is bright without clipping the whole frame: 0-3
- Warm or dark accents do not dominate incorrectly: 0-3

### UI — 10 points

- Survival HUD groups are present and readable in the normal gameplay screenshot: 0-4
- Objective/compass/map cues are present: 0-3
- Touch controls and hotbar do not destroy the scene composition: 0-3

### Map landmarks — 10 points

- Distant ruined skyline/landmark direction matches reference: 0-4
- Cracked moon or equivalent sky landmark is visible: 0-3
- Forest, lake, tower, meteor/ruin landmarks exist in the playable map: 0-3

### Mechanics evidence — 15 points

- Cold/heat, hunger, stamina, or status systems are implemented: 0-3
- Gather/craft/build/cooking loop is implemented: 0-4
- Dog follow/scout/warn/fetch is implemented: 0-3
- Combat, quest progression, fast travel, and save/load are implemented: 0-5

Threshold: **80 / 100**.

## Scoring notes

- Photorealistic texture detail is not required for full points in V/Subjects categories above; silhouette, placement, palette, and readability are scored.
- The proprietary original still wins on photoreal detail. This rubric therefore cannot prove a literal 80% pixel match; it evidences whether the mobile build reaches the predefined composition/subject/palette/UI/map/mechanics threshold.
- A separate QA subagent is asked to score the side-by-side image with this rubric.
