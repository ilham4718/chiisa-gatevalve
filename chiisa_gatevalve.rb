# encoding: UTF-8
# Loader extension Chiisa Gate Valve.
require 'sketchup.rb'
require 'extensions.rb'

module Chiisa
  module GateValve
    PLUGIN_NAME = 'Chiisa Gate Valve'
    VERSION = '0.1.1'
    PATH = File.dirname(__FILE__)
  end
end

unless file_loaded?(__FILE__)
  ex = SketchupExtension.new(
    Chiisa::GateValve::PLUGIN_NAME,
    File.join(Chiisa::GateValve::PATH, 'chiisa_gatevalve', 'main.rb')
  )
  ex.version = Chiisa::GateValve::VERSION
  ex.creator = 'Chiisa'
  ex.description = 'Gate valve generator KITZ Fig. FG16F (PN16, rising stem), DN50-DN300.'
  Sketchup.register_extension(ex, true)
  file_loaded(__FILE__)
end
