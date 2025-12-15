#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint devtodev.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'devtodev'
  s.version          = '1.0.0'
  s.summary          = 'Flutter plugin wrapper for devtodev SDK'
  s.description      = <<-DESC
Flutter plugin wrapper for devtodev SDK 2.0+ supporting iOS, Android, macOS, Windows, and Web platforms.
                       DESC
  s.homepage         = 'https://github.com/devtodev/flutter-sdk'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'devtodev' => 'support@devtodev.com' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'FlutterMacOS'
  s.dependency 'DTDAnalytics', '~> 2.0.0'
  s.platform = :osx, '10.13'

  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version = '5.0'
end


