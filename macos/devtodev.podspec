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
  s.homepage         = 'https://github.com/devtodev-analytics/macos-sdk-2.0'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'devtodev' => 'support@devtodev.com' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'FlutterMacOS'
  # macOS SDK подключается через xcframework из GitHub репозитория
  # Согласно документации: https://docs.devtodev.com/integration/integration-of-sdk-v2/sdk-integration/macos
  # Автоматически скачиваем xcframework при установке pod из репозитория
  s.prepare_command = <<-CMD
    mkdir -p Frameworks
    if [ ! -d "Frameworks/DTDAnalytics.xcframework" ]; then
      echo "Downloading DTDAnalytics.xcframework from GitHub..."
      # Клонируем репозиторий во временную директорию
      git clone --depth 1 https://github.com/devtodev-analytics/macos-sdk-2.0.git /tmp/macos-sdk-repo 2>/dev/null || true
      # Копируем xcframework из правильного пути в репозитории
      if [ -d "/tmp/macos-sdk-repo/DTDAnalytics-MacOS 2.5.1/DTDAnalytics.xcframework" ]; then
        cp -R "/tmp/macos-sdk-repo/DTDAnalytics-MacOS 2.5.1/DTDAnalytics.xcframework" Frameworks/
        echo "DTDAnalytics.xcframework downloaded successfully"
      else
        echo "Warning: Could not find DTDAnalytics.xcframework in repository. Please download it manually from https://github.com/devtodev-analytics/macos-sdk-2.0 and place it in Frameworks/ directory."
      fi
      rm -rf /tmp/macos-sdk-repo
    fi
  CMD
  s.vendored_frameworks = 'Frameworks/DTDAnalytics.xcframework'
  s.preserve_paths = 'Frameworks/DTDAnalytics.xcframework'
  s.platform = :osx, '10.13'

  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version = '5.0'
end


