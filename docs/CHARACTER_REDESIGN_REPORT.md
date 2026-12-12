# Character Redesign Report — v3.8

> **Superseded in v3.9 (instruksi pemilik terbaru):** semua aksesoris pada
> pemain dan anjing dihilangkan — backpack prop pemain, syal, panel mantel,
> beanie, sling rifle, collar anjing, dan prop held-item tidak lagi tampil.
> File aset kandidat (Adventurer/Backpack) juga dihapus dari proyek.
> Laporan di bawah adalah catatan historis v3.8.

Baseline v3.7 utuh (backup: `/data/tmp/opencode/main.gd.bak-v37`).
Audit aset: `docs/CHARACTER_ASSET_AUDIT.md`.

## Pemain
- Badan tetap three.js Soldier (rig 65 tulang, animasi Idle/Walk/Run,
  digerakkan AnimationTree — terbukti tidak rusak saat bergerak).
  Kandidat Quaternius Adventurer dievaluasi dan **ditolak**: tidak punya
  AnimationPlayer/tulang sama sekali (mesh statis) sehingga tidak bisa
  dianimasikan.
- **Backpack pemain (baru):** prop Quaternius `survival_pack/Backpack.glb`
  (CC0, mirror showcase yang sama dengan pack hewan; file lokal
  `assets/quaternius/backpack_prop.glb`) diskala 0.17 dipasang di
  `soldier_holder` pada (0,-0.87,-0.37) — flush di punggung, satu-satunya
  backpack. Percobaan awal memasangnya ke tulang `mixamorigSpine2` via
  BoneAttachment3D ditolak setelah bukti screenshot (prop jatuh ke kaki
  dan tampil sebagai blob di depan dada); penempatan holder-space
  mengikuti bob animasi `player_model` dan terverifikasi di screenshot
  diam/berjalan/berlari (tidak menembus torso, tidak menghalangi lengan,
  tidak ada backpack ganda).
- Aksesori musim dingin tambahan di holder: syal torus leher (rust),
  panel mantel belakang dan samping (olive), beanie rajut & sling rifle
  lama dipertahankan. Tidak ada backpack kedua dari rakitan prosedural
  lama (kode pack lama dihapus).

## Anjing
- **Backpack dihapus total** dari dua lokasi: kotak pack + tutup salju
  pada husky aktif, dan rakitan pack (kotak utama, kantong samping, strap)
  pada model prosedural fallback. Diverifikasi smoke: tidak ada node
  bernama *pack* di seluruh subtree anjing, dan screenshot close-up
  memperlihatkan husky bersih hanya dengan collar oranye.
- Sistem companion tidak berubah: follow (offset kanan-belakang pemain),
  scout (`scout_with_dog`, teruji di smoke lama), stay/interaksi,
  animasi husky, dan penjinakan rubah tetap jalan (smoke hijau).

## Bug lama yang ditemukan & diperbaiki dalam pass ini
Scale capture penuh sempat memunculkan **stack overflow saat mati**:
cabang kematian tanpa totem memanggil `_player_died()` secara rekursif
(sisa `replaceAll` lama) sehingga game-over tak pernah tampil; dan
respawn totem tidak mengembalikan `game_state` ke "playing". Keduanya
diperbaiki dan ditambah smoke checks (kematian tanpa totem → overlay
tampil; dengan totem → respawn di totem dengan HP 45 dan state playing).
Screenshot follow yang pertama justru membuktikan perbaikan ini bekerja
dengan benar: pemain mati oleh kelaparan script-capture dan overlay
"The Cold Won" + statistik run tampil normal tanpa rekursi.

## Verifikasi animasi
- Pose tulang berubah Idle→Walk murni via AnimationTree (sudah ada, tetap hijau).
- Screenshot: `v38-player-front.png` (viewport preview karakter),
  `v38-player-backpack.png` (punggung: backpack menyatu, syal, mantel),
  `v38-player-running.png` (langkah lari: backpack mengikuti, lengan bebas),
  `v38-dog-no-backpack.png` (husky close-up bersih + collar),
  `v38-dog-follow.png` (anjing mengikuti di offset kanan-belakang, jarak
  terukur 3,45 m).
