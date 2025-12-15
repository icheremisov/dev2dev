import 'package:flutter/material.dart';
import 'package:devtodev/devtodev.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'devtodev Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const DevtodevExamplePage(),
    );
  }
}

class DevtodevExamplePage extends StatefulWidget {
  const DevtodevExamplePage({super.key});

  @override
  State<DevtodevExamplePage> createState() => _DevtodevExamplePageState();
}

class _DevtodevExamplePageState extends State<DevtodevExamplePage> {
  bool _initialized = false;
  String _status = 'Not initialized';
  final TextEditingController _appKeyController = TextEditingController(
    text: 'YOUR_APP_ID',
  );
  final TextEditingController _userIdController = TextEditingController();
  final TextEditingController _levelController =
      TextEditingController(text: '1');
  final TextEditingController _eventNameController = TextEditingController();
  final TextEditingController _tutorialIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  Future<void> _initialize() async {
    try {
      final config = DTDAnalyticsConfiguration(
        logLevel: DTDLogLevel.debug,
        currentLevel: 1,
        userId: 'flutter_user_${DateTime.now().millisecondsSinceEpoch}',
        trackingAvailability: DTDTrackingStatus.enable,
      );

      await Devtodev.initialize(
        applicationKey: _appKeyController.text,
        configuration: config,
      );

      setState(() {
        _initialized = true;
        _status = 'Initialized successfully';
      });
      _showSnackBar('SDK initialized successfully');
    } catch (e) {
      setState(() {
        _status = 'Error: $e';
      });
      _showSnackBar('Error: $e');
    }
  }

  // ========== Базовые методы ==========

