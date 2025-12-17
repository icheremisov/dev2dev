import XCTest
import DTDAnalytics

// Импортируем helper класс напрямую
// В реальном проекте это будет через @testable import
@available(iOS 13.0, *)
class DevtodevPluginHelpersTests: XCTestCase {
  
  // MARK: - parseLogLevel Tests
  
  func testParseLogLevel_Unknown() {
    let result = DevtodevPluginHelpers.parseLogLevel("unknown")
    XCTAssertEqual(result, .unknown)
  }
  
  func testParseLogLevel_No() {
    let result1 = DevtodevPluginHelpers.parseLogLevel("none")
    XCTAssertEqual(result1, .no)
    
    let result2 = DevtodevPluginHelpers.parseLogLevel("no")
    XCTAssertEqual(result2, .no)
  }
  
  func testParseLogLevel_Error() {
    let result = DevtodevPluginHelpers.parseLogLevel("error")
    XCTAssertEqual(result, .error)
  }
  
  func testParseLogLevel_Warning() {
    let result = DevtodevPluginHelpers.parseLogLevel("warning")
    XCTAssertEqual(result, .warning)
  }
  
  func testParseLogLevel_Info() {
    let result = DevtodevPluginHelpers.parseLogLevel("info")
    XCTAssertEqual(result, .info)
  }
  
  func testParseLogLevel_Debug() {
    let result = DevtodevPluginHelpers.parseLogLevel("debug")
    XCTAssertEqual(result, .debug)
  }
  
  func testParseLogLevel_CaseInsensitive() {
    let result1 = DevtodevPluginHelpers.parseLogLevel("ERROR")
    XCTAssertEqual(result1, .error)
    
    let result2 = DevtodevPluginHelpers.parseLogLevel("Debug")
    XCTAssertEqual(result2, .debug)
  }
  
  func testParseLogLevel_InvalidDefault() {
    let result = DevtodevPluginHelpers.parseLogLevel("invalid")
    XCTAssertEqual(result, .no)
  }
  
  // MARK: - parseReferralProperty Tests
  
  func testParseReferralProperty_Source() {
    let result = DevtodevPluginHelpers.parseReferralProperty("source")
    XCTAssertEqual(result, DTDReferralProperty.source)
  }
  
  func testParseReferralProperty_Campaign() {
    let result = DevtodevPluginHelpers.parseReferralProperty("campaign")
    XCTAssertEqual(result, DTDReferralProperty.campaign)
  }
  
  func testParseReferralProperty_Content() {
    let result = DevtodevPluginHelpers.parseReferralProperty("content")
    XCTAssertEqual(result, DTDReferralProperty.content)
  }
  
  func testParseReferralProperty_Medium() {
    let result = DevtodevPluginHelpers.parseReferralProperty("medium")
    XCTAssertEqual(result, DTDReferralProperty.medium)
  }
  
  func testParseReferralProperty_Term() {
    let result = DevtodevPluginHelpers.parseReferralProperty("term")
    XCTAssertEqual(result, DTDReferralProperty.term)
  }
  
  func testParseReferralProperty_CaseInsensitive() {
    let result1 = DevtodevPluginHelpers.parseReferralProperty("SOURCE")
    XCTAssertEqual(result1, DTDReferralProperty.source)
    
    let result2 = DevtodevPluginHelpers.parseReferralProperty("Campaign")
    XCTAssertEqual(result2, DTDReferralProperty.campaign)
  }
  
  func testParseReferralProperty_Invalid() {
    let result = DevtodevPluginHelpers.parseReferralProperty("invalid")
    XCTAssertNil(result)
  }
  
  // MARK: - receiptStatusToString Tests
  
  func testReceiptStatusToString_Valid() {
    let result = DevtodevPluginHelpers.receiptStatusToString(.receiptValid)
    XCTAssertEqual(result, "receiptValid")
  }
  
  func testReceiptStatusToString_NotValid() {
    let result = DevtodevPluginHelpers.receiptStatusToString(.receiptNotValid)
    XCTAssertEqual(result, "receiptNotValid")
  }
  
  func testReceiptStatusToString_ServerError() {
    let result = DevtodevPluginHelpers.receiptStatusToString(.receiptServerError)
    XCTAssertEqual(result, "receiptServerError")
  }
  
