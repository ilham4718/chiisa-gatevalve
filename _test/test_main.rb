# encoding: UTF-8
# Uji headless main.rb (pembuatan komponen) + isi dialog.
# Jalankan: ruby test_main.rb
$LOAD_PATH.unshift(File.join(__dir__, 'stub_lib'))
require 'sketchup'

SRC = File.expand_path('../chiisa_gatevalve', __dir__)
require File.join(SRC, 'main')

C = Chiisa::GateValve
$pass = 0
$fail = 0

def ok(name, cond, detail = '')
  if cond
    $pass += 1
    puts format('  ok   %-44s %s', name, detail)
  else
    $fail += 1
    puts format('  FAIL %-44s %s', name, detail)
  end
end

model = Sketchup.active_model

puts '== generate DN200 =='
res = C.generate(200)
ok('generate mengembalikan hasil', res.is_a?(Hash) && res[:ok])
ok('operasi di-commit', model.ops.include?([:commit]))
ok('tidak ada abort', !model.ops.include?([:abort]))
ok('definisi komponen dibuat', model.definitions.list.length == 1,
   model.definitions.list.map(&:name).inspect)

cdef = model.definitions['GV DN200 PN16']
ok('nama definisi', !cdef.nil?)
ok('jumlah bagian 11', cdef.entities.groups.length == 11,
   cdef.entities.groups.length.to_s)
ok('semua bagian bernama',
   cdef.entities.groups.all? { |g| g.name && !g.name.empty? },
   cdef.entities.groups.map(&:name).inspect)
ok('semua bagian bermaterial',
   cdef.entities.groups.all? { |g| !g.material.nil? })

a = 'chiisa_gatevalve'
ok('atribut dn', cdef.get_attribute(a, 'dn') == 200)
ok('atribut face-to-face', cdef.get_attribute(a, 'face_to_face_mm') == 230)
ok('atribut flange OD', cdef.get_attribute(a, 'flange_od_mm') == 340)
ok('atribut bolt circle', cdef.get_attribute(a, 'flange_bcd_mm') == 295)
ok('atribut muka gasket', cdef.get_attribute(a, 'gasket_face_mm') == 266)
ok('atribut tebal flange', cdef.get_attribute(a, 'flange_thick_mm') == 21)
ok('atribut baut', cdef.get_attribute(a, 'bolts') == '12 x 23')
ok('atribut handwheel', cdef.get_attribute(a, 'handwheel_mm') == 250)
ok('atribut tinggi', cdef.get_attribute(a, 'height_mm') == 683)
ok('atribut tipe', cdef.get_attribute(a, 'type').to_s.include?('rising stem'))
ok('atribut standar', cdef.get_attribute(a, 'standard').to_s.include?('FG16F'))
ok('atribut versi', cdef.get_attribute(a, 'version') == '0.1.1')
ok('atribut catatan massa',
   cdef.get_attribute(a, 'mass_note').to_s.include?('perkiraan'))

m = cdef.get_attribute(a, 'mass_kg')
expect = C::Builder.build(200)[:mass].round(3)
ok('massa = hasil builder', m == expect, "#{m} vs #{expect}")
ok('instance ditambahkan', model.active_entities.instances.length == 1)
ok('instance terseleksi', model.selection.items.length == 1)

puts "\n== generate ulang (pakai definisi yang sama) =="
C.generate(200)
ok('definisi tidak dobel', model.definitions.list.length == 1,
   model.definitions.list.length.to_s)
ok('instance jadi 2', model.active_entities.instances.length == 2)

puts "\n== ukuran lain ==\n"
C.generate(50)
d50 = model.definitions['GV DN50 PN16']
ok('DN50 dibuat', !d50.nil?)
ok('DN50 face-to-face 150',
   d50.get_attribute(a, 'face_to_face_mm') == 150)
ok('DN50 flange OD 165', d50.get_attribute(a, 'flange_od_mm') == 165)
ok('DN50 tinggi 254', d50.get_attribute(a, 'height_mm') == 254)
ok('DN50 baut 4 x 19', d50.get_attribute(a, 'bolts') == '4 x 19')

puts "\n== isi dialog =="
html = C::Dialog.html
ok('ada judul', html.include?('Gate Valve'))
ok('ada dropdown', html.include?("id=\"dn\""))
ok('ada 9 ukuran di JSON',
   html.scan(/"dn":/).length == 9, html.scan(/"dn":/).length.to_s)
ok('ada tombol buat', html.include?('Buat Gate Valve'))
ok('callback generate', html.include?('sketchup.gatevalve_generate'))
ok('callback close', html.include?('sketchup.gatevalve_close'))
ok('ada peringatan massa', html.include?('perkiraan'))

puts "\n== template ukuran =="
C::SIZES.keys.sort.each do |dn|
  d = C::Builder.build(dn)
  name = "GV DN#{dn} PN16"
  C.generate(dn)
  cd = model.definitions[name]
  ok("DN#{dn} definisi + atribut",
     !cd.nil? && cd.get_attribute(a, 'dn') == dn &&
     cd.entities.groups.length == 11,
     cd.nil? ? 'nil' : "#{cd.entities.groups.length} grup, " \
                       "#{cd.get_attribute(a, 'mass_kg')} kg")
end

puts
puts 'HASIL: ' + $pass.to_s + ' lulus, ' + $fail.to_s + ' gagal'
exit($fail.zero? ? 0 : 1)
