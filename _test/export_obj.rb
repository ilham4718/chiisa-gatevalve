# encoding: UTF-8
# Ekspor mesh gate valve ke OBJ (untuk pratinjau, bukan bagian plugin).
require 'fileutils'

HERE = File.dirname(File.expand_path(__FILE__))
D = File.join(HERE, '..', 'chiisa_gatevalve')
require File.join(D, 'data')
require File.join(D, 'plate_data')
require File.join(D, 'geom')
require File.join(D, 'builder')

OUT = File.join(HERE, 'out')
FileUtils.mkdir_p(OUT)

Chiisa::GateValve::SIZES.keys.each do |dn|
  data = Chiisa::GateValve::Builder.build(dn)
  path = File.join(OUT, format('gv_dn%03d.obj', dn))
  File.open(path, 'w') do |f|
    f.puts "# Chiisa Gate Valve DN#{dn} FG16F"
    data[:verts].each { |v| f.puts format('v %.4f %.4f %.4f', v[0], v[1], v[2]) }
    data[:groups].each do |g|
      f.puts "g #{g[:name]}"
      base = g[:start]
      cnt = g[:count]
      data[:polys].each do |fc|
        next unless fc[0] >= base && fc[0] < base + cnt
        f.puts 'f ' + fc.map { |i| i + 1 }.join(' ')
      end
    end
  end
  puts format('%-28s %6d v  %5d f', path, data[:verts].length,
              data[:polys].length)
end
