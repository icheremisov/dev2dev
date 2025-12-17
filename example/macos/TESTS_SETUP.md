# Настройка тестов macOS

## Статус

✅ Тестовые файлы добавлены в Xcode проект:
- `DevtodevPluginHelpersTests.swift` - тесты для helper-методов
- `DevtodevPluginParameterTests.swift` - тесты для обработки параметров

✅ Файлы добавлены в target `RunnerTests`

## Как запустить тесты

### Через Xcode (рекомендуется)

1. Откройте `example/macos/Runner.xcworkspace` в Xcode
2. Выберите схему `Runner` и target `RunnerTests`
3. Нажмите `Cmd+U` или `Product > Test`

### Через командную строку

```bash
cd example/macos
xcodebuild test \
  -workspace Runner.xcworkspace \
  -scheme Runner \
  -destination 'platform=macOS'
```

## Структура тестов

### DevtodevPluginHelpersTests
Тестирует helper-методы для парсинга и конвертации данных:
- Парсинг уровней логирования
- Парсинг referral properties
- Конвертация значений в строки
- Валидация типов данных

### DevtodevPluginParameterTests
Тестирует обработку параметров методов плагина:
- Валидация параметров
- Обработка отсутствующих параметров
- Корректность конвертации типов данных

## Важные замечания

1. Тесты используют `@testable import devtodev` для доступа к internal классам плагина
2. Модуль `devtodev` должен быть доступен для тестов через pod (настроено через `inherit! :search_paths` в Podfile)
3. Для работы тестов требуется macOS 10.13+

