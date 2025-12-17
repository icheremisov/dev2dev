# Архитектура универсального wrapper'а для SDK dev2dev

## Обзор

Данный документ описывает структуру универсального мультиплатформенного wrapper'а для SDK dev2dev, включая методы, интерфейсы и структуры данных.

---

## 1. Классификация методов

### 1.1. Методы для полной унификации (есть на всех платформах)

Эти методы можно полностью обобщить с едиными параметрами:

#### Инициализация
```dart
// СИНХРОННЫЙ метод
void initialize(String applicationKey, {DTDAnalyticsConfiguration? configuration});

// Параметры унифицированы:
// - applicationKey: String (везде одинаково)
// - configuration: DTDAnalyticsConfiguration? (опционально, везде одинаково)
```

#### Идентификаторы
```dart
// АСИНХРОННЫЕ методы (имеют completionHandler/callback)
Future<String> getDeviceId();
Future<String> getSDKVersion();
Future<String> getUserId();

// СИНХРОННЫЕ методы
void setUserId(String userId);
void replaceUserId(String fromUserId, String toUserId);
void setIdentifiersListener(DTDIdentifiersListener? listener);
```

#### Уровни пользователя
```dart
// АСИНХРОННЫЙ метод (имеет completionHandler)
Future<int> getCurrentLevel();

// СИНХРОННЫЕ методы
void setCurrentLevel(int level);
void levelUp(int level, {Map<String, int>? balances});
```

#### Отслеживание
```dart
// АСИНХРОННЫЙ метод (имеет completionHandler)
Future<bool> getTrackingAvailability();

// СИНХРОННЫЙ метод
void setTrackingAvailability(bool value);
```

#### События
```dart
// СИНХРОННЫЕ методы
void customEvent(String eventName, {DTDCustomEventParameters? parameters});
void sendBufferedEvents();
```

#### Валюта и покупки
```dart
// СИНХРОННЫЕ методы
void currencyAccrual(String currencyName, int currencyAmount, String source, DTDAccrualType accrualType);
void virtualCurrencyPayment(String purchaseId, String purchaseType, int purchaseAmount, {int? purchasePrice, String? purchaseCurrency, Map<String, int>? resources});
void realCurrencyPayment(String orderId, double price, String productId, String currencyCode);
```

#### Прогрессия
```dart
// СИНХРОННЫЕ методы
void startProgressionEvent(String eventName, {DTDStartProgressionEventParameters? parameters});
void finishProgressionEvent(String eventName, {DTDFinishProgressionEventParameters? parameters});
```

#### Социальные сети
```dart
// СИНХРОННЫЕ методы
void socialNetworkConnect(DTDSocialNetwork socialNetwork);
void socialNetworkPost(DTDSocialNetwork socialNetwork, String reason);
```

#### Другие события
```dart
// СИНХРОННЫЕ методы
void tutorial(int step);
void referrer(Map<DTDReferralProperty, String> utmData);
```

### 1.2. Методы с условной реализацией (частично доступны)

Эти методы нужно реализовать с условной компиляцией или заглушками:

#### Инициализация с AB-Test
```dart
// Доступно: macOS, Android
// Недоступно: iOS
Future<void> initializeWithAbTest(
  String applicationKey, 
  DTDRemoteConfigListener listener, {
  DTDAnalyticsConfiguration? configuration,
});

// Рекомендация: Добавить заглушку для iOS, которая просто вызывает обычный initialize
```

#### Логирование
```dart
// iOS/macOS: свойство logLevel
// Android: методы setLogLevel/getLogLevel
DTDLogLevel get logLevel;
Future<void> setLogLevel(DTDLogLevel level);

// Унификация: использовать методы для всех платформ
// На iOS/macOS: геттер/сеттер будут обращаться к свойству
```

#### Callback инициализации
```dart
// Доступно: macOS, Android
// Недоступно: iOS
// СИНХРОННЫЙ метод (принимает callback)
void setInitializationCompleteCallback(Function()? callback);

// Рекомендация: Заглушка для iOS (no-op)
```

