# Campaign 5H Spec — pemetaan ke quest aktual

Target pacing dokumen (5 bab × ~60 mnt) adalah **sasaran desain**, bukan
klaim terverifikasi. Rantai utama aktual (`_check_quests`) diperpanjang
menjadi susunan berikut — setiap transisi tersimpan (`quest_index` di save):

| Bab | Stage | Objective (aktual) | Sistem yang diperkenalkan |
|---|---|---|---|
| 1 Arrival | 0 | Bangun campfire (3 wood + 2 stone) | Kontrol, gather, craft, shelter awal |
| 2 Tracks in the Pines | 1 | Temukan recording di Bone Cave | Eksplorasi, kompas, peta, bahaya gua |
| 3 Frozen Waters | 2 | Kembali ke radio Glade + perbaiki | Utilitas shelter, rute danau/gua, sinyal |
| 4 Storm Signal | 3 | Bangun shelter + selamatkan 1 badai | Persiapan badai, manajemen shelter |
| 5 The Long Night | 4 | Perbaiki Radio Tower → sinyal akhir (win) | Multi-objective penutup |

Side content yang sudah ada dan mengisi durasi tanpa memaksa grind:
bounty harian, codex penemuan, achievements, merchant, quest pengumpulan
tower radio (5 scrap), eksplorasi zona opsional (Nomad Camp), berburu
ore/blueprint/treasure, dan taming rubah.

Aturan anti-grind yang diterapkan: setiap stage hanya menuntut satu
tindakan bermakna (bangun/pulihkan/selamatkan), bukan pengulangan jumlah
item yang sama; stage tidak bisa terlewat diam-diam (progress tersimpan);
objective opsional (bounty/codex) tidak mengunci story.

Yang belum terverifikasi: durasi 5 jam oleh tester, pacing per bab, dan
cutscene penutup bab (cutscene pembuka saja yang diimplementasikan di
gelombang ini — lihat #35 di MASTER_IMPLEMENTATION_PLAN).
