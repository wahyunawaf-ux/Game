# Frostbound — Gradle Cache Deep Audit (Read-Only)

**Tahap:** `AUDIT → BUKTI → KLASIFIKASI → SIMULASI`; belum ada pembersihan.  
**Tanggal:** 2026-12-12  
**Lokasi utama:** `/data/home/.gradle`  
**Baseline repo:** `a0c4e6e`, branch `feature/world-10km2`  
**Mode:** read-only penuh. Tidak ada `gradle clean`, `./gradlew clean`, `--refresh-dependencies`, unduhan, build, benchmark, perubahan config/source/manifest/wrapper, atau penghentian proses.

## 1. Kondisi disk

```text
df -h /data:
/dev/vdb  size=20G  used=20G  avail=214M  use=99%

df -B1 /data:
total=20,957,446,144 bytes
used=20,716,429,312 bytes
available=224,239,616 bytes        (~213.9 MiB)

df -i /data:
inodes_total=1,310,720
inodes_used=160,012
inodes_free=1,150,708
inodes_use=13%
```

Byte adalah blocker, bukan inode. Tidak ada Worktree atau pekerjaan build besar yang aman dimulai dari kondisi ini.

## 2. Struktur dan ukuran cache aktual

Pengukuran ulang dengan `os.stat` (apparent = total `st_size`; allocated = total `st_blocks * 512`, deduplikasi inode unik dihitung terpisah). Kandidat tidak memiliki hardlink antar-file (`hardlink_files=0`, allocated naive = allocated unique inode) dan tidak memiliki symlink file di dalamnya, sehingga tidak ada double-count antar kandidat dari hardlink di dalam kandidat.

| Kandidat | Apparent bytes | Allocated bytes (unique inode) | Files | Dirs walked | Newest file (UTC) | Root mtime (UTC) |
|---|---:|---:|---:|---:|---|---|
| `/data/home/.gradle/caches/transforms-3` | 416,738,607 (397.43 MiB) | **420,327,424 (400.86 MiB)** | 1,143 | 1,683 | 2026-12-11T15:51:05Z | 2026-12-11T10:42:06Z |
| `/data/home/.gradle/caches/jars-9` | 422,662,992 (403.08 MiB) | **423,641,088 (404.02 MiB)** | 470 | 157 | 2026-12-11T15:51:05Z | 2026-12-10T11:56:53Z |
| `/data/home/.gradle/wrapper/dists` | 271,178,875 (258.62 MiB) | **271,728,640 (259.14 MiB)** | 252 | 9 | 2026-12-10T08:55:26Z | 2026-12-10T08:55:26Z |
| `/data/home/.gradle/caches/modules-2` | 186,565,735 (177.92 MiB) | **188,379,136 (179.65 MiB)** | 720 | 1,807 | 2026-12-11T15:51:05Z | 2026-12-10T11:56:53Z |

Semua kandidat: owner `user`, mode `0775`, bukan symlink, bukan mount point; parent mount hanya `/data` (ext4). Angka `du -sm` audit sebelumnya (408/405/260/187 MiB) berbeda tipis dari allocated terukur di atas karena pembulatan `du` dan blok direktori; skenario di laporan ini memakai **allocated unique-inode bytes**.

### Isi per kandidat

- **`caches/transforms-3`** — 593 entri transformasi hash. Dua entri terbesar:
  - `03841e6c…` ~275 MiB (`du`): direktori hasil ekstraksi `transformed/jetified-godot-lib.template_release/` (berisi `jni/arm64-v8a/libgodot_android.so` 60,050,568 bytes, `R.txt`, `META-INF`, `res`, `jars`).
  - `2064ffda…` ~87 MiB (`du`): file `transformed/jetified-godot-lib.template_release.aar` (90,628,169 bytes) + `results.bin` (42 bytes).
  - Entri lain masing-masing ≤ ~7 MiB.
- **`caches/jars-9`** — 157 direktori hash; JAR terproses terbesar:
  - `kotlin-compiler-embeddable-1.9.20.jar` 164,125,517 bytes
  - `kotlin-gradle-plugin-1.9.20-gradle81.jar` 33,840,904 bytes
  - `bundletool-1.15.2.jar` 31,589,911 bytes
  - `gradle-8.2.0.jar` 28,210,512 bytes
  - `protos-31.2.0.jar`, `builder-8.2.0.jar`, BouncyCastle, plugin Kotlin lain.
