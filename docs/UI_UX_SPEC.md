# UI/UX Spec — implementasi aktual (bukan mockup)

Layout target (16:9 960x540):
```
[quest tracker kiri]        [kompas strip]        [jam][FPS]
[minimap ringkas kanan-atas]                    [Menu/Map/Radial ikon]

[interaksi pesan tengah]

[diamond survival kecil]                 [tombol aksi ikon kanan]
[joystick floating kiri]                 [hotbar 8 slot kanan bawah]
```

## Komponen
- **Main menu / lobby / loading:** state flow `menu → lobby → loading → gameplay`.
  Menu utama: Continue (bila save ada), New Survival, Host LAN, Join LAN,
  Settings, Credits, Exit. Lobby menampilkan nama sesi/host, daftar pemain +
  ready, tombol Start (host), pesan koneksi, Back (memutus peer).
  Loading menampilkan fase nyata build world (`_build_world_async` per
  langkah: terrain, scenery, zones, resources, enemies, wildlife, player,
  dog, UI) dengan progress = langkah selesai/total.
- **Kompas:** strip atas mengikuti `camera_yaw`; huruf N/E/S/W bergerak,
  marker objective kuning, waypoint hijau, zona terdiscoveri berwarna.
- **Quest tracker kiri:** panel transparan di kiri atas dengan teks
  objective aktif + tombol pin untuk menyembunyikan (tetap bisa dipanggil
  ulang). Sumber data `_quest_text()` yang sama dengan kompas.
- **Minimap kecil kanan:** siluet peta tanpa panel border dan tanpa label
  MAP (SubViewport yang sama, style transparan); tap membuka World Map.
- **World Map:** panel besar dengan kamera ortho seluruh peta, marker
  pemain/zona/objective/waypoint/shelter, zoom in-out, reset, pan via drag,
  close. Input kamera gameplay diblokir saat modal terbuka (panel
  mengonsumsi gui_input; drag kamera ditahan selama panel visible).
- **Action buttons:** ikon saja (glyph prosedural `≡ ◎ ◆` untuk sistem,
  ikon prosedural untuk Gather/Attack/Shoot/Dog/Light/Eat/Craft/Build)
  di tepi kanan dengan margin safe-area; tanpa teks permanen.
- **Camera swipe ownership:** sentuhan yang mulai di atas tombol/panel
  tidak memutar kamera; sentuhan di area bebas memutar kamera sampai
  lepas (tidak berpindah pemilik di tengah gesture).
- **Diamond:** komponen satu set ukuran dari `_layout_hud` (skala HUD
  global), dikecilkan ~15% lagi dari v3.7, jarak antar-diamond dihitung
  ulang agar tidak bertumpuk pada rasio apa pun yang didukung layout.
- **Hotbar:** slot kosong di awal game (bingkai saja); ikon+jumlah muncul
  hanya bila item dimiliki/dihitung > 0.
- **Settings berkelompok:** Display, Graphics, Audio, Controls, Gameplay,
  Accessibility, Language, Multiplayer, Data — tiap opsi terhubung ke
  perilaku nyata, Apply menyimpan, Reset Category mengembalikan kelompok
  terkait, Restore Defaults mengembalikan semua. Opsi yang belum didukung
  build ini (mis. resolusi/fullscreen di mobile) tidak ditampilkan.

## Lokalisasi (ID/EN)
Rangka `_tr(key)` dengan tabel ID/EN untuk string inti (menu, panel utama,
settings, hint). Pilihan bahasa tersimpan di settings (`lang`), berlaku
langsung tanpa restart untuk string yang sudah terdaftar. String lain yang
masih hardcoded (nama item di panel tertentu, log multiplayer) dicatat
sebagai PARTIAL di QA_MATRIX — tidak diklaim selesai.

## Mobile vs PC
- Mobile: joystick floating kiri, swipe kamera kanan-tengah, tombol ikon
  tepi kanan, hotbar kanan bawah, diamond kiri bawah (safe-area aware).
- PC: tanpa tombol sentuh, hotbar dipilih angka 1–8, kompas+jam sama.
Layout dihitung di `_layout_hud()` dari ukuran viewport + `hud_safe_top`.
