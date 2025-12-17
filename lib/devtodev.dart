library devtodev;

export 'src/devtodev_platform.dart';
export 'src/devtodev_method_channel.dart';
export 'src/models/dtd_analytics_configuration.dart';
export 'src/models/dtd_log_level.dart';
export 'src/models/dtd_tracking_status.dart';
export 'src/models/enums.dart';
export 'src/models/dtd_custom_event_parameters.dart';
export 'src/models/dtd_start_progression_event_parameters.dart';
export 'src/models/dtd_finish_progression_event_parameters.dart';
export 'src/models/dtd_verify_response.dart';
export 'src/models/dtd_user_card.dart';
export 'src/listeners/dtd_identifiers_listener.dart';
export 'src/listeners/dtd_remote_config_listener.dart';

import 'src/devtodev_platform.dart';
import 'src/devtodev_method_channel.dart';
import 'src/models/dtd_analytics_configuration.dart';
import 'src/models/dtd_log_level.dart';
import 'src/models/enums.dart';
import 'src/models/dtd_custom_event_parameters.dart';
import 'src/models/dtd_start_progression_event_parameters.dart';
import 'src/models/dtd_finish_progression_event_parameters.dart';
import 'src/models/dtd_verify_response.dart';
import 'src/models/dtd_user_card.dart';
import 'src/listeners/dtd_identifiers_listener.dart';
import 'src/listeners/dtd_remote_config_listener.dart';

/// Главный класс для работы с devtodev SDK
class Devtodev {
  // Платформо-специфичная реализация (статический singleton)
  static final DevtodevPlatform _platform = MethodChannelDevtodev();

  /// Инициализация SDK devtodev
  ///
  /// Должен вызываться перед использованием любых других методов SDK.
  /// Рекомендуется вызывать в методе `main()` или в `initState()` основного виджета приложения.
  ///
  /// [applicationKey] - ключ приложения, полученный на http://devtodev.com/
  /// [configuration] - опциональная конфигурация SDK (уровень логирования, userId, уровень и т.д.)
  static void initialize(String applicationKey,
      {DTDAnalyticsConfiguration? configuration}) {
    _platform.initialize(applicationKey, configuration: configuration);
  }

  /// Текущий уровень логирования SDK
  static DTDLogLevel get logLevel => _platform.logLevel;

  /// Установить уровень логирования SDK
  ///
  /// [level] - уровень логирования (no, error, warning, info, debug)
  static void setLogLevel(DTDLogLevel level) => _platform.setLogLevel(level);

  /// Получить уникальный идентификатор устройства
  ///
  /// Возвращает идентификатор устройства, сгенерированный SDK.
  static Future<String> getDeviceId() => _platform.getDeviceId();

  /// Получить версию SDK devtodev
  ///
  /// Возвращает строку с версией установленного SDK.
  static Future<String> getSDKVersion() => _platform.getSDKVersion();

  /// Получить текущий идентификатор пользователя
  ///
  /// Если userId не был установлен, вернется идентификатор, сгенерированный SDK.
  static Future<String> getUserId() => _platform.getUserId();

  /// Установить идентификатор пользователя
  ///
  /// [userId] - уникальный идентификатор пользователя (например, из вашей системы авторизации)
  static void setUserId(String userId) => _platform.setUserId(userId);

  /// Заменить старый идентификатор пользователя на новый
  ///
  /// Используется при смене пользователя в приложении для связывания данных.
  ///
  /// [fromUserId] - старый идентификатор пользователя
  /// [toUserId] - новый идентификатор пользователя
  static void replaceUserId(String fromUserId, String toUserId) =>
      _platform.replaceUserId(fromUserId, toUserId);

  /// Установить слушатель событий идентификаторов
  ///
  /// Позволяет получать уведомления о получении devtodev ID.
  ///
  /// [listener] - объект, реализующий интерфейс DTDIdentifiersListener, или null для отключения
  static void setIdentifiersListener(DTDIdentifiersListener? listener) =>
      _platform.setIdentifiersListener(listener);

  /// Установить callback, вызываемый после завершения инициализации SDK
  ///
  /// Используется на iOS для получения уведомления о готовности SDK.
  /// На других платформах является заглушкой.
  ///
  /// [callback] - функция, вызываемая после завершения инициализации, или null для отключения
  static void setInitializationCompleteCallback(Function()? callback) =>
      _platform.setInitializationCompleteCallback(callback);

