// swift-tools-version: 5.9
// Манифест Swift Package Manager для macOS-части плагина.
//
// В отличие от iOS, devtodev не публикует под для macOS: SDK приезжает
// готовым xcframework'ом. Он лежит внутри пакета и подключается ОДНИМ И ТЕМ ЖЕ
// файлом в обоих путях сборки — здесь как binaryTarget, в devtodev.podspec как
// vendored_frameworks. Так версия SDK физически не может разойтись между
// SPM-сборкой и CocoaPods-сборкой; обновление SDK — это замена одного каталога.

import PackageDescription

let package = Package(
  name: "devtodev",
  platforms: [
    .macOS("10.15")
  ],
  products: [
    .library(name: "devtodev", targets: ["devtodev"])
  ],
  dependencies: [
    // Flutter приезжает отдельным Swift-пакетом: Flutter кладёт его рядом с
    // симлинком плагина, поэтому путь относительный и всегда «../».
    .package(name: "FlutterFramework", path: "../FlutterFramework")
  ],
  targets: [
    .binaryTarget(
      name: "DTDAnalytics",
      path: "Frameworks/DTDAnalytics.xcframework"
    ),
    .target(
      name: "devtodev",
      dependencies: [
        .product(name: "FlutterFramework", package: "FlutterFramework"),
        "DTDAnalytics"
      ],
      resources: [
        .process("PrivacyInfo.xcprivacy")
      ]
    )
  ]
)
