import 'enums.dart';

/// Ответ на проверку платежа
class DTDVerifyResponse {
  /// Результат проверки
  final String? verificationResult;
  
  /// Статус чека
  final DTDReceiptStatus receiptStatus;
  
  DTDVerifyResponse({
    this.verificationResult,
    required this.receiptStatus,
  });
}

