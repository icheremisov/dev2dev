import Flutter
import UIKit
import DTDAnalytics

public class DevtodevPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "devtodev", binaryMessenger: registrar.messenger())
    let instance = DevtodevPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "initialize":
      initialize(call: call, result: result)
    case "setUserId":
      setUserId(call: call, result: result)
    case "setCurrentLevel":
      setCurrentLevel(call: call, result: result)
    case "setTrackingAvailability":
      setTrackingAvailability(call: call, result: result)
    case "customEvent":
      customEvent(call: call, result: result)
    case "currencyAccrual":
      currencyAccrual(call: call, result: result)
    case "currencyPurchase":
      currencyPurchase(call: call, result: result)
    case "levelUp":
      levelUp(call: call, result: result)
    case "tutorialBegin":
      tutorialBegin(call: call, result: result)
    case "tutorialComplete":
      tutorialComplete(call: call, result: result)
    case "setUserAttributes":
      setUserAttributes(call: call, result: result)
    case "getPushToken":
      getPushToken(result: result)
    case "sendBufferedEvents":
      sendBufferedEvents(result: result)
    case "startProgressionEvent":
      startProgressionEvent(call: call, result: result)
    case "finishProgressionEvent":
      finishProgressionEvent(call: call, result: result)
    case "realCurrencyPayment":
      realCurrencyPayment(call: call, result: result)
    case "getDeviceId":
      getDeviceId(result: result)
    case "getSDKVersion":
      getSDKVersion(result: result)
    case "getTrackingAvailability":
      getTrackingAvailability(result: result)
    case "getUserId":
      getUserId(result: result)
    case "getCurrentLevel":
      getCurrentLevel(result: result)
    case "replaceUserId":
      replaceUserId(call: call, result: result)
    case "levelUpWithBalances":
      levelUpWithBalances(call: call, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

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
      if let trackingAvailability = configMap["trackingAvailability"] as? String {
        config.trackingAvailability = trackingAvailability == "enable" ? .enable : .disable
      }
      if let logLevel = configMap["logLevel"] as? String {
        config.logLevel = parseLogLevel(logLevel)
      }
      // applicationVersion is not available in DTDAnalyticsConfiguration
    }

    DTDAnalytics.initialize(applicationKey: applicationKey, configuration: config)
    result(nil)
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

  private func setCurrentLevel(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let level = args["level"] as? Int else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "level is required", details: nil))
      return
    }
    DTDAnalytics.setCurrentLevel(currentLevel: level)
    result(nil)
  }

  private func setTrackingAvailability(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let status = args["status"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "status is required", details: nil))
      return
    }
    let isEnabled = status == "enable"
    DTDAnalytics.setTrackingAvailability(value: isEnabled)
    result(nil)
  }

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

  private func currencyAccrual(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let currencyName = args["currencyName"] as? String,
          let currencyAmount = args["currencyAmount"] as? Double else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "currencyName and currencyAmount are required", details: nil))
      return
    }
    
    let source = args["accType"] as? String ?? "unknown"
    let accrualTypeString = args["purchaseType"] as? String ?? "earned"
    let accrualType: DTDAccrualType = accrualTypeString.lowercased() == "bought" ? .bought : .earned
    
    DTDAnalytics.currencyAccrual(currencyName: currencyName, currencyAmount: Int(currencyAmount), source: source, accrualType: accrualType)
    result(nil)
  }

  private func currencyPurchase(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let purchaseType = args["purchaseType"] as? String,
          let purchaseAmount = args["purchaseAmount"] as? Double,
          let purchaseName = args["purchaseName"] as? String,
          let currencyName = args["currencyName"] as? String,
          let currencyAmount = args["currencyAmount"] as? Double else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "All purchase parameters are required", details: nil))
      return
    }
    // Use virtualCurrencyPayment instead of currencyPurchase
    DTDAnalytics.virtualCurrencyPayment(purchaseId: purchaseName, purchaseType: purchaseType, purchaseAmount: Int(purchaseAmount), purchasePrice: Int(currencyAmount), purchaseCurrency: currencyName)
    result(nil)
  }

  private func levelUp(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let level = args["level"] as? Int else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "level is required", details: nil))
      return
    }
    DTDAnalytics.levelUp(level: level)
    result(nil)
  }

  private func tutorialBegin(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let tutorialId = args["tutorialId"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "tutorialId is required", details: nil))
      return
    }
    // Use tutorialStep instead of tutorialBegin
    // Tutorial step 0 typically means beginning
    DTDAnalytics.tutorial(step: 0)
    result(nil)
  }

  private func tutorialComplete(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let tutorialId = args["tutorialId"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "tutorialId is required", details: nil))
      return
    }
    // Use tutorialStep with a high step number to indicate completion
    // Or use finishProgressionEvent if available
    DTDAnalytics.tutorial(step: 999)
    result(nil)
  }

  private func setUserAttributes(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let attributes = args["attributes"] as? [String: Any] else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "attributes are required", details: nil))
      return
    }
    
    // Set user attributes using DTDUserCard methods
    // Reserved keys must use specific methods, not the generic set(key:value:) method
    for (key, value) in attributes {
      switch key.lowercased() {
      case "name":
        if let stringValue = value as? String {
          DTDUserCard.setName(name: stringValue)
        }
      case "email":
        if let stringValue = value as? String {
          DTDUserCard.setEmail(email: stringValue)
        }
      case "phone":
        if let stringValue = value as? String {
          DTDUserCard.setPhone(phone: stringValue)
        }
      case "photo":
        if let stringValue = value as? String {
          DTDUserCard.setPhoto(photo: stringValue)
        }
      case "gender":
        // Gender must be DTDGender enum, not a string
        if let genderString = value as? String {
          let gender: DTDGender
          switch genderString.lowercased() {
          case "male", "m":
            gender = .male
          case "female", "f":
            gender = .female
          default:
            gender = .unknown
          }
          DTDUserCard.setGender(gender: gender)
        } else if let genderInt = value as? Int, let genderEnum = DTDGender(rawValue: genderInt) {
          DTDUserCard.setGender(gender: genderEnum)
        }
      case "age":
        if let intValue = value as? Int {
          DTDUserCard.setAge(age: intValue)
        } else if let doubleValue = value as? Double {
          DTDUserCard.setAge(age: Int(doubleValue))
        }
      case "cheater":
        if let boolValue = value as? Bool {
          DTDUserCard.setCheater(cheater: boolValue)
        }
      default:
        // For non-reserved keys, use the generic set method
        if let boolValue = value as? Bool {
          DTDUserCard.set(key: key, value: boolValue)
        } else if let intValue = value as? Int {
          DTDUserCard.set(key: key, value: intValue)
        } else if let doubleValue = value as? Double {
          DTDUserCard.set(key: key, value: doubleValue)
        } else if let stringValue = value as? String {
          DTDUserCard.set(key: key, value: stringValue)
        }
      }
    }
    result(nil)
  }

  private func getPushToken(result: @escaping FlutterResult) {
    // iOS push token получается через APNs, не через devtodev SDK напрямую
    // Возвращаем nil, так как токен должен быть получен через Firebase или другой сервис
    result(nil)
  }

  private func sendBufferedEvents(result: @escaping FlutterResult) {
    DTDAnalytics.sendBufferedEvents()
    result(nil)
  }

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
        var spentDict: [String: Int] = [:]
        for (key, value) in spent {
          if let intValue = value as? Int {
            spentDict[key] = intValue
          } else if let doubleValue = value as? Double {
            spentDict[key] = Int(doubleValue)
          }
        }
        params.spent = spentDict
      }
      if let earned = parameters["earned"] as? [String: Any] {
        var earnedDict: [String: Int] = [:]
        for (key, value) in earned {
          if let intValue = value as? Int {
            earnedDict[key] = intValue
          } else if let doubleValue = value as? Double {
            earnedDict[key] = Int(doubleValue)
          }
        }
        params.earned = earnedDict
      }
      DTDAnalytics.finishProgressionEvent(eventName: eventName, parameters: params)
    } else {
      DTDAnalytics.finishProgressionEvent(eventName: eventName)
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

  private func getTrackingAvailability(result: @escaping FlutterResult) {
    DTDAnalytics.getTrackingAvailability { isEnabled in
      result(isEnabled ? "enable" : "disable")
    }
  }

  private func getUserId(result: @escaping FlutterResult) {
    DTDAnalytics.getUserId { userId in
      result(userId)
    }
  }

  private func getCurrentLevel(result: @escaping FlutterResult) {
    DTDAnalytics.getCurrentLevel { level in
      result(level)
    }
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

  private func levelUpWithBalances(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let level = args["level"] as? Int else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "level is required", details: nil))
      return
    }
    
    var balances: [String: Int] = [:]
    if let balancesMap = args["balances"] as? [String: Any] {
      for (key, value) in balancesMap {
        if let intValue = value as? Int {
          balances[key] = intValue
        } else if let doubleValue = value as? Double {
          balances[key] = Int(doubleValue)
        }
      }
    }
    
    if !balances.isEmpty {
      DTDAnalytics.levelUp(level: level, balances: balances)
    } else {
      DTDAnalytics.levelUp(level: level)
    }
    result(nil)
  }

  private func parseLogLevel(_ level: String) -> DTDLogLevel {
    switch level {
    case "none":
      return .no
    case "error":
      return .error
    case "warning":
      return .warning
    case "info":
      return .info
    case "debug":
      return .debug
    default:
      return .no
    }
  }
}
