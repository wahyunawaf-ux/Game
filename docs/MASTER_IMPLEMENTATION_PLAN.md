# Master Implementation Plan — Frostbound 3D (35-requirement spec, 2026-12-11)

Baseline: source v4.2/v4.3 (Godot 4.3, monolith `main.gd`, 960x540).
Urutan mengikuti spec: audit → blocker → UI/UX → dunia → gameplay panjang →
lokalisasi/audio → release. Status jujur per kebutuhan (PASS = bukti
perilaku+screenshot ada, PARTIAL = sebagian, NOT IMPL, NOT VERIFIED).

| # | Kebutuhan | Status | Bukti / catatan |
|---|---|---|---|
| 01 | Lobby (menu utama terpisah) | PARTIAL→diimplementasikan gelombang ini | Main menu + lobby panel (host/join/ready/start) — lihat UI_UX_SPEC; LAN dua perangkat NOT VERIFIED |
| 02 | Loading screen | PARTIAL→diimplementasikan | Overlay fase nyata per langkah build world (bukan animasi pura-pura); cancel tidak tersedia |
| 03 | Gerakan smooth | PARTIAL | Velocity lerp, camera lerp, slope analytic ground_y, xfade animasi terukur (A/B 5.51→0.017 frame pertama); tes lereng 60 dtk di HP belum |
| 04 | Lag | PARTIAL | Draw calls 2318→~446 terukur; FPS HP fisik belum (counter HUD dipasang, menunggu laporan pemilik) |
| 05 | Tombol kanan ikon saja | diimplementasikan | Tombol aksi glyph ikon prosedural di tepi kanan |
| 06 | Area gameplay sempit | PARTIAL | Layout safe-area + _layout_hud; uji rasio 20:9 belum |
| 07 | Diamond terlalu besar | diimplementasikan | Dikecilkan ~15% via hud_scale |
| 08 | Diamond bertumpuk | diimplementasikan | Spacing dihitung ulang di _layout_hud, tanpa overlap di screenshot |
| 09 | Toolbar atas | diimplementasikan | Jam kecil kanan, tombol sistem ikon (≡ ◎ ◆) |
| 10 | World Map bisa dibuka | diimplementasikan | Panel peta penuh dengan pan/zoom/reset/close + marker |
| 11 | Settings berkelompok | diimplementasikan (inti) | Grup Display/Graphics/Audio/Controls/Gameplay/Aksesibilitas + Apply/Reset per grup |
| 12 | Minimap kanan tanpa border/MAP | diimplementasikan | Minimap ringkas tanpa label/border, tap membuka World Map |
| 13 | Misi kiri overlay | diimplementasikan | Tracker kiri transparan + pin/unpin |
| 14 | Collision holes | PARTIAL | Obstacle gunung/skyline/cabin ditambah; lintasan tebing lengkap belum |
| 15 | Bahasa ID/EN | PARTIAL | Framework _tr + terjemahan inti UI; string hardcoded lain menyusul (lihat UI_UX_SPEC) |
| 16 | Musik baru | PARTIAL | Musik generatif adaptif sudah ada (pad+combat); bus Music/SFX dipasang; tema menu/shelter belum terpisah |
| 17 | Jejak kaki | PARTIAL | Footprint dinamis ada; kini bergantian kiri/kanan mengikuti fase jalan |
| 18 | Pohon angin/sentuhan | PARTIAL | Sway pohon individual (zona) ada; sentuhan pemain belum |
| 19 | Variasi pohon | PARTIAL | Pinus multimesh + pohon zona individual; pohon mati multimesh ditambah |
| 20 | Hotbar kosong di awal | diimplementasikan | Ikon slot hanya tampil bila item dimiliki |
| 21 | Clutter di jalan | PARTIAL | Debris tetap di koridor; exclusion koridor awal dipertahankan |
| 22 | Jalan tidak generik | PARTIAL | Path_pairs diperluas mengikuti zona baru |
| 23 | Terrain bervariasi | PARTIAL | ground_y berlapis sine+zona; kurasi landmark belum |
| 24 | Campaign ~5 jam | PARTIAL | Rantai quest diperpanjang (spec di CAMPAIGN_5H_SPEC); pacing 5 jam NOT VERIFIED |
| 25 | Salju realistis | PARTIAL | Intensitas salju ikut cuaca+senja; multi-layer parsial |
| 26 | Salju sore→malam | diimplementasikan | Intensitas salju naik bertahap 16:00–19:00 |
| 27 | Bayangan matahari kontinu | PASS | Rotasi matahari per-frame dari jam yang sama (sudah ada) |
| 28 | Lobby/logo non-AI-ish | PARTIAL | Loading/menu memakai art dunia nyata + icon.png proyek |
| 20d | (lihat 20) | | |
| 29 | Area swipe kamera | PARTIAL | Kepemilikan gesture per titik sentuh (zona tombol dikecualikan) |
| 30 | Hewan lain | PARTIAL | Hare ditambah bila aset tersedia; rubah Pip dipertahankan |
| 31 | Efek darah non-grafis | PARTIAL | Vignette HP rendah sudah ada; toggle reduce-flashing mengaturnya |
| 32 | Diamond sinkron data | PASS | Smoke memeriksa warna HP & °C dari data gameplay yang sama |
| 33 | Downed/revive/respawn | PARTIAL→diimplementasikan | Solo: keputusan respawn di shelter/Glade; co-op: revive progresif (sudah ada) |
| 34 | Respawn di tenda/rumah | diimplementasikan | Tidur/berinteraksi di shelter mengklaim respawn; tersimpan |
| 35 | Cutscene | PARTIAL | Cutscene pembuka singkat (subtitle+skip, flag tersimpan); bab lain belum |

Dependency: 01/02/10/29 (pintu masuk game) sebelum 24/35 (konten panjang
bergantung save/state). 15/16 (lokalisasi/audio) paralel setelah UI stabil.
Detail: docs/UI_UX_SPEC.md, docs/WORLD_ENVIRONMENT_SPEC.md,
docs/CAMPAIGN_5H_SPEC.md, docs/QA_MATRIX.md, docs/ASSET_LICENSES.md.