  /// Получить obfuscated account ID
  ///
  /// Используется для получения обфусцированного идентификатора аккаунта.
  /// На iOS/macOS это App Store account ID. На других платформах возвращает null.
  static Future<String?> getObfuscatedAccountId() =>
      _platform.getObfuscatedAccountId();

  /// Получить текущий уровень пользователя
  ///
  /// Возвращает уровень, установленный через [setCurrentLevel] или в конфигурации при инициализации.
  static Future<int> getCurrentLevel() => _platform.getCurrentLevel();

  /// Установить текущий уровень пользователя
  ///
  /// [level] - текущий уровень игрока
  static void setCurrentLevel(int level) => _platform.setCurrentLevel(level);

  /// Отследить повышение уровня пользователя
  ///
  /// Используется для отслеживания прогресса пользователя по уровням.
  ///
  /// [level] - новый уровень пользователя
  /// [balances] - опциональная карта балансов валют на момент повышения уровня (название валюты -> количество)
  static void levelUp(int level, {Map<String, int>? balances}) =>
      _platform.levelUp(level, balances: balances);

  /// Установить текущий баланс валют пользователя
  ///
  /// Используется для отслеживания балансов игровых валют.
  /// На iOS является заглушкой, так как балансы отслеживаются автоматически.
  ///
  /// [balance] - карта балансов валют (название валюты -> количество)
  static void currentBalance(Map<String, int> balance) =>
      _platform.currentBalance(balance);

  /// Получить статус доступности отслеживания
  ///
  /// Возвращает true, если отслеживание включено, false - если выключено.
  static Future<bool> getTrackingAvailability() =>
      _platform.getTrackingAvailability();

  /// Установить статус доступности отслеживания
  ///
  /// Позволяет включить или выключить отслеживание событий SDK.
  ///
  /// [value] - true для включения отслеживания, false для выключения
  static void setTrackingAvailability(bool value) =>
      _platform.setTrackingAvailability(value);

  /// Включить контроль COPPA (Children's Online Privacy Protection Act)
  ///
  /// Используется для ограничения сбора данных для пользователей младше 13 лет.
  /// На iOS является заглушкой, так как COPPA применяется только на Android.
  static void coppaControlEnable() => _platform.coppaControlEnable();

  /// Отправить кастомное событие
  ///
  /// Используется для отслеживания пользовательских событий в приложении.
  ///
  /// [eventName] - название события (максимум 32 символа)
  /// [parameters] - опциональные параметры события (ключ-значение)
  ///
  /// Пример:
  /// ```dart
  /// Devtodev.customEvent('button_click', parameters: DTDCustomEventParameters()
  ///   ..addString('button_name', 'play')
  ///   ..addInt('level', 5));
  /// ```
  static void customEvent(String eventName,
          {DTDCustomEventParameters? parameters}) =>
      _platform.customEvent(eventName, parameters: parameters);

  /// Отправить все накопленные события
  ///
  /// Принудительно отправляет все события, которые были накоплены в буфере,
  /// но еще не отправлены на сервер.
  static void sendBufferedEvents() => _platform.sendBufferedEvents();

  /// Отследить начисление игровой валюты
  ///
  /// Используется для отслеживания получения игровой валюты (заработанной или купленной).
  ///
  /// [currencyName] - название валюты (максимум 24 символа)
  /// [currencyAmount] - количество начисленной валюты
  /// [source] - источник получения валюты (например, "quest", "purchase", "reward")
  /// [accrualType] - тип начисления (earned - заработано, bought - куплено)
  static void currencyAccrual(String currencyName, int currencyAmount,
          String source, DTDAccrualType accrualType) =>
      _platform.currencyAccrual(
          currencyName, currencyAmount, source, accrualType);

  /// Отследить покупку виртуальной валюты
  ///
  /// Используется для отслеживания покупок игровой валюты за реальные деньги.
  ///
  /// [purchaseId] - уникальный идентификатор покупки
  /// [purchaseType] - тип покупки или группа товаров
  /// [purchaseAmount] - количество купленной валюты
  /// [purchasePrice] - цена покупки (опционально, используется вместе с [purchaseCurrency])
  /// [purchaseCurrency] - валюта покупки, например "USD" (опционально, используется вместе с [purchasePrice])
  /// [resources] - карта ресурсов покупки (название ресурса -> количество) (опционально, альтернатива [purchasePrice]/[purchaseCurrency])
  ///
  /// Примечание: необходимо указать либо [purchasePrice] и [purchaseCurrency], либо [resources].
  static void virtualCurrencyPayment(
    String purchaseId,
    String purchaseType,
    int purchaseAmount, {
    int? purchasePrice,
    String? purchaseCurrency,
    Map<String, int>? resources,
  }) =>
      _platform.virtualCurrencyPayment(
        purchaseId,
        purchaseType,
        purchaseAmount,
        purchasePrice: purchasePrice,
        purchaseCurrency: purchaseCurrency,
        resources: resources,
      );

