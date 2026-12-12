# Frostbound: Audit Lanjutan Cache Pip `imageio-ffmpeg` (Read-Only)

**Tahap:** audit lanjutan saja. Tidak ada file yang dihapus, dipindahkan, di-rename, diedit, diunduh, diinstal, di-build, di-benchmark, atau diuji secara mengubah proyek.  
**Tanggal:** 2026-12-12  
**Target:** `/data/home/.cache/pip/http-v2/4/d/2/3/3/4d2337f1fe54bba747833137f440633d69873953fc9ce65e22c898bd.body`  
**Package:** `imageio-ffmpeg 0.8.2`  
**Baseline repo:** `a0c4e6e`, branch `feature/world-10km2`  
**Hasil akhir:** target tetap **`CONDITIONAL`**, bukan `SAFE`. **Tidak ada izin penghapusan dari laporan ini.**

## 1. Kondisi disk terbaru

Actual read-only check:

```text
df -h /data:
/dev/vdb  size=20G  used=20G  avail=214M  use=99%

df -B1 /data:
total=20,957,446,144 bytes
used=20,716,294,144 bytes
available=224,374,784 bytes        (~214.0 MiB)

df -i /data:
inodes_total=1,310,720
inodes_used=159,992
inodes_free=1,150,728
inodes_use=13%
```

- Blocker adalah **byte**, bukan inode.
- Ruang berubah sedikit selama audit karena aktivitas sistem/OpenCode yang berjalan; **bukan karena pembersihan**.
- Target saat ini dapat **dihitung skenario**, bukan hasil pembersihan:

```text
current available            224,374,784 bytes
+ target allocated            68,005,888 bytes
=                             292,380,672 bytes (~278.8 MiB), arithmetic only
actual df delta after any future approved removal: NOT VERIFIED
```

Angka ~**214 MiB** masih jauh di bawah target kerja `1–2 GB`; satu file ini, bahkan jika nanti disetujui, tidak menyelesaikan kapasitas Worktree/build.

## 2. Target + pemeriksaan wheel

| Item | Evidence terukur |
|---|---|
| Path lengkap | `/data/home/.cache/pip/http-v2/4/d/2/3/3/4d2337f1fe54bba747833137f440633d69873953fc9ce65e22c898bd.body` |
| Apparent size | `67,998,765 bytes` (**64.849 MiB**) |
| Allocated size | `68,005,888 bytes` (**64.855 MiB**, `st_blocks * 512`) |
| SHA-256 `.body` | `4749aa8d7c46c0c194373e97d0dba0b8cee66cd1c4fcea84a91ac37d46f79dc1` |
| Type/owner/mode | regular file, `user:user`, mode `0664`; mtime `2026-12-11T10:58:19.225463Z` |
| Link/mount | `nlink=1`; bukan symlink; bukan mount point; seluruh parent bukan symlink; realpath stabil di `/data` ext4 |
| ZIP integrity | `ZipFile.testzip() == None`; 13 entries; ada `.dist-info/METADATA`, `.dist-info/WHEEL`, `.dist-info/RECORD` |
| Metadata terbaca | `Name: imageio-ffmpeg`, `Version: 0.8.2`; isi file `.body` tidak di-dump |
| Sidecar | file pip cache pendamping `4d2337…bd`, regular, `1,256 bytes`, bukan symlink, `nlink=1`; **tidak termasuk estimasi**, isinya (termasuk header apa pun) tidak dibaca/ditampilkan |
| Seluruh `.cache/pip` | 12 file, 6 `.body`; total `du` ~66 MiB — `.body` target mendominasi cache pip, file `.body` lain terbesar hanya `437,077 bytes` |

### Salinan wheel lain

Pencarian read-only di `/data/home`, `/data/workspace`, dan `/data/tmp` (`-xdev`):

- **Tidak ditemukan file `.whl` lain sama sekali** (`find -name '*.whl'` kosong).
- Pencarian nama `*imageio*ffmpeg*` hanya menemukan direktori paket terinstal di videnv (bukan file wheel):
  - `/data/tmp/opencode/videnv/lib/python3.13/site-packages/imageio_ffmpeg`
  - `/data/tmp/opencode/videnv/lib/python3.13/site-packages/imageio_ffmpeg-0.8.2.dist-info`
- Jadi **satu-satunya arsip wheel utuh** di `/data` adalah `.body` target ini. Tidak ada salinan wheel kedua yang dapat dipakai untuk rebuild offline.

### Salinan terinstal valid (bukan wheel)

Di videnv yang sama terdapat salinan **terpasang**, terpisah dari `.body`:

