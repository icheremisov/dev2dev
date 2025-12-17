import 'package:flutter/services.dart';
import 'enums.dart';

/// Класс для работы с данными пользователя (UserCard)
///
/// Использует MethodChannel для вызова нативных методов SDK
class DTDUserCard {
  static const MethodChannel _channel = MethodChannel('devtodev');

  /// Установить значение по ключу
  ///
  /// Поддерживаемые типы: String, int, double, bool
  void set(String key, dynamic value) {
    _channel.invokeMethod('userCardSet', {
      'key': key,
      'value': value,
    });
  }

  /// Получить значение по ключу
  Future<dynamic> getValue(String key) async {
    return await _channel.invokeMethod('userCardGetValue', {'key': key});
  }

  /// Удалить свойство
  void unset(String property) {
    _channel.invokeMethod('userCardUnset', {'property': property});
  }

  /// Удалить список свойств
  void unsetList(List<String> properties) {
    _channel.invokeMethod('userCardUnsetList', {'properties': properties});
  }

  /// Увеличить значение
  void increment(String key, dynamic value) {
    _channel.invokeMethod('userCardIncrement', {
      'key': key,
      'value': value,
    });
  }

  /// Очистить данные пользователя
  void clearUser() {
    _channel.invokeMethod('userCardClearUser');
  }

  // Расширенные методы (только iOS, заглушки для других платформ)

  /// Установить имя (только iOS)
  void setName(String name) {
    _channel.invokeMethod('userCardSetName', {'name': name});
  }

  /// Установить email (только iOS)
  void setEmail(String email) {
    _channel.invokeMethod('userCardSetEmail', {'email': email});
  }

  /// Установить телефон (только iOS)
  void setPhone(String phone) {
    _channel.invokeMethod('userCardSetPhone', {'phone': phone});
  }

  /// Установить фото (только iOS)
  void setPhoto(String photo) {
    _channel.invokeMethod('userCardSetPhoto', {'photo': photo});
  }

  /// Установить пол (только iOS)
  void setGender(DTDGender gender) {
    _channel.invokeMethod('userCardSetGender', {'gender': gender.value});
  }

  /// Установить возраст (только iOS)
  void setAge(int age) {
    _channel.invokeMethod('userCardSetAge', {'age': age});
  }

  /// Установить флаг читера
  void setCheater(bool cheater) {
    _channel.invokeMethod('userCardSetCheater', {'cheater': cheater});
  }

  /// Установить флаг тестера (macOS, Android)
  void setTester(bool tester) {
    _channel.invokeMethod('userCardSetTester', {'tester': tester});
  }

  // Асинхронные get методы (только iOS)

  /// Получить имя (только iOS)
  Future<String?> getName() async {
    return await _channel.invokeMethod<String>('userCardGetName');
  }

  /// Получить email (только iOS)
  Future<String?> getEmail() async {
    return await _channel.invokeMethod<String>('userCardGetEmail');
  }

  /// Получить телефон (только iOS)
  Future<String?> getPhone() async {
    return await _channel.invokeMethod<String>('userCardGetPhone');
  }

  /// Получить фото (только iOS)
  Future<String?> getPhoto() async {
    return await _channel.invokeMethod<String>('userCardGetPhoto');
  }

  /// Получить пол (только iOS)
  Future<DTDGender?> getGender() async {
    final value = await _channel.invokeMethod<int>('userCardGetGender');
    if (value == null) return null;
    return DTDGender.values.firstWhere(
      (e) => e.value == value,
      orElse: () => DTDGender.unknown,
    );
  }

  /// Получить возраст (только iOS)
  Future<int?> getAge() async {
    return await _channel.invokeMethod<int>('userCardGetAge');
  }

  /// Получить флаг читера (только iOS)
  Future<bool?> getCheater() async {
    return await _channel.invokeMethod<bool>('userCardGetCheater');
  }
}
