# encoding: UTF-8
# Menu, toolbar, dan pembuatan komponen gate valve FG16F.

require 'sketchup.rb'
dir = File.dirname(__FILE__)
require File.join(dir, 'data')
require File.join(dir, 'plate_data')
require File.join(dir, 'geom')
require File.join(dir, 'builder')
require File.join(dir, 'dialog')

module Chiisa
  module GateValve
    VERSION = '0.1.1' unless defined?(VERSION)

    module_function

    def generate(dn)
      dn = dn.to_i
      data = Builder.build(dn)
      name = "GV DN#{dn} PN16"
      place(name, "Chiisa Gate Valve DN#{dn} PN16", data,
            format('Gate valve DN%d PN16 dibuat: %d face, %.2f kg (perkiraan)',
                   dn, data[:polys].length, data[:mass]))
    end

    def place(name, op_name, data, message)
      model = Sketchup.active_model
      model.start_operation(op_name, true)
      begin
        cdef = definition_for(model, name, data)
        inst = model.active_entities.add_instance(cdef, ::Geom::Transformation.new)
        model.selection.clear
        model.selection.add(inst)
        model.commit_operation
      rescue StandardError => e
        model.abort_operation
        raise e
      end
      model.active_view.zoom_extents
      { :ok => true, :dn => data[:dn], :name => name,
        :mass => data[:mass], :message => message }
    end

    def definition_for(model, name, data)
      defs = model.definitions
      existing = defs[name]
      if existing
        return existing if existing.count_used_instances > 0
        defs.remove(existing)
      end
      cdef = defs.add(name)
      data[:groups].each do |g|
        grp = cdef.entities.add_group
        grp.name = g[:name].split('_').map { |s| s.capitalize }.join(' ')
        mesh = ::Geom::PolygonMesh.new(g[:count], data[:polys].length)
        base = g[:start]
        # SketchUp menggabungkan titik berimpit (< 0,0254 mm). Pakai index
        # yang dikembalikan add_point, jangan asumsi urutan.
        index_map = Array.new(g[:count])
        g[:count].times do |i|
          v = data[:verts][base + i]
          index_map[i] = mesh.add_point(
            ::Geom::Point3d.new(v[0].mm, v[1].mm, v[2].mm)
          )
        end
        data[:polys].each do |fc|
          next unless fc[0] >= base && fc[0] < base + g[:count]
          idx = fc.map { |i| index_map[i - base] }
          if idx.any? { |q| q.to_i <= 0 }
            raise "titik tidak masuk mesh di #{g[:name]}: #{fc.inspect}"
          end
          ok = mesh.add_polygon(*idx)
          raise "add_polygon gagal di #{g[:name]}" if ok.to_i.zero?
        end
        grp.entities.add_faces_from_mesh(mesh, ::Geom::PolygonMesh::AUTO_SOFTEN)
        grp.material = material_for(model, g)
      end
      p = data[:meta]
      attr = 'chiisa_gatevalve'
      cdef.set_attribute(attr, 'part', name)
      cdef.set_attribute(attr, 'type', 'gate rising stem, metal seated')
      cdef.set_attribute(attr, 'standard',
                         'KITZ Fig. FG16F, EN 1092-1 PN16, EN 558-1 series 14')
      cdef.set_attribute(attr, 'dn', data[:dn])
      cdef.set_attribute(attr, 'bore_mm', data[:dn])
      cdef.set_attribute(attr, 'face_to_face_mm', p[:l])
      cdef.set_attribute(attr, 'flange_od_mm', p[:d1])
      cdef.set_attribute(attr, 'flange_bcd_mm', p[:c])
      cdef.set_attribute(attr, 'gasket_face_mm', p[:d])
      cdef.set_attribute(attr, 'flange_thick_mm', p[:t])
      cdef.set_attribute(attr, 'bolts', format('%d x %d', p[:n], p[:hl]))
      cdef.set_attribute(attr, 'handwheel_mm', p[:d0])
      cdef.set_attribute(attr, 'height_mm', p[:h])
      cdef.set_attribute(attr, 'mass_kg', data[:mass].round(3))
      cdef.set_attribute(attr, 'mass_note', 'perkiraan (katalog tidak memberi massa)')
      cdef.set_attribute(attr, 'version', VERSION)
      cdef
    end

    def material_for(model, g)
      name = "Chiisa Gate Valve #{g[:name].split('_').map { |s| s.capitalize }.join(' ')}"
      mat = model.materials[name] || model.materials.add(name)
      c = g[:color]
      mat.color = Sketchup::Color.new(c[0], c[1], c[2])
      mat
    end

    # Uji cepat di dalam SketchUp: dimensi katalog vs mesh.
    def self_test
      lines = []
      good = 0
      bad = 0
      SIZES.keys.sort.each do |dn|
        p = SIZES[dn]
        begin
          data = Builder.build(dn)
          flo, fhi = Builder.bbox(data, %w[flange_in flange_out])
          lo, hi = Builder.bbox(data)
          xlen = fhi[0] - flo[0]
          ylen = hi[1] - lo[1]
          zlen = hi[2] - lo[2]
          plate = data[:groups].find { |g| g[:name] == 'flange_out' }
          v_expect = (Math::PI * ((p[:d1] / 2.0)**2 - (dn / 2.0)**2) -
                      p[:n] * Math::PI * (p[:hl] / 2.0)**2) * (p[:t] - p[:f])
          verr = (plate[:volume] - v_expect).abs / v_expect * 100.0
          ok = (xlen - p[:l]).abs < 0.01 &&
               (ylen - p[:d1]).abs < 0.01 &&
               (zlen - p[:h]).abs < 0.01 &&
               verr < 1.0 && data[:mass] > 0.0
          ok ? good += 1 : bad += 1
          lines << format('%s DN%-3d  L %6.1f/%3d  D1 %6.1f/%3d  H %6.1f/%3d  %6.2f kg',
                          ok ? 'OK ' : 'BAD', dn, xlen, p[:l], ylen, p[:d1],
                          zlen, p[:h], data[:mass])
        rescue StandardError => e
          bad += 1
          lines << "BAD DN#{dn} - #{e.class}: #{e.message}"
        end
      end
      UI.messagebox("Chiisa Gate Valve #{VERSION} - Self Test\n" \
                    "#{good} lulus, #{bad} gagal\n\n" + lines.join("\n"))
    end

    def about
      UI.messagebox("Chiisa Gate Valve #{VERSION}\n\n" \
                    "Gate valve PN16 rising stem, KITZ Fig. FG16F.\n" \
                    "DN50-DN300, flange EN 1092-1 PN16, muka-ke-muka " \
                    "EN 558 seri 14.\n\n" \
                    'Dimensi L, D1, C, D, t, f, n-oh, D0, H diambil dari ' \
                    'katalog. Profil bodi, bonnet, stem, dan handwheel ' \
                    'adalah aproksimasi proporsional. Massa perkiraan ' \
                    '(katalog tidak mencantumkan berat). Bukan gambar ' \
                    'manufaktur.')
    end
  end
