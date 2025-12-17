# Анализ методов и структур SDK dev2dev по платформам

## Обзор

Данный документ содержит подробный анализ всех методов и структур SDK dev2dev для платформ:
- **iOS** (DTDAnalytics_iOS.swift)
- **macOS** (DTDAnalytics_MacOS.swift)
- **Android** (DTDAnalytics-android 2.5.2)

---

## 1. Основной класс DTDAnalytics

### 1.1. Инициализация

| Метод | iOS | macOS | Android | Параметры |
|-------|-----|-------|---------|-----------|
| `initialize(applicationKey:)` | ✅ | ✅ | ✅ | `String` |
| `initialize(applicationKey:configuration:)` | ✅ | ✅ | ✅ | `String`, `DTDAnalyticsConfiguration` |
| `initializeWithAbTest(applicationKey:abConfigListener:)` | ❌ | ✅ | ✅ | `String`, `DTDRemoteConfigListener` |
| `initializeWithAbTest(applicationKey:configuration:abConfigListener:)` | ❌ | ✅ | ✅ | `String`, `DTDAnalyticsConfiguration`, `DTDRemoteConfigListener` |

**Примечания:**
- iOS не поддерживает инициализацию с AB-Test модулем
- Android требует `Context` в качестве дополнительного параметра

### 1.2. Управление логированием

| Метод | iOS | macOS | Android | Тип возврата |
|-------|-----|-------|---------|--------------|
| `logLevel` (property) | ✅ | ✅ | ✅ | `DTDLogLevel` |
| `setLogLevel(_:)` | ❌ | ❌ | ✅ | `void` |
| `getLogLevel()` | ❌ | ❌ | ✅ | `DTDLogLevel` |

**Примечания:**
- iOS/macOS: `logLevel` доступен как свойство
- Android: доступны методы `setLogLevel()` и `getLogLevel()`

### 1.3. Идентификаторы и пользователи

| Метод | iOS | macOS | Android | Параметры |
|-------|-----|-------|---------|-----------|
| `getDeviceId(completionHandler:)` | ✅ | ✅ | ✅ | `(String) -> Void` |
| `getSDKVersion(completionHandler:)` | ✅ | ✅ | ✅ | `(String) -> Void` |
| `getUserId(completionHandler:)` | ✅ | ✅ | ✅ | `(String) -> Void` |
| `setUserId(_:)` | ✅ | ✅ | ✅ | `String` |
| `replace(fromUserId:toUserId:)` | ✅ | ✅ | ✅ | `String`, `String` |
| `setIdentifiersListener(_:)` | ✅ | ✅ | ✅ | `DTDIdentifiersListener?` |
| `setInitializationCompleteCallback(_:)` | ❌ | ✅ | ✅ | `(() -> Void)?` |
| `getObfuscatedAccountId(_:)` | ❌ | ❌ | ✅ | `(String) -> Void` |

**Примечания:**
- `setInitializationCompleteCallback` доступен только на macOS и Android
- `getObfuscatedAccountId` доступен только на Android

### 1.4. Уровни пользователя

| Метод | iOS | macOS | Android | Параметры |
|-------|-----|-------|---------|-----------|
| `getCurrentLevel(completionHandler:)` | ✅ | ✅ | ✅ | `(Int) -> Void` |
| `setCurrentLevel(_:)` | ✅ | ✅ | ✅ | `Int` |
| `levelUp(_:)` | ✅ | ✅ | ✅ | `Int` |
| `levelUp(_:withBalances:)` | ✅ | ✅ | ✅ | `Int`, `[String: Int]` |
| `currentBalance(_:)` | ❌ | ✅ | ✅ | `[String: Int]` |

**Примечания:**
- `currentBalance` недоступен на iOS

### 1.5. Отслеживание (Tracking)

| Метод | iOS | macOS | Android | Параметры |
|-------|-----|-------|---------|-----------|
| `getTrackingAvailability(completionHandler:)` | ✅ | ✅ | ✅ | `(Bool) -> Void` |
| `setTrackingAvailability(_:)` | ✅ | ✅ | ✅ | `Bool` |
| `coppaControlEnable()` | ❌ | ✅ | ✅ | - |

