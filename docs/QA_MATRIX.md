# QA Matrix — hasil terukur (diperbarui per gelombang)

| Area | Skenario | Hasil | Bukti |
|---|---|---|---|
| Project/build | Parser + import check | PASS | editor --quit bersih |
| | Smoke test perilaku | PASS | 201/203 checks (bertambah per gelombang) |
| | Module evidence audit | PASS | 200/200 token per modul |
| | Fidelity checker | PASS | 86/100 |
| Lobby/loading | Menu→solo mulai | PASS (smoke: flow funcs) | screenshot menu |
| | Host/join LAN + ready/start | PARTIAL | loopback dua proses v4.x; dua HP fisik NOT VERIFIED |
| UI responsive | 960x540 PC/mobile screenshot | PASS | hud-pc/mobile/night |
| | 20:9 / tablet | NOT VERIFIED | layout dari viewport, belum diuji rasio lain |
| Touch input | Joystick + swipe + tombol | PARTIAL | ownership gesture via exclusion rect; uji dua jari di HP belum |
| Performance | Draw calls segmen identik | PASS (relatif) | 2318 → 446 (−81%) |
| | FPS HP low-end fisik | NOT VERIFIED | menunggu laporan pemilik (counter HUD terpasang) |
| Movement/physics | Jalan/berhenti/lereng | PARTIAL | smoke (ground follow, obstacle); lintasan 60 dtk di HP belum |
| World/vegetation | MultiMesh, variasi pohon | PARTIAL | screenshot vista; pohon mati ditambah |
| Weather/time | Siang/malam/badai, salju sore | PASS (VM) | screenshot night + smoke |
| Survival HUD | Nilai = data gameplay | PASS | smoke (warna HP, °C, jam dari sumber game yang sama) |
| Inventory | Slot kosong di awal, pickup mengisi | PASS | smoke hotbar counts |
| Map/mission | World map buka/tutup/zoom/pan | PASS (smoke+shot) | panel worldmap |
| Multiplayer | Host/client snapshot, chest seq, revive, reconnect | PARTIAL | loopback dua proses; 2 HP fisik NOT VERIFIED |
| Localization/audio | Ganti ID/EN tanpa restart (string inti) | PARTIAL | _tr untuk string inti; sisanya hardcoded (tercatat) |
| Campaign/cutscene | Save per stage; skip cutscene | PARTIAL | save quest_index; cutscene pembuka bisa di-skip |

Definition of Done dokumen spec: fitur hanya PASS bila implementasi +
parser/build + uji perilaku + bukti visual + dokumentasi tersedia.
Status "belum diverifikasi di perangkat fisik" tetap dipakai untuk
FPS HP, LAN dua perangkat, dan rasio layar non-16:9.
