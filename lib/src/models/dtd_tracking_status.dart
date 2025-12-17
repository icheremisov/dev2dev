/// Статус трекинга пользователя
enum DTDTrackingStatus {
  /// Неизвестный статус трекинга
  unknown,

  /// Трекинг разрешен
  enable,

  /// Трекинг запрещен (GDPR)
  disable;
}
