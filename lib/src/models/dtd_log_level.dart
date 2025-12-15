/// Уровни логирования devtodev SDK
enum DTDLogLevel {
  /// Логирование отключено
  none('none'),

  /// Только ошибки
  error('error'),

  /// Предупреждения и ошибки
  warning('warning'),

  /// Информационные сообщения, предупреждения и ошибки
  info('info'),

  /// Все сообщения, включая отладочные
  debug('debug');

  final String value;

  const DTDLogLevel(this.value);
}
