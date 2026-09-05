# Интеграция тестов в Xcode проект

## Добавление тестов в Xcode проект

### Шаг 1: Откройте проект в Xcode

```bash
cd example/ios
open Runner.xcworkspace
```

### Шаг 2: Создайте тестовый target (если его нет)

1. В Xcode выберите `File` → `New` → `Target`
2. Выберите `iOS Unit Testing Bundle`
3. Назовите target `DevtodevPluginTests`
4. Убедитесь, что target добавлен в workspace

### Шаг 3: Добавьте файлы тестов

1. В Project Navigator найдите папку `DevtodevPluginTests`
2. Правой кнопкой → `Add Files to "DevtodevPluginTests"...`
3. Выберите файлы из `../../ios/Tests/`:
   - `DevtodevPluginHelpersTests.swift`
   - `DevtodevPluginParameterTests.swift`
4. Убедитесь, что файлы добавлены в target `DevtodevPluginTests`

### Шаг 4: Добавьте helper класс

1. Добавьте `DevtodevPluginHelpers.swift` в тестовый target
2. Или сделайте класс `public` вместо `internal`

### Шаг 5: Настройте зависимости

В Build Settings тестового target:
- Добавьте `DTDAnalytics` framework
- Добавьте путь к `ios/devtodev/Sources/devtodev/` в `Header Search Paths`
- Убедитесь, что `DevtodevPlugin.swift` доступен для тестов

### Шаг 6: Запустите тесты

1. Выберите схему `DevtodevPluginTests`
2. Нажмите `Cmd+U` для запуска всех тестов
3. Или выберите конкретный тест и нажмите кнопку запуска

## Альтернативный способ: Запуск через командную строку

После добавления тестов в проект:

```bash
cd example/ios
xcodebuild test \
  -workspace Runner.xcworkspace \
  -scheme DevtodevPluginTests \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  -only-testing:DevtodevPluginTests/DevtodevPluginHelpersTests
```

## Проверка тестов без Xcode

Для быстрой проверки синтаксиса можно использовать:

```bash
# Проверка синтаксиса Swift
swiftc -parse ios/Tests/DevtodevPluginHelpersTests.swift

# Но это не проверит импорты и зависимости
```

## Структура тестов

- **DevtodevPluginHelpersTests.swift** - Unit-тесты для helper-методов
- **DevtodevPluginParameterTests.swift** - Тесты обработки параметров методов плагина

## Примечания

- Тесты требуют доступ к `DTDAnalytics` framework
- Тесты используют `@testable import` для доступа к internal классам
- Для полного запуска тестов необходим настроенный Xcode проект

