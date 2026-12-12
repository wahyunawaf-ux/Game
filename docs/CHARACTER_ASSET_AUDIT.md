# Character Asset Audit — Frostbound 3D v3.8 (baseline v3.7)

Diukur langsung dari scene/script aktual (`main.gd`, `_create_player`,
`_create_dog`, `load_model_scene`/`MODEL_PATHS`) dan pengukuran AABB/animasi
dengan skript ukur di editor (Godot 4.3, OpenGL).

## Pemain — model saat ini: three.js Soldier
- Sumber: `assets/quaternius/soldier_threejs.glb` (unduh langsung dari
  github.com/mrdoob/three.js; model contoh resmi three.js, lisensi proyek MIT —
  aset contoh three.js berada di domain publik/MIT).
- Rig: Skeleton3D 65 tulang (mixamorig_*), AnimationPlayer dengan animasi
  `Idle`, `Walk`, `Run`, `TPose`. Digantikan hanya oleh AnimationTree
  state-machine (Idle/Walk/Run) yang terbukti menggerakkan pose.
- Ukuran native: 1.848 x 1.832 x 0.444 m, origin di kepala (kaki di y=-1.83);
  di game: soldier_holder di y=1.78, soldier diskala 0.973, offset -1.78,
  rotasi PI (punggung ke kamera). Terukur & terbukti benar di capture.
- Kelengkapan survival: seragam tempur + rompi; **tidak ada backpack bawaan**.
  Backpack lama = rakitan prosedural holder-space (kotak gelap besar
  `glb_pack` 0.48x0.68x0.28 di (0,-0.85,-0.30) + flap + gulungan + kantong
  samping + sling rifle). Terlihat seperti peti persegi, tidak mengikuti
  tulang, dan menutupi punggung secara kaku.
- Aksesori holder-space yang sudah ada: beanie (bola pipih + band putih),
  sling rifle diagonal di sisi kanan.
- Animasi drive: `_player_drive_anim()` (AnimationTree travel), arm swing
  prosedural ditambahkan anisotropis untuk model prosedural yang kini
  tersembunyi.

## Anjing — model saat ini: Quaternius Husky (+ model prosedural tersembunyi)
- Sumber: `assets/quaternius/husky.gltf` (unduhan langsung GitHub Quaternius,
  CC0). Animasi: Attack, Death, Eating, Gallop, Gallop_Jump, Idle, Idle_2,
  Jump_ToIdle, Walk. Skala 0.32, origin di kaki, wajah ±Z.
- Model prosedural lengkap dibangun lebih dulu di `dog_model`, lalu
  disembunyikan (`child.visible = false`) saat husky berhasil dimuat.
- **Backpack anjing (target penghapusan)** — dua lokasi:
  1. Prosedural (tersembunyi, fallback): kotak utama + 2 kantong samping +
     2 strap di y≈0.70–0.84 (baris 2478–2482 pada baseline).
  2. Husky aktif: kotak olive 0.42x0.20x0.52 di (0, 0.88, -0.04) + tutup
     salju putih di atasnya (baris 2514–2515) — **inilah kotak hijau yang
     terlihat di punggung husky pada semua screenshot**.
- Collar torus oranye dipertahankan (aksesori leher sederhana, sesuai anatomi).
- Sistem anjing: follow/scout/stay terkait `dog_mode`, animasi digerakkan
  `_update_wildlife`-setara di `_update_dog()`; penjinakan rubah terpisah.

## Kandidat pengganti yang dievaluasi (dan keputusan)
| Kandidat | Sumber | Hasil ukur | Keputusan |
|---|---|---|---|
| Quaternius Adventurer (`modular_men/Adventurer.glb`) | Mirror CC0 trebeljahr/quaternius-showcase | 1.68x2.59x0.88, 5 mesh, **tanpa AnimationPlayer/tulang** (meshes statis) | **Ditolak** — tidak bisa dianimasikan; melanggar aturan "jangan pakai model yang rusak saat bergerak" |
| Soldier (saat ini) | three.js | Rig + 3 animasi locomotion terbukti | **Dipertahankan sebagai badan** |
| Quaternius Backpack (`survival_pack/Backpack.glb`) | Mirror CC0 yang sama | 1 mesh statis 3.34x3.12x1.75 (diskala ~0.17 → 0.57x0.53x0.30 m) | **Dipakai** — backpack prop dipasang di `soldier_holder` (mengikuti bob animasi `player_model`); satu-satunya backpack pemain. Percobaan BoneAttachment3D ke `mixamorigSpine2` ditolak setelah bukti screenshot: ruang tulang menempatkan prop di kaki/depan dada dengan skala menyimpang |

## Rencana perubahan v3.8
1. Pemain: hapus rakitan pack prosedural lama; pasang Backpack.glb di
   soldier_holder (skala 0.17, flush di punggung, mengikuti bob animasi),
   setelah percobaan BoneAttachment3D tulang Spine2 ditolak via screenshot.
   Tambah aksesori survivor holder-space: syal leher + panel mantel
   (belakang & samping) agar siluet lebih musim dingin. Beanie & sling
   rifle lama dipertahankan. Hasil akhir diverifikasi di
   `docs/CHARACTER_REDESIGN_REPORT.md`.
2. Anjing: hapus kedua lokasi backpack (prosedural + husky); collar dipertahankan.
3. HUD polish tanpa mengubah posisi dasar: ikon hotbar/diamond lebih besar,
   label AMMO diberi margin kanan, hint dipindah ke atas hotbar kanan
   (tidak lagi melintasi karakter), marker kompas sedikit lebih besar.
4. Verifikasi: smoke perilaku (backpack ada & terikat tulang, tidak ada node
   pack anjing, animasi pose berubah, follow/scout anjing utuh) + 8 screenshot
   gameplay aktual.
