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
      if let applicationVersion = configMap["applicationVersion"] as? String {
        config.applicationVersion = applicationVersion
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
    DTDAnalytics.setUserId(userId)
    result(nil)
  }

  private func setCurrentLevel(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let level = args["level"] as? Int else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "level is required", details: nil))
      return
    }
    DTDAnalytics.setCurrentLevel(level)
    result(nil)
  }

  private func setTrackingAvailability(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let status = args["status"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "status is required", details: nil))
      return
    }
    let trackingStatus: DTDTrackingStatus = status == "enable" ? .enable : .disable
    DTDAnalytics.setTrackingAvailability(trackingStatus)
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
    let parameters = args["parameters"] as? [String: Any]
    DTDAnalytics.customEvent(eventName, parameters: parameters)
    result(nil)
  }

  private func currencyAccrual(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let currencyName = args["currencyName"] as? String,
          let currencyAmount = args["currencyAmount"] as? Double else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "currencyName and currencyAmount are required", details: nil))
      return
    }
    let accType = args["accType"] as? String
    let purchaseType = args["purchaseType"] as? String
    DTDAnalytics.currencyAccrual(currencyName: currencyName, currencyAmount: currencyAmount, accType: accType, purchaseType: purchaseType)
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
    DTDAnalytics.currencyPurchase(purchaseType: purchaseType, purchaseAmount: purchaseAmount, purchaseName: purchaseName, currencyName: currencyName, currencyAmount: currencyAmount)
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
    DTDAnalytics.tutorialBegin(tutorialId: tutorialId)
    result(nil)
  }

  private func tutorialComplete(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let tutorialId = args["tutorialId"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "tutorialId is required", details: nil))
      return
    }
    DTDAnalytics.tutorialComplete(tutorialId: tutorialId)
    result(nil)
  }

  private func setUserAttributes(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let attributes = args["attributes"] as? [String: Any] else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "attributes are required", details: nil))
      return
    }
    DTDAnalytics.setUserAttributes(attributes)
    result(nil)
  }

  private func getPushToken(result: @escaping FlutterResult) {
    // macOS push token получается через APNs, не через devtodev SDK напрямую
    result(nil)
  }

  private func sendPushToken(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let token = args["token"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "token is required", details: nil))
      return
    }
    DTDAnalytics.sendPushToken(token)
    result(nil)
  }

  private func getABTestValue(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let testName = args["testName"] as? String,
          let key = args["key"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "testName and key are required", details: nil))
      return
    }
    let value = DTDAnalytics.getABTestValue(testName: testName, key: key)
    result(value)
  }

  private func getABTestValues(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let testName = args["testName"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "testName is required", details: nil))
      return
    }
    let values = DTDAnalytics.getABTestValues(testName: testName)
    result(values)
  }

  private func getRemoteConfigValue(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let key = args["key"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENT", message: "key is required", details: nil))
      return
    }
    let value = DTDAnalytics.getRemoteConfigValue(key: key)
    result(value)
  }

  private func getRemoteConfigValues(result: @escaping FlutterResult) {
    let values = DTDAnalytics.getRemoteConfigValues()
    result(values)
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

