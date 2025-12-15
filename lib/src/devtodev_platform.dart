import 'package:flutter/services.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'models/dtd_analytics_configuration.dart';
import 'models/dtd_tracking_status.dart';

/// Абстрактный класс для платформенной реализации devtodev
abstract class DevtodevPlatform extends PlatformInterface {
  static DevtodevPlatform _instance = MethodChannelDevtodev();

  static DevtodevPlatform get instance => _instance;

  static set instance(DevtodevPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  static final Object _token = Object();

  DevtodevPlatform() : super(token: _token);

  /// Инициализация SDK
  Future<void> initialize({
    required String applicationKey,
    DTDAnalyticsConfiguration? configuration,
  });

  /// Установка пользовательского ID
  Future<void> setUserId(String userId);

  /// Установка текущего уровня
  Future<void> setCurrentLevel(int level);

  /// Установка статуса трекинга
  Future<void> setTrackingAvailability(DTDTrackingStatus status);

  /// Включение COPPA режима
  Future<void> coppaControlEnable();

  /// Отправка кастомного события
  Future<void> customEvent(
    String eventName, {
    Map<String, dynamic>? parameters,
  });

  /// Начисление валюты
  Future<void> currencyAccrual({
    required String currencyName,
    required double currencyAmount,
    String? accType,
    String? purchaseType,
  });

  /// Покупка валюты
  Future<void> currencyPurchase({
    required String purchaseType,
    required double purchaseAmount,
    required String purchaseName,
    required String currencyName,
    required double currencyAmount,
  });

  /// Повышение уровня
  Future<void> levelUp({required int level});

  /// Начало туториала
  Future<void> tutorialBegin(String tutorialId);

  /// Завершение туториала
  Future<void> tutorialComplete(String tutorialId);

  /// Установка атрибутов пользователя
  Future<void> setUserAttributes(Map<String, dynamic> attributes);

  /// Получение токена для push-уведомлений
  Future<String?> getPushToken();

  /// Отправка push-токена на сервер
  Future<void> sendPushToken(String token);

  /// Получение значения из A/B теста
  Future<dynamic> getABTestValue(String testName, String key);

  /// Получение всех значений A/B теста
  Future<Map<String, dynamic>> getABTestValues(String testName);

  /// Получение значения из Remote Config
  Future<dynamic> getRemoteConfigValue(String key);

  /// Получение всех значений Remote Config
  Future<Map<String, dynamic>> getRemoteConfigValues();
}

/// Реализация через MethodChannel
class MethodChannelDevtodev extends DevtodevPlatform {
  static const MethodChannel _channel = MethodChannel('devtodev');

  @override
  Future<void> initialize({
    required String applicationKey,
    DTDAnalyticsConfiguration? configuration,
  }) async {
    await _channel.invokeMethod('initialize', {
      'applicationKey': applicationKey,
      if (configuration != null) 'configuration': configuration.toMap(),
    });
  }

  @override
  Future<void> setUserId(String userId) async {
    await _channel.invokeMethod('setUserId', {'userId': userId});
  }

  @override
  Future<void> setCurrentLevel(int level) async {
    await _channel.invokeMethod('setCurrentLevel', {'level': level});
  }

  @override
  Future<void> setTrackingAvailability(DTDTrackingStatus status) async {
    await _channel.invokeMethod('setTrackingAvailability', {
      'status': status.value,
    });
  }

  @override
  Future<void> coppaControlEnable() async {
    await _channel.invokeMethod('coppaControlEnable');
  }

  @override
  Future<void> customEvent(
    String eventName, {
    Map<String, dynamic>? parameters,
  }) async {
    await _channel.invokeMethod('customEvent', {
      'eventName': eventName,
      if (parameters != null) 'parameters': parameters,
    });
  }

  @override
  Future<void> currencyAccrual({
    required String currencyName,
    required double currencyAmount,
    String? accType,
    String? purchaseType,
  }) async {
    await _channel.invokeMethod('currencyAccrual', {
      'currencyName': currencyName,
      'currencyAmount': currencyAmount,
      if (accType != null) 'accType': accType,
      if (purchaseType != null) 'purchaseType': purchaseType,
    });
  }

  @override
  Future<void> currencyPurchase({
    required String purchaseType,
    required double purchaseAmount,
    required String purchaseName,
    required String currencyName,
    required double currencyAmount,
  }) async {
    await _channel.invokeMethod('currencyPurchase', {
      'purchaseType': purchaseType,
      'purchaseAmount': purchaseAmount,
      'purchaseName': purchaseName,
      'currencyName': currencyName,
      'currencyAmount': currencyAmount,
    });
  }

  @override
  Future<void> levelUp({required int level}) async {
    await _channel.invokeMethod('levelUp', {'level': level});
  }

  @override
  Future<void> tutorialBegin(String tutorialId) async {
    await _channel.invokeMethod('tutorialBegin', {'tutorialId': tutorialId});
  }

  @override
  Future<void> tutorialComplete(String tutorialId) async {
    await _channel.invokeMethod('tutorialComplete', {'tutorialId': tutorialId});
  }

  @override
  Future<void> setUserAttributes(Map<String, dynamic> attributes) async {
    await _channel
        .invokeMethod('setUserAttributes', {'attributes': attributes});
  }

  @override
  Future<String?> getPushToken() async {
    return await _channel.invokeMethod<String>('getPushToken');
  }

  @override
  Future<void> sendPushToken(String token) async {
    await _channel.invokeMethod('sendPushToken', {'token': token});
  }

  @override
  Future<dynamic> getABTestValue(String testName, String key) async {
    return await _channel.invokeMethod('getABTestValue', {
      'testName': testName,
      'key': key,
    });
  }

  @override
  Future<Map<String, dynamic>> getABTestValues(String testName) async {
    final result =
        await _channel.invokeMethod<Map<Object?, Object?>>('getABTestValues', {
      'testName': testName,
    });
    return Map<String, dynamic>.from(result ?? {});
  }

  @override
  Future<dynamic> getRemoteConfigValue(String key) async {
    return await _channel.invokeMethod('getRemoteConfigValue', {'key': key});
  }

  @override
  Future<Map<String, dynamic>> getRemoteConfigValues() async {
    final result = await _channel
        .invokeMethod<Map<Object?, Object?>>('getRemoteConfigValues');
    return Map<String, dynamic>.from(result ?? {});
  }
}
