# encoding: UTF-8
# Uji headless Chiisa::GateValve::Builder.
# Jalankan: ruby test_builder.rb
#
# Yang diuji:
#  1. tabel data.rb sama dengan salinan independen dari katalog FG16F
#  2. dimensi katalog (L, D1, H) benar-benar muncul di mesh
#  3. volume pelat flange == rumus analitik (annulus - lubang + raised face)
#  4. tiap grup tertutup (setiap sisi dipakai tepat 2 kali) -> solid
#  5. jumlah face tetap rendah

D = File.join(File.dirname(File.expand_path(__FILE__)), '..', 'chiisa_gatevalve')
require File.join(D, 'data')
require File.join(D, 'plate_data')
require File.join(D, 'geom')
require File.join(D, 'builder')

C = Chiisa::GateValve
$pass = 0
$fail = 0

def ok(name, cond, detail = '')
  if cond
    $pass += 1
    puts format('  ok   %-46s %s', name, detail)
  else
    $fail += 1
    puts format('  FAIL %-46s %s', name, detail)
  end
end

# --- 1. tabel katalog (diketik ulang dari PDF, bukan dari data.rb) --------
CATALOG = {
  50  => [150, 165, 125, 99, 16, 2, 4, 19, 160, 254],
  65  => [170, 185, 145, 118, 16, 2, 4, 19, 160, 294],
  80  => [180, 200, 160, 132, 17, 2, 8, 19, 160, 331],
  100 => [190, 220, 180, 156, 17, 2, 8, 19, 200, 385],
  125 => [200, 250, 210, 184, 18, 3, 8, 19, 200, 457],
  150 => [210, 285, 240, 211, 20, 3, 8, 23, 250, 545],
  200 => [230, 340, 295, 266, 21, 3, 12, 23, 250, 683],
  250 => [250, 405, 355, 319, 23, 3, 12, 28, 320, 823],
  300 => [270, 460, 410, 370, 24, 4, 12, 28, 320, 952]
}

puts '== 1. tabel katalog =='
ok('jumlah ukuran 9', C::SIZES.keys.length == 9, C::SIZES.keys.inspect)
CATALOG.each do |dn, row|
  p = C::SIZES[dn]
  got = [p[:l], p[:d1], p[:c], p[:d], p[:t], p[:f], p[:n], p[:hl], p[:d0], p[:h]]
  ok("DN#{dn} sesuai katalog", got == row, got.inspect)
end

# --- 2..5 per ukuran ------------------------------------------------------
def edges_closed?(verts, polys)
  seen = Hash.new(0)
  polys.each do |fc|
    fc.each_index do |i|
      a = fc[i]
      b = fc[(i + 1) % fc.length]
      next if a == b
      key = a < b ? "#{a}_#{b}" : "#{b}_#{a}"
      seen[key] += 1
    end
  end
  bad = seen.reject { |_k, v| v == 2 }
  [bad.empty?, bad.length]
end

puts "\n== 2-5. geometri per ukuran =="
CATALOG.each_key do |dn|
  p = C::SIZES[dn]
  data = C::Builder.build(dn)
  flo, fhi = C::Builder.bbox(data, %w[flange_in flange_out])
  lo, hi = C::Builder.bbox(data)
  xlen = fhi[0] - flo[0]
  ylen = hi[1] - lo[1]
  zlen = hi[2] - lo[2]
  ok("DN#{dn} face-to-face = #{p[:l]}", (xlen - p[:l]).abs < 1.0e-6,
     xlen.round(3).to_s)
  ok("DN#{dn} lebar = D1 #{p[:d1]}", (ylen - p[:d1]).abs < 1.0e-6,
     ylen.round(3).to_s)
  ok("DN#{dn} tinggi = H #{p[:h]}", (zlen - p[:h]).abs < 1.0e-6,
     zlen.round(3).to_s)

  # radius terbesar pelat flange harus tepat D1/2
  rmax = 0.0
  rmin = 1.0e9
  data[:groups].each do |g|
    next unless %w[flange_in flange_out].include?(g[:name])
    base = g[:start]
    g[:count].times do |i|
      v = data[:verts][base + i]
      r = Math.hypot(v[1], v[2])
      rmax = r if r > rmax
      rmin = r if r < rmin
    end
  end
  ok("DN#{dn} radius luar flange = D1/2", (rmax - p[:d1] / 2.0).abs < 1.0e-6,
     rmax.round(3).to_s)
  ok("DN#{dn} radius bore flange = DN/2", (rmin - dn / 2.0).abs < 1.0e-6,
     rmin.round(3).to_s)

  # volume pelat + raised face vs analitik
  plate = data[:groups].find { |g| g[:name] == 'flange_out' }
  ro = p[:d1] / 2.0
  ri = dn / 2.0
  rg = p[:d] / 2.0
  rh = p[:hl] / 2.0
  v_expect = (Math::PI * (ro * ro - ri * ri) -
              p[:n] * Math::PI * rh * rh) * (p[:t] - p[:f]) +
             Math::PI * (rg * rg - ri * ri) * p[:f]
  # Toleransi 0,25%: mesh memakai poligon 56 sisi, sedangkan rumus memakai
  # lingkaran sejati (luas 56-gon = 0,21% lebih kecil dari lingkaran).
  err = ((plate[:volume] - v_expect) / v_expect * 100.0).abs
  ok("DN#{dn} volume flange == analitik", err < 0.25,
     format('%.3f%% (%.0f mm3)', err, plate[:volume]))

  # tiap grup harus tertutup
  bad_groups = []
  data[:groups].each do |g|
    base = g[:start]
    sf = []
    data[:polys].each do |fc|
      next unless fc[0] >= base && fc[0] < base + g[:count]
      sf << fc.map { |i| i - base }
    end
    closed, nbad = edges_closed?(data[:verts][base, g[:count]], sf)
    bad_groups << "#{g[:name]}(#{nbad})" unless closed
  end
  ok("DN#{dn} semua grup tertutup", bad_groups.empty?,
     bad_groups.empty? ? "#{data[:groups].length} grup" : bad_groups.join(' '))

  ok("DN#{dn} face < 6000", data[:polys].length < 6000,
     data[:polys].length.to_s)
  ok("DN#{dn} massa wajar", data[:mass] > 1.0 && data[:mass] < 900.0,
     format('%.2f kg', data[:mass]))
end

puts
puts 'HASIL: ' + $pass.to_s + ' lulus, ' + $fail.to_s + ' gagal'
exit($fail.zero? ? 0 : 1)
