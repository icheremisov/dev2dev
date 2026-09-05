import FlutterMacOS
import AppKit
import DTDAnalytics

public class DevtodevPlugin: NSObject, FlutterPlugin, DTDIdentifiersListener {
  fileprivate var eventSink: FlutterEventSink?
  private var eventChannel: FlutterEventChannel?
  private var initializationCompleteCallback: (() -> Void)?
  private var savedDevtodevId: Int64?
  private var hasIdentifiersListener: Bool = false
  
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "devtodev", binaryMessenger: registrar.messenger)
    let instance = DevtodevPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
    
    // Инициализируем EventChannel для событий
    instance.eventChannel = FlutterEventChannel(name: "devtodev/events", binaryMessenger: registrar.messenger)
    instance.eventChannel?.setStreamHandler(instance)
    
    // Подписываемся на получение идентификатора сразу при регистрации
    DTDAnalytics.setIdentifiersListener(listener: instance)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    // Инициализация
    case "initialize":
      initialize(call: call, result: result)
    case "setLogLevel":
      setLogLevel(call: call, result: result)
    case "getDeviceId":
      getDeviceId(result: result)
    case "getSDKVersion":
      getSDKVersion(result: result)
    case "getUserId":
      getUserId(result: result)
    case "setUserId":
      setUserId(call: call, result: result)
    case "replaceUserId":
      replaceUserId(call: call, result: result)
    case "setIdentifiersListener":
      setIdentifiersListener(call: call, result: result)
    case "setInitializationCompleteCallback":
      setInitializationCompleteCallback(call: call, result: result)
    case "getObfuscatedAccountId":
      getObfuscatedAccountId(result: result)
    case "getCurrentLevel":
      getCurrentLevel(result: result)
    case "setCurrentLevel":
      setCurrentLevel(call: call, result: result)
    case "levelUp":
      levelUp(call: call, result: result)
    case "currentBalance":
      currentBalance(call: call, result: result)
    case "getTrackingAvailability":
      getTrackingAvailability(result: result)
    case "setTrackingAvailability":
      setTrackingAvailability(call: call, result: result)
    case "coppaControlEnable":
      coppaControlEnable(result: result)
    case "customEvent":
      customEvent(call: call, result: result)
    case "sendBufferedEvents":
      sendBufferedEvents(result: result)
    case "currencyAccrual":
      currencyAccrual(call: call, result: result)
    case "virtualCurrencyPayment":
      virtualCurrencyPayment(call: call, result: result)
    case "realCurrencyPayment":
      realCurrencyPayment(call: call, result: result)
    case "subscriptionPayment":
      subscriptionPayment(call: call, result: result)
    case "subscriptionHistory":
      subscriptionHistory(call: call, result: result)
    case "isRestoreTransactionHistoryRequired":
      isRestoreTransactionHistoryRequired(result: result)
    case "startProgressionEvent":
      startProgressionEvent(call: call, result: result)
    case "finishProgressionEvent":
      finishProgressionEvent(call: call, result: result)
    case "socialNetworkConnect":
      socialNetworkConnect(call: call, result: result)
    case "socialNetworkPost":
      socialNetworkPost(call: call, result: result)
    case "tutorial":
      tutorial(call: call, result: result)
    case "referrer":
      referrer(call: call, result: result)
    case "adImpression":
      adImpression(call: call, result: result)
    case "initializeWithAbTest":
      initializeWithAbTest(call: call, result: result)
    case "verifyPayment":
      verifyPayment(call: call, result: result)
    // UserCard методы
    case "userCardSet":
      userCardSet(call: call, result: result)
    case "userCardGetValue":
      userCardGetValue(call: call, result: result)
    case "userCardUnset":
      userCardUnset(call: call, result: result)
    case "userCardUnsetList":
      userCardUnsetList(call: call, result: result)
    case "userCardIncrement":
      userCardIncrement(call: call, result: result)
    case "userCardClearUser":
      userCardClearUser(result: result)
    case "userCardSetName":
      userCardSetName(call: call, result: result)
    case "userCardSetEmail":
      userCardSetEmail(call: call, result: result)
    case "userCardSetPhone":
      userCardSetPhone(call: call, result: result)
    case "userCardSetPhoto":
      userCardSetPhoto(call: call, result: result)
    case "userCardSetGender":
      // macOS SDK не поддерживает setGender - заглушка
      userCardSetGender(call: call, result: result)
    case "userCardSetAge":
      userCardSetAge(call: call, result: result)
    case "userCardSetCheater":
      userCardSetCheater(call: call, result: result)
    case "userCardSetTester":
      userCardSetTester(call: call, result: result)
    case "userCardGetName":
      userCardGetName(result: result)
    case "userCardGetEmail":
      userCardGetEmail(result: result)
    case "userCardGetPhone":
      userCardGetPhone(result: result)
    case "userCardGetPhoto":
      userCardGetPhoto(result: result)
    case "userCardGetGender":
      // macOS SDK не поддерживает getGender - заглушка
      userCardGetGender(result: result)
    case "userCardGetAge":
      userCardGetAge(result: result)
    case "userCardGetCheater":
      userCardGetCheater(result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Инициализация

  private func initialize(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let applicationKey = args["applicationKey"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "applicationKey is required", details: nil))
      return
    }

    let config = DTDAnalyticsConfiguration()
    
    if let configMap = args["configuration"] as? [String: Any] {
      if let currentLevel = configMap["currentLevel"] as? Int {
        config.currentLevel = NSNumber(value: currentLevel)
      }
      if let userId = configMap["userId"] as? String {
        config.userId = userId
      }
      if let trackingAvailability = configMap["trackingAvailability"] as? Bool {
        config.trackingAvailability = trackingAvailability ? .enable : .disable
      }
      if let logLevelString = configMap["logLevel"] as? String {
        config.logLevel = parseLogLevel(logLevelString)
      }
    }

    DTDAnalytics.initialize(applicationKey: applicationKey, configuration: config)
    result(nil)
  }

  private func setLogLevel(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let levelString = args["level"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "level is required", details: nil))
      return
    }
    let level = parseLogLevel(levelString)
    DTDAnalytics.logLevel = level
    result(nil)
  }

  // MARK: - Device & User ID

  private func getDeviceId(result: @escaping FlutterResult) {
    DTDAnalytics.getDeviceId { deviceId in
      result(deviceId)
    }
  }

  private func getSDKVersion(result: @escaping FlutterResult) {
    DTDAnalytics.getSDKVersion { version in
      result(version)
    }
  }

  private func getUserId(result: @escaping FlutterResult) {
    DTDAnalytics.getUserId { userId in
      result(userId)
    }
  }

  private func setUserId(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let userId = args["userId"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "userId is required", details: nil))
      return
    }
    DTDAnalytics.setUserId(userId: userId)
    result(nil)
  }

  private func replaceUserId(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let fromUserId = args["fromUserId"] as? String,
          let toUserId = args["toUserId"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "fromUserId and toUserId are required", details: nil))
      return
    }
    DTDAnalytics.replace(fromUserId: fromUserId, toUserId: toUserId)
    result(nil)
  }

  private func setIdentifiersListener(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let hasListener = args["hasListener"] as? Bool else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "hasListener is required", details: nil))
      return
    }
    
    hasIdentifiersListener = hasListener
    
    // Если идентификатор уже получен, сразу отправляем событие
    if hasListener, let devtodevId = savedDevtodevId {
      sendDevtodevIdEvent(devtodevId: devtodevId)
    }
    
    result(nil)
  }
  
  // MARK: - DTDIdentifiersListener
  
  public func didReceiveDevtodevId(with devtodevId: Int64) {
    // Сохраняем идентификатор локально
    savedDevtodevId = devtodevId
    
    // Если есть активный listener, отправляем событие
    if hasIdentifiersListener {
      sendDevtodevIdEvent(devtodevId: devtodevId)
    }
  }
  
  private func sendDevtodevIdEvent(devtodevId: Int64) {
    // Отправляем событие из главного потока для потокобезопасности
    DispatchQueue.main.async { [weak self] in
      guard let self = self, let eventSink = self.eventSink else {
        return
      }
      eventSink([
        "type": "identifiersListener.didReceiveDevtodevId",
        "devtodevId": devtodevId
      ])
    }
  }

  private func setInitializationCompleteCallback(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let hasCallback = args["hasCallback"] as? Bool else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "hasCallback is required", details: nil))
      return
    }
    
    if hasCallback {
      initializationCompleteCallback = { [weak self] in
        // Отправляем событие из главного потока для потокобезопасности
        DispatchQueue.main.async {
          self?.eventSink?([
            "type": "initializationComplete"
          ])
        }
      }
      DTDAnalytics.setInitializationCompleteCallback(callback: initializationCompleteCallback)
    } else {
      DTDAnalytics.setInitializationCompleteCallback(callback: nil)
      initializationCompleteCallback = nil
    }
    result(nil)
  }

  private func getObfuscatedAccountId(result: @escaping FlutterResult) {
    // iOS SDK не поддерживает getObfuscatedAccountId напрямую
    // Возвращаем nil как заглушку
    result(nil)
  }

  // MARK: - Level

  private func getCurrentLevel(result: @escaping FlutterResult) {
    DTDAnalytics.getCurrentLevel { level in
      result(level)
    }
  }

  private func setCurrentLevel(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let level = args["level"] as? Int else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "level is required", details: nil))
      return
    }
    DTDAnalytics.setCurrentLevel(currentLevel: level)
    result(nil)
  }

  private func levelUp(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let level = args["level"] as? Int else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "level is required", details: nil))
      return
    }
    
    if let balancesMap = args["balances"] as? [String: Any] {
      let balances = DevtodevPluginHelpers.convertToIntDictionary(balancesMap)
      DTDAnalytics.levelUp(level: level, balances: balances)
    } else {
      DTDAnalytics.levelUp(level: level)
    }
    result(nil)
  }

  private func currentBalance(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let balancesMap = args["balance"] as? [String: Any] else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "balance is required", details: nil))
      return
    }
    let balances = DevtodevPluginHelpers.convertToIntDictionary(balancesMap)
    DTDAnalytics.currentBalance(balance: balances)
    result(nil)
  }

  // MARK: - Tracking

  private func getTrackingAvailability(result: @escaping FlutterResult) {
    DTDAnalytics.getTrackingAvailability { isEnabled in
      result(isEnabled)
    }
  }

  private func setTrackingAvailability(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let value = args["value"] as? Bool else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "value is required", details: nil))
      return
    }
    DTDAnalytics.setTrackingAvailability(value: value)
    result(nil)
  }

  private func coppaControlEnable(result: @escaping FlutterResult) {
    // macOS SDK поддерживает coppaControlEnable
    DTDAnalytics.coppaControlEnable()
    result(nil)
  }

  // MARK: - Events

  private func customEvent(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let eventName = args["eventName"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "eventName is required", details: nil))
      return
    }
    
    if let parameters = args["parameters"] as? [String: Any], !parameters.isEmpty {
      let eventParams = DTDCustomEventParameters()
      for (key, value) in parameters {
        if let boolValue = value as? Bool {
          eventParams.add(key: key, value: boolValue)
        } else if let intValue = value as? Int {
          eventParams.add(key: key, value: intValue)
        } else if let doubleValue = value as? Double {
          eventParams.add(key: key, value: doubleValue)
        } else if let stringValue = value as? String {
          eventParams.add(key: key, value: stringValue)
        }
      }
      DTDAnalytics.customEvent(eventName: eventName, parameters: eventParams)
    } else {
      DTDAnalytics.customEvent(eventName: eventName)
    }
    result(nil)
  }

  private func sendBufferedEvents(result: @escaping FlutterResult) {
    DTDAnalytics.sendBufferedEvents()
    result(nil)
  }

  // MARK: - Currency

  private func currencyAccrual(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let currencyName = args["currencyName"] as? String,
          let currencyAmount = args["currencyAmount"] as? Int,
          let source = args["source"] as? String,
          let accrualTypeValue = args["accrualType"] as? Int else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "currencyName, currencyAmount, source, and accrualType are required", details: nil))
      return
    }
    
    let accrualType = DevtodevPluginHelpers.parseAccrualType(accrualTypeValue)
    DTDAnalytics.currencyAccrual(currencyName: currencyName, currencyAmount: currencyAmount, source: source, accrualType: accrualType)
    result(nil)
  }

  private func virtualCurrencyPayment(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let purchaseId = args["purchaseId"] as? String,
          let purchaseType = args["purchaseType"] as? String,
          let purchaseAmount = args["purchaseAmount"] as? Int else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "purchaseId, purchaseType, and purchaseAmount are required", details: nil))
      return
    }
    
    if let purchasePrice = args["purchasePrice"] as? Int,
       let purchaseCurrency = args["purchaseCurrency"] as? String {
      DTDAnalytics.virtualCurrencyPayment(purchaseId: purchaseId, purchaseType: purchaseType, purchaseAmount: purchaseAmount, purchasePrice: purchasePrice, purchaseCurrency: purchaseCurrency)
    } else if let resources = args["resources"] as? [String: Any] {
      let resourcesDict = DevtodevPluginHelpers.convertToIntDictionary(resources)
      DTDAnalytics.virtualCurrencyPayment(purchaseId: purchaseId, purchaseType: purchaseType, purchaseAmount: purchaseAmount, resources: resourcesDict)
    } else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "Either purchasePrice/purchaseCurrency or resources must be provided", details: nil))
      return
    }
    result(nil)
  }

  private func realCurrencyPayment(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let orderId = args["orderId"] as? String,
          let price = args["price"] as? Double,
          let productId = args["productId"] as? String,
          let currencyCode = args["currencyCode"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "All payment parameters are required", details: nil))
      return
    }
    DTDAnalytics.realCurrencyPayment(orderId: orderId, price: price, productId: productId, currencyCode: currencyCode)
    result(nil)
  }

  private func subscriptionPayment(call: FlutterMethodCall, result: @escaping FlutterResult) {
    // iOS SDK не поддерживает subscriptionPayment напрямую
    // Это заглушка
    result(nil)
  }

  private func subscriptionHistory(call: FlutterMethodCall, result: @escaping FlutterResult) {
    // iOS SDK не поддерживает subscriptionHistory напрямую
    // Это заглушка
    result(nil)
  }

  private func isRestoreTransactionHistoryRequired(result: @escaping FlutterResult) {
    // iOS SDK не поддерживает isRestoreTransactionHistoryRequired напрямую
    // Это заглушка
    result(false)
  }

  // MARK: - Progression

  private func startProgressionEvent(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let eventName = args["eventName"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "eventName is required", details: nil))
      return
    }
    
    if let parameters = args["parameters"] as? [String: Any] {
      let params = DTDStartProgressionEventParameters()
      if let source = parameters["source"] as? String {
        params.source = source
      }
      if let difficulty = parameters["difficulty"] as? Int {
        params.setDifficulty(difficulty: difficulty)
      }
      DTDAnalytics.startProgressionEvent(eventName: eventName, parameters: params)
    } else {
      DTDAnalytics.startProgressionEvent(eventName: eventName)
    }
    result(nil)
  }

  private func finishProgressionEvent(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let eventName = args["eventName"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "eventName is required", details: nil))
      return
    }
    
    if let parameters = args["parameters"] as? [String: Any] {
      let params = DTDFinishProgressionEventParameters()
      if let successfulCompletion = parameters["successfulCompletion"] as? Bool {
        params.successfulCompletion = successfulCompletion
      }
      if let duration = parameters["duration"] as? Int {
        params.duration = duration
      }
      if let spent = parameters["spent"] as? [String: Any] {
        params.spent = DevtodevPluginHelpers.convertToIntDictionary(spent)
      }
      if let earned = parameters["earned"] as? [String: Any] {
        params.earned = DevtodevPluginHelpers.convertToIntDictionary(earned)
      }
      DTDAnalytics.finishProgressionEvent(eventName: eventName, parameters: params)
    } else {
      DTDAnalytics.finishProgressionEvent(eventName: eventName)
    }
    result(nil)
  }

  // MARK: - Social Network

  private func socialNetworkConnect(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let socialNetworkName = args["socialNetwork"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "socialNetwork is required", details: nil))
      return
    }
    let socialNetwork = DTDSocialNetwork(name: socialNetworkName)
    DTDAnalytics.socialNetworkConnect(socialNetwork: socialNetwork)
    result(nil)
  }

  private func socialNetworkPost(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let socialNetworkName = args["socialNetwork"] as? String,
          let reason = args["reason"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "socialNetwork and reason are required", details: nil))
      return
    }
    let socialNetwork = DTDSocialNetwork(name: socialNetworkName)
    DTDAnalytics.socialNetworkPost(socialNetwork: socialNetwork, reason: reason)
    result(nil)
  }

  // MARK: - Tutorial & Referrer

  private func tutorial(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let step = args["step"] as? Int else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "step is required", details: nil))
      return
    }
    DTDAnalytics.tutorial(step: step)
    result(nil)
  }

  private func referrer(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let utmData = args["utmData"] as? [String: String] else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "utmData is required", details: nil))
      return
    }
    
    var referralData: [DTDReferralProperty: String] = [:]
    for (key, value) in utmData {
      if let property = parseReferralProperty(key) {
        referralData[property] = value
      }
    }
    DTDAnalytics.referrer(utmData: referralData)
    result(nil)
  }

  // MARK: - Ad Impression

  private func adImpression(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let network = args["network"] as? String,
          let revenue = args["revenue"] as? Double else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "network and revenue are required", details: nil))
      return
    }
    let placement = args["placement"] as? String
    let unit = args["unit"] as? String
    DTDAnalytics.adImpression(network: network, revenue: revenue, placement: placement, unit: unit)
    result(nil)
  }

  // MARK: - AB Test

  private func initializeWithAbTest(call: FlutterMethodCall, result: @escaping FlutterResult) {
    // macOS SDK поддерживает initializeWithAbTest
    // TODO: Реализовать abConfigListener через EventChannel или MethodChannel при необходимости
    guard let args = call.arguments as? [String: Any],
          let applicationKey = args["applicationKey"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "applicationKey is required", details: nil))
      return
    }
    
    let config = DTDAnalyticsConfiguration()
    if let configMap = args["configuration"] as? [String: Any] {
      if let currentLevel = configMap["currentLevel"] as? Int {
        config.currentLevel = NSNumber(value: currentLevel)
      }
      if let userId = configMap["userId"] as? String {
        config.userId = userId
      }
      if let trackingAvailability = configMap["trackingAvailability"] as? Bool {
        config.trackingAvailability = trackingAvailability ? .enable : .disable
      }
      if let logLevelString = configMap["logLevel"] as? String {
        config.logLevel = parseLogLevel(logLevelString)
      }
    }
    
    // TODO: Добавить поддержку abConfigListener
    // Используем версию без listener для упрощения
    DTDAnalytics.initialize(applicationKey: applicationKey, configuration: config)
    result(nil)
  }

  // MARK: - AntiCheat

  private func verifyPayment(call: FlutterMethodCall, result: @escaping FlutterResult) {
    // iOS SDK не поддерживает verifyPayment с параметрами
    // Используем метод без параметров
    DTDAntiCheat.verifyPayment { [weak self] response in
      guard let self = self else { return }
      var resultMap: [String: Any] = [:]
      resultMap["verificationResult"] = response.verificationResult
      resultMap["receiptStatus"] = self.receiptStatusToString(response.receiptStatus)
      result(resultMap)
    }
  }

  // MARK: - UserCard

  private func userCardSet(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let key = args["key"] as? String,
          let value = args["value"] else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "key and value are required", details: nil))
      return
    }
    
    if let boolValue = value as? Bool {
      DTDUserCard.set(key: key, value: boolValue)
    } else if let intValue = value as? Int {
      DTDUserCard.set(key: key, value: intValue)
    } else if let doubleValue = value as? Double {
      DTDUserCard.set(key: key, value: doubleValue)
    } else if let stringValue = value as? String {
      DTDUserCard.set(key: key, value: stringValue)
    } else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "Unsupported value type", details: nil))
      return
    }
    result(nil)
  }

  private func userCardGetValue(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let key = args["key"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "key is required", details: nil))
      return
    }
    DTDUserCard.getValue(key: key) { value in
      result(value)
    }
  }

  private func userCardUnset(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let property = args["property"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "property is required", details: nil))
      return
    }
    DTDUserCard.unset(property: property)
    result(nil)
  }

  private func userCardUnsetList(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let properties = args["properties"] as? [String] else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "properties is required", details: nil))
      return
    }
    DTDUserCard.unset(properties: properties)
    result(nil)
  }

  private func userCardIncrement(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let key = args["key"] as? String,
          let value = args["value"] else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "key and value are required", details: nil))
      return
    }
    
    guard DevtodevPluginHelpers.validateIncrementValue(value) else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "Value must be Int or Double", details: nil))
      return
    }
    
    if let intValue = value as? Int {
      DTDUserCard.increment(key: key, value: intValue)
    } else if let doubleValue = value as? Double {
      DTDUserCard.increment(key: key, value: doubleValue)
    }
    result(nil)
  }

  private func userCardClearUser(result: @escaping FlutterResult) {
    DTDUserCard.clearUser()
    result(nil)
  }

  // macOS SDK не поддерживает setName/setEmail/setPhone/setPhoto - используйте userCardSet
  private func userCardSetName(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let name = args["name"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "name is required", details: nil))
      return
    }
    DTDUserCard.set(key: "name", value: name)
    result(nil)
  }

  private func userCardSetEmail(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let email = args["email"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "email is required", details: nil))
      return
    }
    DTDUserCard.set(key: "email", value: email)
    result(nil)
  }

  private func userCardSetPhone(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let phone = args["phone"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "phone is required", details: nil))
      return
    }
    DTDUserCard.set(key: "phone", value: phone)
    result(nil)
  }

  private func userCardSetPhoto(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let photo = args["photo"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "photo is required", details: nil))
      return
    }
    DTDUserCard.set(key: "photo", value: photo)
    result(nil)
  }

  // macOS SDK не поддерживает setGender - заглушка
  private func userCardSetGender(call: FlutterMethodCall, result: @escaping FlutterResult) {
    // macOS SDK не поддерживает setGender, просто возвращаем успех
    result(nil)
  }

  private func userCardSetAge(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let age = args["age"] as? Int else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "age is required", details: nil))
      return
    }
    // macOS SDK не поддерживает setAge - используем userCardSet
    DTDUserCard.set(key: "age", value: age)
    result(nil)
  }

  private func userCardSetCheater(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let cheater = args["cheater"] as? Bool else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "cheater is required", details: nil))
      return
    }
    DTDUserCard.setCheater(cheater: cheater)
    result(nil)
  }

  private func userCardSetTester(call: FlutterMethodCall, result: @escaping FlutterResult) {
    // iOS SDK не поддерживает setTester
    // Это заглушка
    result(nil)
  }

  private func userCardGetName(result: @escaping FlutterResult) {
    // macOS SDK не поддерживает getName - используем getValue
    DTDUserCard.getValue(key: "name") { value in
      result(value)
    }
  }

  private func userCardGetEmail(result: @escaping FlutterResult) {
    // macOS SDK не поддерживает getEmail - используем getValue
    DTDUserCard.getValue(key: "email") { value in
      result(value)
    }
  }

  private func userCardGetPhone(result: @escaping FlutterResult) {
    // macOS SDK не поддерживает getPhone - используем getValue
    DTDUserCard.getValue(key: "phone") { value in
      result(value)
    }
  }

  private func userCardGetPhoto(result: @escaping FlutterResult) {
    // macOS SDK не поддерживает getPhoto - используем getValue
    DTDUserCard.getValue(key: "photo") { value in
      result(value)
    }
  }

  // macOS SDK не поддерживает getGender - заглушка
  private func userCardGetGender(result: @escaping FlutterResult) {
    // macOS SDK не поддерживает getGender, возвращаем null
    result(nil)
  }

  private func userCardGetAge(result: @escaping FlutterResult) {
    // macOS SDK не поддерживает getAge - используем getValue
    DTDUserCard.getValue(key: "age") { value in
      result(value)
    }
  }

  private func userCardGetCheater(result: @escaping FlutterResult) {
    // macOS SDK не поддерживает getCheater - используем getValue
    DTDUserCard.getValue(key: "cheater") { value in
      result(value)
    }
  }

  // MARK: - Helpers

  private func parseLogLevel(_ level: String) -> DTDLogLevel {
    return DevtodevPluginHelpers.parseLogLevel(level)
  }

  private func parseReferralProperty(_ key: String) -> DTDReferralProperty? {
    return DevtodevPluginHelpers.parseReferralProperty(key)
  }

  private func receiptStatusToString(_ status: DTDReceiptStatus) -> String {
    return DevtodevPluginHelpers.receiptStatusToString(status)
  }
}

// MARK: - FlutterStreamHandler

extension DevtodevPlugin: FlutterStreamHandler {
  public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    // onListen вызывается из главного потока Flutter engine, поэтому можно безопасно присваивать синхронно
    eventSink = events
    
    // Если идентификатор уже получен, отправляем его сразу при подключении к EventChannel
    if let devtodevId = savedDevtodevId, hasIdentifiersListener {
      sendDevtodevIdEvent(devtodevId: devtodevId)
    }
    
    return nil
  }
  
  public func onCancel(withArguments arguments: Any?) -> FlutterError? {
    // onCancel вызывается из главного потока Flutter engine, поэтому можно безопасно присваивать синхронно
    eventSink = nil
    return nil
  }
}

