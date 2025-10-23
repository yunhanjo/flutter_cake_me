# Flutter wrapper – resolves FLUTTER_ROOT from Generated.xcconfig then loads SDK podhelper
require 'fileutils'
require 'json'

def flutter_root
  generated_xcode_build_settings_path = File.expand_path(File.join('..', 'Flutter', 'Generated.xcconfig'), __dir__)
  unless File.exist?(generated_xcode_build_settings_path)
    raise "#{generated_xcode_build_settings_path} must exist. If you're running pod install manually, make sure flutter pub get is executed first"
  end

  File.foreach(generated_xcode_build_settings_path) do |line|
    match = line.match(/FLUTTER_ROOT\=(.*)/)
    return match[1].strip if match
  end

  raise "FLUTTER_ROOT not found in #{generated_xcode_build_settings_path}. Try running flutter pub get"
end

flutter_root_path = flutter_root()
require File.expand_path('packages/flutter_tools/bin/podhelper', flutter_root_path)