- **`wrapper/dists`** — hanya satu distribusi: `gradle-8.2-bin/bbg7u40eoinfdyxsxr3z4i7ta/`, berisi `gradle-8.2-bin.zip` (128,689,645 bytes) + hasil ekstrak Gradle 8.2. Tidak ada versi Gradle lain di cache wrapper.
- **`caches/modules-2`** — `files-2.1` ~183 MiB (`du`), `metadata-2.106` ~5 MiB, `modules-2.lock`, `gc.properties`. Grup terbesar di `files-2.1`: `org.jetbrains.kotlin` ~86 MiB, `com.android.tools.build` ~41 MiB (termasuk artefak `gradle` versi `8.2.0`, `builder`, `aapt2`, dll.), sisanya tersebar `androidx.*`, `com.google.*` (Guava/gRPC/protobuf/tink), `io.netty`, `org.bouncycastle`, `org.jetbrains`, dll.; total 87 grup.

## 3. Dependency dan versi Gradle

### Frostbound (sumber utama cache ini)

Export preset Android (`export_presets.cfg`):

- Preset APK: `gradle_build/use_gradle_build=false`, `export_format=0` — jalur template Godot, **tidak butuh Gradle** untuk APK yang selama ini dibuat.
- Preset AAB: `gradle_build/use_gradle_build=true`, `export_format=1` — jalur Gradle, saat ini `BLOCKED` (disk/toolchain), belum pernah dipakai untuk artefak yang ada.

Proyek Gradle hasil export Godot hanya ada di `android/build/` (terproteksi, generated):

| Item | Nilai terukur |
|---|---|
| Wrapper | `gradle-wrapper.properties`: `distributionUrl=https://services.gradle.org/distributions/gradle-8.2-bin.zip`, `distributionBase=GRADLE_USER_HOME` |
| Android Gradle Plugin | `8.2.0` (`config.gradle`: `androidGradlePlugin: '8.2.0'`; `settings.gradle` memakai `com.android.application` versi tersebut) |
| Kotlin Gradle Plugin | `1.9.20` (`kotlinVersion: '1.9.20'`; `org.jetbrains.kotlin.android`) |
| SDK | compileSdk 34, targetSdk 34, minSdk 21, buildTools 34.0.0, NDK `23.2.8568313`, Java 17 |
| Repository | `google()` + `mavenCentral()` di `settings.gradle` dan `build.gradle` |
| Dependency aplikasi | `androidx.fragment:fragment:1.7.1`, `androidx.core:core-splashscreen:1.0.1`, modul `:lib` Godot (`project(":lib")` / `:godot:lib` / AAR pre-generated `godot-lib.*.aar`) |
| Offline | **Tidak ditemukan** setting offline (`org.gradle.offline` tidak ada di `android/build/gradle.properties`; tidak ada `~/.gradle/gradle.properties`) |

Cache yang ada konsisten dengan versi ini: wrapper hanya **8.2**, `modules-2/files-2.1/com.android.tools.build/gradle/8.2.0`, grup Kotlin 1.9.20, grup `androidx.fragment`/`androidx.core` ada.

Duplikat checksum terverifikasi (diukur ulang):

| File cache | Salinan valid lain | SHA-256 prefix | Allocated cache file |
|---|---|---|---:|
| `transforms-3/2064ffda…/transformed/jetified-godot-lib.template_release.aar` (90,628,169 bytes) | `android/build/libs/release/godot-lib.template_release.aar` (protected) | `89b8466051cd471c` — **identik** | 90,636,288 bytes |
| `transforms-3/03841e6c…/…/jni/arm64-v8a/libgodot_android.so` (60,050,568 bytes) | `/data/tmp/opencode/elfcheck/lib/arm64-v8a/libgodot_android.so` | `79c7635a0b1a19d1` — **identik** | 60,055,552 bytes |

Keduanya `nlink=1` di setiap lokasi; checksum sama **tidak** otomatis berarti aman dihapus — lihat klasifikasi.

### Sandyakala dan proyek lain

