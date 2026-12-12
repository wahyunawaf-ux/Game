# HUD Redesign Audit — Frostbound 3D (pre-redesign state)

Basis: inspeksi langsung `main.gd` (monolith, Godot 4.3, Compatibility/mobile
renderer, viewport dasar 960x540) dan screenshot gameplay terbaru
(`/data/workspace/Frostbound3D-screenshot.png`).

## 1. Struktur proyek
- Satu scene utama `main.tscn` dengan root script `main.gd` (seluruh game:
  player, world, survival, combat, UI). Tidak ada scene HUD terpisah.
- UI dibangun prosedural di `_create_ui()` ke dalam `ui_layer` (CanvasLayer).
- Panel menu/radial/pengaturan dibuat dinamis di `refresh_panel()` /
  `show_panel(mode)`; tombol panel dari `_add_panel_button()`.
- Joystick: floating — `joystick_base`/`joystick_knob` (Panel) muncul di
  titik sentuh; input ditangani `_input()` + `joystick_input`.
- Renderer: mobile (Compatibility-style), `Engine.max_fps = 30`.

## 2. Elemen HUD saat ini dan sumber datanya
| Elemen | Node | Sumber data (aktual) | Perpindahan |
|---|---|---|---|
| Panel statistik teks | `stats_label` (+`status_label` oranye) dalam `stats_panel` (14,12 / 342x104) | `day`, `_format_time()`, `weather`, `_ambient_temperature()`, `health`, `body_temp`, `hunger`, `stamina`, `thirst`, `level`, `xp`, `skill_points`, `_item_count("wood"/"stone"/"scrap")`, `_total_weight()`, `Engine.get_frames_per_second()`, `net_ping_ms` | Update di `_update_hud()`; teks hanya ditulis ulang bila berubah (`last_hud_text`) |
| Status efek (teks) | `status_label` | bleed/sick/sprain timers, wetness, oxygen, hypothermia tier via `body_temp`, weather, `_near_heat_source()`, bandage count | Sama, digabung string status |
| Objective | `objective_panel`+`objective_label` (348,12 / 380x64) | `_quest_text()` | Di bawah panel statistik |
| Kompas | `compass_label` (500,82) teks "N/NE/…" + panah `_objective_arrow()` | `camera_yaw` (di `_update_camera()`), bearing objective via `atan2(-dx,-dz)` | Tiap frame di `_update_camera()` |
| Jam | — (tergabung di baris pertama `stats_label`: `Day 1 09:38 CLEAR -16C`) | `time_hours` via `_format_time()` | — |
| Minimap | `minimap_panel` (14,360 / 164x164) + SubViewport kamera top-down + marker zona & pemain | posisi pemain vs `zones`, `zone["discovered"]` (fog-of-war: marker tak terlihat bila belum ditemukan) | `_update_minimap()`, `_world_to_minimap()` |
| Hotbar | `hotbar_label` teks "Axe ON | Pick OFF | …" (270,488) | `equipment` (axe/pickaxe/coat/bow/rifle), `_item_count("arrows"/"ammo")` | Teks saja; **belum ada slot/pemilihan** |
| Hint tutorial | `hint_label` (220,454) | `_update_hint()` kontekstual per progres | Di atas hotbar |
| Pesan tengah | `message_label` (230,430) | `notify()` dengan prioritas (timer 5.2s penting / 3.2s biasa) | — |
| Tombol sentuh | VBox `actions` (830,286): Gather/Attack/Shoot/Dog Scout; Craft (705,222); Build (705,278); Light (486,444); Eat (595,444) | `perform_interact/melee/ranged`, `scout_with_dog`, panel craft/build, `toggle_flashlight`, `eat_food` | **Selalu terlihat, termasuk di PC** (bug layout) |
| Crosshair | `crosshair_label` "+" | terlihat bila bow/rifle dimiliki | — |
| Panel lain | menu/radial/craft/build/map/journal/skills/merchant/chest/inspect/mp/character + overlay akhir game | `refresh_panel()` | — |

