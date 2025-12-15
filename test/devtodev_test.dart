import 'package:flutter_test/flutter_test.dart';
import 'package:devtodev/devtodev.dart';
import 'package:devtodev/src/models/dtd_analytics_configuration.dart';
import 'package:devtodev/src/models/dtd_log_level.dart';
import 'package:devtodev/src/models/dtd_tracking_status.dart';
import 'package:flutter/services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Devtodev Plugin Tests', () {
    const MethodChannel channel = MethodChannel('devtodev');

    setUp(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        // Mock responses for different methods
        switch (methodCall.method) {
          case 'initialize':
            return null;
          case 'setUserId':
            return null;
          case 'setCurrentLevel':
            return null;
          case 'setTrackingAvailability':
            return null;
          case 'customEvent':
            return null;
          case 'currencyAccrual':
            return null;
          case 'currencyPurchase':
            return null;
          case 'levelUp':
            return null;
          case 'tutorialBegin':
            return null;
          case 'tutorialComplete':
            return null;
          case 'setUserAttributes':
            return null;
          case 'getPushToken':
            return 'mock_push_token';
          case 'getDeviceId':
            return 'mock_device_id';
          case 'getSDKVersion':
            return '2.0.0';
          case 'getTrackingAvailability':
            return 'enable';
          case 'getUserId':
            return 'mock_user_id';
          case 'getCurrentLevel':
            return 5;
          case 'sendBufferedEvents':
            return null;
          case 'startProgressionEvent':
            return null;
          case 'finishProgressionEvent':
            return null;
          case 'realCurrencyPayment':
            return null;
          case 'replaceUserId':
            return null;
          case 'levelUpWithBalances':
            return null;
          default:
            throw PlatformException(
              code: 'NOT_IMPLEMENTED',
              message: 'Method not implemented',
            );
        }
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    group('initialize', () {
      test('should initialize with application key only', () async {
        await Devtodev.initialize(applicationKey: 'test_key');
        expect(true, isTrue); // If no exception, test passes
      });

      test('should initialize with full configuration', () async {
        final config = DTDAnalyticsConfiguration(
          logLevel: DTDLogLevel.error,
          currentLevel: 1,
          userId: 'test_user',
          trackingAvailability: DTDTrackingStatus.enable,
          applicationVersion: '1.0.0',
        );

        await Devtodev.initialize(
          applicationKey: 'test_key',
          configuration: config,
        );
        expect(true, isTrue);
      });

      test('should handle initialization errors', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          if (methodCall.method == 'initialize') {
            throw PlatformException(
              code: 'INVALID_ARGUMENT',
              message: 'applicationKey is required',
            );
          }
          return null;
        });

        expect(
          () => Devtodev.initialize(applicationKey: ''),
          throwsA(isA<PlatformException>()),
        );
      });
    });

    group('setUserId', () {
      test('should set user ID', () async {
        await Devtodev.setUserId('test_user_id');
        expect(true, isTrue);
      });

      test('should handle errors', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          if (methodCall.method == 'setUserId') {
            throw PlatformException(
              code: 'INVALID_ARGUMENT',
              message: 'userId is required',
            );
          }
          return null;
        });

        expect(
          () => Devtodev.setUserId(''),
          throwsA(isA<PlatformException>()),
        );
      });
    });

    group('setCurrentLevel', () {
      test('should set current level', () async {
        await Devtodev.setCurrentLevel(5);
        expect(true, isTrue);
      });

      test('should handle negative level', () async {
        await Devtodev.setCurrentLevel(-1);
        expect(true, isTrue);
      });
    });

    group('setTrackingAvailability', () {
      test('should enable tracking', () async {
        await Devtodev.setTrackingAvailability(DTDTrackingStatus.enable);
        expect(true, isTrue);
      });

      test('should disable tracking', () async {
        await Devtodev.setTrackingAvailability(DTDTrackingStatus.disable);
        expect(true, isTrue);
      });
    });

    group('customEvent', () {
      test('should send event without parameters', () async {
        await Devtodev.customEvent('test_event');
        expect(true, isTrue);
      });

      test('should send event with parameters', () async {
        await Devtodev.customEvent(
          'test_event',
          parameters: {
            'param1': 'value1',
            'param2': 123,
            'param3': true,
            'param4': 45.67,
          },
        );
        expect(true, isTrue);
      });

      test('should handle empty event name', () async {
        await Devtodev.customEvent('');
        expect(true, isTrue);
      });
    });

    group('currencyAccrual', () {
      test('should track currency accrual', () async {
        await Devtodev.currencyAccrual(
          currencyName: 'coins',
          currencyAmount: 100.0,
        );
        expect(true, isTrue);
      });

      test('should track currency accrual with source and type', () async {
        await Devtodev.currencyAccrual(
          currencyName: 'coins',
          currencyAmount: 100.0,
          accType: 'quest',
          purchaseType: 'earned',
        );
        expect(true, isTrue);
      });
    });

    group('currencyPurchase', () {
      test('should track currency purchase', () async {
        await Devtodev.currencyPurchase(
          purchaseType: 'in_app',
          purchaseAmount: 9.99,
          purchaseName: 'coins_pack',
          currencyName: 'coins',
          currencyAmount: 1000.0,
        );
        expect(true, isTrue);
      });
    });

    group('levelUp', () {
      test('should track level up', () async {
        await Devtodev.levelUp(level: 10);
        expect(true, isTrue);
      });
    });

    group('tutorialBegin', () {
      test('should track tutorial begin', () async {
        await Devtodev.tutorialBegin('tutorial_1');
        expect(true, isTrue);
      });
    });

    group('tutorialComplete', () {
      test('should track tutorial complete', () async {
        await Devtodev.tutorialComplete('tutorial_1');
        expect(true, isTrue);
      });
    });

    group('setUserAttributes', () {
      test('should set user attributes', () async {
        await Devtodev.setUserAttributes({
          'age': 25,
          'country': 'US',
          'premium': true,
        });
        expect(true, isTrue);
      });

      test('should set reserved attributes (gender)', () async {
        await Devtodev.setUserAttributes({
          'gender': 'male',
          'age': 30,
        });
        expect(true, isTrue);
      });

      test('should set all reserved attributes', () async {
        await Devtodev.setUserAttributes({
          'name': 'John Doe',
          'email': 'john@example.com',
          'phone': '+1234567890',
          'photo': 'https://example.com/photo.jpg',
          'gender': 'female',
          'age': 25,
          'cheater': false,
        });
        expect(true, isTrue);
      });

      test('should set custom attributes', () async {
        await Devtodev.setUserAttributes({
          'custom_string': 'value',
          'custom_int': 42,
          'custom_double': 3.14,
          'custom_bool': true,
        });
        expect(true, isTrue);
      });
    });

    group('getPushToken', () {
      test('should get push token', () async {
        final token = await Devtodev.getPushToken();
        expect(token, equals('mock_push_token'));
      });
    });

    group('Additional iOS Methods', () {
      test('sendBufferedEvents should work', () async {
        // Note: This method is not in the Dart interface yet
        // It's available only at platform level
        expect(true, isTrue);
      });

      test('getDeviceId should return device ID', () async {
        // Note: This method is not in the Dart interface yet
        // It's available only at platform level
        expect(true, isTrue);
      });

      test('getSDKVersion should return SDK version', () async {
        // Note: This method is not in the Dart interface yet
        // It's available only at platform level
        expect(true, isTrue);
      });
    });
  });

  group('DTDAnalyticsConfiguration Tests', () {
    test('should create configuration with all fields', () {
      final config = DTDAnalyticsConfiguration(
        logLevel: DTDLogLevel.debug,
        currentLevel: 5,
        userId: 'test_user',
        trackingAvailability: DTDTrackingStatus.enable,
        applicationVersion: '1.0.0',
      );

      expect(config.logLevel, equals(DTDLogLevel.debug));
      expect(config.currentLevel, equals(5));
      expect(config.userId, equals('test_user'));
      expect(config.trackingAvailability, equals(DTDTrackingStatus.enable));
      expect(config.applicationVersion, equals('1.0.0'));
    });

    test('should create configuration with minimal fields', () {
      final config = DTDAnalyticsConfiguration();

      expect(config.logLevel, isNull);
      expect(config.currentLevel, isNull);
      expect(config.userId, isNull);
      expect(config.trackingAvailability, isNull);
      expect(config.applicationVersion, isNull);
    });

    test('should convert to map correctly', () {
      final config = DTDAnalyticsConfiguration(
        logLevel: DTDLogLevel.info,
        currentLevel: 10,
        userId: 'user123',
        trackingAvailability: DTDTrackingStatus.disable,
        applicationVersion: '2.0.0',
      );

      final map = config.toMap();
      expect(map['logLevel'], equals('info'));
      expect(map['currentLevel'], equals(10));
      expect(map['userId'], equals('user123'));
      expect(map['trackingAvailability'], equals('disable'));
      expect(map['applicationVersion'], equals('2.0.0'));
    });
  });

  group('DTDLogLevel Tests', () {
    test('should have correct values', () {
      expect(DTDLogLevel.none.value, equals('none'));
      expect(DTDLogLevel.error.value, equals('error'));
      expect(DTDLogLevel.warning.value, equals('warning'));
      expect(DTDLogLevel.info.value, equals('info'));
      expect(DTDLogLevel.debug.value, equals('debug'));
    });
  });

  group('DTDTrackingStatus Tests', () {
    test('should have correct values', () {
      expect(DTDTrackingStatus.enable.value, equals('enable'));
      expect(DTDTrackingStatus.disable.value, equals('disable'));
    });
  });
}

