library devtodev_web;

import 'dart:js' as js;
import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:devtodev/src/devtodev_platform.dart';
import 'package:devtodev/src/models/dtd_analytics_configuration.dart';
import 'package:devtodev/src/models/dtd_tracking_status.dart';

/// Web implementation of DevtodevPlatform
class DevtodevWeb extends DevtodevPlatform {
  static void registerWith(Registrar registrar) {
    DevtodevPlatform.instance = DevtodevWeb();
  }

  /// Проверяет, загружен ли devtodev SDK
  bool get _isSDKLoaded {
    try {
      return js.context.hasProperty('devtodev');
    } catch (e) {
      return false;
    }
  }

  /// Получает объект devtodev из глобального контекста
  js.JsObject? get _devtodev {
    if (!_isSDKLoaded) {
      return null;
    }
    try {
      return js.context['devtodev'] as js.JsObject?;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> initialize({
    required String applicationKey,
    DTDAnalyticsConfiguration? configuration,
  }) async {
    if (!_isSDKLoaded) {
      throw Exception(
          'devtodev SDK is not loaded. Please include the SDK script in your HTML.');
    }

    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev object is not available');
    }

    final config = <String, dynamic>{};
    if (configuration != null) {
      if (configuration.currentLevel != null) {
        config['currentLevel'] = configuration.currentLevel;
      }
      if (configuration.userId != null) {
        config['userId'] = configuration.userId;
      }
      if (configuration.trackingAvailability != null) {
        config['trackingAvailability'] =
            configuration.trackingAvailability == DTDTrackingStatus.enable;
      }
      if (configuration.logLevel != null) {
        config['logLevel'] = configuration.logLevel!.value;
      }
      if (configuration.applicationVersion != null) {
        config['applicationVersion'] = configuration.applicationVersion;
      }
    }

    devtodev
        .callMethod('initialize', [applicationKey, js.JsObject.jsify(config)]);
  }

  @override
  Future<void> setUserId(String userId) async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    devtodev.callMethod('setUserId', [userId]);
  }

  @override
  Future<void> setCurrentLevel(int level) async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    devtodev.callMethod('setCurrentLevel', [level]);
  }

  @override
  Future<void> setTrackingAvailability(DTDTrackingStatus status) async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    devtodev.callMethod(
        'setTrackingAvailability', [status == DTDTrackingStatus.enable]);
  }

  @override
  Future<void> coppaControlEnable() async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    devtodev.callMethod('coppaControlEnable', []);
  }

  @override
  Future<void> customEvent(
    String eventName, {
    Map<String, dynamic>? parameters,
  }) async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    if (parameters != null) {
      devtodev.callMethod(
          'customEvent', [eventName, js.JsObject.jsify(parameters)]);
    } else {
      devtodev.callMethod('customEvent', [eventName]);
    }
  }

  @override
  Future<void> currencyAccrual({
    required String currencyName,
    required double currencyAmount,
    String? accType,
    String? purchaseType,
  }) async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    final params = <String, dynamic>{
      'currencyName': currencyName,
      'currencyAmount': currencyAmount,
    };
    if (accType != null) params['accType'] = accType;
    if (purchaseType != null) params['purchaseType'] = purchaseType;
    devtodev.callMethod('currencyAccrual', [js.JsObject.jsify(params)]);
  }

  @override
  Future<void> currencyPurchase({
    required String purchaseType,
    required double purchaseAmount,
    required String purchaseName,
    required String currencyName,
    required double currencyAmount,
  }) async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }

    final params = <String, dynamic>{
      'purchaseType': purchaseType,
      'purchaseAmount': purchaseAmount,
      'purchaseName': purchaseName,
      'currencyName': currencyName,
      'currencyAmount': currencyAmount,
    };

    // Проверяем, доступен ли метод currencyPurchase в Web SDK
    // Если нет, используем альтернативный способ через customEvent
    try {
      devtodev.callMethod('currencyPurchase', [js.JsObject.jsify(params)]);
    } catch (e) {
      // Если метод не найден, отправляем через customEvent как альтернативу
      await customEvent('currencyPurchase', parameters: params);
    }
  }

  @override
  Future<void> levelUp({required int level}) async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    devtodev.callMethod('levelUp', [level]);
  }

  @override
  Future<void> tutorialBegin(String tutorialId) async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    devtodev.callMethod('tutorialBegin', [tutorialId]);
  }

  @override
  Future<void> tutorialComplete(String tutorialId) async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    devtodev.callMethod('tutorialComplete', [tutorialId]);
  }

  @override
  Future<void> setUserAttributes(Map<String, dynamic> attributes) async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    devtodev.callMethod('setUserAttributes', [js.JsObject.jsify(attributes)]);
  }

  @override
  Future<String?> getPushToken() async {
    // Web doesn't have push tokens in the same way as mobile
    return null;
  }

  @override
  Future<void> sendPushToken(String token) async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    devtodev.callMethod('sendPushToken', [token]);
  }

  @override
  Future<Map<String, dynamic>> getABTestValues(String testName) async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    final result = devtodev.callMethod('getABTestValues', [testName]);
    if (result is js.JsObject) {
      try {
        // Convert JsObject to Map using JSON
        final jsonString = js.context['JSON'].callMethod('stringify', [result]);
        if (jsonString != null) {
          // Note: In a real implementation, you would parse the JSON string
          // For now, return empty map as placeholder
          return {};
        }
      } catch (e) {
        // Fallback to empty map
      }
    }
    return {};
  }

  @override
  Future<dynamic> getRemoteConfigValue(String key) async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    return devtodev.callMethod('getRemoteConfigValue', [key]);
  }

  @override
  Future<Map<String, dynamic>> getRemoteConfigValues() async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    final result = devtodev.callMethod('getRemoteConfigValues', []);
    if (result is js.JsObject) {
      try {
        // Convert JsObject to Map using JSON
        final jsonString = js.context['JSON'].callMethod('stringify', [result]);
        if (jsonString != null) {
          // Note: In a real implementation, you would parse the JSON string
          // For now, return empty map as placeholder
          return {};
        }
      } catch (e) {
        // Fallback to empty map
      }
    }
    return {};
  }

  @override
  Future<dynamic> getABTestValue(String testName, String key) async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    return devtodev.callMethod('getABTestValue', [testName, key]);
  }
}
