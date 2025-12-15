import FlutterMacOS
import AppKit
import DTDAnalytics

public class DevtodevPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "devtodev", binaryMessenger: registrar.messenger)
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
    case "coppaControlEnable":
      coppaControlEnable(result: result)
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
    case "sendPushToken":
      sendPushToken(call: call, result: result)
    case "getABTestValue":
      getABTestValue(call: call, result: result)
    case "getABTestValues":
      getABTestValues(call: call, result: result)
    case "getRemoteConfigValue":
      getRemoteConfigValue(call: call, result: result)
    case "getRemoteConfigValues":
      getRemoteConfigValues(result: result)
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
    let enabled = (status == "enable")
    DTDAnalytics.setTrackingAvailability(value: enabled)
    result(nil)
  }

  private func coppaControlEnable(result: @escaping FlutterResult) {
    DTDAnalytics.coppaControlEnable()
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
        switch value {
        case let boolValue as Bool:
          eventParams.add(key: key, value: boolValue)
        case let intValue as Int:
          eventParams.add(key: key, value: intValue)
        case let doubleValue as Double:
          eventParams.add(key: key, value: doubleValue)
        case let stringValue as String:
          eventParams.add(key: key, value: stringValue)
        default:
          continue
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
    let accType = (args["accType"] as? String)?.lowercased() ?? "earned"
    let purchaseType = args["purchaseType"] as? String ?? "unknown"

    let amountInt = Int(currencyAmount)
    let accrualType: DTDAccrualType = accType == "bought" ? .bought : .earned

    DTDAnalytics.currencyAccrual(
      currencyName: currencyName,
      currencyAmount: amountInt,
      source: purchaseType,
      accrualType: accrualType
    )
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
    // macOS SDK не содержит метода currencyPurchase, используем virtualCurrencyPayment
    let amountInt = Int(currencyAmount)
    let priceInt = Int(purchaseAmount)
    DTDAnalytics.virtualCurrencyPayment(
      purchaseId: purchaseName,
      purchaseType: purchaseType,
      purchaseAmount: amountInt,
      purchasePrice: priceInt,
      purchaseCurrency: currencyName
    )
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
    // В macOS SDK нет явного API для начала/завершения туториала.
    // Отдаём понятную ошибку, чтобы избежать путаницы с поддержкой.
    result(
      FlutterError(
        code: "UNSUPPORTED_METHOD",
        message: "tutorialBegin is not supported on macOS",
        details: "Use DTDAnalytics.tutorial(step:) indirectly only if вы реализуете свою обёртку."
      )
    )
  }

  private func tutorialComplete(call: FlutterMethodCall, result: @escaping FlutterResult) {
    result(
      FlutterError(
        code: "UNSUPPORTED_METHOD",
        message: "tutorialComplete is not supported on macOS",
        details: "Use DTDAnalytics.tutorial(step:) indirectly only if вы реализуете свою обёртку."
      )
    )
  }

  private func setUserAttributes(call: FlutterMethodCall, result: @escaping FlutterResult) {
    result(
      FlutterError(
        code: "UNSUPPORTED_METHOD",
        message: "setUserAttributes is not supported on macOS",
        details: "User attributes API is not available in macOS DTDAnalytics SDK 2.x."
      )
    )
  }

  private func getPushToken(result: @escaping FlutterResult) {
    // macOS push token получается через APNs, не через devtodev SDK напрямую
    result(nil)
  }

  private func sendPushToken(call: FlutterMethodCall, result: @escaping FlutterResult) {
    result(
      FlutterError(
        code: "UNSUPPORTED_METHOD",
        message: "sendPushToken is not supported on macOS",
        details: "Push tokens should be handled via APNs on macOS; DTDAnalytics does not expose this API."
      )
    )
  }

  private func getABTestValue(call: FlutterMethodCall, result: @escaping FlutterResult) {
    result(
      FlutterError(
        code: "UNSUPPORTED_METHOD",
        message: "getABTestValue is not supported on macOS",
        details: "A/B testing APIs are not available in macOS DTDAnalytics SDK 2.x."
      )
    )
  }

  private func getABTestValues(call: FlutterMethodCall, result: @escaping FlutterResult) {
    result(
      FlutterError(
        code: "UNSUPPORTED_METHOD",
        message: "getABTestValues is not supported on macOS",
        details: "A/B testing APIs are not available in macOS DTDAnalytics SDK 2.x."
      )
    )
  }

  private func getRemoteConfigValue(call: FlutterMethodCall, result: @escaping FlutterResult) {
    result(
      FlutterError(
        code: "UNSUPPORTED_METHOD",
        message: "getRemoteConfigValue is not supported on macOS",
        details: "Remote config APIs are not available in macOS DTDAnalytics SDK 2.x."
      )
    )
  }

  private func getRemoteConfigValues(result: @escaping FlutterResult) {
    result(
      FlutterError(
        code: "UNSUPPORTED_METHOD",
        message: "getRemoteConfigValues is not supported on macOS",
        details: "Remote config APIs are not available in macOS DTDAnalytics SDK 2.x."
      )
    )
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

