# Frostbound 3D — Final Mobile Release Checklist

## Build
- [ ] Godot 4.3 editor import/parse clean (`--headless --editor --quit`)
- [ ] Smoke test passes (`tests/smoke_test.gd`)
- [ ] Fidelity checker passes (`tests/fidelity_check.py`, >= 80 with evidence)
- [ ] Static + walking captures eyeballed (`tests/capture_matched.gd`, `tests/capture_walk.gd`)
- [ ] Export Android APK (preset "Android", ARM64) to `exports/Frostbound3D-debug.apk`
- [ ] Sign with debug keystore via `apksigner`, verify with `apksigner verify`
- [x] Optional: export AAB (preset "Android AAB", `export_format=1`) — verified built `exports/Frostbound3D.aab` (30 MB). Requires JDK 17 exactly, Android SDK path in editor settings, android build template installed with `.build_version`, and a project icon.
- [ ] Confirm APK opens on a real Android device (4 GB RAM target) — not yet verified on hardware

## Verification
- [ ] `unzip -t` on final APK
- [ ] SHA-256 of final APK recorded in README
- [ ] GitHub Release created with the signed APK attached
- [ ] Remote asset digest matches local SHA-256
- [ ] Re-downloaded release asset SHA-256 matches local file

## Content/IP
- [ ] No Sandyakala-project files in the build
- [ ] Third-party assets are CC0/public-source (Kenney, Quaternius, three.js Soldier, Poly Haven) with licenses kept
- [ ] No proprietary Permafrost source/assets/branding included

## Known limitations
- Blind visual rubric best score is 75/100 (target 80 unmet) — see `docs/STRICT_VISUAL_SCORE.md`
- Physical 4 GB device testing outstanding
- LAN multiplayer verified only via two-process loopback on this VM
