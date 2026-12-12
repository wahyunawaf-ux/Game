# HUD v3.8 Polish Report

Struktur HUD v3.7 dipertahankan (kompas atas, diamond kiri bawah, hotbar
kanan bawah, minimap kiri atas, objective di bawah kompas). Perubahan
hanya polish visual — tanpa mengubah posisi dasar dan tanpa
mengembalikan panel statistik lama (tetap tersembunyi).

## Perubahan
- Ikon diamond survival diperbesar (24→27 px) dan ikon hotbar (26→32 px)
  agar terbaca di siang/malam/badai pada slot 46 px.
- Label `AMMO n` digeser ke kiri (margin kanan lebih lega, tidak lagi
  mepet tepi layar).
- Label hint tutorial dipindah ke atas hotbar kanan (rata kanan) —
  tidak lagi melintasi karakter di tengah layar (terlihat di screenshot
  lama), tetap terbaca sebagai satu baris.
- Marker objective/waypoint kompas diperbesar (11→13 px, diamond tetap),
  huruf kompas 15→16 px agar kontras di langit terang maupun malam.
- Strip hotbar teks lama yang sempat tertinggal sebagai panel kosong
  disembunyikan (ditemukan dari screenshot v3.7); panel objective
  digeser ke bawah agar tidak menutupi huruf kompas.

## Kontras
- Siang: ikon putih di atas diamond berwarna terbaca (hud-pc).
- Malam badai: diamond tetap kontras di atas salju gelap, jam 22:03 dan
  label -30°C terbaca (hud-night).
- Mobile: tombol sentuh + joystick floating tampil tanpa menabrak
  diamond/hotbar; layout dasar sama (hud-mobile).

## Verifikasi
- Smoke HUD redesign yang ada tetap hijau di dalam smoke 188 checks
  (kompas mengikuti yaw, warna HP, °C aktual, jam, seleksi slot,
  preferensi ammo, sentuh tersembunyi di PC).
- Screenshot v38-hud-pc/mobile/night diperiksa visual satu per satu.
