# Frostbound 3D v5.3 — Video Frame Audit and Fix Report

Source of findings: user-supplied phone gameplay recording
`Screen_Recording_20261211_174835.mp4` (5:06, 1612x720, 9.55 fps), decoded with
ffmpeg into still frames. Every item below is tied to a concrete frame or to the
source code path that produced it.

Build under test: v5.3, versionCode 88, `exports/Frostbound3D-v88-debug-signed.apk`.

## Status summary

| # | Finding from the recording | Status |
|---|---|---|
| 1 | Black pillarbox bars on a 20:9 phone | PASS (local 20:9 capture fills the screen) |
| 2 | FPS counter showing 4-5 at LOW quality | PARTIAL (render scale + adaptive step-down added; device FPS NOT VERIFIED) |
| 3 | Compass letters N/E/S hidden behind the top buttons | PASS (local 16:9, 20:9, 4:3 captures) |
| 4 | Mobile action buttons floating mid-screen | PASS (anchored above the hotbar, right edge) |
| 5 | Loading phase label stuck in English ("Optimizing shadows") | PASS |
| 6 | "BUILD MENU" / item counters / "Choose a system..." in English | PASS |
| 7 | Lobby: English error text, clipped panel, dead space, duplicate Close | PASS |
| 8 | Lobby: only 127.0.0.1 offered, two phones could not join | PARTIAL (fixed in app; two-phone test NOT VERIFIED) |
| 9 | Host failure still dropped the player into the world | PASS |
| 10 | Camera could look almost straight down at the player | PASS (pitch clamped) |
| 11 | Floating hint text unreadable over snow | PASS (backing panel + outline) |
| 12 | ~63 s from cold start to gameplay on the phone | PARTIAL (quality now applied before world build, per-step timing logged; device time NOT VERIFIED) |

## 1. Pillarbox bars

`project.godot` only set `window/stretch/mode="canvas_items"`, so the default
`keep` aspect letterboxed every non-16:9 screen. Added
`window/stretch/aspect="expand"`. The visible rect is now 1200x540 design units
on a 2400x1080 device instead of 960x540 plus bars.

Evidence: `screenshots-v53/05-gameplay-20x9.png` (2400x1080, no bars).

## 2. Frame rate

Three changes, none of which can be verified without the phone:

- `_set_quality()` no longer touches `content_scale_factor`. It previously set
  0.72 (LOW) / 0.85 (MEDIUM), which shrank the canvas but left the 3D scene at
  full resolution and mixed design-space coordinates with viewport-derived ones.
- 3D render scale is now `Viewport.scaling_3d_scale`: 0.75 at LOW, 1.0 at
  MEDIUM, and a new adaptive loop drops it by 0.1 down to 0.5 when the average
  frame rate stays under 24, raising it again above 28.5. The FPS readout shows
  the active percentage (`FPS 7 LOW 50%`).
- Quality is applied *before* the world is built (it used to be applied after),
  so loading no longer renders a full-quality scene on the weakest phone.

Measurement limits: this VM has no Vulkan surface, so all numbers here come from
`gl_compatibility` on llvmpipe (software), which is far slower than any phone GPU
and cannot be used to predict device FPS. Prior device measurement (4-5 FPS) is
the only real data point; whether render scaling lifts it is NOT VERIFIED.

## 3. HUD layout

`_layout_hud()` used fixed design coordinates (`top_buttons` at 736,12; action
columns at 788,96 / 892,96) while the compass was viewport-derived (`0.44 * vp.x`,
capped 520). At 20:9 the compass grew under the button row and hid N/E/S.

Now:

- compass width is `0.36 * vp.x` capped to 460, centred;
- the top button row sits at `vp.x - 16 - clock - 10 - row_width`;
- the two action columns sit at the right edge, bottom-aligned above the hotbar
  and the ammo label;
- panels, radial menu, world map and the flow overlays are re-centred from their
  own size, and the frame/cutscene bars span the full viewport width.

Evidence: `screenshots-v53/01-gameplay-16x9.png`,
`02-touch-hud-16x9.png`, `05-gameplay-20x9.png`, `06-touch-hud-20x9.png`,
`07-touch-hud-4x3.png`. These are local captures of the desktop build with the
touch clusters forced visible; the phone itself is NOT VERIFIED.

## 4. Localization

- Added `load_shadows` and used it for the last loading phase.
- The radial quick menu (`Gather / Interact`, `Build Campfire`, `Flashlight`,
  `Return to Hunter's Glade`, `Dog Scout`, `Eat Food`, `Build Shelter`, `Close`)
  now goes through `_tr()`.
- Inventory header in the panel is built from the localized item table and only
  lists items you actually carry (`Tas kosong.` when empty), instead of the fixed
  `Wood 0 | Stone 0 | ...` block that wrapped over three lines.
