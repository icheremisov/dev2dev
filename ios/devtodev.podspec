#
# Podspec обёртки devtodev для iOS.
#
# Файлы берутся из SPM-раскладки (devtodev/Sources/devtodev), а не из
# отдельной копии: пока живы оба пути сборки, они обязаны собирать один и тот
# же код. Проверка: pod lib lint ios/devtodev.podspec --configuration=Debug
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
  # Манифест приватности едет отдельным бандлом: у CocoaPods нет другого
  # способа положить его в собранный фреймворк так, чтобы Apple его увидела.
  s.resource_bundles = { 'devtodev_privacy' => ['devtodev/Sources/devtodev/PrivacyInfo.xcprivacy'] }
  s.dependency 'Flutter'
  # Диапазон совпадает с .upToNextMinor(from: "2.6.0") в Package.swift.
  s.dependency 'DTDAnalytics', '~> 2.6.0'
  s.platform = :ios, '13.0'

  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version = '5.0'
end
