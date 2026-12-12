# Frostbound 3D v5.3 — HUD Layout Verification

All captures are local desktop builds rendered through `gl_compatibility`
(this VM has no Vulkan surface). They verify geometry, not GPU performance.
Touch clusters are hidden on PC builds, so `tests/_shot_hud.gd` forces them
visible for the capture only.

## What was measured

`get_visible_rect()` with `window/stretch/mode="canvas_items"` and
`aspect="expand"`:

| Window | Design units | Notes |
|---|---|---|
| 1280x720 | 960x540 | 16:9 baseline |
| 2400x1080 | 1200x540 | 20:9 phone, no letterbox |
| 1024x768 | 960x720 | 4:3 tablet |

## Layout rules now applied in `_layout_hud()`

- compass: width `clamp(0.36 * vp.x, 280, 460)`, centred at `top_y + 16`;
- letters W/N/E/S move with the compass, never under the buttons;
- top button row: right-aligned, `vp.x - 16 - 88 (clock) - 10 - row width`;
- FPS readout: `vp.x - 150`, below the clock;
- action columns: `vp.x - 16 - 52` (right) and one column to its left, bottom
  aligned at `vp.y - 100 - 4*52 - 3*8`, above hotbar and ammo;
- hint: centred, 520x34, at `vp.y - 140`;
- panel / radial / world map / overlay / loading / menu / cutscene boxes are
  centred from their own size, and the cutscene bars span the viewport width.

## Screenshots

| File | Content |
|---|---|
| `01-gameplay-16x9.png` | gameplay HUD, 1280x720 |
| `02-touch-hud-16x9.png` | touch clusters visible, 1280x720 |
| `03-build-panel-id.png` | build panel, Indonesian names, 1280x720 |
| `04-lan-lobby-id.png` | LAN lobby with IP field, 1280x720 |
| `05-gameplay-20x9.png` | gameplay, 2400x1080, no bars |
| `06-touch-hud-20x9.png` | touch clusters, 2400x1080 |
| `07-touch-hud-4x3.png` | 4:3, 1024x768 |

## Panel sizing

Panels used a fixed 372x420 box, which left a large empty area under short
content (the lobby was the worst case in the recording). `_fit_panel_to_content()`
now sizes the panel from the real content height, clamped to `vp.y - 48`, and
scrolls the button list only when the content genuinely does not fit.
