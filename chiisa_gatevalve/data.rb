# encoding: UTF-8
# Tabel katalog KITZ / Kitazawa "PN16 Ductile Iron Rising Stem Gate Valve",
# Fig. FG16F, halaman 4. Semua ukuran dalam mm.
#
# Kolom katalog: L  = face-to-face (EN 558 seri 14)
#                d1 = OD flange (EN 1092-1 PN16)
#                c  = bolt circle
#                d  = diameter muka gasket (raised face) -- DIN 2501-1
#                t  = tebal flange
#                f  = tinggi raised face
#                n  = jumlah lubang baut
#                hl = diameter lubang baut
#                d0 = OD handwheel
#                h  = tinggi total (satu angka saja; katalog tidak memberi H1)
#
# Nilai di bawah ini dibaca langsung dari tabel katalog, tanpa koreksi.
# Yang TIDAK ada di katalog (profil bodi, bonnet, stem, handwheel) dihitung
# di builder.rb dan ditandai ASUMSI.

module Chiisa
  module GateValve
    SIZES = {
      50  => { :l => 150, :d1 => 165, :c => 125, :d => 99,  :t => 16, :f => 2,
               :n => 4,  :hl => 19, :d0 => 160, :h => 254 },
      65  => { :l => 170, :d1 => 185, :c => 145, :d => 118, :t => 16, :f => 2,
               :n => 4,  :hl => 19, :d0 => 160, :h => 294 },
      80  => { :l => 180, :d1 => 200, :c => 160, :d => 132, :t => 17, :f => 2,
               :n => 8,  :hl => 19, :d0 => 160, :h => 331 },
      100 => { :l => 190, :d1 => 220, :c => 180, :d => 156, :t => 17, :f => 2,
               :n => 8,  :hl => 19, :d0 => 200, :h => 385 },
      125 => { :l => 200, :d1 => 250, :c => 210, :d => 184, :t => 18, :f => 3,
               :n => 8,  :hl => 19, :d0 => 200, :h => 457 },
      150 => { :l => 210, :d1 => 285, :c => 240, :d => 211, :t => 20, :f => 3,
               :n => 8,  :hl => 23, :d0 => 250, :h => 545 },
      200 => { :l => 230, :d1 => 340, :c => 295, :d => 266, :t => 21, :f => 3,
               :n => 12, :hl => 23, :d0 => 250, :h => 683 },
      250 => { :l => 250, :d1 => 405, :c => 355, :d => 319, :t => 23, :f => 3,
               :n => 12, :hl => 28, :d0 => 320, :h => 823 },
      300 => { :l => 270, :d1 => 460, :c => 410, :d => 370, :t => 24, :f => 4,
               :n => 12, :hl => 28, :d0 => 320, :h => 952 }
    }

    # Bahan per bagian (massa jenis g/cm3, warna tampilan).
    DENSITY = {
      'body'         => 7.10,   # ductile iron
      'flange_in'    => 7.10,
      'flange_out'   => 7.10,
      'bonnet'       => 7.10,
      'bonnet_flange' => 7.10,
      'disc'         => 7.10,
      'gland'        => 7.10,
      'gland_pack'   => 1.60,   # graphite
      'stem'         => 7.85,   # stainless
      'handwheel'    => 7.20,   # cast iron
      'stem_nut'     => 8.50,   # cast brass
      'wheel_nut'    => 7.10,
      'bolts'        => 7.85,
      'gasket'       => 1.60
    }

    COLORS = {
      'body'          => [122, 126, 130],
      'flange_in'     => [110, 114, 118],
      'flange_out'    => [110, 114, 118],
      'bonnet'        => [122, 126, 130],
      'bonnet_flange' => [110, 114, 118],
      'disc'          => [150, 150, 150],
      'gland'         => [122, 126, 130],
      'gland_pack'    => [70, 70, 70],
      'stem'          => [190, 195, 200],
      'handwheel'     => [80, 84, 88],
      'stem_nut'      => [176, 141, 87],
      'wheel_nut'     => [150, 154, 158],
      'bolts'         => [140, 145, 150],
      'gasket'        => [60, 60, 60]
    }
  end
end
