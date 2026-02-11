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
  s.homepage         = 'https://cocoapods.org/pods/DTDAnalytics'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'devtodev' => 'support@devtodev.com' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.dependency 'DTDAnalytics', '~> 2.6.0'
  s.platform = :ios, '9.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end