  /// Отследить покупку за реальные деньги
  ///
  /// Используется для отслеживания покупок товаров за реальные деньги (IAP).
  ///
  /// [orderId] - уникальный идентификатор заказа
  /// [price] - цена покупки
  /// [productId] - идентификатор продукта
  /// [currencyCode] - код валюты (например, "USD", "EUR", "RUB")
  static void realCurrencyPayment(String orderId, double price,
          String productId, String currencyCode) =>
      _platform.realCurrencyPayment(orderId, price, productId, currencyCode);

  /// Отследить покупку подписки
  ///
  /// Используется для отслеживания покупок подписок.
  /// На iOS/macOS можно передать нативные объекты [transaction] и [product],
  /// на Android используются [orderId], [price], [productId], [currencyCode].
  ///
  /// [orderId] - уникальный идентификатор заказа подписки (Android)
  /// [price] - цена подписки (Android)
  /// [productId] - идентификатор продукта подписки (Android)
  /// [currencyCode] - код валюты, например "USD" (Android)
  /// [transaction] - нативный объект транзакции SKPaymentTransaction (iOS/macOS)
  /// [product] - нативный объект продукта SKProduct/Product (iOS/macOS)
  static void subscriptionPayment({
    String? orderId,
    double? price,
    String? productId,
    String? currencyCode,
    dynamic transaction,
    dynamic product,
  }) =>
      _platform.subscriptionPayment(
        orderId: orderId,
        price: price,
        productId: productId,
        currencyCode: currencyCode,
        transaction: transaction,
        product: product,
      );

  /// Отправить историю подписок
  ///
  /// Используется для отправки истории транзакций подписок.
  /// На iOS/macOS передается массив SKPaymentTransaction или Transaction объектов.
  /// На Android передается массив объектов подписок в формате платформы.
  ///
  /// [data] - данные истории подписок (формат зависит от платформы)
  static void subscriptionHistory(dynamic data) =>
      _platform.subscriptionHistory(data);

  /// Проверить, требуется ли восстановление истории транзакций
  ///
  /// Используется для определения, нужно ли восстановить историю транзакций
  /// (например, после переустановки приложения).
  /// На iOS/macOS возвращает true, если требуется восстановление, false - если нет.
  /// На Android всегда возвращает false.
  static Future<bool> isRestoreTransactionHistoryRequired() =>
      _platform.isRestoreTransactionHistoryRequired();

  /// Отследить начало прогрессии (уровня, миссии и т.д.)
  ///
  /// Используется для отслеживания начала выполнения пользователем какого-либо прогресса
  /// (например, начало уровня, начало миссии, начало квеста).
  ///
  /// [eventName] - название события прогрессии (например, "level_start", "mission_start")
  /// [parameters] - опциональные параметры прогрессии (source - источник, difficulty - сложность)
  ///
  /// Пример:
  /// ```dart
  /// Devtodev.startProgressionEvent('level_start', parameters: DTDStartProgressionEventParameters()
  ///   ..source = 'menu'
  ///   ..setDifficulty(5));
  /// ```
  static void startProgressionEvent(String eventName,
          {DTDStartProgressionEventParameters? parameters}) =>
      _platform.startProgressionEvent(eventName, parameters: parameters);

  /// Отследить завершение прогрессии (уровня, миссии и т.д.)
  ///
  /// Используется для отслеживания завершения выполнения пользователем какого-либо прогресса
  /// (например, завершение уровня, завершение миссии, завершение квеста).
  ///
  /// [eventName] - название события прогрессии (должно совпадать с названием в [startProgressionEvent])
  /// [parameters] - опциональные параметры завершения прогрессии
  ///   (successfulCompletion - успешное завершение, duration - длительность в секундах,
  ///   spent - потраченные валюты, earned - заработанные валюты)
  ///
  /// Пример:
  /// ```dart
  /// Devtodev.finishProgressionEvent('level_start', parameters: DTDFinishProgressionEventParameters()
  ///   ..successfulCompletion = true
  ///   ..duration = 120
  ///   ..spent = {'coins': 100}
  ///   ..earned = {'exp': 500});
  /// ```
  static void finishProgressionEvent(String eventName,
          {DTDFinishProgressionEventParameters? parameters}) =>
      _platform.finishProgressionEvent(eventName, parameters: parameters);