#### Obfuscated Account ID
```dart
// Доступно: только Android
// АСИНХРОННЫЙ метод (имеет callback)
Future<String?> getObfuscatedAccountId();

// Рекомендация: Заглушка для iOS/macOS, возвращает null
```

#### Current Balance
```dart
// Доступно: macOS, Android
// Недоступно: iOS
// СИНХРОННЫЙ метод
void currentBalance(Map<String, int> balance);

// Рекомендация: Заглушка для iOS (no-op)
```

#### COPPA Control
```dart
// Доступно: macOS, Android
// Недоступно: iOS
// СИНХРОННЫЙ метод
void coppaControlEnable();

// Рекомендация: Заглушка для iOS (no-op)
```

#### Ad Impression
```dart
// Доступно: macOS, Android
// Недоступно: iOS
// СИНХРОННЫЙ метод
void adImpression(String network, double revenue, {String? placement, String? unit});

// Рекомендация: Заглушка для iOS (no-op)
```

### 1.3. Методы с платформо-специфичными параметрами

Эти методы требуют адаптеров для унификации:

#### Подписки (Subscriptions)

**Android:**
```dart
// СИНХРОННЫЕ методы
void subscriptionPayment(String orderId, double price, String productId, String currencyCode);
void subscriptionHistory(List<String> purchaseList);
```

**macOS/iOS:**
```dart
// Использует нативные типы SKPaymentTransaction и SKProduct
// СИНХРОННЫЕ методы
void subscriptionPaymentFromTransaction(dynamic transaction, dynamic product);
void subscriptionHistoryFromTransactions(List<dynamic> transactions);
```

**Унифицированный интерфейс:**
```dart
// Универсальный СИНХРОННЫЙ метод для всех платформ
void subscriptionPayment({
  String? orderId,
  double? price,
  String? productId,
  String? currencyCode,
  dynamic transaction,  // Для iOS/macOS
  dynamic product,      // Для iOS/macOS
});

// Логика внутри:
// - Если есть orderId, price, productId, currencyCode -> Android метод
// - Если есть transaction и product -> iOS/macOS метод
// - Иначе ошибка
```

#### Верификация платежей (AntiCheat)

**iOS/macOS:**
```dart
// АСИНХРОННЫЙ метод (имеет completionHandler)
Future<DTDVerifyResponse> verifyPayment();
```

**Android:**
```dart
// АСИНХРОННЫЙ метод (имеет callback)
Future<DTDVerifyResponse> verifyPayment(String receipt, String signature, String publicKey);
```

**Унифицированный интерфейс:**
```dart
// АСИНХРОННЫЙ метод
Future<DTDVerifyResponse> verifyPayment({
  String? receipt,
  String? signature,
  String? publicKey,
});

// Логика внутри:
// - Если все параметры null -> iOS/macOS метод (автоматическая проверка)
// - Если все параметры заданы -> Android метод
// - Иначе ошибка
```

#### Restore Transaction History
```dart
// Доступно: macOS, Android
// Недоступно: iOS
// АСИНХРОННЫЙ метод (имеет callback)
Future<bool> isRestoreTransactionHistoryRequired();

// Рекомендация: Заглушка для iOS, возвращает false
```

### 1.4. Методы только для iOS (UserCard расширенные)

Эти методы доступны только на iOS, для других платформ нужны заглушки:

```dart
// Только iOS
// СИНХРОННЫЕ методы set
void setName(String name);
void setEmail(String email);
void setPhone(String phone);
void setPhoto(String photo);
void setGender(DTDGender gender);
void setAge(int age);
void setCheater(bool cheater);

// АСИНХРОННЫЕ методы get (имеют completionHandler)
Future<String?> getName();
Future<String?> getEmail();
Future<String?> getPhone();
Future<String?> getPhoto();
Future<DTDGender?> getGender();
Future<int?> getAge();
Future<bool?> getCheater();

// Рекомендация: 
// - Для macOS/Android: заглушки, которые используют базовые методы set/getValue
// - Или использовать универсальный метод setValue("name", value) для всех платформ
```

