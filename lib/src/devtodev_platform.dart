import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'models/dtd_analytics_configuration.dart';
import 'models/dtd_log_level.dart';
import 'models/enums.dart';
import 'models/dtd_custom_event_parameters.dart';
import 'models/dtd_start_progression_event_parameters.dart';
import 'models/dtd_finish_progression_event_parameters.dart';
import 'models/dtd_verify_response.dart';
import 'listeners/dtd_identifiers_listener.dart';
import 'listeners/dtd_remote_config_listener.dart';

import 'devtodev_method_channel.dart';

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

  // Инициализация (СИНХРОННЫЙ)
  void initialize(String applicationKey,
      {DTDAnalyticsConfiguration? configuration});

  // Логирование
  DTDLogLevel get logLevel;
  void setLogLevel(DTDLogLevel level);

  // Идентификаторы (АСИНХРОННЫЕ get, СИНХРОННЫЕ set)
  Future<String> getDeviceId();
  Future<String> getSDKVersion();
  Future<String> getUserId();
  void setUserId(String userId);
  void replaceUserId(String fromUserId, String toUserId);
  void setIdentifiersListener(DTDIdentifiersListener? listener);
  void setInitializationCompleteCallback(Function()? callback);
  Future<String?> getObfuscatedAccountId();

  // Уровни (АСИНХРОННЫЙ get, СИНХРОННЫЕ set)
  Future<int> getCurrentLevel();
  void setCurrentLevel(int level);
  void levelUp(int level, {Map<String, int>? balances});
  void currentBalance(Map<String, int> balance);

  // Отслеживание (АСИНХРОННЫЙ get, СИНХРОННЫЙ set)
  Future<bool> getTrackingAvailability();
  void setTrackingAvailability(bool value);
  void coppaControlEnable();

  // События (СИНХРОННЫЕ)
  void customEvent(String eventName, {DTDCustomEventParameters? parameters});
  void sendBufferedEvents();

  // Валюта (СИНХРОННЫЕ)
  void currencyAccrual(String currencyName, int currencyAmount, String source,
      DTDAccrualType accrualType);
  void virtualCurrencyPayment(
    String purchaseId,
    String purchaseType,
    int purchaseAmount, {
    int? purchasePrice,
    String? purchaseCurrency,
    Map<String, int>? resources,
  });
  void realCurrencyPayment(
      String orderId, double price, String productId, String currencyCode);

  // Подписки (СИНХРОННЫЕ)
  void subscriptionPayment({
    String? orderId,
    double? price,
    String? productId,
    String? currencyCode,
    dynamic transaction,
    dynamic product,
  });
  void subscriptionHistory(dynamic data);
  Future<bool> isRestoreTransactionHistoryRequired();

  // Прогрессия (СИНХРОННЫЕ)
  void startProgressionEvent(String eventName,
      {DTDStartProgressionEventParameters? parameters});
  void finishProgressionEvent(String eventName,
      {DTDFinishProgressionEventParameters? parameters});

  // Социальные сети (СИНХРОННЫЕ)
  void socialNetworkConnect(DTDSocialNetwork socialNetwork);
  void socialNetworkPost(DTDSocialNetwork socialNetwork, String reason);

  // Другие события (СИНХРОННЫЕ)
  void tutorial(int step);
  void referrer(Map<DTDReferralProperty, String> utmData);
  void adImpression(String network, double revenue,
      {String? placement, String? unit});

  // AB-Test (СИНХРОННЫЙ)
  void initializeWithAbTest(
    String applicationKey,
    DTDRemoteConfigListener listener, {
    DTDAnalyticsConfiguration? configuration,
  });

  // AntiCheat (АСИНХРОННЫЙ)
  Future<DTDVerifyResponse> verifyPayment({
    String? receipt,
    String? signature,
    String? publicKey,
  });
}
