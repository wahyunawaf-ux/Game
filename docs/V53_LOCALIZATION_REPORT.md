# Frostbound 3D v5.3 — Localization Report

Language switch: `set_language` is `id` or `en`, cycled in Settings, and every
string goes through `_tr(key)` which reads `TRANSLATIONS`.

## Static coverage

- 168 distinct `_tr("key")` calls, 0 missing keys.
- Every loading phase uses `_tr`; the last one (`Optimizing shadows`) was the only
  hardcoded phase and is now `load_shadows`.

## New and changed strings

| Area | Before | Now |
|---|---|---|
| Loading | `Optimizing shadows` | `Mengoptimalkan bayangan...` / `Optimizing shadows...` |
| Radial menu title | `RADIAL MENU` | `MENU RADIAL` / `RADIAL MENU` |
| Radial buttons | `Gather / Interact`, `Build Campfire`, `Flashlight`, `Return to Hunter's Glade`, `Dog Scout`, `Eat Food`, `Build Shelter`, `Close` | `Kumpulkan / Interaksi`, `Bangun Api Unggun`, `Senter`, `Kembali ke Hunter's Glade`, `Anjing Mengintai`, `Makan`, `Bangun Shelter`, `Tutup` |
| Inventory header | fixed `Wood 0 | Stone 0 | ...` three-line block | only carried items, localized (`Kayu 3 | Batu 2`), `Tas kosong.` when empty |
| Build / craft names | English dictionary names | `CRAFT_NAMES_ID` map, e.g. `Api Unggun - Kayu 3, Batu 2` |
| Menu hint | `Choose a system. Map markers unlock by exploration.` | `Pilih sistem. Penanda peta terbuka dengan eksplorasi.` |
| Build hint | `Structures are placed ahead of the player.` | `Struktur dibangun di depan pemain.` |
| Map hint | `Fast travel needs discovery, ...` | `Perjalanan cepat butuh lokasi ditemukan, ...` |
| Inspect hint | `Choose an item to inspect it.` | `Pilih barang untuk melihat detailnya.` |
| Lobby | English offline/hosting/connected/ready/sleep-vote/down lines | localized equivalents plus `mp_ip_hint`, `mp_join_ip_btn`, `mp_host_fail`, `mp_join_fail`, `mp_joining`, `mp_stopped` |
| Settings | quality line hardcoded English | `set_quality_line` + `set_quality_note`, and a new `Resolusi 3D: N%` row |
| Back buttons | literal `Back` | `_tr("back")` |

## Still English (honest list)

Journal, skills, merchant and chest body lines; `[undiscovered]`,
`[near workbench]`, `[near cooking]` suffixes; merchant `Buy` / `Sell` payloads;
achievement ids; character tint names; some item descriptions (`ITEM_DESCS`).
These are visible on sub-panels reached from the menu, not on the main HUD.

## Verification

Rendered captures in `screenshots-v53/03-build-panel-id.png` and
`04-lan-lobby-id.png` show the localized build panel and lobby. The rest of the
coverage check is static (key lookup), not a screen-by-screen review of every
panel state.