---

## 2. Структуры данных

### 2.1. Enum'ы (полностью унифицируемые)

```dart
enum DTDAccrualType {
  earned(0),
  bought(1);
  
  final int value;
  const DTDAccrualType(this.value);
}

enum DTDLogLevel {
  unknown,
  no,
  error,
  warning,
  info,
  debug;
}

enum DTDTrackingStatus {
  unknown,
  enable,
  disable;
}

enum DTDReceiptStatus {
  receiptValid,
  receiptNotValid,
  receiptServerError,
  receiptSandbox,
  receiptInternalError;
}

enum DTDGender {
  unknown(0),
  male(1),
  female(2);
  
  final int value;
  const DTDGender(this.value);
}

enum DTDReferralProperty {
  source,
  campaign,
  content,
  medium,
  term;
}

enum DTDSocialNetwork {
  facebook('fb'),
  vkontakte('vk'),
  twitter('tw'),
  googleplus('gp'),
  whatsapp('wp'),
  viber('vb'),
  evernote('en'),
  googlemail('gm'),
  linkedin('in'),
  pinterest('pi'),
  qzone('qq'),
  reddit('rt'),
  renren('rr'),
  tumblr('tb');
  
  final String value;
  const DTDSocialNetwork(this.value);
}
```

### 2.2. Классы конфигурации

```dart
class DTDAnalyticsConfiguration {
  DTDLogLevel logLevel;
  String? userId;
  int? currentLevel;
  DTDTrackingStatus trackingAvailability;
  
  DTDAnalyticsConfiguration({
    this.logLevel = DTDLogLevel.unknown,
    this.userId,
    this.currentLevel,
    this.trackingAvailability = DTDTrackingStatus.unknown,
  });
}
```

### 2.3. Классы параметров событий

```dart
class DTDCustomEventParameters {
  final Map<String, dynamic> _parameters = {};
  
  void addBool(String key, bool value) {
    _parameters[key] = value;
  }
  
  void addInt(String key, int value) {
    _parameters[key] = value;
  }
  
  void addString(String key, String value) {
    _parameters[key] = value;
  }
  
  void addDouble(String key, double value) {
    _parameters[key] = value;
  }
  
  Map<String, dynamic> getAllParameters() => Map.unmodifiable(_parameters);
}

class DTDStartProgressionEventParameters {
  String? source;
  int? difficulty;
  
  void setDifficulty(int difficulty) {
    this.difficulty = difficulty;
  }
}

class DTDFinishProgressionEventParameters {
  bool successfulCompletion;
  int duration;
  Map<String, int> spent;
  Map<String, int> earned;
  
  DTDFinishProgressionEventParameters({
    this.successfulCompletion = false,
    this.duration = 0,
    this.spent = const {},
    this.earned = const {},
  });
}
```

### 2.4. Классы ответов

```dart
class DTDVerifyResponse {
  final String? verificationResult;
  final DTDReceiptStatus receiptStatus;
  
  DTDVerifyResponse({
    this.verificationResult,
    required this.receiptStatus,
  });
}
```

### 2.5. Классы для AB-Test (macOS, Android)

