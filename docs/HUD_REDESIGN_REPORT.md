# HUD Redesign Report — Frostbound 3D (Permafrost-style layout)

Audit awal: `docs/HUD_REDESIGN_AUDIT.md`. Backup kode sebelum perubahan:
`/data/tmp/opencode/main.gd.bak-hud-redesign` (salinan utuh `main.gd` pra-redesign).

## Yang diimplementasikan (di proyek yang sama, tanpa mengubah gameplay)
Semua di `main.gd` (fungsi `_create_hud_redesign`, `_layout_hud`,
`_update_compass`, `_update_hud_redesign`, `_select_hotbar_slot`,
`_hud_icon_texture` + pemanggil dari `_create_ui`, `_update_hud`, `_process`):

1. **Kompas strip atas** — garis horizontal di tengah atas, huruf N/E/S/W
   bergerak mengikuti heading kamera (`camera_yaw` → derajat), penanda
   objective (diamond kuning), waypoint (hijau), dan zona terdiscoveri
   (warna per zona). Jam digital di kanan atas dari `_format_time()`.
   Objective tetap tampil sebagai teks kecil di bawah kompas.
2. **Diamond survival kiri bawah** — enam diamond berbingkai: suhu
   (label °C dari `_ambient_temperature()` di atas diamond pertama), HP,
   stamina, makanan, air, dan status. Ikon digambar prosedural orisinal
   (termometer, hati, petir, apel, tetes, salib, dll — tanpa emoji).
   Warna fill mengikuti nilai asli (`health`, `stamina`, `hunger`,
   `thirst`, suhu) dengan transisi halus; diamond status berganti ikon
   sesuai efek aktif (bleed/sick/sprain/soaked/oxygen/hypothermia).
3. **Hotbar 8 slot kanan bawah** — slot arah 1–8 terhubung ke `equipment`
   dan `inventory`: Axe, Pickaxe, Bow (+arrows), Rifle (+ammo), Coat,
   Flashlight, Bandage, Cooked Meat. Ikon prosedural, nomor slot, jumlah
   item di sudut, slot kosong tetap berbingkai (ikon redup), slot aktif
   berbingkai emas. Dipilih via keyboard 1–8 maupun sentuh (tombol slot);
   slot Bow/Rifle memengaruhi preferensi senjata di `perform_ranged()`;
   memilih slot Bandage memakai bandage. Counter `AMMO n` di atas hotbar.
4. **Mobile vs PC** — tombol sentuh (actions, Eat/Light, Craft/Build)
   disembunyikan di PC (`OS.has_feature("pc")`) dan tampil di mobile;
   joystick floating tidak berubah. Layout dihitung ulang oleh
   `_layout_hud()` dari ukuran viewport + safe-area (`hud_safe_top` dari
   `_apply_safe_area()`), minimap dipindah ke kiri atas yang lebih kecil
   agar tidak bertabrakan dengan diamond.
5. **Fitur lama dipertahankan** — panel statistik & hotbar teks lama
   disembunyikan (masih diupdate), status teks tetap ada di balik layar,
   minimap SubViewport, panel menu/radial/craft/build/map/journal,
   hint tutorial, pesan tengah, crosshair, dan preview karakter semua
   tetap berfungsi. Update HUD dibatasi perubahan nilai (cache untuk
   jam/suhu/jumlah slot/ammo; smoothing hanya saat nilai berubah).

## Pengujian (bukti nyata)
- Parser editor: bersih. Smoke test: **179/179 passed**, termasuk checks
  perilaku baru: 6 diamond & 8 slot tercipta, huruf kompas N/S berpusat
  bergantian mengikuti `camera_yaw`, warna diamond HP berubah dengan
  `health`, label suhu = suhu ambient aktual, jam = `_format_time()`,
  seleksi slot Bow menghabiskan arrows (bukan ammo) dan slot Rifle
  sebaliknya, counter ammo = 9 saat rifle dipilih, panel statistik lama
  tersembunyi, minimap tetap terlihat, kontrol sentuh tersembunyi di PC.
- `tests/module_evidence_check.py`: 200/200 PASS (tidak ada modul pack yang rusak).
- `tests/fidelity_check.py`: 86/100 PASS.
- Screenshot (960x540, OpenGL, diperiksa visual):
  - `hud-pc.png` — layout PC: kompas + jam, diamond, hotbar, tanpa tombol sentuh.
  - `hud-mobile.png` — varian mobile: tombol sentuh + joystick tampil.
  - `hud-survival.png` — malam badai, nilai rendah: label -30°C, diamond menggelap, jam 21:43.
  - `hud-hotbar.png` — semua equip aktif, hitung item tampil, slot rifle terpilih, AMMO 8.

## Berhasil / belum
Berhasil: kompas terhubung kamera/waypoint/objective/zona, diamond dengan
data survival asli + °C, hotbar 8 slot fungsional (keyboard+sentuh, hitung,
highlight, preferensi senjata), layout mobile/PC berbeda, safe-area,
tanpa shader berat (ikon prosedural ter-cache sekali), tanpa node UI
baru per frame.
Belum / catatan: ikon hotbar digambar prosedural sederhana (siluet terbaca,
bukan artwork detail); DOF kompas memakai ppd tetap (250° terlihat);
pengujian di perangkat fisik Android & PC asli masih outstanding
(layout PC/mobile diverifikasi via screenshot build Linux + smoke
headless, bukan dua perangkat fisik).
