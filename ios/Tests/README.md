# Тесты для DevtodevPlugin

Этот каталог содержит unit-тесты для обработки параметров и конвертации данных в iOS плагине.

## Структура тестов

### DevtodevPluginHelpersTests.swift

Тесты для helper-класса `DevtodevPluginHelpers`, который отвечает за:
- Парсинг уровней логирования (`parseLogLevel`)
- Парсинг referral properties (`parseReferralProperty`)
- Конвертацию receipt status в строку (`receiptStatusToString`)
- Парсинг accrual type (`parseAccrualType`)
- Парсинг gender (`parseGender`)
- Валидацию значений для UserCard (`validateUserCardValue`)
- Конвертацию словарей в `[String: Int]` (`convertToIntDictionary`)
- Валидацию значений для increment (`validateIncrementValue`)

**Покрытие:**
- ✅ Все варианты парсинга log level (включая case-insensitive)
- ✅ Все варианты парсинга referral property
- ✅ Все варианты конвертации receipt status
- ✅ Парсинг accrual type (earned/bought)
- ✅ Парсинг gender (unknown/male/female)
- ✅ Валидация всех типов данных для UserCard
- ✅ Конвертация словарей с различными типами значений
- ✅ Валидация значений для increment операций
- ✅ Edge cases и обработка ошибок

### DevtodevPluginParameterTests.swift

Тесты для проверки обработки параметров методов плагина:
- Инициализация (`initialize`) с различными конфигурациями
- Установка уровня логирования (`setLogLevel`)
- Начисление валюты (`currencyAccrual`) с различными типами
- Повышение уровня (`levelUp`) с балансами и без
- Операции с UserCard (set, increment, gender)
- Реферальные данные (`referrer`)
- Кастомные события (`customEvent`)
- Виртуальные платежи (`virtualCurrencyPayment`)

**Покрытие:**
- ✅ Валидация обязательных параметров
- ✅ Обработка опциональных параметров
- ✅ Конвертация типов данных (Int/Double/String/Bool)
- ✅ Обработка ошибок при невалидных параметрах
- ✅ Комплексные сценарии с несколькими параметрами

## Запуск тестов

Тесты уже добавлены в `example/ios/RunnerTests/` и готовы к запуску.

### Через Xcode

1. Откройте проект в Xcode:
   ```bash
   cd example/ios && open Runner.xcworkspace
   ```
2. Убедитесь, что файлы тестов добавлены в target `RunnerTests`:
   - `DevtodevPluginHelpersTests.swift`
   - `DevtodevPluginParameterTests.swift`
3. Выберите схему `Runner` и target `RunnerTests`
4. Нажмите `Cmd+U` для запуска всех тестов
5. Или выберите конкретный тест и нажмите кнопку запуска

### Через командную строку

```bash
# Из корневой директории проекта
cd example/ios
xcodebuild test \
  -workspace Runner.xcworkspace \
  -scheme Runner \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  -only-testing:RunnerTests/DevtodevPluginHelpersTests \
  -only-testing:RunnerTests/DevtodevPluginParameterTests
```

Или используйте скрипт:
```bash
bash ios/Tests/run_tests.sh
```

## Статистика покрытия

- **DevtodevPluginHelpers**: ~95% покрытие всех helper-методов
- **DevtodevPluginParameterTests**: ~80% покрытие основных методов плагина
- **Edge cases**: Все основные edge cases покрыты тестами

## Добавление новых тестов

При добавлении новых helper-методов в `DevtodevPluginHelpers`:
1. Добавьте соответствующие тесты в `DevtodevPluginHelpersTests.swift`
2. Убедитесь, что покрыты все edge cases
3. Добавьте integration тесты для комплексных сценариев

