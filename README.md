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

Add to your `ios/Podfile`:

```ruby
platform :ios, '9.0'

target 'Runner' do
  use_frameworks!
  pod 'DTDAnalytics', '~> 2.0.0'
end
```

Then run:

```bash
cd ios && pod install
```

#### Android

The Android dependencies are automatically included via Gradle. Make sure your `android/build.gradle` includes:

```groovy
repositories {
    mavenCentral()
}
```

#### macOS

Download `DTDAnalytics.xcframework` from the [devtodev macOS SDK repository](https://github.com/devtodev-analytics/macos-sdk-2.0) (latest version: 2.5.1) and add it to your macOS project:

1. Download the latest release from https://github.com/devtodev-analytics/macos-sdk-2.0/releases
2. Extract `DTDAnalytics.xcframework` from the downloaded archive
3. Add the framework to your `macos/Runner.xcodeproj`:
   - Open `macos/Runner.xcodeproj` in Xcode
   - Drag `DTDAnalytics.xcframework` into the project navigator
   - Make sure "Copy items if needed" is checked
   - Add it to the "Frameworks, Libraries, and Embedded Content" section in the target's General settings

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

## Example

See the `example/` directory for a complete example application demonstrating all features.

## License

MIT

## Support

For issues and questions, please visit the [devtodev documentation](https://docs.devtodev.com/) or contact support@devtodev.com.