  func testReceiptStatusToString_Sandbox() {
    let result = DevtodevPluginHelpers.receiptStatusToString(.receiptSandbox)
    XCTAssertEqual(result, "receiptSandbox")
  }
  
  func testReceiptStatusToString_InternalError() {
    let result = DevtodevPluginHelpers.receiptStatusToString(.receiptInternalError)
    XCTAssertEqual(result, "receiptInternalError")
  }
  
  // MARK: - parseAccrualType Tests
  
  func testParseAccrualType_Earned() {
    let result = DevtodevPluginHelpers.parseAccrualType(0)
    XCTAssertEqual(result, .earned)
  }
  
  func testParseAccrualType_Bought() {
    let result = DevtodevPluginHelpers.parseAccrualType(1)
    XCTAssertEqual(result, .bought)
  }
  
  func testParseAccrualType_OtherValues() {
    let result1 = DevtodevPluginHelpers.parseAccrualType(2)
    XCTAssertEqual(result1, .earned) // Default to earned
    
    let result2 = DevtodevPluginHelpers.parseAccrualType(-1)
    XCTAssertEqual(result2, .earned) // Default to earned
  }
  
  // MARK: - parseGender Tests
  
  func testParseGender_Unknown() {
    let result = DevtodevPluginHelpers.parseGender(0)
    XCTAssertNotNil(result)
    XCTAssertEqual(result, .unknown)
  }
  
  func testParseGender_Male() {
    let result = DevtodevPluginHelpers.parseGender(1)
    XCTAssertNotNil(result)
    XCTAssertEqual(result, .male)
  }
  
  func testParseGender_Female() {
    let result = DevtodevPluginHelpers.parseGender(2)
    XCTAssertNotNil(result)
    XCTAssertEqual(result, .female)
  }
  
  func testParseGender_Invalid() {
    let result = DevtodevPluginHelpers.parseGender(99)
    XCTAssertNil(result)
  }
  
  // MARK: - validateUserCardValue Tests
  
  func testValidateUserCardValue_Bool() {
    let result = DevtodevPluginHelpers.validateUserCardValue(true)
    XCTAssertEqual(result.type, "Bool")
    XCTAssertTrue(result.isValid)
  }
  
  func testValidateUserCardValue_Int() {
    let result = DevtodevPluginHelpers.validateUserCardValue(42)
    XCTAssertEqual(result.type, "Int")
    XCTAssertTrue(result.isValid)
  }
  
  func testValidateUserCardValue_Double() {
    let result = DevtodevPluginHelpers.validateUserCardValue(3.14)
    XCTAssertEqual(result.type, "Double")
    XCTAssertTrue(result.isValid)
  }
  
  func testValidateUserCardValue_String() {
    let result = DevtodevPluginHelpers.validateUserCardValue("test")
    XCTAssertEqual(result.type, "String")
    XCTAssertTrue(result.isValid)
  }
  
  func testValidateUserCardValue_Invalid() {
    let result = DevtodevPluginHelpers.validateUserCardValue([1, 2, 3])
    XCTAssertEqual(result.type, "Unknown")
    XCTAssertFalse(result.isValid)
  }
  
  // MARK: - convertToIntDictionary Tests
  
  func testConvertToIntDictionary_IntValues() {
    let input: [String: Any] = [
      "gold": 100,
      "silver": 50,
      "bronze": 25
    ]
    let result = DevtodevPluginHelpers.convertToIntDictionary(input)
    XCTAssertEqual(result["gold"], 100)
    XCTAssertEqual(result["silver"], 50)
    XCTAssertEqual(result["bronze"], 25)
    XCTAssertEqual(result.count, 3)
  }
  
  func testConvertToIntDictionary_DoubleValues() {
    let input: [String: Any] = [
      "gold": 100.5,
      "silver": 50.9
    ]
    let result = DevtodevPluginHelpers.convertToIntDictionary(input)
    XCTAssertEqual(result["gold"], 100)
    XCTAssertEqual(result["silver"], 50)
    XCTAssertEqual(result.count, 2)
  }
  
