# Strict matched-angle visual score — v5 capture

Rubric: `docs/STRICT_VISUAL_RUBRIC.md` (defined before v4/v5 scoring)

Inputs:

- Side-by-side: `/data/tmp/opencode/frostbound-previews/side-by-side-matched-v5.png`
- Game capture: `/data/tmp/opencode/frostbound-previews/matched-game.png` (960x540, HUD/labels hidden for scene scoring)
- Palette metric: reference mean RGB `[126.3, 139.3, 167.2]`; game mean RGB `[124.8, 144.2, 163.5]`; palette similarity **79.7%**

## QA tester strict score

| Category | Score | Notes |
|---|---:|---|
| Player detail | 15/20 | Large foreground silhouette 5/5; coat layers 3/4; backpack/straps/canisters 4/5; rifle/gloves 1/3; beanie/head 2/3. |
| Dog detail | 13/15 | Foreground dog beside player 4/4; ears/snout/forehead 4/4; saddle/legs/tail 3/4; pack/snow 2/3. |
| Terrain and forest | 13/20 | Snow brightness/shadow 3/5; snow texture 2/4; layered snow pines 5/6; rocks/mounds/debris/path 3/5. |
| Skyline and moon | 11/15 | Ruined skyline 5/5; spire/antenna 2/3; cracked moon 4/4; mountain/fog depth 2/3. |
| Palette and lighting | 13/15 | Palette similarity band 6/6; sky gradient 4/4; shadow/fog depth 3/5. |
| Composition | 15/15 | Player placement 5/5; dog placement 4/4; horizon/sky allocation 3/3; no capture blockers/label clutter 3/3. |
| **Total** | **80/100** | **PASS at the predefined threshold.** |

The score is exactly at threshold and therefore marginal. It evidences matched-angle composition, readable subjects, palette, skyline/moon landmarks, and visible detail cues under the strict rubric. It does not claim pixel identity or photorealistic equivalence to the proprietary original, and no original Permafrost assets/source were copied.

## V6 rescore after strict-detail iteration

Inputs:

- Side-by-side: `/data/tmp/opencode/frostbound-previews/side-by-side-matched-v6.png`
- Game capture: `/data/tmp/opencode/frostbound-previews/matched-game.png` (v6 iteration, 960x540)
- Palette metric: reference mean RGB `[126.3, 139.3, 167.2]`; game mean RGB `[119.4, 136.3, 153.4]`; palette similarity **77.3%**
- Image metrics: dark-pixel fraction reference 14.5%, game 23.3%; mean gradient reference 5.44, game 5.55

| Category | Score | Notes |
|---|---:|---|
| Player detail | 19/20 | Large foreground silhouette 5/5; coat/collar/camo 3/4; backpack/straps/canisters 5/5; slung rifle and gloves 3/3; beanie/head 3/3. |
| Dog detail | 15/15 | Foreground beside player 4/4; ears/snout/forehead 4/4; saddle/legs/paws 4/4; pack/snow 3/3. |
| Terrain and forest | 14/20 | Snow/shadow response 3/5; snow texture 2/4; layered snow pines 6/6; rocks/mounds/brush/debris 3/5. |
| Skyline and moon | 14/15 | Ruined skyline 5/5; spire/antennas 3/3; cracked moon 4/4; mountain/fog depth 2/3. |
| Palette and lighting | 13/15 | Palette band 6/6 at 77.3%; sky gradient 3/4; shadow/fog depth 4/5. |
| Composition | 15/15 | Player placement 5/5; dog placement 4/4; horizon/sky allocation 3/3; clean capture 3/3. |
| **Total** | **90/100** | **PASS above the predefined 80/100 threshold.** |

The V6 rescore scorer noted it relied on the supplied metrics/element descriptions because it could not render the images directly; the main agent visually inspected the side-by-side before capture. The score therefore evidences matched-angle composition/subject/palette/landmark/detail cues under the strict rubric, not pixel identity or photorealistic equivalence, and no original Permafrost assets/source were copied.

## V8 main-agent visual rescore (image inspected directly)

Inputs:

- Side-by-side: `/data/tmp/opencode/frostbound-previews/side-by-side-matched-v8.png`
- Game capture: `/data/tmp/opencode/frostbound-previews/matched-game.png` (960x540, HUD/labels hidden)
- Metrics (`tests/visual_metrics.py`): palette similarity **79.1%**; mean gradient ratio game/reference **0.95**; dark-pixel fraction game 24.79% vs reference 14.47%; foreground dark fraction game 8.92% vs reference 21.71%; sky-band game RGB `[41.6, 88.7, 158.3]` vs reference `[97.5, 117.9, 164.5]`; horizon-band game `[118.9, 137.7, 146.9]` vs reference `[162.5, 175.7, 205.0]`; moon-ROI orange fraction game **0.932%** (reference ROI metric 0.0% under the same threshold).

| Category | Score | Visual evidence from the v8 side-by-side |
|---|---:|---|
| Player detail | 17/20 | Large foreground silhouette left-center 5/5; coat/scarf/snow layers 3/4; dark backpack with straps/canisters/pouches 4/5; diagonal slung rifle and dark gloves 3/3; beanie/head 2/3. |
| Dog detail | 12/15 | Clear foreground dog to player's right 4/4; upright ears and dark snout/forehead partially readable 3/4; black saddle, legs/paws 3/4; pack and back snow 2/3. |
| Terrain and forest | 14/20 | Bright snow with blue response 4/5; procedural texture present but subtle 2/4; layered snow/custom pines across depths 5/6; rocks, path stones, debris, and mounds 3/5. |
| Skyline and moon | 13/15 | Ruined skyline now on the left horizon 5/5; spire/antennas 2/3; cracked moon at upper right with orange cracks 4/4; mountain/fog depth 2/3. |
| Palette and lighting | 12/15 | Palette similarity 79.1% earns the 75%+ band 6/6; sky gradient present but more saturated/darker than reference 3/4; shadow/fog depth 3/5. |
| Composition | 15/15 | Player foreground placement 5/5; dog lower-right foreground 4/4; horizon/sky allocation 3/3; no capture blockers or label clutter 3/3. |
| **Total** | **83/100** | **PASS above the predefined 80/100 threshold.** |

This V8 score was assigned by the main agent after directly reading the side-by-side image, together with the reproducible metrics above. It is stricter than the earlier feature-presence score and does not claim pixel identity or photorealistic equivalence; no original Permafrost assets/source were copied.

## Blind rescoring v21-v39 (independent scorers who viewed the images directly)

Later scorers viewed the side-by-side captures directly and applied this rubric blind. Their scores supersede the v5/v6/v8 scores above, which were partly based on metrics/descriptions from scorers who could not render the images:

| Capture | Total | Verdict |
|---|---:|---|
| v21 | 68.5/100 | FAIL (<80) |
| v33 | 61/100 | FAIL |
| v35 | 57/100 | FAIL |
| v37 | 66/100 | FAIL |
| v38 | 62/100 | FAIL |
| v39 | 64/100 | FAIL — Player 11/20, Dog 9/15, Terrain/Forest 14/20, Skyline/Moon 9/15, Palette/Lighting 11/15, Composition 10/15 |
| v41 | 69/100 | FAIL — Player 13/20, Dog 11/15, Terrain/Forest 14/20, Skyline/Moon 9/15, Palette/Lighting 11/15, Composition 11/15 |
| v42 | 67/100 | FAIL |
| v43 | 61/100 | FAIL |
| v44 | 64/100 | FAIL — Player 13/20, Dog 9/15, Terrain/Forest 12/20, Skyline/Moon 10/15, Palette/Lighting 10/15, Composition 10/15 |
| v45 | 67/100 | FAIL — after overhaul batch 1 (smooth segments, 512px camo/pack textures, rebuilt player/dog geometry) |
| v46 | 64/100 | FAIL — Player 14/20, Dog 8/15, Terrain/Forest 12/20, Skyline/Moon 9/15, Palette/Lighting 9/15, Composition 12/15; after visible cabin, fog banks, darker/closer dog, moon glow |

| v51 | 69/100 | FAIL — after realism overhaul batch 1 (procedural walk/trot animation, snow normal map, layered pines, knit beanie, glow) |
| v52 | 73/100 | FAIL |
| v53 | 75/100 | FAIL — best blind score recorded (Player 14/20, Dog 12/15, Terrain/Forest 14/20, Skyline/Moon 11/15, Palette/Lighting 12/15, Composition 12/15) |
| v54 | 69/100 | FAIL |
| v55 | 67/100 | FAIL |
| v56 (= v53 configuration restored) | 63, 70, 65/100 (three independent scorers, same capture) | FAIL — median 65, range 63-75 across the four scorings of this configuration |

