/// Listener для получения идентификаторов devtodev
abstract class DTDIdentifiersListener {
  /// Вызывается при получении devtodev ID
  /// 
  /// [devtodevId] - идентификатор пользователя в системе devtodev
  void didReceiveDevtodevId(int devtodevId);
}

