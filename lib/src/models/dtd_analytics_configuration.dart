import 'dtd_log_level.dart';
import 'dtd_tracking_status.dart';

/// Конфигурация для инициализации devtodev SDK
class DTDAnalyticsConfiguration {
  /// Уровень логирования SDK
  DTDLogLevel logLevel;
  
  /// Пользовательский идентификатор
  String? userId;
  
  /// Текущий уровень игрока на момент инициализации SDK
  int? currentLevel;
  
  /// Статус трекинга пользователя
  DTDTrackingStatus trackingAvailability;
  
  DTDAnalyticsConfiguration({
    this.logLevel = DTDLogLevel.unknown,
    this.userId,
    this.currentLevel,
    this.trackingAvailability = DTDTrackingStatus.unknown,
  });

  /// Преобразует конфигурацию в Map для передачи на нативную платформу
  Map<String, dynamic> toMap() {
    return {
      if (currentLevel != null) 'currentLevel': currentLevel,
      if (userId != null) 'userId': userId,
      'trackingAvailability': trackingAvailability.name,
      'logLevel': logLevel.name,
    };
  }
}
