# devtodev Flutter SDK

Flutter plugin wrapper for devtodev SDK 2.0+ supporting iOS, Android, macOS, Windows, and Web platforms.

## Features

- ✅ Full devtodev SDK 2.0+ support
- ✅ Cross-platform (iOS, Android, macOS, Windows, Web)
- ✅ Analytics events
- ✅ Push notifications
- ✅ A/B testing
- ✅ Remote configuration
- ✅ User attributes management
- ✅ Currency tracking
- ✅ Level progression tracking
- ✅ Tutorial tracking

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  devtodev: ^1.0.0
```

Then run:

```bash
flutter pub get
```

### Install from Git repository

If you want to use the package directly from the Git repository (for example, before it is published to pub.dev), add the following to your `pubspec.yaml`:

```yaml
dependencies:
  devtodev:
    git:
      url: https://github.com/icheremisov/dev2dev.git
      ref: main
```




### Platform-specific setup

#### iOS

Nothing to add by hand: the plugin's podspec already depends on `DTDAnalytics`,
and its `Package.swift` depends on the official Swift package
[`devtodev-analytics/ios-sdk-2.0`](https://github.com/devtodev-analytics/ios-sdk-2.0).
Both paths resolve the same 2.6.x range, so a CocoaPods build and a Swift Package
Manager build link the same SDK.

Adding `pod 'DTDAnalytics'` to the app's `Podfile` is not needed and pins the
version in a second place — remove it if a previous integration added it.

#### Android

The Android dependencies are automatically included via Gradle. Make sure your `android/build.gradle` includes:

```groovy
repositories {
    mavenCentral()
}
```

#### macOS

devtodev does not publish a CocoaPods pod for macOS, so the SDK ships as a
prebuilt `DTDAnalytics.xcframework` inside this repository, at
`macos/devtodev/Frameworks/`. That single copy serves both build paths: the
podspec picks it up as `vendored_frameworks`, `Package.swift` as a
`binaryTarget`. The SDK version therefore cannot drift between them — updating
the SDK means replacing that one directory.

#### Windows

Install the `DevToDev.Analytics` NuGet package in your Windows project.

#### Web

The SDK script is automatically included via the plugin. Make sure your `web/index.html` includes:

```html
<script type="text/javascript" src="https://cdn.devtodev.com/sdk/web/devtodevsdk-2.2.js"></script>
```

## Usage

### Initialization

```dart
import 'package:devtodev/devtodev.dart';

void main() {
  final config = DTDAnalyticsConfiguration(
    logLevel: DTDLogLevel.error,
    currentLevel: 1,
    userId: 'custom_user_id',
    trackingAvailability: DTDTrackingStatus.enable,
    applicationVersion: '1.0.0',
  );
  
  Devtodev.initialize(
    applicationKey: 'YOUR_APP_ID',
    configuration: config,
  );
  
  runApp(MyApp());
}
```

### Custom Events

```dart
// Simple event
await Devtodev.customEvent('button_clicked');

// Event with parameters
await Devtodev.customEvent(
  'purchase_completed',
  parameters: {
    'item_id': 'sword_001',
    'price': 9.99,
    'currency': 'USD',
  },
);
```

### Currency Operations

```dart
// Currency accrual (earned)
await Devtodev.currencyAccrual(
  currencyName: 'coins',
  currencyAmount: 100,
  accType: 'earned',
  purchaseType: 'in_app',
);

// Currency purchase
await Devtodev.currencyPurchase(
  purchaseType: 'in_app',
  purchaseAmount: 9.99,
  purchaseName: 'premium_pack',
  currencyName: 'coins',
  currencyAmount: 1000,
);
```

### Level Progression

```dart
// Level up
await Devtodev.levelUp(level: 5);

// Set current level
await Devtodev.setCurrentLevel(10);
```

### Tutorial Tracking

```dart
// Start tutorial
await Devtodev.tutorialBegin('tutorial_1');