```dart
// Только для macOS и Android
class DTDRemoteConfig {
  static double remoteConfigWaiting = 0.0;
  static double groupDefinitionWaiting = 10.0;
  static Map<String, dynamic> defaults = {};
  
  static DTDRemoteConfigCollection get config => DTDRemoteConfigCollection();
  
  static Future<void> applyConfig() async {
    // Реализация для macOS/Android
  }
  
  static Future<void> cacheTestExperiment() async {
    // Реализация для macOS/Android
  }
  
  static Future<void> resetConfig() async {
    // Реализация для macOS/Android
  }
}

enum DTDRemoteConfigSource {
  empty(0),
  remote(1),
  defaults(2);
  
  final int value;
  const DTDRemoteConfigSource(this.value);
}

enum DTDRemoteConfigReceiveResult {
  failure(0),
  success(1),
  empty(2);
  
  final int value;
  const DTDRemoteConfigReceiveResult(this.value);
}

enum DTDRemoteConfigChangeResult {
  failure(0),
  success(1);
  
  final int value;
  const DTDRemoteConfigChangeResult(this.value);
}

class DTDRemoteConfigValue {
  final DTDRemoteConfigSource source;
  final dynamic value;
  
  DTDRemoteConfigValue(this.value, this.source);
  
  String? get stringValue => value?.toString();
  double get doubleValue => (value as num?)?.toDouble() ?? 0.0;
  int get intValue => (value as num?)?.toInt() ?? 0;
  bool get boolValue => value as bool? ?? false;
}

class DTDRemoteConfigCollection {
  final Map<String, DTDRemoteConfigValue> _values = {};
  
  DTDRemoteConfigValue operator [](String key) {
    return _values[key] ?? DTDRemoteConfigValue(null, DTDRemoteConfigSource.empty);
  }
  
  bool hasKey(String key) => _values.containsKey(key);
}
```

---

## 3. Интерфейсы и протоколы

### 3.1. DTDIdentifiersListener

```dart
abstract class DTDIdentifiersListener {
  void didReceiveDevtodevId(int devtodevId);
  
  // Унификация типов:
  // - iOS: Int
  // - macOS: Int64
  // - Android: Long
  // -> Dart: int (автоматически преобразуется)
}
```

### 3.2. DTDRemoteConfigListener (macOS, Android)

```dart
abstract class DTDRemoteConfigListener {
  void onReceived(DTDRemoteConfigReceiveResult result);
  void onPrepareToChange();
  void onChanged(DTDRemoteConfigChangeResult result, Object? error);
}
```

---

## 4. Основной класс wrapper'а

### 4.1. Структура класса Devtodev

