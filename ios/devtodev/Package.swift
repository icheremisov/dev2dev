// swift-tools-version: 5.9
// Манифест Swift Package Manager для iOS-части плагина.
//
// Раскладка обязана совпадать с той, что ищет Flutter: каталог с именем
// плагина внутри ios/, исходники в Sources/<имя плагина>. Пока CocoaPods жив,
// оба пути сборки должны собирать ОДИН И ТОТ ЖЕ набор файлов — поэтому
// devtodev.podspec указывает на эти же Sources, а не на отдельную копию.

import PackageDescription

let package = Package(
  name: "devtodev",
  platforms: [
    .iOS("13.0")
  ],
  products: [
    .library(name: "devtodev", targets: ["devtodev"])
  ],
  dependencies: [
    // Flutter приезжает отдельным Swift-пакетом: Flutter кладёт его рядом с
    // симлинком плагина, поэтому путь относительный и всегда «../».
    .package(name: "FlutterFramework", path: "../FlutterFramework"),
    // Официальный Swift-пакет devtodev: тот же DTDAnalytics.xcframework, что
    // отдаёт под DTDAnalytics. Диапазон совпадает с '~> 2.6.0' в podspec:
    // расхождение версий между SPM- и CocoaPods-сборкой означало бы разное
    // поведение SDK на одной и той же ветке кода.
    .package(url: "https://github.com/devtodev-analytics/ios-sdk-2.0.git", .upToNextMinor(from: "2.6.0"))
  ],
  targets: [
    .target(
      name: "devtodev",
      dependencies: [
        .product(name: "FlutterFramework", package: "FlutterFramework"),
        .product(name: "DTDAnalytics", package: "ios-sdk-2.0")
      ],
      resources: [
        .process("PrivacyInfo.xcprivacy")
      ]
    )
  ]
)
