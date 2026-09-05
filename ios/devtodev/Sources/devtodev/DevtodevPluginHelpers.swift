import Foundation
import DTDAnalytics

/// Helper класс для обработки параметров и конвертации
/// Создан для возможности тестирования
public class DevtodevPluginHelpers {
  
  /// Парсинг уровня логирования из строки
  public static func parseLogLevel(_ level: String) -> DTDLogLevel {
    switch level.lowercased() {
    case "unknown":
      return .unknown
    case "none", "no":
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
  
  /// Парсинг referral property из строки
  public static func parseReferralProperty(_ key: String) -> DTDReferralProperty? {
    switch key.lowercased() {
    case "source":
      return DTDReferralProperty.source
    case "campaign":
      return DTDReferralProperty.campaign
    case "content":
      return DTDReferralProperty.content
    case "medium":
      return DTDReferralProperty.medium
    case "term":
      return DTDReferralProperty.term
    default:
      return nil
    }
  }
  
  /// Конвертация receipt status в строку
  public static func receiptStatusToString(_ status: DTDReceiptStatus) -> String {
    switch status {
    case .receiptValid:
      return "receiptValid"
    case .receiptNotValid:
      return "receiptNotValid"
    case .receiptServerError:
      return "receiptServerError"
    case .receiptSandbox:
      return "receiptSandbox"
    case .receiptInternalError:
      return "receiptInternalError"
    @unknown default:
      return "receiptInternalError"
    }
  }
  
  /// Конвертация accrual type из Int
  public static func parseAccrualType(_ value: Int) -> DTDAccrualType {
    return value == 1 ? .bought : .earned
  }
  
  /// Валидация gender из Int для iOS SDK, где enum может быть недоступен в публичном API
  public static func parseGender(_ value: Int) -> Int? {
    switch value {
    case 0, 1, 2:
      return value
    default:
      return nil
    }
  }
  
  /// Валидация и конвертация параметров для userCardSet
  public static func validateUserCardValue(_ value: Any) -> (type: String, isValid: Bool) {
    if value is Bool {
      return ("Bool", true)
    } else if value is Int {
      return ("Int", true)
    } else if value is Double {
      return ("Double", true)
    } else if value is String {
      return ("String", true)
    } else {
      return ("Unknown", false)
    }
  }
  
  /// Конвертация Map в [String: Int] для balances/resources
  public static func convertToIntDictionary(_ map: [String: Any]) -> [String: Int] {
    var result: [String: Int] = [:]
    for (key, value) in map {
      if let intValue = value as? Int {
        result[key] = intValue
      } else if let doubleValue = value as? Double {
        result[key] = Int(doubleValue)
      }
    }
    return result
  }
  
  /// Валидация параметров для increment (должен быть Int или Double)
  public static func validateIncrementValue(_ value: Any) -> Bool {
    return value is Int || value is Double
  }
}