```dart
class Devtodev {
  // Singleton pattern
  static Devtodev? _instance;
  static Devtodev get instance => _instance ??= Devtodev._();
  Devtodev._();
  
  // Платформо-специфичная реализация
  late final DevtodevPlatform _platform;
  
  // Инициализация (СИНХРОННЫЙ)
  void initialize(String applicationKey, {DTDAnalyticsConfiguration? configuration}) {
    _platform.initialize(applicationKey, configuration);
  }
  
  // Логирование
  DTDLogLevel get logLevel => _platform.logLevel;
  void setLogLevel(DTDLogLevel level) => _platform.setLogLevel(level);
  
  // Идентификаторы (АСИНХРОННЫЕ get методы, СИНХРОННЫЕ set методы)
  Future<String> getDeviceId() => _platform.getDeviceId();
  Future<String> getSDKVersion() => _platform.getSDKVersion();
  Future<String> getUserId() => _platform.getUserId();
  void setUserId(String userId) => _platform.setUserId(userId);
  void replaceUserId(String fromUserId, String toUserId) => 
    _platform.replaceUserId(fromUserId, toUserId);
  void setIdentifiersListener(DTDIdentifiersListener? listener) => 
    _platform.setIdentifiersListener(listener);
  
  // Callback инициализации (заглушка для iOS) - СИНХРОННЫЙ
  void setInitializationCompleteCallback(Function()? callback) => 
    _platform.setInitializationCompleteCallback(callback);
  
  // Obfuscated Account ID (заглушка для iOS/macOS) - АСИНХРОННЫЙ
  Future<String?> getObfuscatedAccountId() => _platform.getObfuscatedAccountId();
  
  // Уровни (АСИНХРОННЫЙ get, СИНХРОННЫЕ set)
  Future<int> getCurrentLevel() => _platform.getCurrentLevel();
  void setCurrentLevel(int level) => _platform.setCurrentLevel(level);
  void levelUp(int level, {Map<String, int>? balances}) => 
    _platform.levelUp(level, balances: balances);
  
  // Current Balance (заглушка для iOS) - СИНХРОННЫЙ
  void currentBalance(Map<String, int> balance) => 
    _platform.currentBalance(balance);
  
  // Отслеживание (АСИНХРОННЫЙ get, СИНХРОННЫЙ set)
  Future<bool> getTrackingAvailability() => _platform.getTrackingAvailability();
  void setTrackingAvailability(bool value) => 
    _platform.setTrackingAvailability(value);
  
  // COPPA (заглушка для iOS) - СИНХРОННЫЙ
  void coppaControlEnable() => _platform.coppaControlEnable();
  
  // События (СИНХРОННЫЕ)
  void customEvent(String eventName, {DTDCustomEventParameters? parameters}) => 
    _platform.customEvent(eventName, parameters: parameters);
  void sendBufferedEvents() => _platform.sendBufferedEvents();
  
  // Валюта (СИНХРОННЫЕ)
  void currencyAccrual(String currencyName, int currencyAmount, String source, DTDAccrualType accrualType) => 
    _platform.currencyAccrual(currencyName, currencyAmount, source, accrualType);
  
  void virtualCurrencyPayment(
    String purchaseId,
    String purchaseType,
    int purchaseAmount, {
    int? purchasePrice,
    String? purchaseCurrency,
    Map<String, int>? resources,
  }) => _platform.virtualCurrencyPayment(
    purchaseId,
    purchaseType,
    purchaseAmount,
    purchasePrice: purchasePrice,
    purchaseCurrency: purchaseCurrency,
    resources: resources,
  );
  
  void realCurrencyPayment(String orderId, double price, String productId, String currencyCode) => 
    _platform.realCurrencyPayment(orderId, price, productId, currencyCode);
  
  // Подписки (унифицированный интерфейс) - СИНХРОННЫЕ
  void subscriptionPayment({
    String? orderId,
    double? price,
    String? productId,
    String? currencyCode,
    dynamic transaction,
    dynamic product,
  }) => _platform.subscriptionPayment(
    orderId: orderId,
    price: price,
    productId: productId,
    currencyCode: currencyCode,
    transaction: transaction,
    product: product,
  );
  
  void subscriptionHistory(dynamic data) => _platform.subscriptionHistory(data);
  
  // Restore Transaction History - АСИНХРОННЫЙ
  Future<bool> isRestoreTransactionHistoryRequired() => 
    _platform.isRestoreTransactionHistoryRequired();
  
  // Прогрессия (СИНХРОННЫЕ)
  void startProgressionEvent(String eventName, {DTDStartProgressionEventParameters? parameters}) => 
    _platform.startProgressionEvent(eventName, parameters: parameters);
  
  void finishProgressionEvent(String eventName, {DTDFinishProgressionEventParameters? parameters}) => 
    _platform.finishProgressionEvent(eventName, parameters: parameters);
  
  // Социальные сети (СИНХРОННЫЕ)
  void socialNetworkConnect(DTDSocialNetwork socialNetwork) => 
    _platform.socialNetworkConnect(socialNetwork);
  
  void socialNetworkPost(DTDSocialNetwork socialNetwork, String reason) => 
    _platform.socialNetworkPost(socialNetwork, reason);
  
  // Другие события (СИНХРОННЫЕ)
  void tutorial(int step) => _platform.tutorial(step);
  void referrer(Map<DTDReferralProperty, String> utmData) => 
    _platform.referrer(utmData);
  
  void adImpression(String network, double revenue, {String? placement, String? unit}) => 
    _platform.adImpression(network, revenue, placement: placement, unit: unit);
  
  // AB-Test (только macOS, Android) - СИНХРОННЫЙ
  void initializeWithAbTest(
    String applicationKey,
    DTDRemoteConfigListener listener, {
    DTDAnalyticsConfiguration? configuration,
  }) => _platform.initializeWithAbTest(applicationKey, listener, configuration: configuration);
  
  // AntiCheat - АСИНХРОННЫЙ
  Future<DTDVerifyResponse> verifyPayment({
    String? receipt,
    String? signature,
    String? publicKey,
  }) => _platform.verifyPayment(
    receipt: receipt,
    signature: signature,
    publicKey: publicKey,
  );
  
  // UserCard
  DevtodevUserCard get userCard => DevtodevUserCard(_platform);
}

// UserCard wrapper
class DevtodevUserCard {
  final DevtodevPlatform _platform;
  
  DevtodevUserCard(this._platform);
  
  // Базовые методы (все платформы) - СИНХРОННЫЕ set, АСИНХРОННЫЕ get
  void set(String key, dynamic value) => _platform.userCardSet(key, value);
  Future<dynamic> getValue(String key) => _platform.userCardGetValue(key);
  void unset(String property) => _platform.userCardUnset(property);
  void unsetList(List<String> properties) => _platform.userCardUnsetList(properties);
  void increment(String key, dynamic value) => _platform.userCardIncrement(key, value);
  void clearUser() => _platform.userCardClearUser();
  
  // Расширенные методы (только iOS, заглушки для других)
  // СИНХРОННЫЕ set методы
  void setName(String name) => _platform.userCardSetName(name);
  void setEmail(String email) => _platform.userCardSetEmail(email);
  void setPhone(String phone) => _platform.userCardSetPhone(phone);
  void setPhoto(String photo) => _platform.userCardSetPhoto(photo);
  void setGender(DTDGender gender) => _platform.userCardSetGender(gender);
  void setAge(int age) => _platform.userCardSetAge(age);
  void setCheater(bool cheater) => _platform.userCardSetCheater(cheater);
  void setTester(bool tester) => _platform.userCardSetTester(tester);
  
  // АСИНХРОННЫЕ get методы
  Future<String?> getName() => _platform.userCardGetName();
  Future<String?> getEmail() => _platform.userCardGetEmail();
  Future<String?> getPhone() => _platform.userCardGetPhone();
  Future<String?> getPhoto() => _platform.userCardGetPhoto();
  Future<DTDGender?> getGender() => _platform.userCardGetGender();
  Future<int?> getAge() => _platform.userCardGetAge();
  Future<bool?> getCheater() => _platform.userCardGetCheater();
}
```

