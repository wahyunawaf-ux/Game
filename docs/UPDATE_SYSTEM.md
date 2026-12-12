# Frostbound In-Game Update System

## Ringkasan

Game memeriksa rilis terbaru di GitHub (`wahyunawaf-ux/Game`) dan menawarkan unduhan APK bila ada versi lebih baru dari versi yang sedang berjalan. Tidak ada unduhan paksa dan tidak ada instalasi diam-diam: tombol unduh membuka halaman/API unduhan aset APK di browser pengguna, yang merupakan cara standar dan aman di Android.

## Alur

1. Setelah loading selesai dan main menu tampil, `_auto_check_for_updates()` (deferred dari akhir `_ready`) berjalan **sekali per sesi**, hanya bila setting `set_auto_update_check` aktif.
2. `_check_for_updates(false)` meminta `GET https://api.github.com/repos/wahyunawaf-ux/Game/releases/latest` dengan header `Accept: application/vnd.github+json` dan `User-Agent: Frostbound3D-Updater/5.4`, timeout 10 detik, lewat satu node `HTTPRequest` yang dibuat lazy.
3. Response JSON diparsing di `_on_update_request_completed`:
   - Versi dari `tag_name` (format `frostbound3d-vX.Y`) dibandingkan dengan versi berjalan (`_current_version_name()`).
   - Bila lebih baru: panel **Update** dibuka otomatis dari main menu, atau notifikasi muncul bila sedang gameplay. Panel menampilkan versi lama vs baru, catatan rilis (maks 1200 karakter), tombol **Unduh Pembaruan** (`OS.shell_open` ke `browser_download_url` aset APK), **Periksa Pembaruan**, dan **Nanti Saja**.
   - Bila sama/lebih lama: status `up_to_date`; bila pengecekan manual dari Settings, pengguna dinotifikasi.
   - Bila error/offline/JSON tidak valid: status `failed`, tanpa memblokir permainan; manual check menampilkan pesan gagal yang terlokalisasi.
4. Dari **Settings** pengguna dapat sewaktu-waktu:
   - Toggle **Periksa Pembaruan Otomatis: ON/OFF** (tersimpan di `settings.cfg` sebagai `auto_update_check`, default ON);
   - Tombol **Periksa Pembaruan** untuk cek manual;
   - Baris status di badan panel Settings (`Pembaruan: …` / `Update: …`);
   - Tombol unduh langsung bila update ditemukan sesi ini.
5. Tombol kembali dari panel update kembali ke asal yang benar: Settings bila dibuka dari sana, main menu bila dari menu utama.

## Versi: sumber kebenaran

Urutan prioritas di `_current_version_name()`:

1. `ProjectSettings` `application/config/version` (`project.godot`, saat ini `5.4.1`), bila tidak kosong;

> Catatan: APK yang sudah dirilis sebagai `5.4` **belum** memiliki updater — rilis `5.4.1` adalah build pertama yang memuatnya, sehingga pemain dengan 5.4 harus memasang 5.4.1 ini secara manual satu kali.
2. Konstanta `GAME_VERSION_NAME`/`GAME_VERSION_CODE` di `main.gd`.

Perbandingan memakai bagian numerik nama versi (`_version_parts_from_tag` + `_is_newer_version`, dibandingkan berdampingan per komponen, komponen hilang dianggap 0). Tag tanpa awalan `frostbound3d-v` juga diterima selama format akhirnya `vX.Y...`.

## Checklist untuk update berikutnya (pengembang)

1. Bump **ketiga** tempat secara konsisten:
   - `main.gd`: `GAME_VERSION_NAME` + `GAME_VERSION_CODE`
   - `project.godot`: `config/version`
   - `export_presets.cfg`: `version/name` + `version/code` pada **kedua** preset Android
2. Jalankan parser + smoke test (`tests/smoke_test.gd` kini mencakup logika parsing/pembanding versi + pemilih aset APK beserta check versi saat ini harus sinkron).
3. Export APK, tanda tangani, verifikasi `apksigner`.
4. Push branch, lalu buat GitHub Release dengan tag mengikuti pola `frostbound3d-vX.Y` dan lampirkan aset APK (nama mengandung `Frostbound` dan berakhiran `.apk` dipilih oleh `_pick_update_asset_url`; hindari kata `debug` pada nama aset utama agar tidak tertukar dengan aset lain).
5. Client lama otomatis mendeteksi pada start sesi berikutnya selama setting auto-check aktif; pengguna mengunduh dan memasang APK secara manual dari browser.

## Batasan yang disadari

- Perbandingan hanya berdasarkan **nama versi** dari tag (mis. `5.4`); `versionCode` Android lokal tidak dibandingkan lintas jaringan karena tag rilis tidak membawa code. Penomoran rilis wajib monoton naik.
- GitHub API tanpa autentikasi memiliki rate limit per IP; kegagalan pada cek otomatis bersifat senyap (hanya status `failed` di Settings bila dilihat), tidak mengganggu gameplay.
- Tidak ada unduhan latar belakang di dalam game dan tidak ada instalasi otomatis — memang tidak tersedia aman di Android dari dalam aplikasi; tombol unduh membuka browser.
- Cek otomatis hanya dari main menu; pemain yang langsung lanjut bermain tidak diganggu panel sampai kembali ke menu/membuka Settings.
- Android memakai jalur GDScript fallback untuk Rust seperti sebelumnya; sistem update tidak bergantung pada GDExtension.

## Bukti pengujian

- `tests/_probe_update_check.gd`: respons tiruan v9.9 membuka panel dan tombol kembali berfungsi; respons versi berjalan terdeteksi up-to-date; cek jaringan nyata ke `releases/latest` selesai dengan benar.
- `tests/smoke_test.gd`: **225/225 PASS** (termasuk 8 check logika update baru).
- Parser Godot bersih; `tests/module_evidence_check.py` 200/200; `tests/fidelity_check.py` 86/100.
- Screenshot panel Settings + panel Update (EN dan ID) dihasilkan oleh probe rendering di `/data/tmp/opencode/shots_update/` (`SHOT_OK`); inspeksi piksel oleh model ini tidak dapat dilakukan dan hasil visual pada perangkat fisik tetap **NOT VERIFIED**.
- Export Android uji dengan kode baru: **berhasil**, `aapt` melaporkan `versionName 5.4 / versionCode 89`, `apksigner verify` PASS; artefak uji sementara telah dihapus dan APK rilis yang sudah diterbitkan tidak ditimpa oleh pekerjaan ini.