- Di seluruh `/data/home/projects` dan `/data/workspace`, **satu-satunya** `gradle-wrapper.properties` adalah milik Frostbound di `android/build/gradle/wrapper/`.
- Tidak ditemukan `build.gradle`/`settings.gradle`/`gradlew` proyek lain di luar direktori hasil export Frostbound (scope pencarian mengecualikan `.git`, `node_modules`, `android/build` generated, dan cache).
- Sandyakala: `game/build/android` hanya berisi output `Sandyakala.apk` + `.idsig` (tanpa proyek Gradle); varian Unreal (`Sandyakala.uproject`) tidak memakai Gradle; varian Godot (`godot-sandyakala`) tidak memiliki wrapper/settings Gradle yang ditemukan.
- **Kesimpulan keterkaitan:** cache Gradle yang diaudit ini secara bukti tersedia dipakai oleh **build Android Frostbound (jalur Gradle/AAB dan export lama)**. Tidak ditemukan proyek lain yang terbukti berbagi cache ini, tetapi cache bersifat per-user (`~/.gradle`), jadi penggunaan masa depan oleh proyek lain tidak dapat disingkirkan hanya dari pencarian file saat ini.

## 4. Analisis setiap kandidat

### A. `caches/transforms-3` — 420,327,424 allocated bytes

- **Fungsi:** output transformasi artefak (jetify dan transformasi AndroidX/Godot), termasuk dua file duplikat terverifikasi di atas.
- **Dependency terkait:** hasil transformasi dari AAR di `modules-2` dan `android/build/libs/*` (protected source AAR), plugin AGP 8.2.0 / Kotlin 1.9.20.
- **Regenerasi:** dapat dibuat ulang **secara lokal** oleh Gradle dari input yang dipertahankan (`modules-2` + wrapper + protected AAR) **tanpa periode unduhan baru**, selama input tersebut tetap ada — 재생성은 belum dieksekusi dalam audit ini (build dilarang), jadi “dapat dibuat ulang” adalah inferensi mekanisme cache, bukan hasil build terverifikasi hari ini.
- **Risiko offline:** rendah **jika** `modules-2` + wrapper dipertahankan; menghapus seluruh `transforms-3` tetap memaksa recompute penuh pada build Gradle berikutnya.
- **Risiko Android Frostbound:** rendah-sedang; artefak hasil transformasi yang hilang akan dihitung ulang, tidak mengubah source/cache primer, tetapi build Gradle berikutnya wajib berhasil meregenerasi.
- **Klasifikasi:** **`CONDITIONAL`** — file-level untuk dua duplikat terverifikasi adalah risiko terendah; penghapusan seluruh direktori adalah skenario menengah.

### B. `caches/jars-9` — 423,641,088 allocated bytes

- **Fungsi:** cache JAR hasil pemrosesan Gradle/Kotlin (terbesar: Kotlin compiler embeddable 1.9.20).
- **Dependency terkait:** inlet berasal dari artefak di `modules-2` (Kotlin/AGP/Gradle jars).
- **Regenerasi:** cache turunan; dapat dihitung ulang dari `modules-2` **tanpa internet** selama input primer utuh; belum dibuktikan dengan build (dilarang dalam audit ini).
- **Risiko offline:** rendah jika `modules-2` + wrapper dipertahankan; tinggi jika disertai penghapusan `modules-2`.
- **Risiko lintas proyek:** cache per-user bersama; proyek Gradle lain di masa depan akan membayar recompute.
- **Klasifikasi:** **`CONDITIONAL`** (skenario menengah, bukan penghapusan tunggal pertama).

### C. `wrapper/dists` — 271,728,640 allocated bytes

- **Fungsi:** distribusi Gradle 8.2 (zip 128,689,645 bytes + hasil ekstrak), satu-satunya versi di cache.
- **Dependency terkait:** dibutuhkan setiap invocasi `gradlew` Frostbound (URL resmi `services.gradle.org/.../gradle-8.2-bin.zip`).
- **Regenerasi:** memerlukan **unduhan dari internet** (atau cache/distribusi lain); tidak ada salinan Gradle 8.2 lain yang ditemukan di proyek.
- **Risiko offline:** **tinggi** — tanpa distribusi ini, build Gradle/AAB tidak dapat berjalan offline sama sekali.
- **Risiko Android Frostbound:** jalur APK Utama (`use_gradle_build=false`) tidak membutuhkannya; jalur AAB (`true`) membutuhkannya.
- **Klasifikasi:** **`CONDITIONAL`** berat / mendekati `PROTECTED` untuk kebutuhan offline; hanya masuk skenario maksimal.

### D. `caches/modules-2` — 188,379,136 allocated bytes

