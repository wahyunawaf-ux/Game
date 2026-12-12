# World & Environment Spec — status aktual

- **Terrain:** `ground_y()` analitik (lapisan sine besar/kecil + bump zona),
  mesh 176 m dengan jalur tanah antar-zona (path_pairs mengikuti koordinat
  zona baru), heightmap fisik 177x177 dari fungsi yang sama — visual dan
  collision tidak bisa berlubang berbeda.
- **Collision (P0 #14):** obstacle lingkaran untuk pohon (multimesh & zona),
  batu, gunung, menara skyline dalam batas map, sudut kabin, pohon tumbang,
  dan prop besar; pemain/anjing/musuh digerakkan analitis di atas
  `ground_y` + resolusi obstacle, jadi tidak jatuh menembus tanah.
  Batas map ditegakkan clamp `WORLD_HALF`.
- **Vegetasi:** pinus scenery = MultiMesh (3 part + variasi warna per
  instans); ditambah varian pohon mati (tanpa tier) dan semak untuk
  siluet berbeda, penempatan seeded per area.
- **Jejak kaki:** spawn bergantian kiri/kanan mengikuti fase langkah
  (`walk_phase`), ukuran menurut sprint, dibatasi 70 jejak + fade alami
  dari sistem footprint yang ada.
- **Angin:** arah `wind_angle` global menggerakkan salju dan goyangan
  pohon individual di zona; pohon multimesh statis (sway per-instans
  tidak dilakukan demi performa — dicatat sebagai batasan).
- **Cuaca/salju:** intensitas partikel salju mengikuti cuaca dan naik
  bertahap saat sore→malam (16:00–19:00), turun di preset low.
- **Matahari/bayangan:** satu jam game (`time_hours`) menggerakkan
  rotasi/warna/energi matahari, langit, ambient, exposure, moonlight,
  dan fog secara kontinu per frame — tanpa teleport.
- **Props di jalan:** placement menghormati koridor awal dan jarak ke
  objek penting (`_is_clear_spot`, `_in_start_corridor`); debris
  sengaja hanya di area reruntuhan, bukan di jalur utama.