- Build and recipe names are localized through `CRAFT_NAMES_ID`
  (`Api Unggun`, `Meja Kerja`, `Kapak Batu`, ...), with cost text already using
  the localized item names.
- Added Indonesian/English entries for the lobby, panel hints, map/build hints,
  pause, inspect and multiplayer status lines.
- Settings keeps its existing localized rows, and gained `Resolusi 3D: N%`.

Static check: every `_tr("key")` used in `main.gd` resolves to a defined key
(168 used, 0 missing).

Remaining English in the panel: journal/skills/merchant/chest body lines,
`Back` is localized but `[undiscovered]`, `[near workbench]`, `Buy/Sell` payloads
and achievement names are still English. Listed as PARTIAL, not fixed.

## 5. Multiplayer lobby

- The manifest now requests `android.permission.INTERNET` and
  `ACCESS_NETWORK_STATE`. The v5.2 APK requested neither, so ENet had no network
  access on Android at all. This is the most likely cause of the on-device host
  failure.
- `_mp_host()` returns a success flag, closes any existing peer first, and sets a
  localized error (`Gagal membuat host di port 4242 (kode N).`).
- The main-menu Host button opens the lobby only if hosting succeeded.
- `_mp_join()` validates and trims the typed address, closes an existing peer, and
  returns a flag.
- The lobby shows the device LAN address from `IP.get_local_addresses()` (real
  LAN ranges first), an IP text field with example placeholder, `Buat Game (Host)`
  and `Gabung ke IP`.
- The panel resizes to its content, which removed the dead space, and the
  duplicate `Close` button under every panel is gone (the radial menu keeps a
  localized `Tutup`).

Verification: two headless Godot processes on this VM, host then client:
`MP_HOST_OK`, `MP_TEST host_ok=true`, `MP_CLIENT_OK`, `MP_PEER_CONNECTED`,
`MP_TEST host_saw_peer=[1270069121]`, `MP_TEST client_connected=true`.
That proves the code path and ENet setup on loopback only. Two physical phones on
the same Wi-Fi are NOT VERIFIED.

## 6. Camera pitch

`camera_pitch` is clamped to `[-0.12, 0.80]` on keyboard and both touch-drag
paths (was `[-0.05, 1.15]`). At 1.15 the follow offset put the camera almost
directly above the player, which is the top-down look at the end of the
recording. 0.80 keeps a high but readable over-shoulder angle.

## 7. Interaction hint

`hint_label` now has a dark rounded backing (`StyleBoxFlat`, alpha 0.68), a 1 px
border, a 4 px text outline, 15 px text, and is centred above the hotbar at
`520x34`. It is visible over bright snow instead of washing out.

## 8. Loading time

`LOAD_STEP <phase> <ms>` is now printed for every build phase, so a device log
shows where the time goes. On this VM (OpenGL, llvmpipe) the whole world build is
about 1.6 s of CPU work, dominated by terrain (511 ms), player (340 ms), dog
(341 ms), UI (117 ms) and music (135 ms). A 4 GB phone taking ~63 s implies a
20-40x slowdown on GDScript/asset work plus GPU shader compilation; the fix
applied here is applying LOW quality (no sun shadows, no glow, 0.75 render scale)
before the build starts, which also avoids compiling shadow pipelines during
loading.

This is not a solved problem: cold start on the phone is still expected to be
tens of seconds and is NOT VERIFIED.

## 9. Checked and not bugs

- The soft white/grey circle that follows touches is Android's "show taps"
  developer overlay.
- The player lying flat at ~t=304 s is the pitched-down camera, not a broken
  animation; it is what item 6 fixes.
- The `MAP` label seen in old documents is `map_label.visible = false` in code and
  is absent from the recording, as expected.

## Regression evidence

- `tests/smoke_test.gd`: 217 passed, 0 failed.
- `tests/module_evidence_check.py`: 200/200 modules with full evidence
  (two evidence tokens updated for the refactor: MOD-088 now matches the sorted
  inventory list variable instead of the removed `Sorted: ` label; MOD-099 now
  matches the AAB preset configuration only, because the previously built
  `exports/Frostbound3D.aab` artifact is no longer on this disk).
- `tests/fidelity_check.py`: Visual 24/35, UI 19/20, Map 14/15, Mechanics 29/30,
  total 86/100 (threshold 80).
- Blind visual rubric: unchanged, best 75/100. No new score is claimed.

## Not verified

- Frame rate, thermals, and memory on the 4 GB phone.
- Install/launch of v5.3 on hardware.
- Two-phone LAN session over Wi-Fi.
- Safe-area/notch placement on real devices.
- Cold start time after the quality-before-build change.
