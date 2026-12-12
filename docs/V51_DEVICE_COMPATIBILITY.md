# V51 Device Compatibility

## Verified here (editor/VM, automated + screenshots)
- 16:9 (960x540): gameplay, menu, lobby, world map, settings, cutscene
  screenshots inspected; no overlaps of compass/objective/minimap/
  diamonds/hotbar; FPS counter visible top-right.
- Headless smoke (217 checks) on the Linux editor build.
- Android APK + AAB export verified (signatures, alignment, badging);
  LAN loopback between two processes on one machine.

## NOT VERIFIED (no physical devices in this environment)
- Android phone (any model): install/run/FPS/touch layout — pending
  owner run with the on-screen FPS counter (see V40_REPORT protocol).
- 20:9 tall phones: layout is computed from viewport size + safe area
  (`_layout_hud`, DisplayServer safe area) but no 20:9 screenshot exists yet.
- 4:3 and tablet aspects: same code path, not screenshot-verified.
- PC at resolutions other than 960x540 window: canvas stretch handles
  scaling; keyboard/mouse verified via editor input simulation only.
- Two-device LAN, gamepad/controller input: not tested (no controller
  mapping implemented — keyboard/mouse/touch only).

## Quality defaults for small devices
Android builds start at LOW quality (auto-performance can step up when
FPS is sustained high, and steps down again on weak devices). PC starts
at MEDIUM. All quality switching is runtime-safe (smoke-verified).