```text
/data/tmp/opencode/videnv/lib/python3.13/site-packages/imageio_ffmpeg/binaries/ffmpeg-linux-x86_64-v9.0.2
size:                 172,692,552 bytes
package files:        14 files under imageio_ffmpeg/
dist-info:            imageio_ffmpeg-0.8.2.dist-info present
embedded binary SHA:  0d709a0bed1a43f24cd2c420878c63afea4580671b6949ad19ed124572f3bc3d
installed SHA:        0d709a0bed1a43f24cd2c420878c63afea4580671b6949ad19ed124572f3bc3d
matches embedded:     True
```

- Ini membuktikan **runtime yang sudah terinstal tidak membutuhkan `.body`**.
- Ini **bukan** salinan wheel: paket terinstal adalah hasil ekstrak; membuat ulang environment dari nol tetap membutuhkan wheel atau unduhan.
- Hardlink tidak relevan: `.body` adalah ZIP 68 MB dengan `nlink=1`; binary terinstal adalah file berbeda berukuran 172 MB; **tidak ada penghematan ruang yang diklaim dari checksum semata**.

## 3. Ketergantungan setiap proyek

Pemeriksaan read-only atas manifest (`requirements*.txt`, `pyproject.toml`, `Pipfile*`, `poetry.lock`, `uv.lock`, `setup.py`, `environment.yml`) dan referensi kode `imageio` / `imageio-ffmpeg` / `ffmpeg`. Secrets tidak dibaca.

| Proyek / lingkungan | Bukti | Dampak jika `.body` dihapus nanti |
|---|---|---|
| **Frostbound** (`/data/home/projects/frostbound-3d`) | Tidak ada manifest Python; `git grep -i imageio` pada tracked files: **tidak ada hasil**. Proyek game Godot/GDScript, tidak memakai pip runtime. | **Tidak ada ketergantungan langsung.** Penghapusan `.body` tidak berpengaruh ke source, save, build Godot, atau test Frostbound yang ada. |
| **Sandyakala** (`/data/home/projects/game/Sandyakala` = Unreal; `godot-sandyakala` = Godot) | Tidak ada manifest Python yang mereferensikan `imageio`; pencarian di `godot-sandyakala`, `Sandyakala/Source`, `Sandyakala/Config` kosong. Satu-satunya `.py` terkait (`validate_project.py`) hanya import `pathlib`, `re`, `sys`. | **Tidak ada ketergantungan langsung yang ditemukan.** |
| **Virtual environment OpenCode / video** (`/data/tmp/opencode/videnv`) | `pyvenv.cfg`: dibuat dengan `/usr/bin/python3 -m venv /data/tmp/opencode/videnv`, Python `3.13.5`. `site-packages` hanya berisi `pip` + `imageio_ffmpeg` (+ dist-info). | Runtime terinstal **tidak** membutuhkan `.body`. **Membuat ulang videnv dari nol** akan membutuhkan wheel ini atau unduhan. Tidak ada requirements file di videnv yang ditemukan. |
| **Proyek lain di `/data/home/projects`** | Daftar manifest Python pada kedalaman terbatas: **tidak ada file**; pencarian manifest yang mengandung `imageio`: **tidak ada hasil**. | Tidak ditemukan proyek dependent lain dalam scope pencarian. |
| **Cache pip bersama** (`~/.cache/pip`) | Cache per-user bersama, bukan per-proyek. `pip cache list`: tidak ada locally built wheels. Tidak ada `PIP_*` env override; tidak ada `pip.conf`. | Proyek/sesi lain yang mengandalkan cache ini untuk install offline ikut terdampak; scope tidak dapat dibatasi ke satu proyek dari bukti yang ada. |

**Kesimpulan dependensi:** tidak ada dependensi proyek langsung; satu-satunya penggunaan nyata yang terbukti adalah pembuatan videnv video tersebut. Ini menurunkan risiko runtime, tetapi **tidak** membuktikan tidak ada penggunaan masa depan/offline.

## 4. Risiko penggunaan offline

- **Wheel lokal lain:** tidak ada (hasil `find '*.whl'` kosong di `/data/home`, `/data/workspace`, `/data/tmp`).
- **Sumber lokal untuk reproduksi:** tidak ada wheelhouse; satu-satunya arsip wheel adalah `.body` target. Salinan terinstal di videnv dapat dipakai runtime, tetapi **tidak dapat dipakai `pip install` untuk membuat environment baru** tanpa mengemas ulang.
- **Internet:** ketersediaan **tidak diuji** sesuai batasan audit (tidak ada unduhan). `pip config list` kosong dan tidak ada `pip.conf`; tidak ada bukti index kustom. Klaim “bisa diunduh ulang” adalah kemungkinan, bukan bukti.
- **Reproduksi tanpa internet:** jika `.body` dihapus, pembuatan ulang videnv/`imageio-ffmpeg==0.8.2` dari nol **akan gagal offline** kecuali wheel diperoleh dari sumber lain.
- **Runtime saat ini:** aman — paket terinstal tetap berfungsi tanpa cache.
- Karena kebutuhan offline masa depan **UNKNOWN**, file ini **tetap `CONDITIONAL`**, bukan `SAFE`.