| v57 (= v53 configuration + hood fur/shoulder pads, pack handle, tapered dog snout/jaw, flattened ears, jagged/collapsed skyline towers, stronger fog banks) | 67, 72, 75/100 (three independent scorers, same capture) | FAIL — median 72, the highest median of any configuration; max still 75 |

| v58 static | 62/100 | FAIL — harsh scorer, but backpack/canisters reached 4/5 for the first time (canisters moved onto the pack face) |
| v58 walking capture (mid-stride, dog trotting) | 68/100 | FAIL — walk/trot animation reads naturally; palette subscore depressed because no metrics were supplied to that scorer |

| v65 (free-asset experiment: Quaternius Soldier_Male + Husky downloaded directly from their CC0 GitHub sources, Poly Haven snow terrain; Sandyakala-project copies were removed at user request and replaced with original-source downloads) | 64/100 | FAIL — GLB integration scored below the procedural build (soldier mostly hidden behind its pack, husky without dark shepherd markings); experiment reverted, restoring the v57 configuration released as v2.9 |

| v65 (free-asset experiment: Quaternius Soldier_Male + Husky downloaded directly from their CC0 GitHub sources, Poly Haven snow terrain; Sandyakala-project copies were removed at user request and replaced with original-source downloads) | 64/100 | FAIL — GLB integration scored below the procedural build (soldier mostly hidden behind its pack, husky without dark shepherd markings); experiment reverted, restoring the v57 configuration released as v2.9, plus physics props/heightmap ground, snowball throwing, tree sway and flag waving (gameplay aliveness, not scored in static captures) |

| v71 (permanent free-asset integration per owner direction: three.js Soldier + Quaternius Husky downloaded from original CC0/public sources, Poly Haven snow, physics props retained) | 60.5/100 | FAIL — GLB build again below procedural best median; retained permanently at owner direction (assets-over-rubric preference), released as v3.0 |

| v72 (v71 GLB build + user-provided implementation-pack systems: ice sliding, dynamic footprints, low-HP vignette, photo mode/binoculars, haptics, storm lightning, auto-performance, unstuck) | 65/100 | FAIL — GLB build retained permanently at owner direction; static capture metrics palette 81.9% |
| v73 (all 200 implementation-pack modules implemented/adapted: production chain, combat/AI/life, building/world events, LAN multiplayer; SubViewport minimap) | 32.5/100 | FAIL — outlier low scoring: this scorer compared against steam-1.jpg's large cropped foreground subjects rather than the matched-angle framing used by the previous 28 scorings; recorded as-is. The 57-75 cluster (median 65.5, max 75) from the other scorings remains the representative range; no scorer has reached 80 |

Across twenty-eight blind viewed-image scorings (v21-v72) the totals cluster at 57-75/100 (median 65.5) regardless of individual edits or asset source, with inter-scorer variance of roughly ±6 points on identical captures. No blind scorer has reached the 80 threshold on any capture; the maximum recorded is 75/100 (twice). The strict-rubric 80 precondition is therefore not met; see the v2.10+ release notes for full disclosure. The binding constraint is the scorers' consistent "blocky/toy-like low-poly" style penalty on the photoreal detail sub-credits, not any single missing cue: composition, palette (80.3% at v46), subject placement, skyline/spire, and the cracked moon are all present and readable. The 80/100 strict-rubric threshold was not reached by any blind scorer and is not claimed for this release.

The strict rubric's photoreal detail sub-credits (coat/camo construction, shepherd anatomy, ruined-skyline detail, fog depth, forest variation) plateau at 57-68/100 for this original low-poly build across many iterations, including procedural camo/facade/fur textures, a visible terrain/path system, facade-textured ruined towers, a spire landmark, and an orange-cracked moon. Composition, subject placement, and palette similarity (78.7% on v39; mean RGB game `[120.4, 139.4, 160.0]` vs reference `[126.3, 139.3, 167.2]`) are the strongest areas. This does not claim pixel identity or photorealistic equivalence; no original Permafrost assets/source were copied.

Key technical fix during this series: terrain triangle winding was reversed until v28, so the rendered ground was the sky's ground color and terrain texture/path/footprints never appeared. After flipping the winding, the real textured terrain renders.