## 3. Sistem di balik indikator
- HP: `health` (0-100); turun oleh musuh/lingkungan, naik oleh makanan/perban/tidur.
- Suhu tubuh: `body_temp` ("Heat"); suhu lingkungan: `_ambient_temperature()`
  (siklus harian + badai + bonus zona gua/meteor). Hipotermia bertingkat dari `body_temp`.
- Stamina: `stamina` (drain saat sprint, regen saat diam).
- Makanan: `hunger` + `calories` (2000 cap, bonus variasi diet di `eat_food()`).
- Air: `thirst`; `dirty_water` berisiko sakit, `clean_water` aman (`drink_water()`).
- Status: `bleed_timer`, `sick_timer`, `sprain_timer`, `wetness`, `oxygen` (gua).
- Inventory: dictionary `inventory` + `ITEM_WEIGHTS`; equip di dictionary
  `equipment` (axe, pickaxe, coat, bow, rifle, flashlight); durability di `tool_durability`.
- Waktu: `time_hours`/`day`/`weather` di `_update_time_and_weather()`; host
  multiplayer menyinkronkan cuaca lewat `_rpc_weather`.
- Waypoint: `waypoint_on`/`waypoint_pos` + beacon 3D; objective dari `quest_index`.
- Input: keyboard WASD + mouse-drag kamera + tombol/Q (block), F (snowball),
  Tab (lock-on), G ping, V waypoint, C emote, R herb, B binocular, P photo;
  sentuh: joystick floating + tombol UI. Deteksi platform memakai
  `OS.has_feature("pc")` (sprint/crouch hanya PC).

## 4. Masalah teramati (dari screenshot + kode)
1. Panel statistik teks besar permanen di kiri atas — padat, bukan gaya referensi.
2. Kompas hanya teks satu huruf di tengah + panah kecil; tidak ada strip E/S/W/N, penanda objective/waypoint, atau jam terpisah.
3. Hotbar hanya teks dua baris; tidak ada slot visual, nomor, ikon, atau pemilihan slot (keyboard 1-8 belum berfungsi).
4. Tombol sentuh tampil juga di PC dan tombol Light/Eat bertabrakan dengan label hint (sudah digeser sebagian pada pass bug-fix sebelumnya).
5. Informasi amunisi hanya sebagai teks di hotbar_label, tidak ada counter terpisah.
6. Elemen HUD menumpuk di kiri (stats + minimap + hint + hotbar teks) — tidak ada hierarki visual ala referensi.

## 5. Rencana redesign (tanpa menghapus fitur)
- Sembunyikan (jangan hapus) panel statistik teks & hotbar_label lama; data tetap
  diupdate untuk kompatibilitas. Pengganti visual:
  - Kompas strip atas-tengah (huruf E/S/W/N bergerak mengikuti heading kamera,
    marker objective kuning, waypoint hijau, marker zona terdiscoveri), jam digital di kanan atas.
  - Enam diamond survival kiri bawah: suhu (°C dari `_ambient_temperature()`),
    HP, stamina, makanan, air, status — ikon prosedural orisinal, warna sesuai nilai, transisi halus.
  - Hotbar 8 slot kanan bawah terhubung ke `equipment`/`inventory`, nomor 1-8,
    hitung item, highlight slot aktif, pemilihan via keyboard 1-8 & sentuh;
    slot 3/4 memengaruhi preferensi senjata ranged. Counter ammo di atas hotbar.
- Minimap dipertahankan, dipindah ke kiri atas yang lebih kecil agar tidak
  bertabrakan dengan diamond. Objective dipertahankan sebagai teks kecil di
  bawah kompas + marker di strip.
- Tombol sentuh disembunyikan di PC (`OS.has_feature("pc")`), tetap di mobile;
  layout dikunci ulang oleh `_layout_hud()` dari ukuran viewport + safe area.
- Semua update dibatasi perubahan nilai (cache), ikon dibuat sekali (cache tekstur).
