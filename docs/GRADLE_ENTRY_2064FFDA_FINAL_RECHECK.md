# Frostbound — Final Read-Only Verification: Gradle Entry `2064ffda…`

**Tahap:** verifikasi ulang read-only. **Tidak ada penghapusan.**  
**Tanggal:** 2026-12-12  
**Target tunggal:** `/data/home/.gradle/caches/transforms-3/2064ffda0e42f079127aef50e90a09af/`  
**Status verifikasi:** **`PASS`** untuk identitas, isi, checksum, tidak-berubah, dan tidak-ada-proses; **klasifikasi tindakan tetap `CONDITIONAL`** — persetujuan eksplisit baru tetap wajib. Regenerasi tidak dieksekusi (build dilarang dalam tahap ini).

## Kondisi disk terbaru

```text
df -h /data:   /dev/vdb 20G size, 20G used, 214M avail, 99%
df -B1 /data:  total=20,957,446,144  used=20,716,634,112  available=224,034,816 bytes (~213.7 MiB)
df -i /data:   inodes_total=1,310,720  used=160,021  free=1,150,699  use=13%
```

Byte tetap blocker; inode tidak kritis. Ruang dibebaskan sejauh ini: **0 byte**.

## Identitas direktori

```text
canonical path : /data/home/.gradle/caches/transforms-3/2064ffda0e42f079127aef50e90a09af
realpath sama  : True
symlink        : False (root dan subdirektori; tidak ada symlink parent di dalam entri)
mount point    : False (mount terdekat hanya /data ext4)
owner/mode     : user:user, 0775
inode root     : 923764, nlink=3 (2 subdirektori: . .. transformed — link count direktori, bukan hardlink file)
mtime root     : 2026-12-10T08:57:47.288306Z  (sama dengan audit sebelumnya)
```

## Daftar lengkap isi direktori

Tidak ada file tersembunyi atau file tambahan di luar daftar ini. Tepat **2 file + 1 subdirektori**:

| Path relatif | Type | Apparent bytes | Allocated bytes | Inode | nlink | SHA-256 | Mtime (UTC) |
|---|---|---:|---:|---:|---:|---|---|
| `2064ffda…/` (root) | directory | 4,096 | 4,096 | 923764 | 3 | — | 2026-12-10T08:57:47.288306Z |
| `results.bin` | regular file | 42 | 4,096 | 924499 | 1 | `32aec108411209101b7e9a7b788abb8a9d51e284d7ff5639694ae08b38767ad0` | 2026-12-10T08:57:47.288306Z |
| `transformed/` | directory | 4,096 | 4,096 | 923766 | 2 | — | 2026-12-10T08:57:47.220306Z |
| `transformed/jetified-godot-lib.template_release.aar` | regular file | 90,628,169 | 90,636,288 | 924498 | 1 | `89b8466051cd471ca0c4fc5b90f0248bca9a7e108f4f6b87a1bb63f8ebaf337c` | 2026-12-10T08:57:47.288306Z |

### Total ukuran direktori (unique inode, tanpa double-count)

```text
apparent incl. directories : 90,636,403 bytes
allocated unique-inode     : 90,648,576 bytes  (~86.45 MiB)
  - files only allocated   : 90,640,384 bytes (AAR 90,636,288 + results.bin 4,096)
  - directory entries      :     8,192 bytes (root 4,096 + transformed 4,096)
```

Tidak ada hardlink file (`nlink=1` pada kedua file), tidak ada symlink file, sehingga estimated freeing tidak menduplikasi blok yang sama.

## Hasil checksum dan salinan protected