// Complete tutorial
await Devtodev.tutorialComplete('tutorial_1');
```

### User Attributes

```dart
await Devtodev.setUserAttributes({
  'age': 25,
  'gender': 'male',
  'country': 'US',
  'premium': true,
});
```

### User Management

```dart
// Set custom user ID
await Devtodev.setUserId('user_12345');

// Disable tracking (GDPR)
await Devtodev.setTrackingAvailability(DTDTrackingStatus.disable);

// Enable tracking
await Devtodev.setTrackingAvailability(DTDTrackingStatus.enable);
```

### COPPA Compliance

For apps targeted at children under 13:

```dart
// Call before initialization
await Devtodev.coppaControlEnable();

await Devtodev.initialize(
  applicationKey: 'YOUR_APP_ID',
  configuration: config,
);
```

### Push Notifications

```dart
// Get push token (platform-specific implementation required)
final token = await Devtodev.getPushToken();

// Send push token to devtodev
if (token != null) {
  await Devtodev.sendPushToken(token);
}
```

### A/B Testing

```dart
// Get single A/B test value
final value = await Devtodev.getABTestValue('test_name', 'key');

// Get all A/B test values
final values = await Devtodev.getABTestValues('test_name');
```

### Remote Configuration

```dart
// Get single remote config value
final value = await Devtodev.getRemoteConfigValue('feature_enabled');

// Get all remote config values
final values = await Devtodev.getRemoteConfigValues();
```

## Configuration Options

### DTDAnalyticsConfiguration

- `currentLevel` (int?) - Current player level
- `userId` (String?) - Custom user identifier
- `trackingAvailability` (DTDTrackingStatus?) - Enable/disable tracking
- `logLevel` (DTDLogLevel?) - SDK logging level
- `applicationVersion` (String?) - Application version

### DTDLogLevel

- `none` - No logging
- `error` - Errors only
- `warning` - Warnings and errors
- `info` - Info, warnings, and errors
- `debug` - All messages

### DTDTrackingStatus

- `enable` - Tracking enabled
- `disable` - Tracking disabled (GDPR)

## Platform Support

- ✅ iOS 9.0+
- ✅ Android API 21+
- ✅ macOS 10.13+
- ✅ Windows 10+
- ✅ Web (all modern browsers)

## Apple platforms: layout, Swift Package Manager, privacy manifest

Swift sources for iOS and macOS live in the layout Swift Package Manager
expects, and CocoaPods reads the very same files:

```
ios/devtodev/Package.swift
ios/devtodev/Sources/devtodev/*.swift
ios/devtodev/Sources/devtodev/PrivacyInfo.xcprivacy
ios/devtodev.podspec

macos/devtodev/Package.swift
macos/devtodev/Sources/devtodev/*.swift
macos/devtodev/Sources/devtodev/PrivacyInfo.xcprivacy
macos/devtodev/Frameworks/DTDAnalytics.xcframework
macos/devtodev.podspec
```

Keeping one copy of the sources is the point: a plugin that carried separate
files per build system would drift the moment someone fixed a bug in only one
of them.

### Privacy manifest

`PrivacyInfo.xcprivacy` declares no accessed API types, because the wrapper
touches none of the required reason APIs — every such call lives inside
`DTDAnalytics`, which ships its own manifest inside the xcframework. The
collected data types mirror what the SDK declares, since the wrapper is the
channel those values travel through.

When the SDK is updated, compare the manifest inside the new xcframework with
the wrapper's: this file must stay a subset of it.

### Building the example with Swift Package Manager

Swift Package Manager refuses to resolve a package whose directory name differs
from the package name when the app being built sits inside that directory —
which is exactly the case for `example/`. Clone this repository into a
directory named `devtodev` if you intend to build the example with Swift
Package Manager enabled:

```bash
git clone https://github.com/icheremisov/dev2dev.git devtodev
```

Apps that consume the plugin as a dependency are unaffected: the plugin then
lives in the pub cache, outside the app's directory tree.

## Example

See the `example/` directory for a complete example application demonstrating all features.

## License

MIT

## Support

For issues and questions, please visit the [devtodev documentation](https://docs.devtodev.com/) or contact support@devtodev.com.