**Примечания:**
- `coppaControlEnable` недоступен на iOS

### 1.6. События

| Метод | iOS | macOS | Android | Параметры |
|-------|-----|-------|---------|-----------|
| `customEvent(_:)` | ✅ | ✅ | ✅ | `String` |
| `customEvent(_:withParameters:)` | ✅ | ✅ | ✅ | `String`, `DTDCustomEventParameters` |
| `sendBufferedEvents()` | ✅ | ✅ | ✅ | - |

### 1.7. Валюта и покупки

| Метод | iOS | macOS | Android | Параметры |
|-------|-----|-------|---------|-----------|
| `currencyAccrual(currencyName:currencyAmount:source:accrualType:)` | ✅ | ✅ | ✅ | `String`, `Int`, `String`, `DTDAccrualType` |
| `virtualCurrencyPayment(purchaseId:purchaseType:purchaseAmount:purchasePrice:purchaseCurrency:)` | ✅ | ✅ | ✅ | `String`, `String`, `Int`, `Int`, `String` |
| `virtualCurrencyPayment(purchaseId:purchaseType:purchaseAmount:resources:)` | ✅ | ✅ | ✅ | `String`, `String`, `Int`, `[String: Int]` |
| `realCurrencyPayment(orderId:price:productId:currencyCode:)` | ✅ | ✅ | ✅ | `String`, `Double`, `String`, `String` |
| `subscriptionPayment(orderId:price:productId:currencyCode:)` | ❌ | ❌ | ✅ | `String`, `Double`, `String`, `String` |
| `subscriptionPayment(transaction:product:)` | ❌ | ✅ | ❌ | `SKPaymentTransaction`, `SKProduct` |
| `subscriptionPayment(transaction:product:)` (iOS 15+) | ❌ | ✅ | ❌ | `Transaction`, `Product` |
| `subscriptionHistory(_:)` (List) | ❌ | ❌ | ✅ | `List<String>` |
| `subscriptionHistory(_:)` (SKPaymentTransaction) | ❌ | ✅ | ❌ | `[SKPaymentTransaction]` |
| `subscriptionHistory(_:)` (Transaction iOS 15+) | ❌ | ✅ | ❌ | `[Transaction]` |
| `isRestoreTransactionHistoryRequired(_:)` | ❌ | ✅ | ✅ | `(Bool) -> Void` |

**Примечания:**
- Android имеет отдельный метод `subscriptionPayment` с параметрами `orderId`, `price`, `productId`, `currencyCode`
- macOS/iOS используют нативные типы `SKPaymentTransaction` и `SKProduct`
- `isRestoreTransactionHistoryRequired` недоступен на iOS

### 1.8. Прогрессия (Progression Events)

| Метод | iOS | macOS | Android | Параметры |
|-------|-----|-------|---------|-----------|
| `startProgressionEvent(_:)` | ✅ | ✅ | ✅ | `String` |
| `startProgressionEvent(_:withParameters:)` | ✅ | ✅ | ✅ | `String`, `DTDStartProgressionEventParameters` |
| `finishProgressionEvent(_:)` | ✅ | ✅ | ✅ | `String` |
| `finishProgressionEvent(_:withParameters:)` | ✅ | ✅ | ✅ | `String`, `DTDFinishProgressionEventParameters` |

### 1.9. Социальные сети

| Метод | iOS | macOS | Android | Параметры |
|-------|-----|-------|---------|-----------|
| `socialNetworkConnect(_:)` | ✅ | ✅ | ✅ | `DTDSocialNetwork` |
| `socialNetworkPost(_:withReason:)` | ✅ | ✅ | ✅ | `DTDSocialNetwork`, `String` |

### 1.10. Другие события

