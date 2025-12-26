import 'dart:async';
import 'package:flutter/services.dart';
import 'devtodev_platform.dart';
import 'models/dtd_analytics_configuration.dart';
import 'models/dtd_log_level.dart';
import 'models/enums.dart';
import 'models/dtd_custom_event_parameters.dart';
import 'models/dtd_start_progression_event_parameters.dart';
import 'models/dtd_finish_progression_event_parameters.dart';
import 'models/dtd_verify_response.dart';
import 'listeners/dtd_identifiers_listener.dart';
import 'listeners/dtd_remote_config_listener.dart';

/// Реализация через MethodChannel
class MethodChannelDevtodev extends DevtodevPlatform {
  static const MethodChannel _channel = MethodChannel('devtodev');
  static const EventChannel _eventChannel = EventChannel('devtodev/events');
  
  DTDIdentifiersListener? _identifiersListener;
  Function()? _initializationCompleteCallback;
  // ignore: unused_field
  late final StreamSubscription<dynamic> _eventSubscription;
  
  MethodChannelDevtodev() {
    _eventSubscription = _eventChannel.receiveBroadcastStream().listen(
      _handleEvent,
      onError: (error) {
        // Обработка ошибок потока событий
      },
    );
  }
  
  void _handleEvent(dynamic event) {
    if (event is Map) {
      final eventType = event['type'] as String?;
      
      switch (eventType) {
        case 'identifiersListener.didReceiveDevtodevId':
          final devtodevId = event['devtodevId'] as int?;
          if (devtodevId != null) {
            _identifiersListener?.didReceiveDevtodevId(devtodevId);
          }
          break;
        case 'initializationComplete':
          _initializationCompleteCallback?.call();
          break;
      }
    }
  }

  @override
  void initialize(String applicationKey,
      {DTDAnalyticsConfiguration? configuration}) {
    _channel.invokeMethod('initialize', {
      'applicationKey': applicationKey,
      if (configuration != null) 'configuration': configuration.toMap(),
    });
  }

  @override
  DTDLogLevel get logLevel {
    // MethodChannel не поддерживает синхронные вызовы
    // Это значение должно кэшироваться на нативной стороне
    // Пока возвращаем unknown, реальное значение нужно получать через метод
    return DTDLogLevel.unknown;
  }

  @override
  void setLogLevel(DTDLogLevel level) {
    _channel.invokeMethod('setLogLevel', {'level': level.name});
  }

  @override
  Future<String> getDeviceId() async {
    final result = await _channel.invokeMethod<String>('getDeviceId');
    return result ?? '';
  }

  @override
  Future<String> getSDKVersion() async {
    final result = await _channel.invokeMethod<String>('getSDKVersion');
    return result ?? '';
  }

  @override
  Future<String> getUserId() async {
    final result = await _channel.invokeMethod<String>('getUserId');
    return result ?? '';
  }

  @override
  void setUserId(String userId) {
    _channel.invokeMethod('setUserId', {'userId': userId});
  }

  @override
  void replaceUserId(String fromUserId, String toUserId) {
    _channel.invokeMethod('replaceUserId', {
      'fromUserId': fromUserId,
      'toUserId': toUserId,
    });
  }

  @override
  void setIdentifiersListener(DTDIdentifiersListener? listener) {
    _identifiersListener = listener;
    _channel.invokeMethod(
        'setIdentifiersListener', {'hasListener': listener != null});
  }

  @override
  void setInitializationCompleteCallback(Function()? callback) {
    _initializationCompleteCallback = callback;
    _channel.invokeMethod(
        'setInitializationCompleteCallback', {'hasCallback': callback != null});
  }

  @override
  Future<String?> getObfuscatedAccountId() async {
    return await _channel.invokeMethod<String>('getObfuscatedAccountId');
  }

  @override
  Future<int> getCurrentLevel() async {
    final result = await _channel.invokeMethod<int>('getCurrentLevel');
    return result ?? 0;
  }

  @override
  void setCurrentLevel(int level) {
    _channel.invokeMethod('setCurrentLevel', {'level': level});
  }

  @override
  void levelUp(int level, {Map<String, int>? balances}) {
    _channel.invokeMethod('levelUp', {
      'level': level,
      if (balances != null) 'balances': balances,
    });
  }

  @override
  void currentBalance(Map<String, int> balance) {
    _channel.invokeMethod('currentBalance', {'balance': balance});
  }

  @override
  Future<bool> getTrackingAvailability() async {
    final result = await _channel.invokeMethod<bool>('getTrackingAvailability');
    return result ?? false;
  }

  @override
  void setTrackingAvailability(bool value) {
    _channel.invokeMethod('setTrackingAvailability', {'value': value});
  }

  @override
  void coppaControlEnable() {
    _channel.invokeMethod('coppaControlEnable');
  }

  @override
  void customEvent(String eventName, {DTDCustomEventParameters? parameters}) {
    _channel.invokeMethod('customEvent', {
      'eventName': eventName,
      if (parameters != null) 'parameters': parameters.getAllParameters(),
    });
  }

  @override
  void sendBufferedEvents() {
    _channel.invokeMethod('sendBufferedEvents');
  }

