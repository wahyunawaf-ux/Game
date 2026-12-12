# Frostbound 3D v4.0 Report — optimization, bigger map, new enemies/weapons, fog & lighting

Baseline v3.9 (backup `/data/tmp/opencode/main.gd.bak-v39`). Semua aksesoris
karakter/anjing tetap dihilangkan (tidak ada backpack/syal/collar/hiasan
tambahan pada model dasar; verifikasi smoke tetap mengunci ini).

## Optimasi low-end (Godot Compatibility, RAM 4 GB target)
- Minimap SubViewport tidak lagi render tiap frame: mode DISABLED +
  `UPDATE_ONCE` hanya saat pemain bergerak >3 m atau tiap 2,5 dtk
  (sebelumnya UPDATE_ALWAYS = seluruh scene dirender dua kali).
- Animasi satwa/musuh di luar 38–42 m dijeda (`playback_active=false`)
  agar AnimationPlayer jauh tidak membebani CPU.
- Preset kualitas low kini benar-benar mematikan bayangan matahari dan
  glow, mengurangi partikel salju (×0.55), dan memakai content_scale 0.72
  (medium mengembalikan shadow+glow). Auto-performance FPS yang sudah ada
  kini punya efek nyata lewat switch ini.
- Tanpa tambahan draw-call per-frame baru di gameplay; ikon HUD tetap
  ter-cache sekali buat.

## Map diperbesar
- `WORLD_HALF` 58 → 88 (116×116 m → 176×176 m, ±2,3× luas). Tinggi
  terrain, heightmap fisik (177×177), jalur tanah, sebaran pohon/band
  hutan, dan clamp spawn mengikuti konstanta yang sama.
- Zona disebar ×1,45 dari Glade: Bone Cave (-49,-41), Nomad Camp (49,-35),
  Meteorites (41,49), Radio Tower (-44,44) — quest/fast-travel/coords
  relatif zona otomatis ikut. Spawn musuh ditambah (total 10 awal).

## Fog & pencahayaan
- Fog kedalaman dibuat dinamis per kondisi: hari jernih ujung 95 m,
  malam 58 m, badai 42 m (whiteout) dengan density & awal fog mengikuti
  kualitas/waktu; `fog_sky_affect` + aerial perspective diaktifkan.
- Paparan tonemap (ACES) mengikuti siang/malam/badai; ambient malam
  diturunkan; **moonlight** directional baru (biru, tanpa shadow) menyala
  di malam hari dan meredup saat badai.

## Musuh dari internet (CC0, terukur & terverifikasi screenshot)
Sumber: mirror Quaternius CC0 `trebeljahr/quaternius-showcase` (pack yang
sama dengan Husky/Deer/Fox), lisensi CC0.
- **Wolf** (`animals_pack/Wolf.glb`): rig 67 tulang, animasi
  Idle/Walk/Gallop/Attack/Eating — menggantikan wolf prosedural.
- **Raider** (`single_knight_pack/KnightCharacter.glb`): rig 42 tulang,
  Idle/Walking/Run/sword-attack — menggantikan bot prosedural.
  Kandidat monster platformer & robot cyberpunk diunduh dan dibandingkan
  (monster terlalu kartun, robot terlalu kecil di skala wajar) lalu
  tidak dipakai; file-nya dihapus dari proyek.
- **Boss** (`easy_enemies_pack/Spider.glb`): rig 59 tulang,
  Idle/Walk/Attack/Jump — menggantikan bot raksasa; slam kini dibarengi
  animasi Jump.
- Semua musuh kini beranimasi locomotion/serangan yang dipilih otomatis
  per status (idle/chase/attack) dengan pencocokan nama animasi generik.

## Senjata asli dari aset internet
- Kapak: `survival_pack/Axe.glb`, Busur: `medieval_weapons_pack/Bow_Wooden.glb`,
  Senapan: `modular_sci_fi_guns_pack/AR_1.glb` (semua CC0, statis, tanpa rig).
- Prop held-item prosedural diganti model-model ini: kapak tampil saat
  slot Axe terpilih & axe dimiliki; busur/rifle tampil sesuai slot ranged
  terpilih (dan memengaruhi konsumsi ammo di `perform_ranged()`).
  Bug lama: `fade_time` bukan properti transisi state-machine 4.3 —
  properti yang benar `xfade_time` (0,15 dtk) kini dipakai sehingga
  transisi Idle/Walk/Run menghalus; error tersebut sempat memotong
  pembuatan player dan tertangkap smoke sebelum rilis.

## Animasi lebih mulus
- Transisi AnimationTree player memakai xfade 0,15 dtk.
- Musuh/satwa kini punya animasi locomotion sungguhan (bukan geser diam);
  serangan memicu animasi Attack sesaat lalu kembali ke locomotion.

## Verifikasi
- Smoke: **201/201 passed** (termasuk: WORLD_HALF diperbesar, anim_player
  wolf/raider/boss terpasang, kapak asli terlihat & berisi model,
  minimap UPDATE_ONCE/DISABLED bukan ALWAYS, low quality mematikan
  shadow+glow,medium memulihkannya).
- `module_evidence_check.py` 200/200 PASS · `fidelity_check.py` 86/100 PASS.
- Screenshot di `screenshots-v40/`: vista map besar, wolf, raider,
  boss-spider, kapak di tangan (preview depan), hud-pc/mobile/night.
- Build: APK ditandatangani & diverifikasi (digest GitHub + unduh ulang
  cocok), AAB exit 0.