| Метод | iOS | macOS | Android | Параметры |
|-------|-----|-------|---------|-----------|
| `tutorial(_:)` | ✅ | ✅ | ✅ | `Int` |
| `referrer(_:)` | ✅ | ✅ | ✅ | `[DTDReferralProperty: String]` |
| `adImpression(network:revenue:placement:unit:)` | ❌ | ✅ | ✅ | `String`, `Double`, `String?`, `String?` |

**Примечания:**
- `adImpression` недоступен на iOS

---

## 2. Класс DTDAnalyticsConfiguration

### Свойства

| Свойство | iOS | macOS | Android | Тип |
|----------|-----|-------|---------|-----|
| `logLevel` | ✅ | ✅ | ✅ | `DTDLogLevel` |
| `userId` | ✅ | ✅ | ✅ | `String?` |
| `currentLevel` | ✅ | ✅ | ✅ | `NSNumber?` / `Integer?` |
| `trackingAvailability` | ✅ | ✅ | ✅ | `DTDTrackingStatus` |

**Примечания:**
- iOS/macOS используют `NSNumber?` для `currentLevel`
- Android использует `Integer?`

---

## 3. Класс DTDCustomEventParameters

### Методы

| Метод | iOS | macOS | Android | Параметры |
|-------|-----|-------|---------|-----------|
| `add(key:value:)` (Bool) | ✅ | ✅ | ✅ | `String`, `Bool` |
| `add(key:value:)` (Int) | ✅ | ✅ | ✅ | `String`, `Int` |
| `add(key:value:)` (String) | ✅ | ✅ | ✅ | `String`, `String` |
| `add(key:value:)` (Double) | ✅ | ✅ | ✅ | `String`, `Double` |
| `getAllParameters()` | ✅ | ✅ | ✅ | `[String: Any]` |

**Примечания:**
- Android использует `long` вместо `Int` для целочисленных значений
- Все платформы поддерживают одинаковые типы параметров

---

## 4. Класс DTDStartProgressionEventParameters

### Свойства и методы

| Элемент | iOS | macOS | Android | Тип |
|---------|-----|-------|---------|-----|
| `source` | ✅ | ✅ | ✅ | `String?` |
| `setDifficulty(_:)` | ✅ | ✅ | ✅ | `Int` |

---

## 5. Класс DTDFinishProgressionEventParameters

### Свойства

| Свойство | iOS | macOS | Android | Тип |
|----------|-----|-------|---------|-----|
| `successfulCompletion` | ✅ | ✅ | ✅ | `Bool` |
| `duration` | ✅ | ✅ | ✅ | `Int` |
| `spent` | ✅ | ✅ | ✅ | `[String: Int]` |
| `earned` | ✅ | ✅ | ✅ | `[String: Int]` |

**Примечания:**
- Android использует `Map<String, Long>` для `spent` и `earned`
- iOS/macOS используют `[String: Int]`

---

## 6. Класс DTDUserCard

### Методы iOS

