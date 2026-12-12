# Frostbound 3D v5.4 — AAB Status

**AAB: BLOCKED (not produced), not silently skipped.**

- Requirement: `Frostbound3D-v5.4.aab` **if disk allows**; it does not on this VM.
- `df` `/data`: **~283 MB free** at check time; baseline checkpoint recorded ~483 MB free; Godot Android Gradle exports commonly require additional temporary space; no `gradle` CLI on PATH; `gradlew` exists in `android/build`, but `gradle_build/use_gradle_build=false` was used for the shipped **debug-signed APK** (`Frostbound3D-v5.4.apk`, versionCode 89, versionName 5.4, package `org.frostbound3d.game`, permissions `INTERNET` + `ACCESS_NETWORK_STATE`, debug keystore alias `androiddebugkey`).
- Android SDK `/data/home/projects/game/godot-android-sdk`, JDK17 `/data/tmp/opencode/jdk17`, Godot export templates present; not disk-space sufficient.
- No AAB content fabricated; `Frostbound3D-v5.4.apk` is the verified artifact. SHA-256 recorded in `SHA256SUMS.txt`. Re-copy checksum verified; **remote re-download + checksum match NOT VERIFIED** (no upload/push; explicit approval required for external publishing; repo not pushed).
- Release **not** pushed to GitHub; not published; no external submission.