### 4.2. Абстрактный класс платформы

```dart
abstract class DevtodevPlatform {
  // Инициализация (СИНХРОННЫЙ)
  void initialize(String applicationKey, DTDAnalyticsConfiguration? configuration);
  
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
  void currencyAccrual(String currencyName, int currencyAmount, String source, DTDAccrualType accrualType);
  void virtualCurrencyPayment(
    String purchaseId,
    String purchaseType,
    int purchaseAmount, {
    int? purchasePrice,
    String? purchaseCurrency,
    Map<String, int>? resources,
  });
  void realCurrencyPayment(String orderId, double price, String productId, String currencyCode);
  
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
  void startProgressionEvent(String eventName, {DTDStartProgressionEventParameters? parameters});
  void finishProgressionEvent(String eventName, {DTDFinishProgressionEventParameters? parameters});
  
  // Социальные сети (СИНХРОННЫЕ)
  void socialNetworkConnect(DTDSocialNetwork socialNetwork);
  void socialNetworkPost(DTDSocialNetwork socialNetwork, String reason);
  
  // Другие события (СИНХРОННЫЕ)
  void tutorial(int step);
  void referrer(Map<DTDReferralProperty, String> utmData);
  void adImpression(String network, double revenue, {String? placement, String? unit});
  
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
  
  // UserCard (СИНХРОННЫЕ set, АСИНХРОННЫЕ get)
  void userCardSet(String key, dynamic value);
  Future<dynamic> userCardGetValue(String key);
  void userCardUnset(String property);
  void userCardUnsetList(List<String> properties);
  void userCardIncrement(String key, dynamic value);
  void userCardClearUser();
  
  // UserCard расширенные (заглушки для не-iOS)
  // СИНХРОННЫЕ set методы
  void userCardSetName(String name);
  void userCardSetEmail(String email);
  void userCardSetPhone(String phone);
  void userCardSetPhoto(String photo);
  void userCardSetGender(DTDGender gender);
  void userCardSetAge(int age);
  void userCardSetCheater(bool cheater);
  void userCardSetTester(bool tester);
  
  // АСИНХРОННЫЕ get методы
  Future<String?> userCardGetName();
  Future<String?> userCardGetEmail();
  Future<String?> userCardGetPhone();
  Future<String?> userCardGetPhoto();
  Future<DTDGender?> userCardGetGender();
  Future<int?> userCardGetAge();
  Future<bool?> userCardGetCheater();
}
```