  /// Отследить подключение к социальной сети
  ///
  /// Используется для отслеживания факта подключения пользователя к социальной сети.
  ///
  /// [socialNetwork] - идентификатор социальной сети (facebook, vkontakte, twitter и т.д.)
  static void socialNetworkConnect(DTDSocialNetwork socialNetwork) =>
      _platform.socialNetworkConnect(socialNetwork);

  /// Отследить публикацию в социальной сети
  ///
  /// Используется для отслеживания факта публикации пользователем контента в социальной сети.
  ///
  /// [socialNetwork] - идентификатор социальной сети (facebook, vkontakte, twitter и т.д.)
  /// [reason] - причина публикации (например, "level_complete", "achievement_unlock")
  static void socialNetworkPost(
          DTDSocialNetwork socialNetwork, String reason) =>
      _platform.socialNetworkPost(socialNetwork, reason);

  /// Отследить шаг туториала
  ///
  /// Используется для отслеживания прохождения пользователем туториала.
  ///
  /// [step] - номер шага туториала
  static void tutorial(int step) => _platform.tutorial(step);

  /// Отследить реферальные данные (UTM параметры)
  ///
  /// Используется для отслеживания реферальных данных (utm_source, utm_campaign и т.д.).
  ///
  /// [utmData] - карта реферальных свойств и их значений
  ///
  /// Пример:
  /// ```dart
  /// Devtodev.referrer({
  ///   DTDReferralProperty.source: 'google',
  ///   DTDReferralProperty.campaign: 'summer_sale',
  /// });
  /// ```
  static void referrer(Map<DTDReferralProperty, String> utmData) =>
      _platform.referrer(utmData);

  /// Отследить показ рекламы
  ///
  /// Используется для отслеживания показов рекламы в приложении.
  ///
  /// [network] - название рекламной сети
  /// [revenue] - доход от показа рекламы в USD
  /// [placement] - размещение рекламы (опционально, например, "banner", "interstitial")
  /// [unit] - название/идентификатор рекламной единицы (опционально)
  static void adImpression(String network, double revenue,
          {String? placement, String? unit}) =>
      _platform.adImpression(network, revenue,
          placement: placement, unit: unit);

  /// Инициализация SDK с поддержкой AB-тестирования и Remote Config
  ///
  /// Используется для инициализации SDK с поддержкой функций AB-тестирования и Remote Config.
  /// Доступно только на macOS и Android. На iOS является заглушкой.
  ///
  /// [applicationKey] - ключ приложения, полученный на http://devtodev.com/
  /// [listener] - слушатель изменений Remote Config
  /// [configuration] - опциональная конфигурация SDK
  static void initializeWithAbTest(
    String applicationKey,
    DTDRemoteConfigListener listener, {
    DTDAnalyticsConfiguration? configuration,
  }) =>
      _platform.initializeWithAbTest(applicationKey, listener,
          configuration: configuration);

  /// Проверить платеж через Anti-Cheat систему
  ///
  /// Используется для проверки валидности покупок через систему защиты от мошенничества.
  ///
  /// [receipt] - чек покупки (receipt data)
  /// [signature] - подпись чека (signature)
  /// [publicKey] - публичный ключ для проверки подписи
  ///
  /// Возвращает результат проверки с информацией о статусе чека.
  ///
  /// Пример:
  /// ```dart
  /// final response = await Devtodev.verifyPayment(
  ///   receipt: receiptData,
  ///   signature: signatureData,
  ///   publicKey: publicKey,
  /// );
  /// print('Receipt status: ${response.receiptStatus}');
  /// ```
  static Future<DTDVerifyResponse> verifyPayment({
    String? receipt,
    String? signature,
    String? publicKey,
  }) =>
      _platform.verifyPayment(
        receipt: receipt,
        signature: signature,
        publicKey: publicKey,
      );

  /// Получить объект для работы с карточкой пользователя (UserCard)
  ///
  /// Возвращает экземпляр DTDUserCard для управления данными пользователя
  /// (имя, email, телефон, возраст, фото и т.д.).
  ///
  /// Пример:
  /// ```dart
  /// Devtodev.userCard.setName('John Doe');
  /// Devtodev.userCard.setEmail('john@example.com');
  /// ```
  static DTDUserCard get userCard => DTDUserCard();
}
