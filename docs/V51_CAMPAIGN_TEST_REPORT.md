# V51 Campaign Test Report

## Chain audit (actual code)
`_check_quests()` stages: 0 campfire → 1 Bone Cave recording → 2 Glade
radio repaired → 3 shelter built + 1 storm survived → 4 Radio Tower
repaired → 5 win (ending cutscene, then win overlay). Objective zone
markers follow stages 1/2/4; stage 3 is location-free (survive by shelter).
`quest_index`, flags, inventory, and built objects persist through
save/load (smoke round-trips quest state and inventory).

## Objective variety (actual)
Five distinct actions: build fire, explore cave for recording, repair
radio (scrap), prepare shelter + outlast storm, repair tower. Side
objectives: daily bounty, codex discoveries, trader economy, ore/
blueprint/treasure hunts, fox/shiba taming. No stage repeats "collect N
of the same item" as its sole gating action except resource costs.

## Duration estimate (computed, not played)
Zone distances on the enlarged map: Glade→Bone Cave ≈ 66 m, Glade→Tower
≈ 59 m, Cave→Glade ≈ 66 m. At walk/sprint speeds (~3.4/5.5 m/s) pure
travel is roughly 6–10 minutes total. Realistic first clear with
gathering, crafting, food/water management, combat, and waiting out a
storm cycle (first storm ~85–140 s in, lasting ~22–34 s) is estimated at
**45–90 minutes**, plus optional side content. A full 5-hour playthrough
was **not** performed; the spec's 5-hour target is therefore
**NOT VERIFIED and not claimed**. Reaching it would require pacing
content (more chapters/objectives), recorded as future work in
CAMPAIGN_5H_SPEC.md rather than simulated by timers.

## Save/load progression
Smoke verifies quest_index transitions and save/load round-trips
(inventory, quest, craft queue, respawn point). Chapter cutscenes
(settings-persisted seen flags) trigger on stage transitions 2→3, 3→4,
and the ending; each is skippable and never repeats after being seen.