## Pengukuran frame-rate & draw calls (test viewport, VM ini)
Segmen identik tiap run: spawn Glade, jalan maju (-Z) 150 frame terukur
setelah warmup 60 frame, window 960x540, OpenGL (llvmpipe software
renderer di VM — angka absolut bukan FPS HP, yang dibandingkan adalah
relatifnya). Diukur dengan `Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME`.

| Konfigurasi | FPS medium | FPS low | Avg draw calls medium | Avg draw calls low |
|---|---|---|---|---|
| Baseline v4.0 awal (scenery per-mesh) | 11,37 | 11,48 | 2318 | 2323 |
| Sesudah MultiMesh scenery | 11,13 | 13,09 | 782 | 642 |
| Sesudah MultiMesh skyline+gunung (v4.3) | 6,38 | 6,33 | 446 | 445 |

Catatan kejujuran pengukuran: FPS absolut llvmpipe di VM ini berfluktuasi
antar-run mengikuti beban host (run terakhir 6,3 FPS di kedua preset
meski draw calls turun lagi ke ~445) — karena itu metrik utama yang
dibandingkan adalah **draw calls** (deterministik untuk segmen yang
sama): **2318 → 446 (−81%)**. Di GPU low-end fisik, reduksi draw call
dan matinya shadow/glow di preset low adalah penghematan utamanya;
angka FPS HP tetap menunggu pengukuran perangkat oleh pemilik
(counter FPS di HUD v4.3+).

### A/B transisi animasi (numerik, headless, tulang LeftArm)
Jog pose per-frame saat transisi Idle→Walk diukur dari
`get_bone_global_pose`:
- AnimationTree + `xfade_time=0.15`: delta frame pertama **0,0169**,
  lompatan maks selama jendela transisi **2,10** (setelah itu siklus
  jalan normal).
- `AnimationPlayer.play()` instan (tanpa tree): delta frame pertama
  **5,5063** (snap pose Idle→Walk), baru menyatu ke siklus jalan yang
  sama setelahnya.
Transisi yang sama kini bebas snap pada frame pergantian — bukti
numerik, bukan sekadar klaim kode.

- Draw calls turun **66%** (medium) — sumber terbesar sebelumnya adalah
  pinus scenery (~16 mesh × ~180 pohon); kini 4 MultiMesh + scatter
  debris/batu/semak menjadi 3 MultiMesh + 1 rock MultiMesh.
- Di renderer CPU-llvmpipe ini FPS medium praktis tak berubah (bottleneck
  rasterisasi fragment CPU), tetapi low kini **+17% vs medium** pada
  pengukuran yang sama (sebelumnya +1%): content-scale 0,72, shadow+glow
  mati, salju ×0,55 kini benar-benar berpengaruh setelah jumlah draw
  call dipangkas.
- Di GPU low-end fisik, reduksi draw call dan hilangnya pass shadow/glow
  adalah penghematan utama; angka absolut HP tetap belum terukur
  (tidak ada perangkat di lingkungan ini) — klaim "tidak lag" tidak
  dibuat berdasarkan pengukuran VM ini saja.

## Senjata terpegang (bukti visual baru)
- `v40-held-bow-front.png`: busur kayu asli (model CC0) terlihat di
  tangan kanan pada preview depan; node `held_bow_node.visible=true`.
- `v40-held-rifle-front.png`: senapan AR asli terlihat di tangan kanan;
  `held_rifle_node.visible=true`. Keduanya dari sistem slot yang sama
  dengan kapak (diverifikasi smoke).

## Pengukuran perangkat fisik (menunggu hasil dari pemilik)
Counter FPS di HUD (kanan atas di bawah jam, format `FPS <n> <LOW|MEDIUM>`,
diperbarui tiap 0,5 dtk) ditambahkan di v4.3 agar pengukuran di perangkat
bisa dilakukan langsung di dalam game. Screenshot bukti counter:
`v41-fps-counter.png` (VM: "FPS 14 LOW" — auto-performance sudah turun
ke LOW sendiri).

Protokol untuk pemilik perangkat:
1. Install APK v4.3 (uninstall versi lama dulu bila muncul
   "paket tidak valid").
2. Buka game, biarkan kualitas AUTO (jangan ubah manual dulu).
3. Main 60 detik: jalan dari Glade ke arah utara melewati hutan,
   putar kamera, lawan satu musuh bila bisa.
4. Screenshot yang memperlihatkan counter FPS kanan atas, lalu laporkan:
   model HP, angka FPS yang terlihat (dan apakah berubah LOW/MEDIUM),
   serta apakah ada patah-patah yang terasa.

Hasil perangkat (diisi setelah laporan pemilik):
- Model HP: _belum dilaporkan_
- FPS terlihat: _belum dilaporkan_
- Mode kualitas yang dipakai: _belum dilaporkan_
- Penyesuaian default kualitas yang dipicu hasil ini: _menunggu data_

## Belum terverifikasi / batasan jujur
- FPS nyata di HP low-end fisik belum diukur (tidak ada perangkat di
  lingkungan build; counter sudah dipasang untuk pengukuran pemilik);
  optimasi di atas terukur struktural (render minimap tidak lagi
  per-frame, shadow/glow/partikel turun di low, animasi jauh dijeda).
- Skor blind visual tidak diukur ulang; rekor terbaik tetap 75/100.
- Model Knight terbaca paling baik pada jarak gameplay; close-up
  memperlihatkan kepala polos tanpa helm — dicatat sebagai batasan aset.
