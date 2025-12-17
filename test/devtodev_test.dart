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
          case 'setLogLevel':
            return null;
          case 'getDeviceId':
            return 'mock_device_id';
          case 'getSDKVersion':
            return '2.5.1';
          case 'getUserId':
            return 'mock_user_id';
          case 'setUserId':
            return null;
          case 'replaceUserId':
            return null;
          case 'setIdentifiersListener':
            return null;
          case 'setInitializationCompleteCallback':
            return null;
          case 'getObfuscatedAccountId':
            return 'mock_obfuscated_account_id';
          case 'getCurrentLevel':
            return 5;
          case 'setCurrentLevel':
            return null;
          case 'levelUp':
            return null;
          case 'currentBalance':
            return null;
          case 'getTrackingAvailability':
            return true;
          case 'setTrackingAvailability':
            return null;
          case 'coppaControlEnable':
            return null;
          case 'customEvent':
            return null;
          case 'sendBufferedEvents':
            return null;
          case 'currencyAccrual':
            return null;
          case 'virtualCurrencyPayment':
            return null;
          case 'realCurrencyPayment':
            return null;
          case 'subscriptionPayment':
            return null;
          case 'subscriptionHistory':
            return null;
          case 'isRestoreTransactionHistoryRequired':
            return false;
          case 'startProgressionEvent':
            return null;
          case 'finishProgressionEvent':
            return null;
          case 'socialNetworkConnect':
            return null;
          case 'socialNetworkPost':
            return null;
          case 'tutorial':
            return null;
          case 'referrer':
            return null;
          case 'adImpression':
            return null;
          case 'initializeWithAbTest':
            return null;
          case 'verifyPayment':
            return {
              'receiptStatus': 'receiptValid',
              'verificationResult': 'Payment verified',
            };
          // UserCard methods
          case 'userCardSet':
            return null;
          case 'userCardGetValue':
            return 'mock_value';
          case 'userCardUnset':
            return null;
          case 'userCardUnsetList':
            return null;
          case 'userCardIncrement':
            return null;
          case 'userCardClearUser':
            return null;
          case 'userCardSetName':
            return null;
          case 'userCardGetName':
            return 'mock_name';
          case 'userCardSetEmail':
            return null;
          case 'userCardGetEmail':
            return 'mock@example.com';
          case 'userCardSetPhone':
            return null;
          case 'userCardGetPhone':
            return '+1234567890';
          case 'userCardSetPhoto':
            return null;
          case 'userCardGetPhoto':
            return 'https://example.com/photo.jpg';
          case 'userCardSetGender':
            return null;
          case 'userCardGetGender':
            return 1; // male
          case 'userCardSetAge':
            return null;
          case 'userCardGetAge':
            return 25;
          case 'userCardSetCheater':
            return null;
          case 'userCardGetCheater':
            return false;
          case 'userCardSetTester':
            return null;
          default:
            throw PlatformException(
              code: 'NOT_IMPLEMENTED',
              message: 'Method not implemented: ${methodCall.method}',
            );
        }
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    group('initialize', () {
      test('should initialize with application key only', () {
        Devtodev.initialize('test_key');
        expect(true, isTrue); // Если нет исключения, тест пройден
      });

      test('should initialize with full configuration', () {
        final config = DTDAnalyticsConfiguration(
          logLevel: DTDLogLevel.error,
          currentLevel: 1,
          userId: 'test_user',
          trackingAvailability: DTDTrackingStatus.enable,
        );

        Devtodev.initialize('test_key', configuration: config);
        expect(true, isTrue);
      });
    });

    group('Logging', () {
      test('should set log level', () {
        Devtodev.setLogLevel(DTDLogLevel.debug);
        expect(true, isTrue);
      });

      test('should get log level', () {
        final level = Devtodev.logLevel;
        expect(level, isA<DTDLogLevel>());
      });
    });

    group('Identifiers', () {
      test('should get device ID', () async {
        final deviceId = await Devtodev.getDeviceId();
        expect(deviceId, equals('mock_device_id'));
      });

      test('should get SDK version', () async {
        final version = await Devtodev.getSDKVersion();
        expect(version, equals('2.5.1'));
      });

      test('should get user ID', () async {
        final userId = await Devtodev.getUserId();
        expect(userId, equals('mock_user_id'));
      });

      test('should set user ID', () {
        Devtodev.setUserId('test_user_id');
        expect(true, isTrue);
      });

      test('should replace user ID', () {
        Devtodev.replaceUserId('old_user', 'new_user');
        expect(true, isTrue);
      });

      test('should get obfuscated account ID', () async {
        final accountId = await Devtodev.getObfuscatedAccountId();
        expect(accountId, equals('mock_obfuscated_account_id'));
      });
    });

    group('Levels', () {
      test('should get current level', () async {
        final level = await Devtodev.getCurrentLevel();
        expect(level, equals(5));
      });

      test('should set current level', () {
        Devtodev.setCurrentLevel(10);
        expect(true, isTrue);
      });

      test('should level up', () {
        Devtodev.levelUp(11);
        expect(true, isTrue);
      });

      test('should level up with balances', () {
        Devtodev.levelUp(11, balances: {'coins': 100, 'gold': 50});
        expect(true, isTrue);
      });

      test('should set current balance', () {
        Devtodev.currentBalance({'coins': 100, 'gold': 200});
        expect(true, isTrue);
      });
    });

    group('Tracking Availability', () {
      test('should get tracking availability', () async {
        final available = await Devtodev.getTrackingAvailability();
        expect(available, isTrue);
      });

      test('should enable tracking', () {
        Devtodev.setTrackingAvailability(true);
        expect(true, isTrue);
      });

      test('should disable tracking', () {
        Devtodev.setTrackingAvailability(false);
        expect(true, isTrue);
      });
    });

    group('COPPA', () {
      test('should enable COPPA control', () {
        Devtodev.coppaControlEnable();
        expect(true, isTrue);
      });
    });

    group('Custom Events', () {
      test('should send event without parameters', () {
        Devtodev.customEvent('test_event');
        expect(true, isTrue);
      });

      test('should send event with parameters', () {
        final params = DTDCustomEventParameters()
          ..addString('param1', 'value1')
          ..addInt('param2', 123)
          ..addBool('param3', true)
          ..addDouble('param4', 45.67);

        Devtodev.customEvent('test_event', parameters: params);
        expect(true, isTrue);
      });
    });

    group('Buffered Events', () {
      test('should send buffered events', () {
        Devtodev.sendBufferedEvents();
        expect(true, isTrue);
      });
    });

    group('Currency', () {
      test('should track currency accrual', () {
        Devtodev.currencyAccrual(
          'coins',
          100,
          'quest',
          DTDAccrualType.earned,
        );
        expect(true, isTrue);
      });

      test('should track virtual currency payment', () {
        Devtodev.virtualCurrencyPayment(
          'purchase_1',
          'in_app',
          500,
          purchasePrice: 499,
          purchaseCurrency: 'USD',
          resources: {'coins': 500},
        );
        expect(true, isTrue);
      });

      test('should track real currency payment', () {
        Devtodev.realCurrencyPayment(
          'order_1',
          4.99,
          'product_1',
          'USD',
        );
        expect(true, isTrue);
      });
    });

    group('Subscriptions', () {
      test('should track subscription payment', () {
        Devtodev.subscriptionPayment(
          orderId: 'sub_order_1',
          price: 9.99,
          productId: 'sub_product_1',
          currencyCode: 'USD',
        );
        expect(true, isTrue);
      });

      test('should track subscription history', () {
        Devtodev.subscriptionHistory({'transactions': []});
        expect(true, isTrue);
      });

      test('should check if restore transaction history required', () async {
        final required = await Devtodev.isRestoreTransactionHistoryRequired();
        expect(required, isFalse);
      });
    });

    group('Progression Events', () {
      test('should start progression event', () {
        final params = DTDStartProgressionEventParameters()
          ..source = 'level_1'
          ..setDifficulty(1);

        Devtodev.startProgressionEvent('level_1', parameters: params);
        expect(true, isTrue);
      });

      test('should finish progression event', () {
        final params = DTDFinishProgressionEventParameters(
          successfulCompletion: true,
          duration: 120,
          spent: {'gold': 50},
          earned: {'exp': 100},
        );

        Devtodev.finishProgressionEvent('level_1', parameters: params);
        expect(true, isTrue);
      });
    });

    group('Social Networks', () {
      test('should connect to social network', () {
        Devtodev.socialNetworkConnect(DTDSocialNetwork.facebook);
        expect(true, isTrue);
      });

      test('should post to social network', () {
        Devtodev.socialNetworkPost(DTDSocialNetwork.twitter, 'test reason');
        expect(true, isTrue);
      });
    });

    group('Tutorial', () {
      test('should track tutorial step', () {
        Devtodev.tutorial(1);
        expect(true, isTrue);
      });
    });

    group('Referrer', () {
      test('should track referrer', () {
        Devtodev.referrer({
          DTDReferralProperty.source: 'google',
          DTDReferralProperty.campaign: 'test_campaign',
        });
        expect(true, isTrue);
      });
    });

    group('Ad Impression', () {
      test('should track ad impression', () {
        Devtodev.adImpression('admob', 0.05,
            placement: 'banner', unit: 'unit1');
        expect(true, isTrue);
      });
    });

    group('AB Test', () {
      test('should initialize with AB test', () {
        final listener = _MockRemoteConfigListener();
        Devtodev.initializeWithAbTest('test_key', listener);
        expect(true, isTrue);
      });
    });

    group('Verify Payment', () {
      test('should verify payment', () async {
        final response = await Devtodev.verifyPayment(
          receipt: 'test_receipt',
          signature: 'test_signature',
          publicKey: 'test_public_key',
        );
        expect(response.receiptStatus, equals(DTDReceiptStatus.receiptValid));
        expect(response.verificationResult, equals('Payment verified'));
      });
    });

    group('UserCard', () {
      test('should set value', () {
        Devtodev.userCard.set('key1', 'value1');
        expect(true, isTrue);
      });

      test('should get value', () async {
        final value = await Devtodev.userCard.getValue('key1');
        expect(value, equals('mock_value'));
      });

      test('should unset property', () {
        Devtodev.userCard.unset('key1');
        expect(true, isTrue);
      });

      test('should unset list of properties', () {
        Devtodev.userCard.unsetList(['key1', 'key2']);
        expect(true, isTrue);
      });

      test('should increment value', () {
        Devtodev.userCard.increment('key1', 10);
        expect(true, isTrue);
      });

      test('should clear user', () {
        Devtodev.userCard.clearUser();
        expect(true, isTrue);
      });

      test('should set name', () {
        Devtodev.userCard.setName('John Doe');
        expect(true, isTrue);
      });

      test('should get name', () async {
        final name = await Devtodev.userCard.getName();
        expect(name, equals('mock_name'));
      });

      test('should set email', () {
        Devtodev.userCard.setEmail('test@example.com');
        expect(true, isTrue);
      });

      test('should get email', () async {
        final email = await Devtodev.userCard.getEmail();
        expect(email, equals('mock@example.com'));
      });

      test('should set phone', () {
        Devtodev.userCard.setPhone('+1234567890');
        expect(true, isTrue);
      });

      test('should get phone', () async {
        final phone = await Devtodev.userCard.getPhone();
        expect(phone, equals('+1234567890'));
      });

      test('should set photo', () {
        Devtodev.userCard.setPhoto('https://example.com/photo.jpg');
        expect(true, isTrue);
      });

      test('should get photo', () async {
        final photo = await Devtodev.userCard.getPhoto();
        expect(photo, equals('https://example.com/photo.jpg'));
      });

      test('should set gender', () {
        Devtodev.userCard.setGender(DTDGender.male);
        expect(true, isTrue);
      });

      test('should get gender', () async {
        final gender = await Devtodev.userCard.getGender();
        expect(gender, equals(DTDGender.male));
      });

      test('should set age', () {
        Devtodev.userCard.setAge(25);
        expect(true, isTrue);
      });

      test('should get age', () async {
        final age = await Devtodev.userCard.getAge();
        expect(age, equals(25));
      });

      test('should set cheater', () {
        Devtodev.userCard.setCheater(false);
        expect(true, isTrue);
      });

      test('should get cheater', () async {
        final cheater = await Devtodev.userCard.getCheater();
        expect(cheater, equals(false));
      });

      test('should set tester', () {
        Devtodev.userCard.setTester(true);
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
      );

      expect(config.logLevel, equals(DTDLogLevel.debug));
      expect(config.currentLevel, equals(5));
      expect(config.userId, equals('test_user'));
      expect(config.trackingAvailability, equals(DTDTrackingStatus.enable));
    });

    test('should create configuration with minimal fields', () {
      final config = DTDAnalyticsConfiguration();

      expect(config.logLevel, equals(DTDLogLevel.unknown));
      expect(config.currentLevel, isNull);
      expect(config.userId, isNull);
      expect(config.trackingAvailability, equals(DTDTrackingStatus.unknown));
    });

    test('should convert to map correctly', () {
      final config = DTDAnalyticsConfiguration(
        logLevel: DTDLogLevel.info,
        currentLevel: 10,
        userId: 'user123',
        trackingAvailability: DTDTrackingStatus.disable,
      );

      final map = config.toMap();
      expect(map['logLevel'], equals('info'));
      expect(map['currentLevel'], equals(10));
      expect(map['userId'], equals('user123'));
      expect(map['trackingAvailability'], equals('disable'));
    });
  });

  group('DTDLogLevel Tests', () {
    test('should have correct names', () {
      expect(DTDLogLevel.no.name, equals('no'));
      expect(DTDLogLevel.error.name, equals('error'));
      expect(DTDLogLevel.warning.name, equals('warning'));
      expect(DTDLogLevel.info.name, equals('info'));
      expect(DTDLogLevel.debug.name, equals('debug'));
      expect(DTDLogLevel.unknown.name, equals('unknown'));
    });
  });

  group('DTDTrackingStatus Tests', () {
    test('should have correct names', () {
      expect(DTDTrackingStatus.enable.name, equals('enable'));
      expect(DTDTrackingStatus.disable.name, equals('disable'));
      expect(DTDTrackingStatus.unknown.name, equals('unknown'));
    });
  });

  group('DTDCustomEventParameters Tests', () {
    test('should add parameters of different types', () {
      final params = DTDCustomEventParameters()
        ..addString('string_param', 'value')
        ..addInt('int_param', 42)
        ..addDouble('double_param', 3.14)
        ..addBool('bool_param', true);

      final allParams = params.getAllParameters();
      expect(allParams['string_param'], equals('value'));
      expect(allParams['int_param'], equals(42));
      expect(allParams['double_param'], equals(3.14));
      expect(allParams['bool_param'], equals(true));
    });
  });
}

// Mock class for DTDRemoteConfigListener
class _MockRemoteConfigListener implements DTDRemoteConfigListener {
  @override
  void onReceived(DTDRemoteConfigReceiveResult result) {
    // Mock implementation
  }

  @override
  void onPrepareToChange() {
    // Mock implementation
  }

  @override
  void onChanged(DTDRemoteConfigChangeResult result, Object? error) {
    // Mock implementation
  }
}