  Future<void> _setUserId() async {
    try {
      final userId = _userIdController.text.isEmpty
          ? 'user_${DateTime.now().millisecondsSinceEpoch}'
          : _userIdController.text;
      await Devtodev.setUserId(userId);
      _showSnackBar('User ID set: $userId');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  Future<void> _setCurrentLevel() async {
    try {
      final level = int.tryParse(_levelController.text) ?? 1;
      await Devtodev.setCurrentLevel(level);
      _showSnackBar('Current level set: $level');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  Future<void> _setTrackingAvailability(bool enable) async {
    try {
      await Devtodev.setTrackingAvailability(
        enable ? DTDTrackingStatus.enable : DTDTrackingStatus.disable,
      );
      _showSnackBar('Tracking ${enable ? "enabled" : "disabled"}');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  // ========== События ==========

  Future<void> _sendCustomEvent() async {
    try {
      final eventName = _eventNameController.text.isEmpty
          ? 'test_event_${DateTime.now().millisecondsSinceEpoch}'
          : _eventNameController.text;
      await Devtodev.customEvent(
        eventName,
        parameters: {
          'button_name': 'custom_event_button',
          'timestamp': DateTime.now().toIso8601String(),
          'platform': 'flutter',
          'test_number': 42,
          'test_bool': true,
          'test_double': 3.14,
        },
      );
      _showSnackBar('Custom event sent: $eventName');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  Future<void> _sendCustomEventWithoutParams() async {
    try {
      await Devtodev.customEvent('simple_event');
      _showSnackBar('Simple custom event sent');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  Future<void> _sendCurrencyAccrual() async {
    try {
      await Devtodev.currencyAccrual(
        currencyName: 'coins',
        currencyAmount: 100.0,
        accType: 'quest_reward',
        purchaseType: 'earned',
      );
      _showSnackBar('Currency accrual sent: 100 coins earned');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  Future<void> _sendCurrencyPurchase() async {
    try {
      await Devtodev.currencyPurchase(
        purchaseType: 'in_app',
        purchaseAmount: 4.99,
        purchaseName: 'coins_pack_small',
        currencyName: 'coins',
        currencyAmount: 500.0,
      );
      _showSnackBar('Currency purchase sent');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  Future<void> _sendLevelUp() async {
    try {
      final level = int.tryParse(_levelController.text) ?? 5;
      await Devtodev.levelUp(level: level);
      _showSnackBar('Level up sent: level $level');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  // ========== Туториалы ==========

  Future<void> _tutorialBegin() async {
    try {
      final tutorialId = _tutorialIdController.text.isEmpty
          ? 'tutorial_${DateTime.now().millisecondsSinceEpoch}'
          : _tutorialIdController.text;
      await Devtodev.tutorialBegin(tutorialId);
      _showSnackBar('Tutorial begin: $tutorialId');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  Future<void> _tutorialComplete() async {
    try {
      final tutorialId = _tutorialIdController.text.isEmpty
          ? 'tutorial_${DateTime.now().millisecondsSinceEpoch}'
          : _tutorialIdController.text;
      await Devtodev.tutorialComplete(tutorialId);
      _showSnackBar('Tutorial complete: $tutorialId');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  // ========== Пользовательские атрибуты ==========

  Future<void> _setUserAttributes() async {
    try {
      await Devtodev.setUserAttributes({
        'age': 25,
        'gender': 'male',
        'country': 'US',
        'premium': true,
      });
      _showSnackBar('User attributes set');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  Future<void> _setReservedAttributes() async {
    try {
      await Devtodev.setUserAttributes({
        'name': 'John Doe',
        'email': 'john@example.com',
        'phone': '+1234567890',
        'photo': 'https://example.com/photo.jpg',
        'gender': 'male',
        'age': 30,
        'cheater': false,
      });
      _showSnackBar('Reserved attributes set');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  Future<void> _setCustomAttributes() async {
    try {
      await Devtodev.setUserAttributes({
        'custom_string': 'test_value',
        'custom_int': 42,
        'custom_double': 3.14,
        'custom_bool': true,
        'favorite_game': 'Flutter Game',
        'total_playtime': 3600,
      });
      _showSnackBar('Custom attributes set');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  // ========== Получение данных ==========

  Future<void> _getPushToken() async {
    try {
      final token = await Devtodev.getPushToken();
      _showSnackBar('Push token: ${token ?? "null"}');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  Future<void> _getRemoteConfig() async {
    try {
      final values = await Devtodev.getRemoteConfigValues();
      _showSnackBar('Remote config: $values');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  Future<void> _getRemoteConfigValue() async {
    try {
      final value = await Devtodev.getRemoteConfigValue('test_key');
      _showSnackBar('Remote config value: $value');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  Future<void> _getABTestValue() async {
    try {
      final value =
          await Devtodev.getABTestValue('test_experiment', 'test_key');
      _showSnackBar('AB test value: $value');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  Future<void> _getABTestValues() async {
    try {
      final values = await Devtodev.getABTestValues('test_experiment');
      _showSnackBar('AB test values: $values');
    } catch (e) {
      _showSnackBar('Error: $e');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildButton({
    required String text,
    required VoidCallback? onPressed,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: ElevatedButton(
        onPressed: _initialized ? onPressed : null,
        style: color != null
            ? ElevatedButton.styleFrom(backgroundColor: color)
            : null,
        child: Text(text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('devtodev Example'),
        actions: [
          IconButton(
            icon: Icon(_initialized ? Icons.check_circle : Icons.error),
            color: _initialized ? Colors.green : Colors.red,
            onPressed: null,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Статус и инициализация
            _buildSection(
              title: 'Инициализация',
              children: [
                Text(
                  'Status: $_status',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _appKeyController,
                  decoration: const InputDecoration(
                    labelText: 'App ID',
                    border: OutlineInputBorder(),
                    hintText: 'Введите ваш App ID',
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _initialized ? null : _initialize,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Initialize SDK'),
                ),
              ],
            ),

            // Базовые методы
            _buildSection(
              title: 'Базовые методы',
              children: [
                TextField(
                  controller: _userIdController,
                  decoration: const InputDecoration(
                    labelText: 'User ID',
                    border: OutlineInputBorder(),
                    hintText: 'Оставьте пустым для автогенерации',
                  ),
                ),
                const SizedBox(height: 8),
                _buildButton(
                  text: 'Set User ID',
                  onPressed: _setUserId,
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _levelController,
                        decoration: const InputDecoration(
                          labelText: 'Level',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildButton(
                        text: 'Set Level',
                        onPressed: _setCurrentLevel,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: _buildButton(
                        text: 'Enable Tracking',
                        onPressed: () => _setTrackingAvailability(true),
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildButton(
                        text: 'Disable Tracking',
                        onPressed: () => _setTrackingAvailability(false),
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // События
            _buildSection(
              title: 'События',
              children: [
                TextField(
                  controller: _eventNameController,
                  decoration: const InputDecoration(
                    labelText: 'Event Name',
                    border: OutlineInputBorder(),
                    hintText: 'Оставьте пустым для автогенерации',
                  ),
                ),
                const SizedBox(height: 8),
                _buildButton(
                  text: 'Custom Event (с параметрами)',
                  onPressed: _sendCustomEvent,
                ),
                _buildButton(
                  text: 'Custom Event (без параметров)',
                  onPressed: _sendCustomEventWithoutParams,
                ),
                _buildButton(
                  text: 'Currency Accrual',
                  onPressed: _sendCurrencyAccrual,
                ),
                _buildButton(
                  text: 'Currency Purchase',
                  onPressed: _sendCurrencyPurchase,
                ),
                _buildButton(
                  text: 'Level Up',
                  onPressed: _sendLevelUp,
                ),
              ],
            ),

            // Туториалы
            _buildSection(
              title: 'Туториалы',
              children: [
                TextField(
                  controller: _tutorialIdController,
                  decoration: const InputDecoration(
                    labelText: 'Tutorial ID',
                    border: OutlineInputBorder(),
                    hintText: 'Оставьте пустым для автогенерации',
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildButton(
                        text: 'Tutorial Begin',
                        onPressed: _tutorialBegin,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildButton(
                        text: 'Tutorial Complete',
                        onPressed: _tutorialComplete,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Пользовательские атрибуты
            _buildSection(
              title: 'Пользовательские атрибуты',
              children: [
                _buildButton(
                  text: 'Set User Attributes (базовые)',
                  onPressed: _setUserAttributes,
                ),
                _buildButton(
                  text: 'Set Reserved Attributes',
                  onPressed: _setReservedAttributes,
                ),
                _buildButton(
                  text: 'Set Custom Attributes',
                  onPressed: _setCustomAttributes,
                ),
              ],
            ),

            // Получение данных
            _buildSection(
              title: 'Получение данных',
              children: [
                _buildButton(
                  text: 'Get Push Token',
                  onPressed: _getPushToken,
                ),
                _buildButton(
                  text: 'Get Remote Config (все)',
                  onPressed: _getRemoteConfig,
                ),
                _buildButton(
                  text: 'Get Remote Config (значение)',
                  onPressed: _getRemoteConfigValue,
                ),
                _buildButton(
                  text: 'Get AB Test Value',
                  onPressed: _getABTestValue,
                ),
                _buildButton(
                  text: 'Get AB Test Values',
                  onPressed: _getABTestValues,
                ),
              ],
            ),

            // Информация
            Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Примечания',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '• Некоторые методы могут быть недоступны на всех платформах\n'
                      '• iOS SDK 2.0+ имеет дополнительные методы (sendBufferedEvents, startProgressionEvent, etc.)\n'
                      '• Методы получения данных могут возвращать null если SDK не инициализирован\n'
                      '• Зарезервированные атрибуты (gender, age, name, etc.) обрабатываются специально',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _appKeyController.dispose();
    _userIdController.dispose();
    _levelController.dispose();
    _eventNameController.dispose();
    _tutorialIdController.dispose();
    super.dispose();
  }
}