  @override
  void currencyAccrual(String currencyName, int currencyAmount, String source,
      DTDAccrualType accrualType) {
    _channel.invokeMethod('currencyAccrual', {
      'currencyName': currencyName,
      'currencyAmount': currencyAmount,
      'source': source,
      'accrualType': accrualType.value,
    });
  }

  @override
  void virtualCurrencyPayment(
      String purchaseId, String purchaseType, int purchaseAmount,
      {int? purchasePrice,
      String? purchaseCurrency,
      Map<String, int>? resources}) {
    _channel.invokeMethod('virtualCurrencyPayment', {
      'purchaseId': purchaseId,
      'purchaseType': purchaseType,
      'purchaseAmount': purchaseAmount,
      if (purchasePrice != null) 'purchasePrice': purchasePrice,
      if (purchaseCurrency != null) 'purchaseCurrency': purchaseCurrency,
      if (resources != null) 'resources': resources,
    });
  }

  @override
  void realCurrencyPayment(
      String orderId, double price, String productId, String currencyCode) {
    _channel.invokeMethod('realCurrencyPayment', {
      'orderId': orderId,
      'price': price,
      'productId': productId,
      'currencyCode': currencyCode,
    });
  }

  @override
  void subscriptionPayment(
      {String? orderId,
      double? price,
      String? productId,
      String? currencyCode,
      dynamic transaction,
      dynamic product}) {
    _channel.invokeMethod('subscriptionPayment', {
      if (orderId != null) 'orderId': orderId,
      if (price != null) 'price': price,
      if (productId != null) 'productId': productId,
      if (currencyCode != null) 'currencyCode': currencyCode,
      // transaction и product передаются как есть (нужно сериализовать на нативной стороне)
    });
  }

  @override
  void subscriptionHistory(dynamic data) {
    _channel.invokeMethod('subscriptionHistory', {'data': data});
  }

  @override
  Future<bool> isRestoreTransactionHistoryRequired() async {
    final result = await _channel
        .invokeMethod<bool>('isRestoreTransactionHistoryRequired');
    return result ?? false;
  }

  @override
  void startProgressionEvent(String eventName,
      {DTDStartProgressionEventParameters? parameters}) {
    _channel.invokeMethod('startProgressionEvent', {
      'eventName': eventName,
      if (parameters != null)
        'parameters': {
          if (parameters.source != null) 'source': parameters.source,
          if (parameters.difficulty != null)
            'difficulty': parameters.difficulty,
        },
    });
  }

  @override
  void finishProgressionEvent(String eventName,
      {DTDFinishProgressionEventParameters? parameters}) {
    _channel.invokeMethod('finishProgressionEvent', {
      'eventName': eventName,
      if (parameters != null)
        'parameters': {
          'successfulCompletion': parameters.successfulCompletion,
          'duration': parameters.duration,
          'spent': parameters.spent,
          'earned': parameters.earned,
        },
    });
  }

  @override
  void socialNetworkConnect(DTDSocialNetwork socialNetwork) {
    _channel.invokeMethod(
        'socialNetworkConnect', {'socialNetwork': socialNetwork.value});
  }

  @override
  void socialNetworkPost(DTDSocialNetwork socialNetwork, String reason) {
    _channel.invokeMethod('socialNetworkPost', {
      'socialNetwork': socialNetwork.value,
      'reason': reason,
    });
  }

  @override
  void tutorial(int step) {
    _channel.invokeMethod('tutorial', {'step': step});
  }

  @override
  void referrer(Map<DTDReferralProperty, String> utmData) {
    final map = <String, String>{};
    utmData.forEach((key, value) {
      map[key.name] = value;
    });
    _channel.invokeMethod('referrer', {'utmData': map});
  }

  @override
  void adImpression(String network, double revenue,
      {String? placement, String? unit}) {
    _channel.invokeMethod('adImpression', {
      'network': network,
      'revenue': revenue,
      if (placement != null) 'placement': placement,
      if (unit != null) 'unit': unit,
    });
  }

  @override
  void initializeWithAbTest(
      String applicationKey, DTDRemoteConfigListener listener,
      {DTDAnalyticsConfiguration? configuration}) {
    _channel.invokeMethod('initializeWithAbTest', {
      'applicationKey': applicationKey,
      if (configuration != null) 'configuration': configuration.toMap(),
      'hasListener': true,
    });
  }

  @override
  Future<DTDVerifyResponse> verifyPayment(
      {String? receipt, String? signature, String? publicKey}) async {
    final result =
        await _channel.invokeMethod<Map<Object?, Object?>>('verifyPayment', {
      if (receipt != null) 'receipt': receipt,
      if (signature != null) 'signature': signature,
      if (publicKey != null) 'publicKey': publicKey,
    });

    if (result == null) {
      throw Exception('Verify payment failed');
    }

    return DTDVerifyResponse(
      verificationResult: result['verificationResult'] as String?,
      receiptStatus: DTDReceiptStatus.values.firstWhere(
        (e) =>
            e.name ==
            (result['receiptStatus'] as String? ?? 'receiptInternalError'),
        orElse: () => DTDReceiptStatus.receiptInternalError,
      ),
    );
  }
}
