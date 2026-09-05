library devtodev_web;

// ignore_for_file: deprecated_member_use
// Взаимодействие с веб-SDK построено на dart:js: перевод на dart:js_interop
// означает переписать каждый вызов SDK, и это отдельная работа.
// Исключение — колбэк идентификаторов: Dart-функцию нельзя отдать в
// JavaScript напрямую, а прежний allowInterop из dart:js больше не
// существует, поэтому именно этот вызов идёт через dart:js_interop.
import 'dart:js' as js;
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:devtodev/src/devtodev_platform.dart';
import 'package:devtodev/src/models/dtd_analytics_configuration.dart';
import 'package:devtodev/src/models/dtd_log_level.dart';
import 'package:devtodev/src/models/dtd_tracking_status.dart';
import 'package:devtodev/src/models/enums.dart';
import 'package:devtodev/src/models/dtd_custom_event_parameters.dart';
import 'package:devtodev/src/models/dtd_start_progression_event_parameters.dart';
import 'package:devtodev/src/models/dtd_finish_progression_event_parameters.dart';
import 'package:devtodev/src/models/dtd_verify_response.dart';
import 'package:devtodev/src/listeners/dtd_identifiers_listener.dart';
import 'package:devtodev/src/listeners/dtd_remote_config_listener.dart';

/// Web implementation of DevtodevPlatform
class DevtodevWeb extends DevtodevPlatform {
  static void registerWith(Registrar registrar) {
    DevtodevPlatform.instance = DevtodevWeb();
  }

  DTDLogLevel _logLevel = DTDLogLevel.unknown;
  DTDIdentifiersListener? _identifiersListener;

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
  void initialize(String applicationKey,
      {DTDAnalyticsConfiguration? configuration}) {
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
      if (configuration.trackingAvailability != DTDTrackingStatus.unknown) {
        config['trackingAvailability'] =
            configuration.trackingAvailability == DTDTrackingStatus.enable;
      }
      if (configuration.logLevel != DTDLogLevel.unknown) {
        config['logLevel'] = configuration.logLevel.name;
        _logLevel = configuration.logLevel;
      }
    }