```text
cache AAR   : size=90,628,169  alloc=90,636,288  inode=924498  nlink=1
              sha256=89b8466051cd471ca0c4fc5b90f0248bca9a7e108f4f6b87a1bb63f8ebaf337c
protected   : size=90,628,169  alloc=90,632,192  inode=1182493 nlink=1
  /data/home/projects/frostbound-3d/android/build/libs/release/godot-lib.template_release.aar
              sha256=89b8466051cd471ca0c4fc5b90f0248bca9a7e108f4f6b87a1bb63f8ebaf337c
match       : True
protected mtime: 2024-08-15T03:41:14Z (tidak berubah; file protected tidak disentuh dalam audit ini)
```

- Kedua file adalah inode berbeda (`924498` vs `1182493`), bukan hardlink yang sama.
- SHA-256 AAR sama persis dengan nilai yang dicatat pada audit sebelumnya — **tidak berubah**.
- `results.bin` adalah metadata hasil transformasi untuk entri ini; menghapus seluruh entri lebih koheren daripada menghapus AAR saja dan menyisakan metadata yatim.

## Hasil pemeriksaan proses

- `fuser -v` pada kedua file: **tidak ada proses**.
- Scan `/proc` standalone (139 proses, self + ancestors dikecualikan; hanya metadata `pid`/`comm` dan jenis referensi yang dicatat, isi argv tidak ditampilkan): **tidak ada hit** untuk path entri ini pada `cwd`, `fd`, `maps`, maupun `argv`.
- Tidak ada proses Java/Gradle/Kotlin yang ditemukan.
- Catatan transparansi: satu scan awal yang berjalan paralel dengan perintah shell audit lain sempat menangkap proses shell audit itu sendiri (`bash`, jenis `argv`) karena string path ada di command tersebut; scan ulang standalone tanpa konkurensi menunjukkan **nol hit**. Itu bukan proses pengguna/proyek lain.
- Hasil ini point-in-time; wajib diulang tepat sebelum eksekusi apa pun di masa depan.

## Tidak berubah sejak audit sebelumnya

- Daftar isi identik: hanya `results.bin` + `transformed/jetified-godot-lib.template_release.aar`.
- Seluruh mtime tetap `2026-12-10T08:57:47Z` (root, subdir `transformed`, dan kedua file).
- Checksum kedua file sama dengan audit sebelumnya; tidak ada file tambahan, tidak ada symlink, tidak ada perubahan path/identitas.
- Direktori induk `transforms-3` tidak disentuh; entri lain tidak disentuh.

## Dampak yang dianalisis (tanpa menjalankan regenerasi)

- **AAR protected tetap tersedia:** ya — salinan identik terverifikasi checksum di `android/build/libs/release/` (protected, tidak disentuh), inode terpisah.
- **Sifat cache:** entri ini adalah output transformasi (jetify) Gradle atas AAR Godot tersebut. `results.bin` adalah metadata hasil transformasi pada entri yang sama.
- **Input regenerasi:** AAR sumber protected (`android/build/libs/release/godot-lib.template_release.aar`), Gradle wrapper 8.2 (`wrapper/dists`, di luar entri ini), plugin/artefak AGP 8.2.0 + Kotlin 1.9.20 di `modules-2` (di luar entri ini), JDK 17 + Android SDK yang sudah dipakai jalur export. **Tidak satu pun input itu berada di dalam entri yang diverifikasi ini.**
- **Internet untuk regenerasi entri ini:** berdasarkan struktur cache, transformasi dihitung ulang secara lokal dari input di atas **tanpa unduhan baru selama `modules-2` + wrapper dipertahankan**. Ini inferensi mekanisme cache — **tidak dieksekusi dan tidak dibuktikan dengan build dalam audit ini** karena build dilarang.
- **Risiko terhadap build APK:** preset APK Frostbound memakai `gradle_build/use_gradle_build=false` (jalur template), sehingga transform cache Gradle ini tidak dipakai oleh jalur tersebut. Risiko yang diharapkan: tidak ada.
- **Risiko terhadap build AAB:** preset AAB memakai `use_gradle_build=true`; pada build Gradle berikutnya Gradle akan menghitung ulang transformasi yang hilang (biaya CPU/waktu satu kali). Hasil akhir harus identik karena input sama, tetapi **belum dibuktikan** dalam audit read-only ini.
- **Risiko kehilangan offline:** menghapus **entri ini saja** tidak menghilangkan kemampuan offline, karena input primer (`wrapper/dists`, `modules-2`) berada di luar cakupan dan tidak disentuh. Risiko offline baru muncul bila kandidat primer itu ikut dihapus — di luar simulasi ini.
- **Risiko terhadap proyek lain:** entri ini adalah hasil transformasi spesifik AAR Godot release Frostbound pada versi plugin yang sama. Proyek Gradle lain yang (tanpa bukti ditemukan) memakai transformasi identik hanya akan membayar recompute yang sama; tidak ada source/data proyek lain di dalam entri ini.

