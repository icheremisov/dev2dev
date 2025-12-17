import XCTest
import FlutterMacOS
@testable import devtodev
import DTDAnalytics

/// Тесты для проверки обработки параметров методов плагина
/// Эти тесты проверяют корректность парсинга и валидации параметров
@available(macOS 10.13, *)
class DevtodevPluginParameterTests: XCTestCase {
  
  var plugin: DevtodevPlugin!
  var mockResult: MockFlutterResult!
  
  override func setUp() {
    super.setUp()
    plugin = DevtodevPlugin()
    mockResult = MockFlutterResult()
    // Сбрасываем состояние перед каждым тестом
    mockResult.error = nil
    mockResult.resultValue = nil
  }
  
  override func tearDown() {
    plugin = nil
    mockResult = nil
    super.tearDown()
  }
  
  // MARK: - Initialize Tests
  
  func testInitialize_ValidParameters() {
    let args: [String: Any] = [
      "applicationKey": "test-key-123"
    ]
    let call = FlutterMethodCall(methodName: "initialize", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    // Проверяем, что не было ошибки
    XCTAssertNil(mockResult.error, "Initialize should succeed with valid parameters")
  }
  
  func testInitialize_WithConfiguration() {
    let args: [String: Any] = [
      "applicationKey": "test-key-123",
      "configuration": [
        "currentLevel": 5,
        "userId": "user123",
        "trackingAvailability": true,
        "logLevel": "debug"
      ]
    ]
    let call = FlutterMethodCall(methodName: "initialize", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error, "Initialize should succeed with configuration")
  }
  
  func testInitialize_MissingApplicationKey() {
    let args: [String: Any] = [:]
    let call = FlutterMethodCall(methodName: "initialize", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNotNil(mockResult.error, "Initialize should fail without applicationKey")
    XCTAssertEqual(mockResult.error?.code, "INVALID_ARGUMENT")
  }
  
  // MARK: - SetLogLevel Tests
  
  func testSetLogLevel_ValidLevels() {
    let levels = ["unknown", "none", "no", "error", "warning", "info", "debug"]
    
    for level in levels {
      mockResult = MockFlutterResult()
      let args: [String: Any] = ["level": level]
      let call = FlutterMethodCall(methodName: "setLogLevel", arguments: args)
      
      plugin.handle(call, result: mockResult.result)
      
      XCTAssertNil(mockResult.error, "setLogLevel should succeed for level: \(level)")
    }
  }
  
  func testSetLogLevel_MissingLevel() {
    let args: [String: Any] = [:]
    let call = FlutterMethodCall(methodName: "setLogLevel", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNotNil(mockResult.error)
    XCTAssertEqual(mockResult.error?.code, "INVALID_ARGUMENT")
  }
  
  // MARK: - CurrencyAccrual Tests
  
  func testCurrencyAccrual_ValidParameters() {
    let args: [String: Any] = [
      "currencyName": "gold",
      "currencyAmount": 100,
      "source": "quest",
      "accrualType": 0 // earned
    ]
    let call = FlutterMethodCall(methodName: "currencyAccrual", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error, "currencyAccrual should succeed with valid parameters")
  }
  
  func testCurrencyAccrual_MissingParameters() {
    let args: [String: Any] = [
      "currencyName": "gold"
      // Missing other required parameters
    ]
    let call = FlutterMethodCall(methodName: "currencyAccrual", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNotNil(mockResult.error)
    XCTAssertEqual(mockResult.error?.code, "INVALID_ARGUMENT")
  }
  
  func testCurrencyAccrual_AccrualTypeEarned() {
    let args: [String: Any] = [
      "currencyName": "gold",
      "currencyAmount": 100,
      "source": "quest",
      "accrualType": 0 // earned
    ]
    let call = FlutterMethodCall(methodName: "currencyAccrual", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error)
  }
  
  func testCurrencyAccrual_AccrualTypeBought() {
    let args: [String: Any] = [
      "currencyName": "gold",
      "currencyAmount": 100,
      "source": "shop",
      "accrualType": 1 // bought
    ]
    let call = FlutterMethodCall(methodName: "currencyAccrual", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error)
  }
  
  // MARK: - LevelUp Tests
  
  func testLevelUp_WithoutBalances() {
    let args: [String: Any] = [
      "level": 5
    ]
    let call = FlutterMethodCall(methodName: "levelUp", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error)
  }
  
  func testLevelUp_WithBalances() {
    let args: [String: Any] = [
      "level": 5,
      "balances": [
        "gold": 1000,
        "silver": 500
      ]
    ]
    let call = FlutterMethodCall(methodName: "levelUp", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error)
  }
  
  func testLevelUp_WithDoubleBalances() {
    let args: [String: Any] = [
      "level": 5,
      "balances": [
        "gold": 1000.5,
        "silver": 500.9
      ]
    ]
    let call = FlutterMethodCall(methodName: "levelUp", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error)
  }
  
  // MARK: - UserCard Tests
  
  func testUserCardSet_String() {
    let args: [String: Any] = [
      "key": "name",
      "value": "John Doe"
    ]
    let call = FlutterMethodCall(methodName: "userCardSet", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error)
  }
  
  func testUserCardSet_Int() {
    let args: [String: Any] = [
      "key": "age",
      "value": 25
    ]
    let call = FlutterMethodCall(methodName: "userCardSet", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error)
  }
  
  func testUserCardSet_Double() {
    let args: [String: Any] = [
      "key": "score",
      "value": 123.45
    ]
    let call = FlutterMethodCall(methodName: "userCardSet", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error)
  }
  
  func testUserCardSet_Bool() {
    let args: [String: Any] = [
      "key": "premium",
      "value": true
    ]
    let call = FlutterMethodCall(methodName: "userCardSet", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error)
  }
  
  func testUserCardIncrement_Int() {
    let args: [String: Any] = [
      "key": "score",
      "value": 10
    ]
    let call = FlutterMethodCall(methodName: "userCardIncrement", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error)
  }
  
  func testUserCardIncrement_Double() {
    let args: [String: Any] = [
      "key": "score",
      "value": 10.5
    ]
    let call = FlutterMethodCall(methodName: "userCardIncrement", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error)
  }
  
  func testUserCardIncrement_InvalidType() {
    let args: [String: Any] = [
      "key": "score",
      "value": "invalid"
    ]
    let call = FlutterMethodCall(methodName: "userCardIncrement", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNotNil(mockResult.error)
    XCTAssertEqual(mockResult.error?.code, "INVALID_ARGUMENT")
  }
  
  func testUserCardSetGender_Valid() {
    let args: [String: Any] = [
      "gender": 1 // male
    ]
    let call = FlutterMethodCall(methodName: "userCardSetGender", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error)
  }
  
  func testUserCardSetGender_Invalid() {
    let args: [String: Any] = [
      "gender": 99 // invalid
    ]
    let call = FlutterMethodCall(methodName: "userCardSetGender", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNotNil(mockResult.error)
    XCTAssertEqual(mockResult.error?.code, "INVALID_ARGUMENT")
  }
  
  // MARK: - Referrer Tests
  
  func testReferrer_ValidUtmData() {
    let args: [String: Any] = [
      "utmData": [
        "source": "google",
        "campaign": "summer_sale",
        "medium": "cpc",
        "content": "banner",
        "term": "shoes"
      ]
    ]
    let call = FlutterMethodCall(methodName: "referrer", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error)
  }
  
  func testReferrer_InvalidKeys() {
    let args: [String: Any] = [
      "utmData": [
        "invalid_key": "value",
        "another_invalid": "value2"
      ]
    ]
    let call = FlutterMethodCall(methodName: "referrer", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    // Должно пройти успешно, но невалидные ключи будут проигнорированы
    XCTAssertNil(mockResult.error)
  }
  
  // MARK: - CustomEvent Tests
  
  func testCustomEvent_WithoutParameters() {
    let args: [String: Any] = [
      "eventName": "test_event"
    ]
    let call = FlutterMethodCall(methodName: "customEvent", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error)
  }
  
  func testCustomEvent_WithParameters() {
    let args: [String: Any] = [
      "eventName": "test_event",
      "parameters": [
        "param1": "value1",
        "param2": 42,
        "param3": 3.14,
        "param4": true
      ]
    ]
    let call = FlutterMethodCall(methodName: "customEvent", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error)
  }
  
  // MARK: - VirtualCurrencyPayment Tests
  
  func testVirtualCurrencyPayment_WithPriceAndCurrency() {
    let args: [String: Any] = [
      "purchaseId": "purchase123",
      "purchaseType": "weapon",
      "purchaseAmount": 1,
      "purchasePrice": 100,
      "purchaseCurrency": "gold"
    ]
    let call = FlutterMethodCall(methodName: "virtualCurrencyPayment", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error)
  }
  
  func testVirtualCurrencyPayment_WithResources() {
    let args: [String: Any] = [
      "purchaseId": "purchase123",
      "purchaseType": "weapon",
      "purchaseAmount": 1,
      "resources": [
        "gold": 100,
        "silver": 50
      ]
    ]
    let call = FlutterMethodCall(methodName: "virtualCurrencyPayment", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNil(mockResult.error)
  }
  
  func testVirtualCurrencyPayment_MissingRequired() {
    let args: [String: Any] = [
      "purchaseId": "purchase123"
      // Missing other required parameters
    ]
    let call = FlutterMethodCall(methodName: "virtualCurrencyPayment", arguments: args)
    
    plugin.handle(call, result: mockResult.result)
    
    XCTAssertNotNil(mockResult.error)
    XCTAssertEqual(mockResult.error?.code, "INVALID_ARGUMENT")
  }
}

// MARK: - Mock FlutterResult

class MockFlutterResult {
  var resultValue: Any?
  var error: FlutterError?
  
  func result(_ value: Any?) {
    // Если значение является FlutterError, сохраняем как ошибку
    if let flutterError = value as? FlutterError {
      self.error = flutterError
      self.resultValue = nil // Очищаем resultValue при ошибке
    } else {
      self.resultValue = value
      self.error = nil // Очищаем error при успехе
    }
  }
}