## 5. Penggunaan aktif

Scan read-only point-in-time:

- `fuser -v <file>`: **tidak ada proses**.
- Scan `/proc` (150 proses; `cwd`, `fd`, `exe`, `maps`, `argv`): **tidak ada hit** untuk path target.
- Tidak ada referensi aktif dari `pip`, Python installer, Godot, Gradle, Cargo, atau OpenCode ke file ini pada saat pemeriksaan.
- **Batasan:** ini hanya membuktikan *tidak sedang digunakan saat pemeriksaan*. Ini **tidak** membuktikan tidak akan digunakan proyek lain, sesi lain, pembuatan ulang videnv, atau install offline di masa depan. Dimensi masa depan tetap `UNKNOWN`.

## 6. Kandidat alternatif (diukur ulang, read-only)

Tidak ada kandidat alternatif yang naik menjadi `SAFE`. Semua berikut tetap perlu persetujuan eksplisit per path dan, untuk sebagian, bukti tambahan.

| Kandidat | Ukuran actual `du -sm` | Mtime direktori | Bukti / risiko | Klasifikasi |
|---|---:|---|---|---|
| `/data/home/.gradle/caches/transforms-3` | ~**408 MiB** | 2026-12-11 10:42 | Gradle transform cache; dapat dibuat ulang dari AAR/dependency sumber, tetapi membutuhkan rebuild/offline check + tidak ada Gradle aktif + tidak ada proyek lain yang berbagi cache. Dua file di dalamnya terverifikasi checksum sama dengan salinan protected/terinstal; itu **tidak** otomatis membuat seluruh direktori aman. | `CONDITIONAL` |
| `/data/home/.gradle/caches/jars-9` | ~**405 MiB** | 2026-12-10 11:56 | Cache JAR Gradle/Kotlin; rebuild membutuhkan unduhan/dependency check; shared cache, offline belum terbukti. | `CONDITIONAL` |
| `/data/home/.gradle/wrapper/dists` | ~**260 MiB** | 2026-12-10 08:55 | Wrapper Gradle 8.2; re-download diperlukan jika dihapus; proyek memakai `gradle_build/use_gradle_build=false` untuk preset Android utama, tetapi preset AAB memakai `true`, dan proyek lain dapat berbagi wrapper. | `CONDITIONAL` |
| `/data/home/.gradle/caches/modules-2` | ~**187 MiB** | 2026-12-10 11:56 | Dependency cache; butuh internet/offline proof + lock/version check. | `CONDITIONAL` |
| `/data/home/.local/share/opencode/snapshot` | ~**129 MiB** | **2026-12-12 12:01:18** | Baru disentuh hari ini seiring run OpenCode; terkait sesi/snapshot OpenCode aktif. | `PROTECTED` untuk saat ini |
| `/data/home/.npm` | ~**65 MiB** | **2026-12-12 12:01:13** | Baru disentuh hari ini; kemungkinan baru dipakai sesi berjalan; ownership proyek belum dipisahkan. | `UNKNOWN` |
| Python `__pycache__` tersebar di `/data` | ~**59.6 MiB** total (295 dirs, 2,884 files) | beragam | Dapat dibuat ulang oleh interpreter, tetapi tersebar di banyak package lintas proyek; butuh bukti tidak ada proses Python yang mengandalkannya dan bukan satu path tunggal. | `CONDITIONAL` |
| `/data/home/.cache/pip` selain `.body` target | ~1 MiB sisanya | — | File `.body` lain hanya puluhan–ratusan KB; tidak sebanding dengan risiko pembersihan massal. | `UNKNOWN` |
| `/data/home/.cache/mesa_shader_cache_db` + `mesa_shader_cache` | ~**12 MiB** | 2026-12-09 / 2026-12-05 | Shader cache dapat dibuat ulang, tetapi kecil dan renderer/proyek lain belum dipetakan. | `CONDITIONAL` |
| `/data/home/.cache/godot` | ~**3 MiB** | 2026-12-12 06:11 | Kecil; tidak material. | `CONDITIONAL` |
| `/data/home/.local/share/godot/shader_cache` | ~**2 MiB** | — | Kecil; terkait `.godot` protected. | `CONDITIONAL` |

