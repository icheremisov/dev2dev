/// Результат получения Remote Config
enum DTDRemoteConfigReceiveResult {
  /// Ошибка
  failure(0),
  
  /// Успех
  success(1),
  
  /// Пусто
  empty(2);
  
  final int value;
  const DTDRemoteConfigReceiveResult(this.value);
}

/// Результат изменения Remote Config
enum DTDRemoteConfigChangeResult {
  /// Ошибка
  failure(0),
  
  /// Успех
  success(1);
  
  final int value;
  const DTDRemoteConfigChangeResult(this.value);
}

/// Listener для работы с Remote Config (AB-Test)
/// 
/// Доступно только на macOS и Android
abstract class DTDRemoteConfigListener {
  /// Вызывается при получении конфигурации
  void onReceived(DTDRemoteConfigReceiveResult result);
  
  /// Вызывается перед изменением конфигурации
  void onPrepareToChange();
  
  /// Вызывается после изменения конфигурации
  void onChanged(DTDRemoteConfigChangeResult result, Object? error);
}

