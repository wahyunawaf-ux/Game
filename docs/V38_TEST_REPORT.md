# v3.8 Test Report

## Perintah & hasil (dijalankan sesi ini)
```
$ godot --headless --editor --quit   (parser/import check)
  -> bersih (setelah perbaikan nama kelas BoneAttachment3D -> pendekatan
     holder-space; dua parse error awal tertangkap & diperbaiki)

$ godot --headless --script res://tests/smoke_test.gd
  Frostbound 3D smoke checks: 188 passed, 0 failed, total 188
  Baru di v3.8: node PlayerBackpack ada/terlihat/berskala 0.17,
  nol node *pack* di subtree anjing, kematian tanpa totem -> state lost
  + overlay tampil (regresi rekursi), respawn totem -> state playing
  + HP 45 + teleport ke totem.

$ python3 tests/module_evidence_check.py
  Module evidence audit: 200/200 modules with full evidence — PASS

$ python3 tests/fidelity_check.py
  TOTAL: 86/100 — THRESHOLD: PASS

$ export Android APK + sign + verify
  SIGN_VERIFY_OK (apksigner), ZIP integrity OK
$ export Android AAB (preset "Android AAB", Gradle/JDK 17)
  exit 0, bundle valid (unzip -t OK)
```

## Soak runtime
- Headless 70s: 0 SCRIPT ERROR (hanya artefak dummy-renderer "mesh null"
  28x yang juga 0x di OpenGL — bukan bug build).
- OpenGL capture penuh (hud-pc/mobile/night, running, dog): run pertama
  memunculkan 1 stack overflow di `_player_died` (bug lama cabang
  tanpa-totem, kini diperbaiki + dicakup smoke). Run ulang bersih:
  exit 0, 0 SCRIPT ERROR, semua 6 shot + FINAL dog-follow terisi.

## Screenshot bukti (di screenshots-v38/ dan /data/workspace)
| File | Isi | Status visual |
|---|---|---|
| v38-player-front.png | Preview viewport: survivor depan (beanie, syal) | Bersih (partikel salju di depan kamera preview di shot pertama terbukti artefak capture, hilang saat snowfall disembunyikan) |
| v38-player-backpack.png | Punggung: backpack Quaternius menyatu | OK, satu backpack, lengan bebas |
| v38-player-running.png | Langkah lari | OK, backpack mengikuti, mantel tidak menghalangi |
| v38-dog-no-backpack.png | Husky close-up + collar | OK, tanpa backpack sama sekali |
| v38-dog-follow.png | Anjing mengikuti di kanan-belakang (3.45 m) | OK (diambil ulang dengan vital penuh setelah script capture pertama kehabisan makanan di tengah jalan — overlay game-over justru membuktikan perbaikan bug kematian bekerja) |
| v38-hud-pc.png | Layout PC tanpa tombol sentuh | OK |
| v38-hud-mobile.png | Layout mobile + joystick | OK |
| v38-hud-night.png | Malam badai, -30°C, jam 22:03 | OK, kontras terjaga |

## Belum terverifikasi (jujur)
- Perangkat fisik Android 4 GB dan PC asli: belum diuji (layout diverifikasi
  via screenshot editor 960x540 + smoke headless).
- Skor blind visual: tidak diukur ulang di v3.8; rekor terbaik tetap
  75/100, threshold 80 tidak diklaim.
- Backpack menempel di holder (bukan tulang): mengikuti bob badan, tetapi
  tidak mengikuti tekukan tulang belakang animasi secara individu —
  pada animasi Idle/Walk/Run soldier perbedaannya tidak terlihat di
  screenshot; dicatat sebagai batasan sadar setelah jalur tulang ditolak
  via bukti visual.
