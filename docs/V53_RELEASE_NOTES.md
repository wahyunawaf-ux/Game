# Frostbound 3D v5.3 — Release Notes

- APK: `Frostbound3D-v88-debug-signed.apk`
- Size: 44,236,596 bytes
- SHA-256: `2b8539c44801a9ca5fca2b92512115b68615cf4560d37109dbb75a364727329f`
- versionCode 88, versionName 5.3, package `org.frostbound3d.game`
- Signatures: v1 (JAR), v2, v3 verified with `apksigner verify`; zip aligned
  with `zipalign -p -f 4` before signing; `unzip -t` clean.
- Permissions: `android.permission.INTERNET`,
  `android.permission.ACCESS_NETWORK_STATE`.

## Highlights

1. LAN multiplayer can work on Android at all (permissions were missing), hosts
   report their real LAN address, and joining is done by IP.
2. 20:9 screens are filled instead of letterboxed, and the HUD no longer
   overlaps the compass, hotbar or ammo readout.
3. 3D render scale with adaptive step-down at LOW, applied before the world is
   built.
4. Indonesian/English coverage for the radial menu, build and recipe names,
   inventory header, lobby and loading phases.
5. Camera pitch clamped so the player cannot be viewed from directly above.
6. Interaction hint has a readable backing and outline.
7. Panels size to their content; the duplicate Close button is gone.
8. `LOAD_STEP` timings printed for every loading phase.

## Files

- Source ZIP: `Frostbound3D-source-v5.3.zip`
- Screenshots: `screenshots-v53/` (7 captures, 16:9 / 20:9 / 4:3)
- Reports: `docs/V53_VIDEO_FIX_REPORT.md`, `docs/V53_HUD_LAYOUT_REPORT.md`,
  `docs/V53_LAN_REPORT.md`, `docs/V53_PERFORMANCE_REPORT.md`,
  `docs/V53_LOCALIZATION_REPORT.md`

## Verification

- Smoke test: 217 passed, 0 failed.
- Module evidence audit: 200/200 (two tokens realigned to the refactor; AAB
  artifact token removed because the file is not on this disk).
- Fidelity: 86/100.
- LAN host/join verified with two Godot processes on loopback.

## Not verified

- Install and gameplay on the 4 GB phone (FPS, thermals, memory, safe area).
- Two-phone Wi-Fi session.
- Cold start time after moving quality earlier in the boot.
- AAB export: still blocked by disk quota on this machine (726 MB free, Gradle
  needs more); APK path is unaffected.
- Blind visual rubric remains 75/100 best; no new score is claimed.

## Install

The package name is unchanged, so upgrading over v5.2 works if the signing key
matches (debug key). If install fails with `INSTALL_FAILED_UPDATE_INCOMPATIBLE`,
uninstall the old Frostbound 3D first.
