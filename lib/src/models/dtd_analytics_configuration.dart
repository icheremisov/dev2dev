import 'dtd_log_level.dart';
import 'dtd_tracking_status.dart';

/// Конфигурация для инициализации devtodev SDK
class DTDAnalyticsConfiguration {
  /// Текущий уровень игрока на момент инициализации SDK
  final int? currentLevel;

  /// Пользовательский идентификатор
  final String? userId;

  /// Статус трекинга пользователя
  final DTDTrackingStatus? trackingAvailability;

  /// Уровень логирования SDK
  final DTDLogLevel? logLevel;

  /// Версия приложения
  final String? applicationVersion;

  const DTDAnalyticsConfiguration({
    this.currentLevel,
    this.userId,
    this.trackingAvailability,
    this.logLevel,
    this.applicationVersion,
  });

  /// Преобразует конфигурацию в Map для передачи на нативную платформу
  Map<String, dynamic> toMap() {
    return {
      if (currentLevel != null) 'currentLevel': currentLevel,
      if (userId != null) 'userId': userId,
      if (trackingAvailability != null)
        'trackingAvailability': trackingAvailability!.value,
      if (logLevel != null) 'logLevel': logLevel!.value,
      if (applicationVersion != null) 'applicationVersion': applicationVersion,
    };
  }
}
