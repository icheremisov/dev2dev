/// Параметры начала события прогрессии
class DTDStartProgressionEventParameters {
  /// Источник события
  String? source;
  
  /// Сложность
  int? difficulty;
  
  /// Установить сложность
  void setDifficulty(int difficulty) {
    this.difficulty = difficulty;
  }
}