end

unless file_loaded?(__FILE__)
  icon_dir = File.join(File.dirname(__FILE__), 'icons')

  cmd = UI::Command.new('Chiisa Gate Valve') { Chiisa::GateValve::Dialog.show }
  cmd.menu_text = 'Buat Gate Valve...'
  cmd.tooltip = 'Buat gate valve KITZ FG16F PN16'
  cmd.status_bar_text = 'Buat gate valve rising stem DN50-DN300'
  cmd.small_icon = File.join(icon_dir, 'gatevalve24.png')
  cmd.large_icon = File.join(icon_dir, 'gatevalve32.png')

  begin
    tb = UI::Toolbar.new('Chiisa Gate Valve')
    tb.add_item(cmd)
    tb.restore
    tb.show
  rescue StandardError => e
    puts "Chiisa Gate Valve: toolbar gagal (#{e.message}), menu tetap dipasang."
  end

  menu = UI.menu('Extensions')
  sub = menu.add_submenu('Chiisa Gate Valve')
  sub.add_item('Buat Gate Valve...') { Chiisa::GateValve::Dialog.show }
  sub.add_item('Self Test') { Chiisa::GateValve.self_test }
  sub.add_item('Tentang') { Chiisa::GateValve.about }

  file_loaded(__FILE__)
end
