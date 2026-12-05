# encoding: UTF-8
# Builder gate valve KITZ Fig. FG16F (PN16, rising stem, metal seated).
# Menghasilkan mesh murni dalam mm; tidak memakai API SketchUp.
#
# Sumbu: X = aliran (muka flange di x = +/- L/2), Z = atas.
# Z = 0 di sumbu pipa; titik terendah = OD flange (z = -D1/2), sama seperti
# cara katalog mengukur H.
#
# Semua bagian yang tidak ada di katalog dihitung dari proporsi (ASUMSI):
# profil bodi, leher, bonnet, stuffing box, stem, handwheel, jumlah baut.

module Chiisa
  module GateValve
    module Builder
      module_function

      def build(dn)
        dn = dn.to_i
        p = SIZES[dn]
        raise ArgumentError, "ukuran DN#{dn} tidak ada di katalog" if p.nil?

        l    = p[:l].to_f
        d1   = p[:d1].to_f
        cbc  = p[:c].to_f
        dgat = p[:d].to_f
        t    = p[:t].to_f
        f    = p[:f].to_f
        nh   = p[:n].to_i
        hl   = p[:hl].to_f
        d0   = p[:d0].to_f
        hgt  = p[:h].to_f

        rk = dn / 2.0
        rf = d1 / 2.0
        rg = dgat / 2.0

        # ---- ASUMSI proporsi ------------------------------------------
        r_mid = [0.72 * rf, rk + 0.10 * dn].max   # belly bodi
        r_end = [rk + 0.06 * dn, 0.80 * r_mid].max # radius di belakang flange
        z0    = -rf
        zt    = z0 + hgt

        xa = -l / 2.0 + t - 1.0
        xb =  l / 2.0 - t + 1.0
        sh = 0.20 * l

        r_neck  = 0.215 * d1
        r_cone  = 0.5 * r_neck           # ujung atas kerucut = setengah leher
        r_bfl   = 0.360 * d1
        r_box   = 0.62 * r_neck
        r_gln   = 0.72 * r_neck
        r_stem  = [0.075 * dn + 3.0, 8.0].max
        r_hole  = r_stem + 1.2
        bd      = 8.0 + 0.030 * dn               # baut bonnet

        z_fl  = r_mid + 0.10 * d1
        n_b   = dn <= 150 ? 4 : 8
        ft    = [0.060 * d1, 14.0].max
        z_box = zt - 0.100 * hgt
        z_gln = z_box + 0.022 * hgt
        th_hw = 0.042 * hgt
        nut_h = 0.030 * hgt
        z_hw  = zt - nut_h - th_hw

        verts = []
        polys = []
        groups = []
        add = lambda do |name, vf|
          v, fc = vf
          raise "mesh kosong: #{name}" if v.empty?
          start = verts.length
          verts.concat(v)
          fc.each { |q| polys << q.map { |i| i + start } }
          groups << { :name => name, :start => start, :count => v.length,
                      :color => COLORS[name], :density => DENSITY[name] }
        end

        seg = dn <= 100 ? 32 : 40

        # ---- 1. bodi: selubung putar berongga + leher vertikal -------
        # Dinding bodi berongga: permukaan luar menggemuk di tengah,
        # permukaan dalam membentuk rongga tempat gate. Di kedua ujung
        # rongga menyempit tepat ke bore DN, jadi lubang flange tetap DN.
        wall  = [8.0, 0.045 * dn].max
        r_cav = r_mid - wall
        prof = [
          [rk, xa], [r_end, xa],
          [0.96 * r_mid, xa + 0.10 * l], [r_mid, xa + 0.30 * l],
          [r_mid, xb - 0.30 * l], [0.96 * r_mid, xb - 0.10 * l],
          [r_end, xb], [rk, xb],
          [rk + 2.0, xb - 0.06 * l], [r_cav, xb - 0.18 * l],
          [r_cav, xa + 0.18 * l], [rk + 2.0, xa + 0.06 * l]
        ]
        body = [Geom.revolve(prof, seg, :x)]
        body << Geom.revolve([[r_neck - 9.0, 0.0], [r_neck, 0.0],
                              [r_neck, z_fl + ft * 0.5],
                              [r_neck - 9.0, z_fl + ft * 0.5]], seg, :z)
        add.call('body', Geom.merge(body))

        # ---- 2. flange: pelat berlubang + raised face ----------------
        # Muka gasket = x = +/- L/2 (L diukur antar muka gasket, sesuai
        # EN 558). Raised face masuk ke DALAM, jadi L tetap persis.
        tris = PLATE_TRIS[nh]
        [[[-l / 2.0 + f, -l / 2.0 + t], [-l / 2.0, -l / 2.0 + f]],
         [[l / 2.0 - t, l / 2.0 - f], [l / 2.0 - f, l / 2.0]]].each_with_index do |(px, fx), i|
          plate = Geom.plate_solid(px[0], px[1], rf, rk, cbc / 2.0, hl / 2.0,
                                   nh, tris)
          face = Geom.revolve([[rk, fx[0]], [rg, fx[0]],
                               [rg, fx[1]], [rk, fx[1]]], seg, :x)
          add.call(i.zero? ? 'flange_in' : 'flange_out',
                   Geom.merge([plate, face]))
        end

        # ---- 3. flange bonnet (sumbu Z) ------------------------------
        bf = Geom.plate_solid(-ft / 2.0, ft / 2.0, r_bfl, r_neck, r_bfl * 0.72,
                              bd * 0.55, n_b, PLATE_TRIS[n_b])
        add.call('bonnet_flange',
                 [Geom.move(Geom.rot_y(bf[0], -90.0), 0.0, 0.0, z_fl), bf[1]])

        # ---- 4. bonnet: leher KERUCUT + stuffing box ------------------
        # Aturan user (2026-11-26): leher mengerucut, diameter atas =
        # setengah diameter leher bawah (yaitu diameter leher bodi).
        hb = z_box - z_fl
        z_tap = z_fl + 0.12 * hb
        z_box0 = z_fl + 0.80 * hb
        wb = [5.0, 0.018 * d1].max
        r_box_in = r_box - wb
        prof = [
          [r_hole, z_fl],
          [r_neck, z_fl],
          [r_neck, z_tap],
          [r_cone, z_box0],
          [r_box, z_box0 + 0.06 * hb],
          [r_box, z_box],
          [r_box_in, z_box],
          [r_box_in, z_box0 + 0.09 * hb],
          [r_cone - wb, z_box0],
          [r_neck - wb, z_tap],
          [r_hole, z_fl + 0.10 * hb]
        ]
        add.call('bonnet', Geom.revolve(prof, seg, :z))

        # ---- 5. gland -------------------------------------------------
        add.call('gland', Geom.revolve(
          [[r_hole, z_box], [r_gln, z_box],
           [r_gln, z_gln], [r_hole, z_gln]], seg, :z))

        # ---- 6. stem --------------------------------------------------
        add.call('stem', Geom.cylinder(r_stem, -0.04 * dn, zt, seg, :z))

        # ---- 7. disc (gate tertutup) ---------------------------------
        disc_t = 0.10 * dn + 4.0
        add.call('disc', Geom.cylinder(rk - 1.0, -disc_t / 2.0, disc_t / 2.0,
                                       seg, :x))

        # ---- 8. handwheel: hub + rim + 3 spoke -----------------------
        hw = []
        hw << Geom.cylinder(0.115 * d0, z_hw, z_hw + th_hw, seg, :z)
        rim_in = d0 / 2.0 - 0.075 * d0
        hw << Geom.revolve(
          [[rim_in, z_hw], [d0 / 2.0, z_hw], [d0 / 2.0, z_hw + th_hw],
           [rim_in, z_hw + th_hw]], seg, :z)
        spoke_w = 0.055 * d0
        mid = (0.115 * d0 + rim_in) / 2.0
        3.times do |i|
          box = Geom.box(mid, 0.0, z_hw + th_hw / 2.0,
                         rim_in - 0.115 * d0 + 2.0, spoke_w, th_hw * 0.85)
          hw << [Geom.rot_z(box[0], 360.0 * i / 3.0), box[1]]
        end
        add.call('handwheel', Geom.merge(hw))

        # ---- 9. mur stem ---------------------------------------------
        add.call('stem_nut', Geom.cylinder(r_stem * 1.7, zt - nut_h, zt, 6, :z))

        # ---- 10. baut bonnet + baut gland ----------------------------
        parts = []
        r_bolt = (r_neck + r_bfl) / 2.0
        n_b.times do |i|
          a = Geom::TAU * i / n_b + Math::PI / n_b
          px = r_bolt * Math.cos(a)
          py = r_bolt * Math.sin(a)
          parts << Geom.cylinder(bd * 0.40, z_fl - ft * 0.5 - nut_h * 0.8,
                                 z_fl + ft * 0.5 + nut_h * 1.6, 8, :z,
                                 [px, py, 0.0])
          parts << Geom.cylinder(bd * 0.60, z_fl + ft * 0.5 + 0.2,
                                 z_fl + ft * 0.5 + nut_h, 6, :z,
                                 [px, py, 0.0])
          parts << Geom.cylinder(bd * 0.60, z_fl - ft * 0.5 - nut_h,
                                 z_fl - ft * 0.5 - 0.2, 6, :z,
                                 [px, py, 0.0])
        end
        r_gb = (r_box + r_gln) / 2.0
        [-1.0, 1.0].each do |sgn|
          parts << Geom.cylinder(bd * 0.24, z_box - 0.03 * hgt,
                                 z_gln + nut_h * 0.9, 8, :z,
                                 [sgn * r_gb, 0.0, 0.0])
          parts << Geom.cylinder(bd * 0.50, z_gln + nut_h * 0.1,
                                 z_gln + nut_h * 0.9, 6, :z,
                                 [sgn * r_gb, 0.0, 0.0])
        end
        add.call('bolts', Geom.merge(parts))

        # ---- volume + massa -----------------------------------------
        total_vol = 0.0
        total_mass = 0.0
        groups.each do |grp|
          base = grp[:start]
          sv = verts[base, grp[:count]]
          sf = []
          polys.each do |fc|
            next unless fc[0] >= base && fc[0] < base + grp[:count]
            sf << fc.map { |i| i - base }
          end
          vol = Geom.volume(sv, sf).abs
          grp[:volume] = vol
          grp[:mass] = vol / 1000.0 * grp[:density] / 1000.0
          total_vol += vol
          total_mass += grp[:mass]
        end

        {
          :dn => dn, :verts => verts, :polys => polys, :groups => groups,
          :volume => total_vol, :mass => total_mass, :meta => p,
          :params => { :seg => seg, :z0 => z0, :zt => zt, :z_fl => z_fl,
                       :z_box => z_box, :d0 => d0, :l => l, :d1 => d1,
                       :r_mid => r_mid }
        }
      end

      # Bounding box [lo, hi], opsional dibatasi nama grup.
      def bbox(data, names = nil)
        lo = [1.0e9, 1.0e9, 1.0e9]
        hi = [-1.0e9, -1.0e9, -1.0e9]
        data[:groups].each do |g|
          next if !names.nil? && !names.include?(g[:name])
          base = g[:start]
          g[:count].times do |i|
            v = data[:verts][base + i]
            3.times do |k|
              lo[k] = v[k] if v[k] < lo[k]
              hi[k] = v[k] if v[k] > hi[k]
            end
          end
        end
        [lo, hi]
      end
    end
  end
end
