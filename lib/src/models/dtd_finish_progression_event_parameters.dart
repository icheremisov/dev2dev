/// Параметры завершения события прогрессии
class DTDFinishProgressionEventParameters {
  /// Успешное завершение
  bool successfulCompletion;
  
  /// Длительность в секундах
  int duration;
  
  /// Потраченные ресурсы
  Map<String, int> spent;
  
  /// Заработанные ресурсы
  Map<String, int> earned;
  
  DTDFinishProgressionEventParameters({
    this.successfulCompletion = false,
    this.duration = 0,
    this.spent = const {},
    this.earned = const {},
  });
}