- **Fungsi:** cache dependency primer: artefak hasil unduhan dari `google()` dan `mavenCentral()` (AGP 8.2.0, Kotlin 1.9.20, AndroidX, Guava, gRPC, protobuf, BouncyCastle, Netty, dll.; 87 grup, semuanya tampak publik — tidak ditemukan grup privat/custom dalam daftar grup).
- **Dependency privat:** tidak ditemukan grup privat/kustom dalam listing `files-2.1`. Ini menurunkan risiko, tetapi **tidak** membuktikan setiap artefak selalu dapat diunduh ulang (ketersediaan jaringan/repo tidak diuji; unduhan dilarang dalam audit ini).
- **Regenerasi:** butuh **internet** ke `google()`/`mavenCentral()` pada resolusi berikutnya bila cache hilang.
- **Risiko offline:** **tinggi** — ini satu-satunya salinan lokal dependency Gradle Frostbound.
- **Risiko lintas proyek:** cache per-user; proyek Gradle masa depan berbagi manfaat yang sama.
- **Klasifikasi:** **`CONDITIONAL`** berat (skenario maksimal saja); dari sisi offline mendekati `PROTECTED`.

## 5. Risiko build offline

| Agar build Gradle Frostbound bisa offline | Yang wajib tetap ada |
|---|---|
| Wrapper tidak mengunduh ulang distribusi | `wrapper/dists/gradle-8.2-bin` **atau** akses `services.gradle.org` |
| Plugin/dependency tidak mengunduh ulang | `caches/modules-2` **atau** akses `google()` + `mavenCentral()` |
| Transformasi artefak tidak mengunduh | `caches/jars-9` + `caches/transforms-3` dapat dihitung ulang dari dua butir di atas |
| AAR Godot ada | `android/build` (protected) selalu dipertahankan dalam audit ini |

- Tidak ditemukan setting offline di proyek maupun user `gradle.properties`; perilaku offline **tidak pernah dikonfigurasi secara eksplisit**, dan tidak diuji dalam audit ini.
- Kesimpulan: `transforms-3` dan `jars-9` adalah **cache turunan** (paling aman), sedangkan `wrapper/dists` dan `modules-2` adalah **cache primer** (kehilangan offline).

### Proses aktif

- Tidak ada proses Java/Gradle/Kotlin yang ditemukan pada saat pemeriksaan.
- Scan `/proc` 143 proses: tidak ada referensi `cwd`/`fd`/`maps`/`argv` ke keempat kandidat; `fuser` tidak melaporkan penggunaan.
- Ini adalah bukti point-in-time. Proses dapat muncul kapan saja; pemeriksaan wajib diulang tepat sebelum eksekusi apa pun.

## 6. Keterkaitan lintas proyek

- Cache berada di `~/.gradle` per-user, dipakai bersama secara desain oleh semua proyek Gradle milik user yang sama.
- Bukti saat ini: hanya Frostbound (jalur AAB/Gradle lama) yang terbukti memakai versi persis ini (Gradle 8.2, AGP 8.2.0, Kotlin 1.9.20).
- Tidak ditemukan proyek Gradle lain di VPS dalam scope pencarian; output Sandyakala yang ada adalah APK prebuilt tanpa proyek Gradle sumber.
- Karena tidak ada bukti eksklusivitas, **tidak ada kandidat yang naik ke `SAFE`**.

## 7. Klasifikasi

| Kandidat | Klasifikasi | Ringkasan alasan |
|---|---|---|
| File duplikat terverifikasi di `transforms-3` (`jetified-godot-lib.template_release.aar` 90,636,288 allocated bytes; `libgodot_android.so` 60,055,552 allocated bytes) | **`CONDITIONAL`** (paling rendah risiko) | Salinan valid terverifikasi checksum + sumber transformasi (AAR protected di `android/build`) dipertahankan; regenerasi lokal masuk akal tetapi belum dieksekusi/diuji dalam audit ini; penggunaan masa depan oleh build Gradle tetap mungkin |
| Seluruh `caches/transforms-3` | `CONDITIONAL` | Cache turunan; dibuat ulang dari `modules-2` + wrapper + AAR protected; butuh build Gradle untuk regenerasi |
| Seluruh `caches/jars-9` | `CONDITIONAL` | Cache turunan dari `modules-2`; regenerasi tanpa internet masuk akal selama input primer utuh |
| `wrapper/dists` (Gradle 8.2 saja) | `CONDITIONAL` berat | Butuh internet untuk diunduh ulang; kehilangan offline total untuk build Gradle |
| `caches/modules-2` | `CONDITIONAL` berat | Cache primer; butuh internet ke `google()`/`mavenCentral()`; tidak ditemukan dependency privat, tetapi ketersediaan online tidak diuji |
| `.gradle` secara keseluruhan | `PROTECTED` | Menghapus seluruhnya juga menghapus wrapper + dependency primer sekaligus |

