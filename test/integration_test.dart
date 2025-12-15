import 'package:flutter_test/flutter_test.dart';
import 'package:devtodev/devtodev.dart';
import 'package:devtodev/src/models/dtd_analytics_configuration.dart';
import 'package:devtodev/src/models/dtd_log_level.dart';
import 'package:devtodev/src/models/dtd_tracking_status.dart';

/// Интеграционные тесты для проверки работы плагина
/// 
/// Эти тесты проверяют полный цикл работы методов плагина
/// и их взаимодействие с нативными платформами.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Integration Tests - Full Workflow', () {
    test('Complete user journey', () async {
      // 1. Инициализация
      final config = DTDAnalyticsConfiguration(
        logLevel: DTDLogLevel.info,
        currentLevel: 1,
        userId: 'integration_test_user',
        trackingAvailability: DTDTrackingStatus.enable,
      );

      await Devtodev.initialize(
        applicationKey: 'test_integration_key',
        configuration: config,
      );

      // 2. Установка пользовательских данных
      await Devtodev.setUserId('integration_test_user');
      await Devtodev.setCurrentLevel(1);

      // 3. Отслеживание событий
      await Devtodev.customEvent('user_started_session');
      await Devtodev.customEvent('user_opened_menu', parameters: {
        'menu_type': 'main',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });

      // 4. Отслеживание валюты
      await Devtodev.currencyAccrual(
        currencyName: 'coins',
        currencyAmount: 100.0,
        accType: 'quest_reward',
        purchaseType: 'earned',
      );

      // 5. Отслеживание уровня
      await Devtodev.levelUp(level: 2);

      // 6. Отслеживание туториала
      await Devtodev.tutorialBegin('tutorial_1');
      await Devtodev.tutorialComplete('tutorial_1');

      // 7. Установка атрибутов пользователя
      await Devtodev.setUserAttributes({
        'age': 25,
        'country': 'US',
        'premium': false,
      });

      // 8. Покупка валюты
      await Devtodev.currencyPurchase(
        purchaseType: 'in_app',
        purchaseAmount: 4.99,
        purchaseName: 'coins_pack_small',
        currencyName: 'coins',
        currencyAmount: 500.0,
      );

      // Если все методы выполнились без исключений, тест пройден
      expect(true, isTrue);
    });

    test('Game progression workflow', () async {
      await Devtodev.initialize(applicationKey: 'test_key');

      // Начало уровня
      await Devtodev.setCurrentLevel(5);
      await Devtodev.customEvent('level_started', parameters: {
        'level_id': 5,
        'difficulty': 'normal',
      });

      // Прогресс в уровне
      await Devtodev.currencyAccrual(
        currencyName: 'points',
        currencyAmount: 50.0,
        accType: 'enemy_kill',
        purchaseType: 'earned',
      );

      // Завершение уровня
      await Devtodev.levelUp(level: 6);
      await Devtodev.customEvent('level_completed', parameters: {
        'level_id': 5,
        'score': 1000,
        'time_spent': 120,
      });
    });

    test('User attributes workflow', () async {
      await Devtodev.initialize(applicationKey: 'test_key');

      // Установка базовых атрибутов
      await Devtodev.setUserAttributes({
        'name': 'Test User',
        'email': 'test@example.com',
      });

      // Обновление атрибутов
      await Devtodev.setUserAttributes({
        'age': 30,
        'premium': true,
      });

      // Установка зарезервированных атрибутов
      await Devtodev.setUserAttributes({
        'gender': 'male',
        'age': 30,
        'cheater': false,
      });
    });

    test('Currency tracking workflow', () async {
      await Devtodev.initialize(applicationKey: 'test_key');

      // Начисление валюты
      await Devtodev.currencyAccrual(
        currencyName: 'gold',
        currencyAmount: 1000.0,
        accType: 'quest',
        purchaseType: 'earned',
      );

      // Покупка валюты
      await Devtodev.currencyPurchase(
        purchaseType: 'in_app',
        purchaseAmount: 9.99,
        purchaseName: 'gold_pack_large',
        currencyName: 'gold',
        currencyAmount: 5000.0,
      );

      // Трата валюты (отслеживается через customEvent)
      await Devtodev.customEvent('currency_spent', parameters: {
        'currency_name': 'gold',
        'amount': 500.0,
        'item_purchased': 'weapon_upgrade',
      });
    });

    test('Tutorial tracking workflow', () async {
      await Devtodev.initialize(applicationKey: 'test_key');

      // Начало туториала
      await Devtodev.tutorialBegin('tutorial_intro');

      // Промежуточные шаги (можно отслеживать через customEvent)
      await Devtodev.customEvent('tutorial_step', parameters: {
        'tutorial_id': 'tutorial_intro',
        'step': 1,
      });

      // Завершение туториала
      await Devtodev.tutorialComplete('tutorial_intro');
    });

    test('Error handling workflow', () async {
      await Devtodev.initialize(applicationKey: 'test_key');

      // Тест с пустыми значениями
      await Devtodev.setUserId('');
      await Devtodev.setCurrentLevel(0);
      await Devtodev.customEvent('');

      // Тест с некорректными типами данных
      await Devtodev.setUserAttributes({
        'string_value': 'test',
        'int_value': 123,
        'double_value': 45.67,
        'bool_value': true,
      });
    });
  });

  group('Integration Tests - Edge Cases', () {
    test('Multiple rapid calls', () async {
      await Devtodev.initialize(applicationKey: 'test_key');

      // Быстрые последовательные вызовы
      for (int i = 0; i < 10; i++) {
        await Devtodev.customEvent('rapid_event_$i');
      }
    });

    test('Large parameter sets', () async {
      await Devtodev.initialize(applicationKey: 'test_key');

      final largeParams = <String, dynamic>{};
      for (int i = 0; i < 50; i++) {
        largeParams['param_$i'] = 'value_$i';
      }

      await Devtodev.customEvent('large_event', parameters: largeParams);
    });

    test('Unicode and special characters', () async {
      await Devtodev.initialize(applicationKey: 'test_key');

      await Devtodev.setUserId('用户_123');
      await Devtodev.customEvent('事件_测试', parameters: {
        '参数': '值',
        'emoji': '🎮',
      });
      await Devtodev.setUserAttributes({
        'name': 'Иван Иванов',
        'description': 'Тестовый пользователь',
      });
    });

    test('Very long strings', () async {
      await Devtodev.initialize(applicationKey: 'test_key');

      final longString = 'a' * 1000;
      await Devtodev.setUserId(longString);
      await Devtodev.customEvent('long_event', parameters: {
        'long_param': longString,
      });
    });

    test('Negative and zero values', () async {
      await Devtodev.initialize(applicationKey: 'test_key');

      await Devtodev.setCurrentLevel(0);
      await Devtodev.setCurrentLevel(-1);
      await Devtodev.currencyAccrual(
        currencyName: 'coins',
        currencyAmount: 0.0,
      );
      await Devtodev.currencyAccrual(
        currencyName: 'coins',
        currencyAmount: -100.0,
      );
    });
  });

  group('Integration Tests - Configuration', () {
    test('All log levels', () async {
      final levels = [
        DTDLogLevel.none,
        DTDLogLevel.error,
        DTDLogLevel.warning,
        DTDLogLevel.info,
        DTDLogLevel.debug,
      ];

      for (final level in levels) {
        final config = DTDAnalyticsConfiguration(logLevel: level);
        await Devtodev.initialize(
          applicationKey: 'test_key',
          configuration: config,
        );
      }
    });

    test('All tracking statuses', () async {
      await Devtodev.initialize(applicationKey: 'test_key');

      await Devtodev.setTrackingAvailability(DTDTrackingStatus.enable);
      await Devtodev.setTrackingAvailability(DTDTrackingStatus.disable);
    });

    test('Configuration combinations', () async {
      // Минимальная конфигурация
      await Devtodev.initialize(applicationKey: 'test_key');

      // Полная конфигурация
      final fullConfig = DTDAnalyticsConfiguration(
        logLevel: DTDLogLevel.debug,
        currentLevel: 10,
        userId: 'test_user',
        trackingAvailability: DTDTrackingStatus.enable,
        applicationVersion: '1.0.0',
      );
      await Devtodev.initialize(
        applicationKey: 'test_key',
        configuration: fullConfig,
      );

      // Частичная конфигурация
      final partialConfig = DTDAnalyticsConfiguration(
        logLevel: DTDLogLevel.error,
        userId: 'partial_user',
      );
      await Devtodev.initialize(
        applicationKey: 'test_key',
        configuration: partialConfig,
      );
    });
  });
}