## Simulasi tindakan hipotetis (hanya entri ini)

Jika kelak disetujui secara eksplisit, tindakan yang disimulasikan **hanya**:

```text
HAPUS DIREKTORI:
  /data/home/.gradle/caches/transforms-3/2064ffda0e42f079127aef50e90a09af/

FILE YANG AKAN TERHAPUS:
  - results.bin                                                   apparent    42  allocated     4,096
  - transformed/jetified-godot-lib.template_release.aar       apparent 90,628,169  allocated 90,636,288
  - transformed/ (direktori)                                                        allocated     4,096
  - 2064ffda…/ (root entri)                                                           allocated     4,096

ESTIMASI RUANG:
  apparent total (incl. dirs)      90,636,403 bytes
  allocated unique-inode total     90,648,576 bytes (~86.45 MiB)
  inode yang berpotensi bebas:      4 (2 file + 2 direktori), diverifikasi ulang dengan df -i sesudahnya
  skenario available /data:        224,034,816 + 90,648,576 = 314,683,392 bytes (~300.1 MiB), aritmetika saja

TETAP DIPERTAHANKAN:
  - parent /data/home/.gradle/caches/transforms-3/ dan seluruh entri lain (593 entri)
  - protected: /data/home/projects/frostbound-3d/android/build/libs/release/godot-lib.template_release.aar
  - wrapper/dists, caches/modules-2, caches/jars-9, .git, .godot, android/build, exports, backup, APK/AAB/ZIP, checksum, evidence
  - tidak ada file lain yang termasuk dalam simulasi ini
```

Dampak regenerasi bila diperlukan nanti: build Gradle berikutnya menghitung ulang satu transformasi ini dari input yang dipertahankan (biaya waktu/CPU satu kali); tidak diperlukan unduhan untuk entri ini selama input primer tetap ada.

## Keputusan akhir yang diminta

**Status verifikasi: `PASS`** — identitas canonical cocok, bukan symlink/mount, isi lengkap teridentifikasi (2 file + 1 subdirektori), checksum AAR cocok dengan salinan protected, protected tidak berubah, tidak ada proses aktif, direktori tidak berubah sejak audit sebelumnya, dan tidak ada file tambahan yang belum teridentifikasi.

**Klasifikasi tindakan: `CONDITIONAL`.** Verifikasi ini **bukan** persetujuan penghapusan. Satu-satunya batasan yang tersisa adalah regenerasi belum dieksekusi (dilarang dalam tahap ini) dan pemeriksaan proses bersifat point-in-time.

**Tindakan final yang akan saya lakukan bila disetujui:** audit ulang cepat atas path/checksum/proses yang sama, lalu hapus **hanya** direktori `/data/home/.gradle/caches/transforms-3/2064ffda0e42f079127aef50e90a09af/` beserta `results.bin` dan `transformed/jetified-godot-lib.template_release.aar` di dalamnya; parent `transforms-3` dan semua entri lain dipertahankan; estimasi allocated yang mungkin dibebaskan **90,648,576 bytes**.

**STOP. Tidak ada yang dihapus. Menunggu persetujuan eksplisit baru yang menyebut path lengkap direktori entri ini.**