| Метод | iOS | macOS | Android | Параметры |
|-------|-----|-------|---------|-----------|
| `setName(_:)` | ✅ | ❌ | ❌ | `String` |
| `getName(completionHandler:)` | ✅ | ❌ | ❌ | `(String) -> Void` |
| `setEmail(_:)` | ✅ | ❌ | ❌ | `String` |
| `getEmail(completionHandler:)` | ✅ | ❌ | ❌ | `(String) -> Void` |
| `setPhone(_:)` | ✅ | ❌ | ❌ | `String` |
| `getPhone(completionHandler:)` | ✅ | ❌ | ❌ | `(String) -> Void` |
| `setPhoto(_:)` | ✅ | ❌ | ❌ | `String` |
| `getPhoto(completionHandler:)` | ✅ | ❌ | ❌ | `(String) -> Void` |
| `setGender(_:)` | ✅ | ❌ | ❌ | `DTDGender` |
| `getGender(completionHandler:)` | ✅ | ❌ | ❌ | `(DTDGender) -> Void` |
| `setAge(_:)` | ✅ | ❌ | ❌ | `Int` |
| `getAge(completionHandler:)` | ✅ | ❌ | ❌ | `(Int) -> Void` |
| `setCheater(_:)` | ✅ | ✅ | ✅ | `Bool` |
| `getCheater(completionHandler:)` | ✅ | ❌ | ❌ | `(Bool) -> Void` |
| `setTester(_:)` | ❌ | ✅ | ✅ | `Bool` |
| `set(key:value:)` (String) | ✅ | ✅ | ✅ | `String`, `String` |
| `set(key:value:)` (Bool) | ✅ | ✅ | ✅ | `String`, `Bool` |
| `set(key:value:)` (Int) | ✅ | ✅ | ✅ | `String`, `Int` |
| `set(key:value:)` (Double) | ✅ | ✅ | ✅ | `String`, `Double` |
| `getValue(key:_:)` | ✅ | ✅ | ✅ | `String`, `(Any?) -> Void` |
| `unset(_:)` (property) | ✅ | ✅ | ✅ | `String` |
| `unset(_:)` (properties) | ✅ | ✅ | ✅ | `[String]` |
| `increment(key:value:)` (Int) | ✅ | ✅ | ✅ | `String`, `Int` |
| `increment(key:value:)` (Double) | ✅ | ✅ | ✅ | `String`, `Double` |
| `clearUser()` | ✅ | ✅ | ✅ | - |

**Примечания:**
- iOS имеет расширенный набор методов для работы с пользовательскими данными (name, email, phone, photo, gender, age)
- macOS и Android имеют только базовые методы
- Android использует `long` и `double` вместо `Int` и `Double` для некоторых методов

---

## 7. Класс DTDAntiCheat

### Методы

| Метод | iOS | macOS | Android | Параметры |
|-------|-----|-------|---------|-----------|
| `verifyPayment(completionHandler:)` | ✅ | ✅ | ❌ | `(DTDVerifyResponse) -> Void` |
| `verifyPayment(receipt:signature:publicKey:completionHandler:)` | ❌ | ❌ | ✅ | `String`, `String`, `String`, `(DTDVerifyResponse) -> Void` |

**Примечания:**
- iOS/macOS: метод без параметров, использует встроенную проверку
- Android: требует явной передачи `receipt`, `signature`, `publicKey`

---

## 8. Класс DTDRemoteConfig (AB-Test)

### Методы и свойства

| Элемент | iOS | macOS | Android | Тип |
|---------|-----|-------|---------|-----|
| `remoteConfigWaiting` | ❌ | ✅ | ✅ | `Double` |
| `groupDefinitionWaiting` | ❌ | ✅ | ✅ | `Double` |
| `defaults` | ❌ | ✅ | ✅ | `[String: Any]` |
| `config` | ❌ | ✅ | ✅ | `DTDRemoteConfigCollection` |
| `applyConfig()` | ❌ | ✅ | ✅ | - |
| `cacheTestExperiment()` | ❌ | ✅ | ✅ | - |
| `resetConfig()` | ❌ | ✅ | ✅ | - |

**Примечания:**
- Все методы AB-Test недоступны на iOS

---

## 9. Класс DTDPurchases (macOS)

### Методы

| Метод | iOS | macOS | Android | Параметры |
|-------|-----|-------|---------|-----------|
| `startAutoTracking()` | ❌ | ✅ | ❌ | - |

**Примечания:**
- Доступен только на macOS

---

## 10. Enum'ы и типы

### 10.1. DTDAccrualType

| Значение | iOS | macOS | Android | Raw Value |
|----------|-----|-------|---------|-----------|
| `earned` | ✅ | ✅ | ✅ | 0 |
| `bought` | ✅ | ✅ | ✅ | 1 |

### 10.2. DTDLogLevel

| Значение | iOS | macOS | Android |
|----------|-----|-------|---------|
| `unknown` | ✅ | ✅ | ✅ |
| `no` | ✅ | ✅ | ✅ |
| `error` | ✅ | ✅ | ✅ |
| `warning` | ✅ | ✅ | ✅ |
| `info` | ✅ | ✅ | ✅ |
| `debug` | ✅ | ✅ | ✅ |

