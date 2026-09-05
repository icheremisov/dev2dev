#
# Podspec обёртки devtodev для macOS.
#
# Файлы берутся из SPM-раскладки (devtodev/Sources/devtodev), SDK — из того же
# xcframework, что подключает Package.swift как binaryTarget. Одна копия SDK на
# оба пути сборки: разъехаться версиям физически негде.
# Проверка: pod lib lint macos/devtodev.podspec --configuration=Debug
#
Pod::Spec.new do |s|
  s.name             = 'devtodev'
  s.version          = '1.2.0'
  s.summary          = 'Flutter plugin wrapper for devtodev SDK'
  s.description      = <<-DESC
Flutter plugin wrapper for devtodev SDK 2.0+ supporting iOS, Android, macOS, Windows, and Web platforms.
                       DESC
  s.homepage         = 'https://github.com/icheremisov/dev2dev'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'devtodev' => 'support@devtodev.com' }
  s.source           = { :path => '.' }
  s.source_files = 'devtodev/Sources/devtodev/**/*.swift'
  s.resource_bundles = { 'devtodev_privacy' => ['devtodev/Sources/devtodev/PrivacyInfo.xcprivacy'] }
  s.dependency 'FlutterMacOS'
  # Пода для macOS devtodev не публикует: SDK приезжает готовым xcframework.
  # https://docs.devtodev.com/integration/integration-of-sdk-v2/sdk-integration/macos
  s.vendored_frameworks = 'devtodev/Frameworks/DTDAnalytics.xcframework'
  s.preserve_paths = 'devtodev/Frameworks/DTDAnalytics.xcframework'
  s.platform = :osx, '10.15'

  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version = '5.0'
end
