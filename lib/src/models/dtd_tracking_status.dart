/// Статус трекинга пользователя
enum DTDTrackingStatus {
  /// Трекинг разрешен
  enable('enable'),

  /// Трекинг запрещен (GDPR)
  disable('disable');

  final String value;

  const DTDTrackingStatus(this.value);
}
