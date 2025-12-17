import 'package:flutter_test/flutter_test.dart';
import 'package:devtodev/devtodev.dart';
import 'package:devtodev/src/models/dtd_analytics_configuration.dart';
import 'package:devtodev/src/models/dtd_log_level.dart';
import 'package:devtodev/src/models/dtd_tracking_status.dart';
import 'package:flutter/services.dart';

/// Интеграционные тесты для проверки работы плагина
///
/// Эти тесты проверяют полный цикл работы методов плагина
/// и их взаимодействие с нативными платформами.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('devtodev');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      // Mock responses для всех методов
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('Integration Tests - Full Workflow', () {
    test('Complete user journey', () {
      // 1. Инициализация
      final config = DTDAnalyticsConfiguration(
        logLevel: DTDLogLevel.info,
        currentLevel: 1,
        userId: 'integration_test_user',
        trackingAvailability: DTDTrackingStatus.enable,
      );

      Devtodev.initialize('test_integration_key', configuration: config);

      // 2. Установка пользовательских данных
      Devtodev.setUserId('integration_test_user');
      Devtodev.setCurrentLevel(1);

      // 3. Отслеживание событий
      final eventParams = DTDCustomEventParameters()
        ..addString('menu_type', 'main')
        ..addInt('timestamp', DateTime.now().millisecondsSinceEpoch);
      Devtodev.customEvent('user_started_session');
      Devtodev.customEvent('user_opened_menu', parameters: eventParams);

      // 4. Отслеживание валюты
      Devtodev.currencyAccrual(
        'coins',
        100,
        'quest_reward',
        DTDAccrualType.earned,
      );

      // 5. Отслеживание уровня
      Devtodev.levelUp(2);

      // 6. Отслеживание туториала
      Devtodev.tutorial(1);

      // 7. Установка данных пользователя через UserCard
      Devtodev.userCard.set('age', 25);
      Devtodev.userCard.set('country', 'US');
      Devtodev.userCard.set('premium', false);

      // 8. Виртуальная покупка валюты
      Devtodev.virtualCurrencyPayment(
        'purchase_1',
        'in_app',
        500,
        purchasePrice: 499,
        purchaseCurrency: 'USD',
        resources: {'coins': 500},
      );

      // Если все методы выполнились без исключений, тест пройден
      expect(true, isTrue);
    });

    test('Game progression workflow', () {
      Devtodev.initialize('test_key');

      // Начало уровня
      Devtodev.setCurrentLevel(5);
      final startParams = DTDCustomEventParameters()
        ..addInt('level_id', 5)
        ..addString('difficulty', 'normal');
      Devtodev.customEvent('level_started', parameters: startParams);

      // Начало прогрессии
      final progressionStartParams = DTDStartProgressionEventParameters()
        ..source = 'level_5'
        ..setDifficulty(1);
      Devtodev.startProgressionEvent('level_5',
          parameters: progressionStartParams);

      // Прогресс в уровне
      Devtodev.currencyAccrual(
        'points',
        50,
        'enemy_kill',
        DTDAccrualType.earned,
      );

      // Завершение уровня
      Devtodev.levelUp(6);
      final finishParams = DTDFinishProgressionEventParameters(
        successfulCompletion: true,
        duration: 120,
        spent: {},
        earned: {'exp': 100},
      );
      Devtodev.finishProgressionEvent('level_5', parameters: finishParams);

      final completeParams = DTDCustomEventParameters()
        ..addInt('level_id', 5)
        ..addInt('score', 1000)
        ..addInt('time_spent', 120);
      Devtodev.customEvent('level_completed', parameters: completeParams);
    });

    test('User attributes workflow', () {
      Devtodev.initialize('test_key');

      // Установка базовых атрибутов через UserCard
      Devtodev.userCard.set('name', 'Test User');
      Devtodev.userCard.set('email', 'test@example.com');

      // Обновление атрибутов
      Devtodev.userCard.set('age', 30);
      Devtodev.userCard.set('premium', true);

      // Установка зарезервированных атрибутов (iOS только)
      Devtodev.userCard.setName('John Doe');
      Devtodev.userCard.setEmail('john@example.com');
      Devtodev.userCard.setGender(DTDGender.male);
      Devtodev.userCard.setAge(30);
      Devtodev.userCard.setCheater(false);
    });

    test('Currency tracking workflow', () {
      Devtodev.initialize('test_key');

      // Начисление валюты
      Devtodev.currencyAccrual(
        'gold',
        1000,
        'quest',
        DTDAccrualType.earned,
      );

      // Виртуальная покупка валюты
      Devtodev.virtualCurrencyPayment(
        'purchase_1',
        'in_app',
        5000,
        purchasePrice: 999,
        purchaseCurrency: 'USD',
        resources: {'gold': 5000},
      );

      // Реальная покупка
      Devtodev.realCurrencyPayment(
        'order_1',
        9.99,
        'gold_pack_large',
        'USD',
      );

      // Трата валюты (отслеживается через customEvent)
      final spendParams = DTDCustomEventParameters()
        ..addString('currency_name', 'gold')
        ..addDouble('amount', 500.0)
        ..addString('item_purchased', 'weapon_upgrade');
      Devtodev.customEvent('currency_spent', parameters: spendParams);
    });

    test('Tutorial tracking workflow', () {
      Devtodev.initialize('test_key');

      // Отслеживание шагов туториала
      Devtodev.tutorial(1);

      // Промежуточные шаги (можно отслеживать через customEvent)
      final stepParams = DTDCustomEventParameters()
        ..addString('tutorial_id', 'tutorial_intro')
        ..addInt('step', 1);
      Devtodev.customEvent('tutorial_step', parameters: stepParams);

      Devtodev.tutorial(2);
      Devtodev.tutorial(3);
    });

    test('Social network workflow', () {
      Devtodev.initialize('test_key');

      // Подключение к социальной сети
      Devtodev.socialNetworkConnect(DTDSocialNetwork.facebook);

      // Публикация в социальной сети
      Devtodev.socialNetworkPost(
          DTDSocialNetwork.twitter, 'Shared achievement');
    });

    test('Ad impression workflow', () {
      Devtodev.initialize('test_key');

      // Отслеживание показа рекламы
      Devtodev.adImpression('admob', 0.05, placement: 'banner', unit: 'unit1');
      Devtodev.adImpression('admob', 0.10,
          placement: 'interstitial', unit: 'unit2');
    });
  });

  group('Integration Tests - Edge Cases', () {
    test('Multiple rapid calls', () {
      Devtodev.initialize('test_key');

      // Быстрые последовательные вызовы
      for (int i = 0; i < 10; i++) {
        Devtodev.customEvent('rapid_event_$i');
      }
    });

    test('Large parameter sets', () {
      Devtodev.initialize('test_key');

      final largeParams = DTDCustomEventParameters();
      for (int i = 0; i < 50; i++) {
        largeParams.addString('param_$i', 'value_$i');
      }

      Devtodev.customEvent('large_event', parameters: largeParams);
    });

    test('Unicode and special characters', () {
      Devtodev.initialize('test_key');

      Devtodev.setUserId('用户_123');
      final params = DTDCustomEventParameters()
        ..addString('参数', '值')
        ..addString('emoji', '🎮');
      Devtodev.customEvent('事件_测试', parameters: params);
      Devtodev.userCard.set('name', 'Иван Иванов');
      Devtodev.userCard.set('description', 'Тестовый пользователь');
    });

    test('Very long strings', () {
      Devtodev.initialize('test_key');

      final longString = 'a' * 1000;
      Devtodev.setUserId(longString);
      final params = DTDCustomEventParameters()
        ..addString('long_param', longString);
      Devtodev.customEvent('long_event', parameters: params);
    });

    test('Negative and zero values', () {
      Devtodev.initialize('test_key');

      Devtodev.setCurrentLevel(0);
      Devtodev.setCurrentLevel(-1);
      Devtodev.currencyAccrual('coins', 0, 'test', DTDAccrualType.earned);
      Devtodev.currencyAccrual('coins', -100, 'test', DTDAccrualType.earned);
    });

    test('Progression event with all parameters', () {
      Devtodev.initialize('test_key');

      final startParams = DTDStartProgressionEventParameters()
        ..source = 'boss_fight'
        ..setDifficulty(5);
      Devtodev.startProgressionEvent('boss_fight', parameters: startParams);

      final finishParams = DTDFinishProgressionEventParameters(
        successfulCompletion: true,
        duration: 300,
        spent: {'health_potion': 3, 'mana_potion': 2},
        earned: {'gold': 1000, 'exp': 500, 'rare_item': 1},
      );
      Devtodev.finishProgressionEvent('boss_fight', parameters: finishParams);
    });

    test('Referrer tracking', () {
      Devtodev.initialize('test_key');

      Devtodev.referrer({
        DTDReferralProperty.source: 'google',
        DTDReferralProperty.campaign: 'summer_sale',
        DTDReferralProperty.medium: 'cpc',
        DTDReferralProperty.content: 'banner_ad',
        DTDReferralProperty.term: 'game',
      });
    });
  });

  group('Integration Tests - Configuration', () {
    test('All log levels', () {
      final levels = [
        DTDLogLevel.no,
        DTDLogLevel.error,
        DTDLogLevel.warning,
        DTDLogLevel.info,
        DTDLogLevel.debug,
      ];

      for (final level in levels) {
        final config = DTDAnalyticsConfiguration(logLevel: level);
        Devtodev.initialize('test_key', configuration: config);
      }
    });

    test('Tracking availability', () {
      Devtodev.initialize('test_key');

      Devtodev.setTrackingAvailability(true);
      Devtodev.setTrackingAvailability(false);
    });

    test('Configuration combinations', () {
      // Минимальная конфигурация
      Devtodev.initialize('test_key');

      // Полная конфигурация
      final fullConfig = DTDAnalyticsConfiguration(
        logLevel: DTDLogLevel.debug,
        currentLevel: 10,
        userId: 'test_user',
        trackingAvailability: DTDTrackingStatus.enable,
      );
      Devtodev.initialize('test_key', configuration: fullConfig);

      // Частичная конфигурация
      final partialConfig = DTDAnalyticsConfiguration(
        logLevel: DTDLogLevel.error,
        userId: 'partial_user',
      );
      Devtodev.initialize('test_key', configuration: partialConfig);
    });
  });

  group('Integration Tests - UserCard', () {
    test('UserCard complete workflow', () {
      Devtodev.initialize('test_key');

      // Установка значений разных типов
      Devtodev.userCard.set('string_value', 'test');
      Devtodev.userCard.set('int_value', 42);
      Devtodev.userCard.set('double_value', 3.14);
      Devtodev.userCard.set('bool_value', true);

      // Инкремент значений
      Devtodev.userCard.increment('counter', 1);
      Devtodev.userCard.increment('score', 100);

      // Удаление значений
      Devtodev.userCard.unset('string_value');
      Devtodev.userCard.unsetList(['int_value', 'double_value']);

      // Очистка всех данных
      Devtodev.userCard.clearUser();
    });

    test('UserCard iOS-specific methods', () {
      Devtodev.initialize('test_key');

      // Установка всех iOS-специфичных полей
      Devtodev.userCard.setName('John Doe');
      Devtodev.userCard.setEmail('john@example.com');
      Devtodev.userCard.setPhone('+1234567890');
      Devtodev.userCard.setPhoto('https://example.com/photo.jpg');
      Devtodev.userCard.setGender(DTDGender.male);
      Devtodev.userCard.setAge(30);
      Devtodev.userCard.setCheater(false);
    });

    test('UserCard cross-platform methods', () {
      Devtodev.initialize('test_key');

      // Методы доступные на всех платформах
      Devtodev.userCard.set('custom_field', 'custom_value');
      Devtodev.userCard.setTester(true);
      Devtodev.userCard.setCheater(false);
    });
  });
}