### 10.3. DTDTrackingStatus

| Значение | iOS | macOS | Android |
|----------|-----|-------|---------|
| `unknown` | ✅ | ✅ | ✅ |
| `enable` | ✅ | ✅ | ✅ |
| `disable` | ✅ | ✅ | ✅ |

### 10.4. DTDReceiptStatus

| Значение | iOS | macOS | Android |
|----------|-----|-------|---------|
| `receiptValid` | ✅ | ✅ | ✅ |
| `receiptNotValid` | ✅ | ✅ | ✅ |
| `receiptServerError` | ✅ | ✅ | ✅ |
| `receiptSandbox` | ✅ | ✅ | ✅ |
| `receiptInternalError` | ✅ | ✅ | ✅ |

### 10.5. DTDGender (iOS)

| Значение | iOS | macOS | Android |
|----------|-----|-------|---------|
| `unknown` | ✅ | ❌ | ❌ |
| `male` | ✅ | ❌ | ❌ |
| `female` | ✅ | ❌ | ❌ |

**Примечания:**
- `DTDGender` доступен только на iOS

### 10.6. DTDReferralProperty

| Значение | iOS | macOS | Android |
|----------|-----|-------|---------|
| `source` | ✅ | ✅ | ✅ |
| `campaign` | ✅ | ✅ | ✅ |
| `content` | ✅ | ✅ | ✅ |
| `medium` | ✅ | ✅ | ✅ |
| `term` | ✅ | ✅ | ✅ |

### 10.7. DTDSocialNetwork

| Значение | iOS | macOS | Android |
|----------|-----|-------|---------|
| `facebook` | ✅ | ✅ | ✅ |
| `vkontakte` | ✅ | ✅ | ✅ |
| `twitter` | ✅ | ✅ | ✅ |
| `googleplus` | ✅ | ✅ | ✅ |
| `whatsapp` | ✅ | ✅ | ✅ |
| `viber` | ✅ | ✅ | ✅ |
| `evernote` | ✅ | ✅ | ✅ |
| `googlemail` | ✅ | ✅ | ✅ |
| `linkedin` | ✅ | ✅ | ✅ |
| `pinterest` | ✅ | ✅ | ✅ |
| `qzone` | ✅ | ✅ | ✅ |
| `reddit` | ✅ | ✅ | ✅ |
| `renren` | ✅ | ✅ | ✅ |
| `tumblr` | ✅ | ✅ | ✅ |

---

## 11. Протоколы и интерфейсы

### 11.1. DTDIdentifiersListener

| Метод | iOS | macOS | Android |
|-------|-----|-------|---------|
| `didReceiveDevtodevId(with:)` | ✅ | ✅ | ✅ |

**Примечания:**
- iOS: возвращает `Int`
- macOS: возвращает `Int64`
- Android: возвращает `Long`

### 11.2. DTDRemoteConfigListener

| Метод | iOS | macOS | Android |
|-------|-----|-------|---------|
| `onReceived(result:)` | ❌ | ✅ | ✅ |
| `onPrepareToChange()` | ❌ | ✅ | ✅ |
| `onChanged(result:error:)` | ❌ | ✅ | ✅ |

**Примечания:**
- Доступен только на macOS и Android

---

## 12. Класс DTDVerifyResponse

### Свойства

| Свойство | iOS | macOS | Android | Тип |
|----------|-----|-------|---------|-----|
| `verificationResult` | ✅ | ✅ | ✅ | `String?` |
| `receiptStatus` | ✅ | ✅ | ✅ | `DTDReceiptStatus` |

---

## 13. Сводная таблица различий

### Методы, доступные только на iOS:
- `DTDUserCard.setName/getName`
- `DTDUserCard.setEmail/getEmail`
- `DTDUserCard.setPhone/getPhone`
- `DTDUserCard.setPhoto/getPhoto`
- `DTDUserCard.setGender/getGender`
- `DTDUserCard.setAge/getAge`
- `DTDUserCard.getCheater`

