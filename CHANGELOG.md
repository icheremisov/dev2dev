## 1.2.3

- Android: consumer-правила R8 больше не держат весь
  `com.google.android.gms.**`. Широкий keep уходил в каждое приложение с
  плагином и запрещал сжатие, оптимизацию и обфускацию всего GMS — около 15%
  dex-кода игры с рекламой. Остался точечный keep рекламного идентификатора и
  клиента Install Referrer, которые SDK трогает сам.

## 1.2.2

- Android: devtodev SDK поднят с 2.5.2 до 2.6.2 (как ветка 2.6 на iOS).
  В 2.6 `DTDAnalytics.initializeWithAbTest` заменён на
  `initializeWithRemoteConfig`, а у `DTDRemoteConfigListener` остался один
  колбэк `onChanged(DTDRemoteConfigUpdate)` — метод канала
  `initializeWithAbTest` переведён на новый вызов, слушатель по-прежнему
  заглушка.

## 1.2.1

- Web: слушатель идентификатора снова компилируется. `allowInterop` пропал из
  `dart:js`, а `dart:js_util` анализатору недоступен, поэтому обёртка
  Dart-функции делается через `dart:js_interop`, и объект SDK для этого вызова
  берётся оттуда же: значение js_interop нельзя передать через мост `dart:js`.

## 1.2.0

- Swift Package Manager support for iOS and macOS alongside CocoaPods: Swift
  sources moved to `ios/devtodev/Sources/devtodev` and
  `macos/devtodev/Sources/devtodev`, with a `Package.swift` per platform. Both
  build systems read the same files.
- iOS resolves `DTDAnalytics` from the official Swift package
  `devtodev-analytics/ios-sdk-2.0` in the same 2.6.x range the podspec uses.
- macOS keeps a single `DTDAnalytics.xcframework`, now at
  `macos/devtodev/Frameworks`, shared by the podspec and the Swift package.
- Added `PrivacyInfo.xcprivacy` for both platforms, shipped through the Swift
  package resources and through a CocoaPods resource bundle.
- Raised the declared minimum platforms to iOS 13 and macOS 10.15, matching what
  Flutter itself requires.

## 1.0.0

- Initial release of the `devtodev` Flutter plugin wrapping devtodev SDK 2.0+ for iOS, Android, macOS, Windows, and Web.


