library devtodev;

export 'src/devtodev_platform.dart';
export 'src/models/dtd_analytics_configuration.dart';
export 'src/models/dtd_log_level.dart';
export 'src/models/dtd_tracking_status.dart';

import 'src/devtodev_platform.dart';
import 'src/models/dtd_analytics_configuration.dart';
import 'src/models/dtd_tracking_status.dart';

/// Главный класс для работы с devtodev SDK
class Devtodev {
  Devtodev._();

  /// Инициализация SDK
  ///
  /// [applicationKey] - идентификатор приложения из настроек devtodev
  /// [configuration] - опциональная конфигурация SDK
  static Future<void> initialize({
    required String applicationKey,
    DTDAnalyticsConfiguration? configuration,
  }) {
    return DevtodevPlatform.instance.initialize(
      applicationKey: applicationKey,
      configuration: configuration,
    );
  }

  /// Установка пользовательского идентификатора
  static Future<void> setUserId(String userId) {
    return DevtodevPlatform.instance.setUserId(userId);
  }

  /// Установка текущего уровня игрока
  static Future<void> setCurrentLevel(int level) {
    return DevtodevPlatform.instance.setCurrentLevel(level);
  }

  /// Установка статуса трекинга
  ///
  /// Используйте [DTDTrackingStatus.disable] для отключения трекинга
  /// в соответствии с GDPR
  static Future<void> setTrackingAvailability(DTDTrackingStatus status) {
    return DevtodevPlatform.instance.setTrackingAvailability(status);
  }

  /// Включение COPPA режима
  ///
  /// Должно быть вызвано до инициализации SDK для приложений,
  /// нацеленных на детей до 13 лет
  static Future<void> coppaControlEnable() {
    return DevtodevPlatform.instance.coppaControlEnable();
  }

  /// Отправка кастомного события
  ///
  /// [eventName] - название события
  /// [parameters] - опциональные параметры события
  static Future<void> customEvent(
    String eventName, {
    Map<String, dynamic>? parameters,
  }) {
    return DevtodevPlatform.instance.customEvent(
      eventName,
      parameters: parameters,
    );
  }

  /// Начисление валюты
  ///
  /// [currencyName] - название валюты
  /// [currencyAmount] - количество валюты
  /// [accType] - тип начисления (например, 'earned', 'purchased')
  /// [purchaseType] - тип покупки (например, 'in_app', 'real')
  static Future<void> currencyAccrual({
    required String currencyName,
    required double currencyAmount,
    String? accType,
    String? purchaseType,
  }) {
    return DevtodevPlatform.instance.currencyAccrual(
      currencyName: currencyName,
      currencyAmount: currencyAmount,
      accType: accType,
      purchaseType: purchaseType,
    );
  }

  /// Покупка валюты
  ///
  /// [purchaseType] - тип покупки
  /// [purchaseAmount] - стоимость покупки
  /// [purchaseName] - название покупки
  /// [currencyName] - название валюты
  /// [currencyAmount] - количество валюты
  static Future<void> currencyPurchase({
    required String purchaseType,
    required double purchaseAmount,
    required String purchaseName,
    required String currencyName,
    required double currencyAmount,
  }) {
    return DevtodevPlatform.instance.currencyPurchase(
      purchaseType: purchaseType,
      purchaseAmount: purchaseAmount,
      purchaseName: purchaseName,
      currencyName: currencyName,
      currencyAmount: currencyAmount,
    );
  }

  /// Повышение уровня игрока
  static Future<void> levelUp({required int level}) {
    return DevtodevPlatform.instance.levelUp(level: level);
  }

  /// Начало туториала
  static Future<void> tutorialBegin(String tutorialId) {
    return DevtodevPlatform.instance.tutorialBegin(tutorialId);
  }

  /// Завершение туториала
  static Future<void> tutorialComplete(String tutorialId) {
    return DevtodevPlatform.instance.tutorialComplete(tutorialId);
  }

  /// Установка атрибутов пользователя
  ///
  /// [attributes] - карта атрибутов (ключ-значение)
  static Future<void> setUserAttributes(Map<String, dynamic> attributes) {
    return DevtodevPlatform.instance.setUserAttributes(attributes);
  }

  /// Получение токена для push-уведомлений
  static Future<String?> getPushToken() {
    return DevtodevPlatform.instance.getPushToken();
  }

  /// Отправка push-токена на сервер devtodev
  static Future<void> sendPushToken(String token) {
    return DevtodevPlatform.instance.sendPushToken(token);
  }

  /// Получение значения из A/B теста
  ///
  /// [testName] - название A/B теста
  /// [key] - ключ значения
  static Future<dynamic> getABTestValue(String testName, String key) {
    return DevtodevPlatform.instance.getABTestValue(testName, key);
  }

  /// Получение всех значений A/B теста
  ///
  /// [testName] - название A/B теста
  static Future<Map<String, dynamic>> getABTestValues(String testName) {
    return DevtodevPlatform.instance.getABTestValues(testName);
  }

  /// Получение значения из Remote Config
  ///
  /// [key] - ключ значения
  static Future<dynamic> getRemoteConfigValue(String key) {
    return DevtodevPlatform.instance.getRemoteConfigValue(key);
  }

  /// Получение всех значений Remote Config
  static Future<Map<String, dynamic>> getRemoteConfigValues() {
    return DevtodevPlatform.instance.getRemoteConfigValues();
  }
}