**Tidak ada kandidat `SAFE`.** Klasifikasi terbaik tetap `CONDITIONAL`.

## 8. Simulasi ruang (allocated unique-inode bytes, tanpa double-count hardlink)

Dasar: available saat laporan `224,239,616 bytes`. Karena kandidat pertama–keempat tidak memiliki hardlink internal (allocated naive = allocated unique-inode), penjumlahan antar kandidat tidak menduplikasi blok yang sama.

| Skenario | Isi | Ruang yang mungkin dibebaskan | Available hasil skenario (aritmetika) |
|---|---|---:|---:|
| **1. Konservatif** | Hanya dua file duplikat terverifikasi di `transforms-3`: AAR 90,636,288 + SO 60,055,552 | **150,691,840 bytes (~143.7 MiB)** | ~374,931,456 bytes (~357.5 MiB) |
| **2. Menengah** | Seluruh `transforms-3` + `jars-9` (cache turunan; `modules-2` + wrapper + AAR protected dipertahankan untuk regenerasi lokal) | **843,968,512 bytes (~804.9 MiB)** | ~1,068,208,128 bytes (~1,018.7 MiB) |
| **3. Maksimal** | Keempat kandidat (`transforms-3` + `jars-9` + `wrapper/dists` + `modules-2`) | **1,304,076,288 bytes (~1,243.7 MiB)** | ~1,528,315,904 bytes (~1,457.5 MiB) |

Catatan skenario:

- Semua angka adalah **estimasi allocated**, bukan janji hasil `df` aktual; metadata extent, file yang masih terbuka, dan aktivitas sistem dapat mengubah delta riil.
- Skenario 2 hanya masuk akal bila regenerasi cache turunan diterima dan hanya bila build berikutnya diizinkan terpisah.
- Skenario 3 berarti **kehilangan kemampuan offline penuh** sampai distribusi Gradle dan dependency diunduh ulang; internet tidak diuji dalam audit ini.
- Bahkan skenario 1 tidak mencapai target kerja `1–2 GB`. Skenario 2 mendekatinya, skenario 3 melampaui ~1.45 GiB available secara aritmetika, tetapi dengan risiko offline tertinggi.

## 9. Rekomendasi urutan pembersihan (belum dieksekusi)

1. **Tidak ada penghapusan sekarang.** Urutan berikut hanya untuk persetujuan di masa depan, satu path pada satu waktu:
2. Kandidat terbaik untuk dibahas pertama: file AAR duplikat  
   `/data/home/.gradle/caches/transforms-3/2064ffda0e42f079127aef50e90a09af/transformed/jetified-godot-lib.template_release.aar`  
   (90,636,288 allocated bytes; salinan protected identik di `android/build/libs/release/godot-lib.template_release.aar`). Alternatif se-unit: seluruh direktori entri `2064ffda…` termasuk `results.bin` — keputusan unit penghapusan harus eksplisit dan tidak boleh melebar diam-diam.
3. Setelah itu, bila disetujui terpisah: file `libgodot_android.so` duplikat di entri `03841e6c…`.
4. Baru kemudian, bila regenerasi cache turunan diterima: seluruh `transforms-3`, lalu `jars-9`.
5. `wrapper/dists` dan `modules-2` hanya pada tahap maksimal dengan keputusan offline/internet yang eksplisit.
6. Sebelum setiap eksekusi: audit ulang path, checksum, ukuran allocated, `nlink`, symlink/mount, proses aktif, kepemilikan/shared use, salinan valid, dan tindakan final persis; tampilkan rencana lalu tunggu persetujuan final per path.

## 10. Perlindungan dan status akhir audit

- Tidak ada file yang dihapus/dipindahkan/diubah; tidak ada `gradle clean`, `--refresh-dependencies`, unduhan, build, benchmark, atau konfigurasi yang diubah.
- `.git`, `.godot`, `android/build`, `exports`, source, backup, APK, AAB, ZIP, checksum, screenshot, evidence, `/data/home/.gradle` selain dibaca, Godot templates, JDK17, Sandyakala, dan file lain **tidak disentuh**.
- Empat agent project-local tetap ada dan tidak diubah oleh audit ini; satu-satunya file baru dari tahap ini adalah laporan ini.
- **`SAFE`: tidak ada. Pembersihan belum dapat dilakukan tanpa persetujuan eksplisit per path.**

**STOP. Menampilkan satu kandidat terbaik untuk dibahas di pesan berikutnya; tidak ada eksekusi.**