### Методы, доступные только на macOS:
- `coppaControlEnable()`
- `setInitializationCompleteCallback(_:)`
- `currentBalance(_:)`
- `initializeWithAbTest` (все варианты)
- `isRestoreTransactionHistoryRequired(_:)`
- `subscriptionPayment(transaction:product:)`
- `subscriptionHistory(_:)` (SKPaymentTransaction/Transaction)
- `adImpression(network:revenue:placement:unit:)`
- Все методы `DTDRemoteConfig`
- `DTDPurchases.startAutoTracking()`
- `DTDUserCard.setTester`

### Методы, доступные только на Android:
- `setLogLevel/getLogLevel`
- `getObfuscatedAccountId(_:)`
- `subscriptionPayment(orderId:price:productId:currencyCode:)`
- `subscriptionHistory(_:)` (List<String>)
- `DTDAntiCheat.verifyPayment(receipt:signature:publicKey:completionHandler:)`

### Методы, недоступные на iOS:
- `coppaControlEnable()`
- `setInitializationCompleteCallback(_:)`
- `currentBalance(_:)`
- `initializeWithAbTest` (все варианты)
- `isRestoreTransactionHistoryRequired(_:)`
- `adImpression(network:revenue:placement:unit:)`
- Все методы `DTDRemoteConfig`

### Методы, недоступные на macOS:
- `DTDUserCard.setName/getName`
- `DTDUserCard.setEmail/getEmail`
- `DTDUserCard.setPhone/getPhone`
- `DTDUserCard.setPhoto/getPhoto`
- `DTDUserCard.setGender/getGender`
- `DTDUserCard.setAge/getAge`
- `DTDUserCard.getCheater`

### Методы, недоступные на Android:
- `DTDUserCard.setName/getName`
- `DTDUserCard.setEmail/getEmail`
- `DTDUserCard.setPhone/getPhone`
- `DTDUserCard.setPhoto/getPhoto`
- `DTDUserCard.setGender/getGender`
- `DTDUserCard.setAge/getAge`
- `DTDUserCard.getCheater`
- `DTDAntiCheat.verifyPayment(completionHandler:)` (без параметров)

---

## 14. Рекомендации для универсального враппера

### 14.1. Обязательные методы (есть на всех платформах):
1. Инициализация: `initialize(applicationKey:)`, `initialize(applicationKey:configuration:)`
2. Идентификаторы: `getDeviceId`, `getSDKVersion`, `getUserId`, `setUserId`, `replace`
3. Уровни: `getCurrentLevel`, `setCurrentLevel`, `levelUp`
4. События: `customEvent`, `sendBufferedEvents`
5. Валюта: `currencyAccrual`, `virtualCurrencyPayment`, `realCurrencyPayment`
6. Прогрессия: `startProgressionEvent`, `finishProgressionEvent`
7. Социальные сети: `socialNetworkConnect`, `socialNetworkPost`
8. Другие: `tutorial`, `referrer`
9. UserCard: базовые методы `set`, `getValue`, `unset`, `increment`, `clearUser`

### 14.2. Опциональные методы (платформо-специфичные):
- iOS: расширенные методы UserCard (name, email, phone, photo, gender, age)
- macOS: AB-Test модуль, подписки, COPPA
- Android: отдельные методы для подписок, obfuscatedAccountId

### 14.3. Типы данных для унификации:
- Использовать `int` вместо `Int`/`long` где возможно
- Использовать `double` для всех платформ
- Использовать `Map<String, dynamic>` для словарей
- Использовать опциональные типы для nullable значений

---

## 15. Заключение

Данный анализ показывает, что:
1. **Базовый функционал** доступен на всех платформах
2. **iOS** имеет расширенные возможности для работы с пользовательскими данными
3. **macOS** имеет наиболее полную поддержку AB-Test и подписок
4. **Android** имеет специфичные методы для подписок и верификации платежей

Для создания универсального враппера рекомендуется:
- Реализовать все общие методы
- Добавить условную компиляцию для платформо-специфичных методов
- Использовать единообразные типы данных
- Документировать различия в API