---

## 5. Рекомендации по реализации заглушек

### 5.1. Заглушки для методов, недоступных на платформе

```dart
// Пример для iOS (методы AB-Test)
@override
void initializeWithAbTest(
  String applicationKey,
  DTDRemoteConfigListener listener, {
  DTDAnalyticsConfiguration? configuration,
}) {
  // Просто вызываем обычный initialize
  initialize(applicationKey, configuration: configuration);
}

// Пример для iOS (currentBalance)
@override
void currentBalance(Map<String, int> balance) {
  // No-op для iOS
}

// Пример для iOS/macOS (getObfuscatedAccountId)
@override
Future<String?> getObfuscatedAccountId() async {
  // Возвращаем null для платформ, где недоступно
  return null;
}

// Пример для macOS/Android (UserCard расширенные методы)
@override
void userCardSetName(String name) {
  // Используем базовый метод set
  userCardSet('name', name);
}

@override
Future<String?> userCardGetName() async {
  // Используем базовый метод getValue
  return await userCardGetValue('name') as String?;
}
```

### 5.2. Унификация типов данных

```dart
// Преобразование Map<String, int> в Map<String, Long> для Android
Map<String, dynamic> _convertIntMap(Map<String, int> map) {
  if (Platform.isAndroid) {
    return map.map((k, v) => MapEntry(k, v.toInt()));
  }
  return map;
}

// Преобразование int в long для Android
dynamic _convertInt(int value) {
  if (Platform.isAndroid) {
    return value.toInt(); // Dart int автоматически преобразуется в Java long
  }
  return value;
}
```

---

## 6. Итоговая структура файлов

```
lib/
├── devtodev.dart                    # Главный класс Devtodev
├── models/
│   ├── dtd_analytics_configuration.dart
│   ├── dtd_custom_event_parameters.dart
│   ├── dtd_start_progression_event_parameters.dart
│   ├── dtd_finish_progression_event_parameters.dart
│   ├── dtd_verify_response.dart
│   └── enums.dart                   # Все enum'ы
├── src/
│   ├── devtodev_platform.dart     # Абстрактный класс
│   ├── devtodev_ios.dart          # iOS реализация
│   ├── devtodev_macos.dart        # macOS реализация
│   ├── devtodev_android.dart      # Android реализация
│   └── devtodev_stub.dart        # Заглушки для методов
└── listeners/
    ├── dtd_identifiers_listener.dart
    └── dtd_remote_config_listener.dart
```

---

## 7. Резюме: Синхронные vs Асинхронные методы

### Асинхронные методы (имеют completionHandler/callback):

**Идентификаторы:**
- `Future<String> getDeviceId()`
- `Future<String> getSDKVersion()`
- `Future<String> getUserId()`
- `Future<String?> getObfuscatedAccountId()` (только Android)

**Уровни и отслеживание:**
- `Future<int> getCurrentLevel()`
- `Future<bool> getTrackingAvailability()`

**Подписки:**
- `Future<bool> isRestoreTransactionHistoryRequired()`

**AntiCheat:**
- `Future<DTDVerifyResponse> verifyPayment(...)`

