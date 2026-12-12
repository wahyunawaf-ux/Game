# Frostbound — Gradle Entry `2064ffda…` Cleanup Result

**Eksekusi terbatas selesai untuk satu direktori yang disetujui.**  
**Tanggal:** 2026-12-12  
**Persetujuan:** pengguna menyetujui penghapusan persis `/data/home/.gradle/caches/transforms-3/2064ffda0e42f079127aef50e90a09af/` dalam pesan "EKSEKUSI TERBATAS — APPROVED DIRECTORY 2064FFDA". Persetujuan ini **tidak** mencakup path, direktori, cache, atau tindakan lain mana pun.

## 1. Hasil preflight (sebelum penghapusan)

Semua pemeriksaan wajib **PASS** pada saat dijalankan, dalam satu panggilan berurutan:

| Pemeriksaan | Hasil |
|---|---|
| Canonical path sama dengan target yang disetujui | PASS — `realpath == /data/home/.gradle/caches/transforms-3/2064ffda0e42f079127aef50e90a09af` |
| Direktori ada, bukan symlink, bukan mount point | PASS |
| Isi persis sesuai audit terakhir | PASS — `results.bin` + `transformed/jetified-godot-lib.template_release.aar` + subdirektori `transformed/`; tidak ada file tambahan |
| SHA-256 AAR cache | PASS — `89b8466051cd471ca0c4fc5b90f0248bca9a7e108f4f6b87a1bb63f8ebaf337c` |
| SHA-256 AAR cocok dengan salinan protected | PASS — identik; protected `/data/home/projects/frostbound-3d/android/build/libs/release/godot-lib.template_release.aar` ada |
| `results.bin` SHA-256 | `32aec108411209101b7e9a7b788abb8a9d51e284d7ff5639694ae08b38767ad0` (tidak berubah) |
| Ukuran total terukur ulang | PASS — apparent incl. dirs **90,636,403 bytes**; allocated unique-inode incl. dirs **90,648,576 bytes** (AAR 90,636,288 + `results.bin` 4,096 + 2 direktori 4,096) |
| Inode/hardlink | PASS — kedua file `nlink=1`, inode unik (924498, 924499); root 923764, `transformed/` 923766 |
| Proses aktif | PASS — scan standalone 139 proses (self + ancestors dikecualikan): **nol hit** pada `cwd`/`fd`/`maps`/`argv` untuk entri ini; tidak ada proses Java/Gradle/Kotlin |
| Parent dipertahankan | PASS pra-eksekusi — parent ada dengan **593 entri** |

Apabila satu saja pemeriksaan gagal, eksekusi dibatalkan. Tidak ada yang gagal.

## 2. Path yang dihapus dan ukuran aktual sebelum penghapusan

```text
DIHAPUS (hanya ini):
  /data/home/.gradle/caches/transforms-3/2064ffda0e42f079127aef50e90a09af/
    results.bin                                                   apparent        42  allocated     4,096
    transformed/jetified-godot-lib.template_release.aar       apparent 90,628,169  allocated 90,636,288
    transformed/ (direktori)                                                                    allocated     4,096
    root entri (direktori)                                                                    allocated     4,096
  TOTAL allocated unique-inode sebelum penghapusan: 90,648,576 bytes (~86.45 MiB)
```

Metode: satu panggilan `shutil.rmtree` Python pada string path absolut yang persis disetujui, dengan assertion canonical-path, bukan-symlink, bukan-mount, dan daftar file persis sebelum penghapusan di dalam panggilan yang sama. Parent `transforms-3`, entri lain, file protected, dan cache lain **tidak disentuh**. Tidak ada `gradle clean`, `cargo clean`, cache prune, `rm` massal, atau cleanup tambahan yang dijalankan.

## 3. Ruang disk sebelum dan sesudah

| Metrik | Sebelum (preflight) | Sesudah (verifikasi) | Delta terukur |
|---|---:|---:|---:|
| Available bytes (`df -B1 /data`) | 223,940,608 | 314,576,896 | **+90,636,288 bytes dibebaskan** |
| Available (`df -h`) | 214M (99%) | 214M→~300M class (99% tetap karena pembulatan GB di header `df -h` tidak menampilkan byte persis) | lihat baris byte |
| Inodes used (`df -i`) | 160,027 | 160,025 | **−2 inode net terukur** (4 inode entri terhapus; aktivitas sistem lain selama interval dapat mengoffset sisanya) |
| Inodes free | 1,150,693 | 1,150,695 | +2 |

**Ruang yang benar-benar dibebaskan: 90,636,288 bytes (~86.44 MiB)**, persis sama dengan alokasi file AAR. Selisih terhadap estimasi allocated total 90,648,576 adalah 12,288 bytes (blok `results.bin` + dua direktori) yang tidak tercermin sebagai delta `df` bersih pada interval pengukuran (aktivitas sistem/OpenCode berjalan bersamaan dapat memengaruhi snapshot); angka yang dilaporkan adalah **delta `df` terukur**, bukan estimasi.

## 4. Verifikasi artefak protected dan pasca-eksekusi

| Pemeriksaan | Hasil |
|---|---|
| Target sudah tidak ada | PASS — `still_exists: False` |
| Parent `transforms-3` masih ada | PASS |
| Entri lain dipertahankan | PASS — parent entries **593 → 592**; entri saudara `03841e6c…` masih ada |
| AAR protected masih tersedia | PASS — `/data/home/projects/frostbound-3d/android/build/libs/release/godot-lib.template_release.aar` ada |
| Checksum AAR protected tetap cocok | PASS — `89b8466051cd471ca0c4fc5b90f0248bca9a7e108f4f6b87a1bb63f8ebaf337c` (sama dengan nilai audit sebelumnya) |
| Artefak rilis tetap ada | PASS — APK di `exports/` dan `/data/workspace/Frostbound3D-v5.4-out/` keduanya masih terdaftar |
| Source Frostbound tidak berubah | PASS — `git diff --check` bersih; tidak ada tracked changes; `git status` hanya `.opencode/` + laporan disk untracked |
| Empat agent Frostbound | PASS — tetap 4 file, tidak diubah |
| `wrapper/dists`, `modules-2`, `jars-9` | Tidak disentuh oleh tindakan ini (di luar cakupan) |

Tidak ada build, benchmark, atau tes yang dijalankan setelah penghapusan (sesuai perintah: jangan menjalankan build besar otomatis).

## 5. Kegagalan, risiko tersisa, dan batas

- **Kegagalan selama eksekusi: tidak ada.** Preflight PASS penuh; penghapusan satu direktori berhasil; verifikasi pasca-eksekusi PASS.
- **Risiko tersisa:** entri transformasi ini akan dihitung ulang oleh Gradle pada build Gradle berikutnya yang membutuhkan transformasi AAR yang sama, dari input yang dipertahankan (AAR protected + `modules-2` + wrapper). Regenerasi itu **belum dieksekusi atau dibuktikan** dalam tindakan ini.
- **Offline:** penghapusan entri ini saja tidak menghilangkan `modules-2`/wrapper; kemampuan offline build Gradle tidak berubah oleh tindakan ini.
- **Kapasitas tersisa:** ~314,576,896 bytes (~300 MiB) — masih jauh di bawah kebutuhan aman untuk Worktree + build besar. **Worktree tetap tidak dibuat. Tidak ada pembersihan lanjutan yang dilakukan.**

**Status akhir tindakan ini: `PASS` (eksekusi terbatas sesuai persetujuan), tanpa perluasan cakupan apa pun.**
