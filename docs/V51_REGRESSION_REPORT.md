# V51 Regression Report

## Automated suite (this pass, headless editor run)
```
Frostbound 3D smoke checks: 217 passed, 0 failed
Module evidence audit:     200/200 PASS
Fidelity checker:          86/100 PASS (evidence threshold met)
Parser/import check:       clean (editor --quit, no parse errors)
```
The suite covers: menu→gameplay flow, loading completion, HUD diamonds/
compass/hotbar/ammo behavior, settings+language cycles, audio buses,
world map open/close, cutscene start/skip/seen flags, shelter respawn
claim, downed→Glade respawn (no-recursion regression), totem respawn,
quest chain incl. win stage, crafting queue persistence, save/load
round-trips, enemy/wildlife models + anims, dog follow/scout/feed,
fox/shiba taming, fishing minigame, zipline/ladder/cave gate/fallen
tree/nests, merchant/chest/bounty, multiplayer host lifecycle + weather
sync + chest anti-duplication, night spawner, ice cracks.

## Editor/visual checks (OpenGL captures, inspected)
Loading overlay, main menu (ID), lobby (host), world map, cutscene,
new HUD at PC and forced-mobile layouts — all rendered from the actual
game (no mockups). One capture artifact was diagnosed and excluded:
a snowfall particle crossing the preview camera can look like a white
blob in front-view preview shots (visible in one v3.8 capture, absent
when snowfall is hidden) — not a model defect.

## Known issues carried (honest list)
- Physical-device FPS/LAN/20:9 verification outstanding (see
  V51_DEVICE_COMPATIBILITY.md and V51_LAN_TEST_REPORT.md).
- Localization partial: recipe/item names and many event notifications
  remain English in both languages (see V51_LOCALIZATION_REPORT.md).
- Campaign main-path duration estimated 45–90 min, not the spec's
  ~5-hour target (see V51_CAMPAIGN_TEST_REPORT.md).
- Knight Raider model looks plain at very close range (documented in
  V40_REPORT); distant gameplay readability is fine.
- Join-LAN from the menu joins 127.0.0.1; entering a remote host IP in
  the mobile UI is not yet implemented (lobby displays the host address).
