/// Параметры кастомного события
class DTDCustomEventParameters {
  final Map<String, dynamic> _parameters = {};
  
  /// Добавить булево значение
  void addBool(String key, bool value) {
    _parameters[key] = value;
  }
  
  /// Добавить целое число
  void addInt(String key, int value) {
    _parameters[key] = value;
  }
  
  /// Добавить строку
  void addString(String key, String value) {
    _parameters[key] = value;
  }
  
  /// Добавить число с плавающей точкой
  void addDouble(String key, double value) {
    _parameters[key] = value;
  }
  
  /// Получить все параметры
  Map<String, dynamic> getAllParameters() {
    return Map.unmodifiable(_parameters);
  }
}