Tidak ada kandidat alternatif dengan bukti lebih kuat daripada target pip: kandidat yang lebih besar (Gradle) sama-sama `CONDITIONAL`, dan kandidat yang disentuh hari ini (snapshot/npm) justru lebih berisiko.

## 7. Klasifikasi akhir

| Path | Klasifikasi | Alasan ringkas |
|---|---|---|
| `/data/home/.cache/pip/http-v2/4/d/2/3/3/4d2337f1fe54bba747833137f440633d69873953fc9ce65e22c898bd.body` | **`CONDITIONAL`** | Wheel valid + salinan terinstal identik + tidak ada dependensi proyek + tidak ada proses aktif; **tetapi** tidak ada salinan wheel lain untuk rebuild offline, cache pip bersama per-user, penggunaan masa depan `UNKNOWN`, internet tidak diuji |
| File lain di `/data/home/.cache/pip` | `UNKNOWN` | Ukuran kecil, tidak dievaluasi satu per satu dalam audit ini |
| Cache Gradle di atas | `CONDITIONAL` | Lebih besar, tetapi shared + offline + rebuild belum dibuktikan |
| OpenCode snapshot/cache, `.opencode`, DB, binary | `PROTECTED` | Aktif / sesi / konfigurasi / tidak disentuh |
| Source, `.git`, `.godot`, `android/build`, `exports`, backup, APK/AAB/ZIP, checksum, screenshot, evidence, Godot templates, JDK17, Sandyakala | `PROTECTED` | Instruksi + bukti rilis/backup/aktif |
| `/tmp`, `/tmp/opencode-v2`, `/data/swapfile` | `PROTECTED` | Dilarang disentuh / swap aktif |

**Tidak ada kandidat `SAFE`.**

## 8. Estimasi ruang yang mungkin dibebaskan

Hanya untuk target ini, jika pada tahap eksekusi nanti benar-benar disetujui dan semua syarat Tahap 4 terpenuhi:

```text
apparent:         67,998,765 bytes  (~64.849 MiB)
allocated:        68,005,888 bytes  (~64.855 MiB)
sidecar:               1,256 bytes  (tidak dihitung, tidak termasuk lingkup)
skenario /data:    ~214.0 MiB + ~64.85 MiB ≈ ~278.8 MiB (aritmetika saja)
actual df delta:   NOT VERIFIED (belum ada penghapusan)
inode:             nlink=1, berpotensi +1 inode bebas; diverifikasi ulang dengan df -i bila dieksekusi
```

Estimasi untuk Gradle/`__pycache__`/lainnya di atas adalah ukuran `du` direktori, **bukan janji ruang bebas**, dan tidak dijumlahkan dengan target pip karena harus disetujui satu per satu.

## 9. Rekomendasi tindakan berikutnya

1. **Pertahankan file target.** Bukti saat ini cukup untuk `CONDITIONAL`, tidak cukup untuk `SAFE`.
2. Persetujuan eksplisit berikutnya, bila diberikan, harus menyebut **satu path lengkap** `/data/home/.cache/pip/http-v2/4/d/2/3/3/4d2337f1fe54bba747833137f440633d69873953fc9ce65e22c898bd.body`, ukuran terukur `67,998,765` apparent / `68,005,888` allocated, dan SHA-256 `4749aa8d7c46c0c194373e97d0dba0b8cee66cd1c4fcea84a91ac37d46f79dc1`.
3. Sebelum eksekusi apa pun: audit ulang path, checksum, ZIP, `nlink`, symlink/mount, proses aktif, ownership/shared use, serta keputusan offline (wheel `imageio-ffmpeg==0.8.2` tersedia di tempat lain **atau** unduhan diizinkan **atau** kebutuhan rebuild offline secara eksplisit dilepas).
4. Tampilkan tindakan final persis: hapus **hanya `.body` ini**, bukan parent `.cache/pip`, bukan sidecar, bukan cache lain; lalu tunggu persetujuan final per path.
5. Jika salah satu syarat tidak terpenuhi, **berhenti dan pertahankan file**.
6. Setelah (dan hanya setelah) persetujuan final tersebut: eksekusi terbatas satu path, lalu verifikasi `df -h`, `df -i`, Git status, keberadaan empat agent, dan artefak terproteksi. Jangan menjalankan build besar otomatis.

**STOP. Menunggu persetujuan eksplisit untuk satu path tertentu. Tidak ada pembersihan yang dilakukan.**