  func testConvertToIntDictionary_MixedValues() {
    let input: [String: Any] = [
      "gold": 100,
      "silver": 50.7,
      "bronze": 25
    ]
    let result = DevtodevPluginHelpers.convertToIntDictionary(input)
    XCTAssertEqual(result["gold"], 100)
    XCTAssertEqual(result["silver"], 50)
    XCTAssertEqual(result["bronze"], 25)
    XCTAssertEqual(result.count, 3)
  }
  
  func testConvertToIntDictionary_IgnoresNonNumeric() {
    let input: [String: Any] = [
      "gold": 100,
      "name": "test",
      "enabled": true
    ]
    let result = DevtodevPluginHelpers.convertToIntDictionary(input)
    XCTAssertEqual(result["gold"], 100)
    XCTAssertNil(result["name"])
    XCTAssertNil(result["enabled"])
    XCTAssertEqual(result.count, 1)
  }
  
  func testConvertToIntDictionary_Empty() {
    let input: [String: Any] = [:]
    let result = DevtodevPluginHelpers.convertToIntDictionary(input)
    XCTAssertTrue(result.isEmpty)
  }
  
  // MARK: - validateIncrementValue Tests
  
  func testValidateIncrementValue_Int() {
    let result = DevtodevPluginHelpers.validateIncrementValue(42)
    XCTAssertTrue(result)
  }
  
  func testValidateIncrementValue_Double() {
    let result = DevtodevPluginHelpers.validateIncrementValue(3.14)
    XCTAssertTrue(result)
  }
  
  func testValidateIncrementValue_String() {
    let result = DevtodevPluginHelpers.validateIncrementValue("test")
    XCTAssertFalse(result)
  }
  
  func testValidateIncrementValue_Bool() {
    let result = DevtodevPluginHelpers.validateIncrementValue(true)
    XCTAssertFalse(result)
  }
  
  func testValidateIncrementValue_Array() {
    let result = DevtodevPluginHelpers.validateIncrementValue([1, 2, 3])
    XCTAssertFalse(result)
  }
  
  // MARK: - Integration Tests
  
  func testParseLogLevel_AllCases() {
    let testCases: [(String, DTDLogLevel)] = [
      ("unknown", .unknown),
      ("none", .no),
      ("no", .no),
      ("error", .error),
      ("warning", .warning),
      ("info", .info),
      ("debug", .debug),
      ("INVALID", .no)
    ]
    
    for (input, expected) in testCases {
      let result = DevtodevPluginHelpers.parseLogLevel(input)
      XCTAssertEqual(result, expected, "Failed for input: \(input)")
    }
  }
  
  func testParseReferralProperty_AllCases() {
    let testCases: [(String, DTDReferralProperty?)] = [
      ("source", DTDReferralProperty.source),
      ("campaign", DTDReferralProperty.campaign),
      ("content", DTDReferralProperty.content),
      ("medium", DTDReferralProperty.medium),
      ("term", DTDReferralProperty.term),
      ("invalid", nil)
    ]
    
    for (input, expected) in testCases {
      let result = DevtodevPluginHelpers.parseReferralProperty(input)
      XCTAssertEqual(result, expected, "Failed for input: \(input)")
    }
  }
  
  func testReceiptStatusToString_AllCases() {
    let testCases: [(DTDReceiptStatus, String)] = [
      (.receiptValid, "receiptValid"),
      (.receiptNotValid, "receiptNotValid"),
      (.receiptServerError, "receiptServerError"),
      (.receiptSandbox, "receiptSandbox"),
      (.receiptInternalError, "receiptInternalError")
    ]
    
    for (input, expected) in testCases {
      let result = DevtodevPluginHelpers.receiptStatusToString(input)
      XCTAssertEqual(result, expected, "Failed for status: \(input)")
    }
  }
  
  func testConvertToIntDictionary_ComplexScenario() {
    let input: [String: Any] = [
      "gold": 1000,
      "silver": 500.99,
      "bronze": 100,
      "name": "player",
      "level": 5.0,
      "active": true
    ]
    
    let result = DevtodevPluginHelpers.convertToIntDictionary(input)
    
    XCTAssertEqual(result["gold"], 1000)
    XCTAssertEqual(result["silver"], 500)
    XCTAssertEqual(result["bronze"], 100)
    XCTAssertEqual(result["level"], 5)
    XCTAssertNil(result["name"])
    XCTAssertNil(result["active"])
    XCTAssertEqual(result.count, 4)
  }
}