**UserCard get методы:**
- `Future<dynamic> getValue(String key)`
- `Future<String?> getName()` (только iOS)
- `Future<String?> getEmail()` (только iOS)
- `Future<String?> getPhone()` (только iOS)
- `Future<String?> getPhoto()` (только iOS)
- `Future<DTDGender?> getGender()` (только iOS)
- `Future<int?> getAge()` (только iOS)
- `Future<bool?> getCheater()` (только iOS)

### Синхронные методы (большинство):

**Инициализация:**
- `void initialize(...)`
- `void initializeWithAbTest(...)` (macOS, Android)

**Логирование:**
- `DTDLogLevel get logLevel`
- `void setLogLevel(DTDLogLevel level)`

**Идентификаторы:**
- `void setUserId(String userId)`
- `void replaceUserId(String fromUserId, String toUserId)`
- `void setIdentifiersListener(DTDIdentifiersListener? listener)`
- `void setInitializationCompleteCallback(Function()? callback)` (macOS, Android)

**Уровни:**
- `void setCurrentLevel(int level)`
- `void levelUp(int level, {Map<String, int>? balances})`
- `void currentBalance(Map<String, int> balance)` (macOS, Android)

**Отслеживание:**
- `void setTrackingAvailability(bool value)`
- `void coppaControlEnable()` (macOS, Android)

**События:**
- `void customEvent(String eventName, {DTDCustomEventParameters? parameters})`
- `void sendBufferedEvents()`

**Валюта и покупки:**
- `void currencyAccrual(...)`
- `void virtualCurrencyPayment(...)`
- `void realCurrencyPayment(...)`
- `void subscriptionPayment(...)`
- `void subscriptionHistory(...)`

**Прогрессия:**
- `void startProgressionEvent(...)`
- `void finishProgressionEvent(...)`

**Социальные сети:**
- `void socialNetworkConnect(...)`
- `void socialNetworkPost(...)`

**Другие события:**
- `void tutorial(int step)`
- `void referrer(...)`
- `void adImpression(...)` (macOS, Android)

**UserCard set методы:**
- `void set(String key, dynamic value)`
- `void unset(String property)`
- `void unsetList(List<String> properties)`
- `void increment(String key, dynamic value)`
- `void clearUser()`
- `void setName(String name)` (только iOS)
- `void setEmail(String email)` (только iOS)
- `void setPhone(String phone)` (только iOS)
- `void setPhoto(String photo)` (только iOS)
- `void setGender(DTDGender gender)` (только iOS)
- `void setAge(int age)` (только iOS)
- `void setCheater(bool cheater)`
- `void setTester(bool tester)` (macOS, Android)

---

## 8. Заключение

### Методы для полной унификации:
- Все базовые методы аналитики (события, валюта, прогрессия) - **СИНХРОННЫЕ**
- Методы идентификации и пользователей - **СИНХРОННЫЕ set, АСИНХРОННЫЕ get**
- Методы уровней и отслеживания - **СИНХРОННЫЕ set, АСИНХРОННЫЕ get**

### Методы с заглушками:
- AB-Test методы (iOS) - **СИНХРОННЫЕ**, вызывают обычный initialize
- COPPA (iOS) - **СИНХРОННЫЙ**, no-op
- Current Balance (iOS) - **СИНХРОННЫЙ**, no-op
- Ad Impression (iOS) - **СИНХРОННЫЙ**, no-op
- Obfuscated Account ID (iOS/macOS) - **АСИНХРОННЫЙ**, возвращает null
- UserCard расширенные методы (macOS/Android) - используют базовые методы

### Методы с адаптерами:
- Подписки (разные параметры на разных платформах) - **СИНХРОННЫЕ**
- Верификация платежей (разные параметры) - **АСИНХРОННЫЙ**

### Рекомендации:
1. Использовать единые типы данных (int, double, String, Map)
2. Реализовать заглушки для недоступных методов
3. Создать адаптеры для платформо-специфичных параметров
4. Документировать различия в API
5. Использовать условную компиляцию для оптимизации
6. **ВАЖНО**: Большинство методов синхронные! Асинхронными должны быть только методы с completionHandler/callback