    devtodev
        .callMethod('initialize', [applicationKey, js.JsObject.jsify(config)]);
  }

  @override
  DTDLogLevel get logLevel => _logLevel;

  @override
  void setLogLevel(DTDLogLevel level) {
    _logLevel = level;
    final devtodev = _devtodev;
    if (devtodev != null) {
      try {
        devtodev.callMethod('setLogLevel', [level.name]);
      } catch (e) {
        // Метод может не существовать в Web SDK
      }
    }
  }

  @override
  Future<String> getDeviceId() async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    try {
      final result = devtodev.callMethod('getDeviceId');
      return result?.toString() ?? '';
    } catch (e) {
      return '';
    }
  }

  @override
  Future<String> getSDKVersion() async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    try {
      final result = devtodev.callMethod('getSDKVersion');
      return result?.toString() ?? '';
    } catch (e) {
      return '';
    }
  }

  @override
  Future<String> getUserId() async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    try {
      final result = devtodev.callMethod('getUserId');
      return result?.toString() ?? '';
    } catch (e) {
      return '';
    }
  }

  @override
  void setUserId(String userId) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    devtodev.callMethod('setUserId', [userId]);
  }

  @override
  void replaceUserId(String fromUserId, String toUserId) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    try {
      devtodev.callMethod('replaceUserId', [fromUserId, toUserId]);
    } catch (e) {
      // Метод может не существовать в Web SDK
    }
  }

  @override
  void setIdentifiersListener(DTDIdentifiersListener? listener) {
    _identifiersListener = listener;

    // Объект SDK берётся через dart:js_interop, а не через _devtodev: обёртка
    // Dart-функции (`.toJS`) — значение js_interop, и передавать его через мост
    // dart:js нельзя, конвертер там работает со своим представлением объектов.
    final sdk = globalContext['devtodev'] as JSObject?;
    if (sdk == null) {
      return;
    }

    if (listener != null) {
      void onDevtodevId(JSAny? devtodevId) {
        // SDK отдаёт число, но в зависимости от версии это int или double.
        final id = devtodevId.dartify();
        if (id is num) {
          _identifiersListener?.didReceiveDevtodevId(id.toInt());
        }
      }

      try {
        sdk.callMethod('setIdentifiersListener'.toJS, onDevtodevId.toJS);
      } catch (e) {
        // Метод может не существовать в некоторых версиях Web SDK
      }
    } else {
      // Если listener удален, передаем null
      try {
        sdk.callMethod('setIdentifiersListener'.toJS, null);
      } catch (e) {
        // Игнорируем ошибки при удалении listener
      }
    }
  }

  @override
  void setInitializationCompleteCallback(Function()? callback) {
    // Web SDK инициализируется синхронно
    if (callback != null && _isSDKLoaded) {
      callback();
    }
  }

  @override
  Future<String?> getObfuscatedAccountId() async {
    // Web не поддерживает obfuscated account ID
    return null;
  }

  @override
  Future<int> getCurrentLevel() async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    try {
      final result = devtodev.callMethod('getCurrentLevel');
      return (result as num?)?.toInt() ?? 0;
    } catch (e) {
      return 0;
    }
  }

  @override
  void setCurrentLevel(int level) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    devtodev.callMethod('setCurrentLevel', [level]);
  }

  @override
  void levelUp(int level, {Map<String, int>? balances}) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    if (balances != null) {
      devtodev.callMethod('levelUp', [level, js.JsObject.jsify(balances)]);
    } else {
      devtodev.callMethod('levelUp', [level]);
    }
  }

  @override
  void currentBalance(Map<String, int> balance) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    try {
      devtodev.callMethod('currentBalance', [js.JsObject.jsify(balance)]);
    } catch (e) {
      // Метод может не существовать в Web SDK
    }
  }

  @override
  Future<bool> getTrackingAvailability() async {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    try {
      final result = devtodev.callMethod('getTrackingAvailability');
      return result as bool? ?? true;
    } catch (e) {
      return true;
    }
  }

  @override
  void setTrackingAvailability(bool value) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    devtodev.callMethod('setTrackingAvailability', [value]);
  }

  @override
  void coppaControlEnable() {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    try {
      devtodev.callMethod('coppaControlEnable', []);
    } catch (e) {
      // Метод может не существовать в Web SDK
    }
  }

  @override
  void customEvent(String eventName, {DTDCustomEventParameters? parameters}) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    if (parameters != null) {
      final params = parameters.getAllParameters();
      devtodev
          .callMethod('customEvent', [eventName, js.JsObject.jsify(params)]);
    } else {
      devtodev.callMethod('customEvent', [eventName]);
    }
  }

  @override
  void sendBufferedEvents() {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    try {
      devtodev.callMethod('sendBufferedEvents', []);
    } catch (e) {
      // Метод может не существовать в Web SDK
    }
  }

  @override
  void currencyAccrual(String currencyName, int currencyAmount, String source,
      DTDAccrualType accrualType) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    final params = <String, dynamic>{
      'currencyName': currencyName,
      'currencyAmount': currencyAmount,
      'source': source,
      'accrualType': accrualType.value,
    };
    devtodev.callMethod('currencyAccrual', [js.JsObject.jsify(params)]);
  }

  @override
  void virtualCurrencyPayment(
      String purchaseId, String purchaseType, int purchaseAmount,
      {int? purchasePrice,
      String? purchaseCurrency,
      Map<String, int>? resources}) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    final params = <String, dynamic>{
      'purchaseId': purchaseId,
      'purchaseType': purchaseType,
      'purchaseAmount': purchaseAmount,
    };
    if (purchasePrice != null) params['purchasePrice'] = purchasePrice;
    if (purchaseCurrency != null) params['purchaseCurrency'] = purchaseCurrency;
    if (resources != null) params['resources'] = resources;
    try {
      devtodev
          .callMethod('virtualCurrencyPayment', [js.JsObject.jsify(params)]);
    } catch (e) {
      // Метод может не существовать в Web SDK, используем customEvent
      customEvent('virtualCurrencyPayment',
          parameters: DTDCustomEventParameters()
            ..addString('purchaseId', purchaseId)
            ..addString('purchaseType', purchaseType)
            ..addInt('purchaseAmount', purchaseAmount));
    }
  }

  @override
  void realCurrencyPayment(
      String orderId, double price, String productId, String currencyCode) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    final params = <String, dynamic>{
      'orderId': orderId,
      'price': price,
      'productId': productId,
      'currencyCode': currencyCode,
    };
    try {
      devtodev.callMethod('realCurrencyPayment', [js.JsObject.jsify(params)]);
    } catch (e) {
      // Метод может не существовать в Web SDK, используем customEvent
      customEvent('realCurrencyPayment',
          parameters: DTDCustomEventParameters()
            ..addString('orderId', orderId)
            ..addDouble('price', price)
            ..addString('productId', productId)
            ..addString('currencyCode', currencyCode));
    }
  }

  @override
  void subscriptionPayment(
      {String? orderId,
      double? price,
      String? productId,
      String? currencyCode,
      dynamic transaction,
      dynamic product}) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    final params = <String, dynamic>{};
    if (orderId != null) params['orderId'] = orderId;
    if (price != null) params['price'] = price;
    if (productId != null) params['productId'] = productId;
    if (currencyCode != null) params['currencyCode'] = currencyCode;
    try {
      devtodev.callMethod('subscriptionPayment', [js.JsObject.jsify(params)]);
    } catch (e) {
      // Метод может не существовать в Web SDK
    }
  }

  @override
  void subscriptionHistory(dynamic data) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    try {
      devtodev.callMethod('subscriptionHistory', [data]);
    } catch (e) {
      // Метод может не существовать в Web SDK
    }
  }

  @override
  Future<bool> isRestoreTransactionHistoryRequired() async {
    // Web не поддерживает восстановление истории транзакций
    return false;
  }

  @override
  void startProgressionEvent(String eventName,
      {DTDStartProgressionEventParameters? parameters}) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    final params = <String, dynamic>{};
    if (parameters != null) {
      if (parameters.source != null) {
        params['source'] = parameters.source;
      }
      if (parameters.difficulty != null) {
        params['difficulty'] = parameters.difficulty;
      }
    }
    try {
      devtodev.callMethod(
          'startProgressionEvent', [eventName, js.JsObject.jsify(params)]);
    } catch (e) {
      // Метод может не существовать в Web SDK
    }
  }

  @override
  void finishProgressionEvent(String eventName,
      {DTDFinishProgressionEventParameters? parameters}) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    if (parameters != null) {
      final params = <String, dynamic>{
        'successfulCompletion': parameters.successfulCompletion,
        'duration': parameters.duration,
        'spent': parameters.spent,
        'earned': parameters.earned,
      };
      try {
        devtodev.callMethod(
            'finishProgressionEvent', [eventName, js.JsObject.jsify(params)]);
      } catch (e) {
        // Метод может не существовать в Web SDK
      }
    } else {
      try {
        devtodev.callMethod('finishProgressionEvent', [eventName]);
      } catch (e) {
        // Метод может не существовать в Web SDK
      }
    }
  }

  @override
  void socialNetworkConnect(DTDSocialNetwork socialNetwork) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    try {
      devtodev.callMethod('socialNetworkConnect', [socialNetwork.value]);
    } catch (e) {
      // Метод может не существовать в Web SDK
    }
  }

  @override
  void socialNetworkPost(DTDSocialNetwork socialNetwork, String reason) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    try {
      devtodev.callMethod('socialNetworkPost', [socialNetwork.value, reason]);
    } catch (e) {
      // Метод может не существовать в Web SDK
    }
  }

  @override
  void tutorial(int step) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    try {
      devtodev.callMethod('tutorial', [step]);
    } catch (e) {
      // Метод может не существовать в Web SDK
    }
  }

  @override
  void referrer(Map<DTDReferralProperty, String> utmData) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    final map = <String, String>{};
    utmData.forEach((key, value) {
      map[key.name] = value;
    });
    try {
      devtodev.callMethod('referrer', [js.JsObject.jsify(map)]);
    } catch (e) {
      // Метод может не существовать в Web SDK
    }
  }

  @override
  void adImpression(String network, double revenue,
      {String? placement, String? unit}) {
    final devtodev = _devtodev;
    if (devtodev == null) {
      throw Exception('devtodev is not initialized');
    }
    final params = <String, dynamic>{
      'network': network,
      'revenue': revenue,
    };
    if (placement != null) params['placement'] = placement;
    if (unit != null) params['unit'] = unit;
    try {
      devtodev.callMethod('adImpression', [js.JsObject.jsify(params)]);
    } catch (e) {
      // Метод может не существовать в Web SDK
    }
  }

  @override
  void initializeWithAbTest(
      String applicationKey, DTDRemoteConfigListener listener,
      {DTDAnalyticsConfiguration? configuration}) {
    // Web SDK может не поддерживать AB-Test напрямую
    // Используем обычную инициализацию
    initialize(applicationKey, configuration: configuration);
  }

  @override
  Future<DTDVerifyResponse> verifyPayment(
      {String? receipt, String? signature, String? publicKey}) async {
    // Web не поддерживает Anti-Cheat проверку
    return DTDVerifyResponse(
        receiptStatus: DTDReceiptStatus.receiptInternalError);
  }
}
