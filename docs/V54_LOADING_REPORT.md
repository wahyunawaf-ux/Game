# Frostbound 3D v5.4 — Loading Report (Wave 2)

**Date:** 2026-12-12
**Scope:** real per-phase timing, no fake progress, no frozen UI; measured on the VM headless + rendered runs; Android cold-start remains **NOT VERIFIED**.
**Evidence:** `docs/V54_EVIDENCE/v54-loading-headless.txt`; per-step `LOAD_STEP`, slow-frame `LOAD_FRAME`, `LOAD_TOTAL`, `LOAD_ENGINE_READY`, `LOAD_MENU_READY` instrumentation in `_build_world_steps()`.

## Progress bar correctness (v5.4)
- Weighted phase costs: `steps` carries per-phase weights; `total_weight`; `done_weight`. Bar is `done_weight/total_weight *100`, clamped to **99.0 until the phase actually finishes**; 100% only after `_finish_loading_state()` (`_load_settings`, audio, `_reset_run`, `_apply_language_live`) and all phases completed; phase label `load_ready`. No cosmetic/fake 100%.
- `_finish_loading_state()` runs after shadows; menu/save state is loaded before `LOAD_MENU_READY`; game opens only in `_enter_gameplay`/menu after `_hide_loading_overlay`. `_apply_language_live()` ensures localized menu/HUD at real readiness. Fresh `_load_settings` reads saved `settings/quality`, `settings/language`, etc.
- No blocking sleeps; each phase `await get_tree().process_frame` between phases; `max_fps` raised to 60 during load then restored to 30; frames >120 ms logged as `LOAD_FRAME`. `loading_abort` supported with localized `load_aborted`. Async structure prevents a blank frozen screen as far as VM verification allows; per-phase await keeps processing frames.

## Measured VM phase timing (headless, rendered path built; totals are VM only)
- `LOAD_ENGINE_READY ~314-520 ms` (engine boot to `_ready`, includes audio attempts which fall back silently on VM).
- Steps measured (`LOAD_STEP`, ms; identical conditions, language=en):
  - Terrain ~550
  - Scenery ~26
  - Zones ~16
  - World events ~2
  - Resources ~7
  - Enemies ~11; Wildlife ~19; Player ~278; Dog ~168
  - Snowfall ~0; UI ~48; Safe area ~1; Post layers ~17
  - Audio ~0 + ~79 + ~0
  - Shadows ~3
  - Finish/menu ~2
- `LOAD_TOTAL` ≈ 1.65 s (v5.3 baseline on same VM ~1.77 s), `weights=1701`, `LOAD_MENU_READY` equals `LOAD_TOTAL`.
- `LOAD_FRAME` entries would print any post-phase frame >120 ms; none observed on this VM run.
- **Remaining slowest phases:** terrain mesh build + player/dog model creation + music. Player/dog ~450 ms combined (Kenney/Quaternius GLB instantiation + animation tree); terrain ~550 ms. Improvements landed: shared materials, reduced per-tree meshes, reduced `CylinderMesh` rings, packed terrain chunking, lazy/optional audio safety, no duplicate rebuilds. No phase removed.

## Device cold-start discrepancy (user-reported 63 s on Android; hypothesis, NOT verified)
- User reported ~63 s on a 4 GB phone. VM `LOAD_TOTAL` ~1.65 s cannot refute it. **Leading hypothesis (unverified):** first-draw shader/pipeline compilation + mobile GPU warmup + disk/asset extraction + physical thermal/CPU scaling; VM uses llvmpipe + already-imported assets.
- **What the instrumentation gives you on-device:** run `adb logcat` / saved log and capture `LOAD_ENGINE_READY`, every `LOAD_STEP` phase + ms, every `LOAD_FRAME` slow frame >120 ms, `LOAD_TOTAL`, `LOAD_MENU_READY`. Compare per-phase deltas. If `LOAD_STEP` phases are short but `LOAD_FRAME`/menu-ready gaps are huge, cost is first-frame shader compilation, not CPU building. If `LOAD_STEP` (terrain/scenery/player) dominates, optimize those phases. If `LOAD_ENGINE_READY` dominates, asset extraction/engine boot. Nothing here claims confirmation.

## Physical verification checklist (user-side; NOT VERIFIED here)
- Cold start vs warm start on 4 GB Android, screen stays responsive, no >120 ms frames unexplained, progress advances truthfully, no fake 100%, first frame not black, scene render correct, no shader hitch blocking input, memory < safe for phone, ID/EN loading text correct, safe-area/notch, Android background return during load.
