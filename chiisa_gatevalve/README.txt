CHIISA GATE VALVE v0.1.1
=======================

Generator gate valve untuk SketchUp (Extensions > Chiisa Gate Valve).

SUMBER DATA
-----------
Katalog KITZ / Kitazawa "PN16 Ductile Iron Rising Stem Gate Valve",
Fig. FG16F, halaman 4.

Terverifikasi dari katalog (9 ukuran, DN50-DN300):
  L  face-to-face (EN 558 seri 14)
  D1 OD flange (EN 1092-1 PN16)
  C  bolt circle
  D  diameter muka gasket (raised face, nilai DIN 2501-1)
  t  tebal flange
  f  tinggi raised face
  n  jumlah lubang baut
  hl diameter lubang baut
  D0 OD handwheel
  H  tinggi total

Contoh DN100: L 190, D1 220, C 180, D 156, t 17, f 2, 8 x 19,
D0 200, H 385.

ASUMSI (tidak ada di katalog)
-----------------------------
1. Profil bodi: radius belly 0,72 x radius flange (minimum 10% DN di atas
   bore), tebal dinding 8 mm atau 4,5% DN, rongga dalam 18% L dari tiap muka.
2. Leher bodi (boss coran di bawah flange bonnet) 0,215 x D1, silinder.
   Di atas flange bonnet lehernya KERUCUT: diameter di pangkal = diameter
   leher bodi, menyempit ke TEPAT SETENGAHNYA di ujung atas (aturan user
   2026-11-26). Stuffing box 0,62 x leher bodi, gland 0,72 x leher bodi,
   flange bonnet 0,36 x D1.
3. Tebal flange bonnet 6% D1 (minimum 14 mm); baut bonnet 4 buah sampai
   DN150, 8 buah di atasnya (katalog hanya menulis "1S").
4. Diameter stem 0,075 DN + 3 mm (minimum 16 mm). Panjang stem: dari dalam
   bodi sampai puncak, H dianggap posisi TERTUTUP (katalog tidak memberi H1).
5. Handwheel: 3 spoke, tebal 4,2% H, hub 0,115 D0.
6. Disc dimodelkan sebagai gate tertutup di dalam rongga (tidak terlihat
   dari luar, hanya tampak kalau melihat ke dalam lubang).
7. Seat ring (2 buah di bodi + 2 di disc) TIDAK dimodelkan - tidak terlihat
   saat valve tertutup.

MASSA
-----
Katalog tidak mencantumkan berat, jadi massa = volume mesh x massa jenis
(ductile iron 7,10; stem 7,85; handwheel 7,20; stem nut 8,50). Angkanya
cenderung 10-30% lebih tinggi dari valve asli karena bodi dan bonnet
dimodelkan sebagai casting pejal yang disederhanakan, bukan coran berongga
sempurna. Label di atribut: "perkiraan".

BATAS
-----
- Layout / visualisasi, BUKAN gambar manufaktur.
- Hanya PN16, hanya rising stem, hanya DN50-DN300 (sesuai halaman ini).
- Tidak ada yoke, tidak ada bypass, tidak ada drain plug.
- Dimensi yang dipakai adalah angka katalog apa adanya; lubang baut 19/23/28
  sekitar 1 mm lebih besar dari EN 1092-1 (18/22/26) - itu memang angka
  katalog Kitazawa.

CARA PAKAI
----------
1. Extensions > Chiisa Gate Valve > Buat Gate Valve...
2. Pilih DN, klik Buat Gate Valve.
3. Komponen jadi: "GV DN100 PN16", 11 group, atribut chiisa_gatevalve/*.

FILE
----
chiisa_gatevalve.rb            loader extension
chiisa_gatevalve/data.rb       tabel katalog 9 ukuran + warna/massa jenis
chiisa_gatevalve/geom.rb       primitif mesh (revolve, cylinder, box, pelat)
chiisa_gatevalve/plate_data.rb topologi pelat flange berlubang (keyhole)
chiisa_gatevalve/builder.rb    perakitan valve
chiisa_gatevalve/main.rb       menu, toolbar, pembuatan komponen
chiisa_gatevalve/dialog.rb     panel pemilihan ukuran
chiisa_gatevalve/icons/        ikon toolbar 24/32 px

UJI
---
Headless (tanpa SketchUp):
  ruby _test/test_builder.rb   91 uji
  ruby _test/test_main.rb      47 uji

Yang diperiksa test_builder: tabel data.rb vs salinan katalog yang diketik
ulang, L/D1/H persis di mesh, radius flange dan bore, volume pelat flange
vs rumus analitik (toleransi 0,25% karena poligon 56 sisi), tiap group
tertutup (setiap sisi dipakai tepat 2 kali), jumlah face < 6000.

Di SketchUp: Extensions > Chiisa Gate Valve > Self Test.

PERUBAHAN
---------
0.1.1 (2026-11-26)
- Leher di atas flange bonnet sekarang KERUCUT, bukan silinder bertingkat:
  diameter pangkal = diameter leher bodi (0,215 D1), ujung atas tepat
  setengahnya. Stuffing box, gland, dan baut gland ikut menyesuaikan.
- Efek samping: massa turun (DN300 150 -> 130 kg, DN100 20,9 -> 19,4 kg)
  karena bonnet jauh lebih ramping.

0.1.0 (2026-11-26)
- Rilis pertama: FG16F DN50-DN300, 11 group, tanpa boolean.
