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

class _DevtodevExamplePageState extends State<DevtodevExamplePage>
    implements DTDIdentifiersListener {
  @override
  void didReceiveDevtodevId(int devtodevId) {
    // Обработка получения devtodev ID
    _showMessage('Received devtodev ID: $devtodevId');
  }

  bool _initialized = false;

  final TextEditingController _appKeyController = TextEditingController(
    text: 'YOUR_APP_ID',
  );

  // Значения для get/set методов
  String _deviceId = '';
  String _sdkVersion = '';
  String _userId = '';
  int _currentLevel = 0;
  bool _trackingAvailability = false;
  String? _obfuscatedAccountId;
  bool? _restoreRequired;

  // Контроллеры для set методов
  final TextEditingController _setUserIdController = TextEditingController();
  final TextEditingController _setLevelController =
      TextEditingController(text: '1');

  // Контроллеры для событий
  final TextEditingController _eventNameController = TextEditingController();
  final TextEditingController _customEventKeyController =
      TextEditingController();
  final TextEditingController _customEventValueController =
      TextEditingController();

  // Контроллеры для валюты
  final TextEditingController _currencyNameController =
      TextEditingController(text: 'coins');
  final TextEditingController _currencyAmountController =
      TextEditingController(text: '100');
  final TextEditingController _currencySourceController =
      TextEditingController(text: 'quest');
  DTDAccrualType _accrualType = DTDAccrualType.earned;

  // Контроллеры для прогрессии
  final TextEditingController _progressionNameController =
      TextEditingController(text: 'level_1');
  final TextEditingController _progressionSourceController =
      TextEditingController(text: 'level_1');
  final TextEditingController _progressionDifficultyController =
      TextEditingController(text: '1');
  final TextEditingController _progressionDurationController =
      TextEditingController(text: '120');
  bool _progressionSuccessful = true;

  // Контроллеры для UserCard
  final TextEditingController _userCardKeyController = TextEditingController();
  final TextEditingController _userCardValueController =
      TextEditingController();
  String? _userCardGetValue;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  void _initialize() {
    try {
      final config = DTDAnalyticsConfiguration(
        logLevel: DTDLogLevel.debug,
        currentLevel: 1,
        userId: 'flutter_user_${DateTime.now().millisecondsSinceEpoch}',
        trackingAvailability: DTDTrackingStatus.enable,
      );
      Devtodev.setIdentifiersListener(this);
      Devtodev.setInitializationCompleteCallback(() => {
            _showMessage('Devtodev SDK initialization complete'),
          });
      Devtodev.initialize(_appKeyController.text, configuration: config);
      setState(() {
        _initialized = true;
      });
      _showMessage('SDK initialized');
      _refreshAllValues();
    } catch (e) {
      _showMessage('Error: $e');
    }
  }

  Future<void> _refreshAllValues() async {
    if (!_initialized) return;
    try {
      final deviceId = await Devtodev.getDeviceId();
      final sdkVersion = await Devtodev.getSDKVersion();
      final userId = await Devtodev.getUserId();
      final level = await Devtodev.getCurrentLevel();
      final tracking = await Devtodev.getTrackingAvailability();
      final obfuscatedId = await Devtodev.getObfuscatedAccountId();
      final restoreRequired =
          await Devtodev.isRestoreTransactionHistoryRequired();

      setState(() {
        _deviceId = deviceId;
        _sdkVersion = sdkVersion;
        _userId = userId;
        _currentLevel = level;
        _trackingAvailability = tracking;
        _obfuscatedAccountId = obfuscatedId;
        _restoreRequired = restoreRequired;
        _setUserIdController.text = userId;
        _setLevelController.text = level.toString();
      });
    } catch (e) {
      // Игнорируем ошибки при обновлении
    }
  }

  @override
  void dispose() {
    _appKeyController.dispose();
    _setUserIdController.dispose();
    _setLevelController.dispose();
    _eventNameController.dispose();
    _customEventKeyController.dispose();
    _customEventValueController.dispose();
    _currencyNameController.dispose();
    _currencyAmountController.dispose();
    _currencySourceController.dispose();
    _progressionNameController.dispose();
    _progressionSourceController.dispose();
    _progressionDifficultyController.dispose();
    _progressionDurationController.dispose();
    _userCardKeyController.dispose();
    _userCardValueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('devtodev Example'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _initialized ? _refreshAllValues : null,
            tooltip: 'Refresh values',
          ),
          Icon(
            _initialized ? Icons.check_circle : Icons.error,
            color: _initialized ? Colors.green : Colors.red,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Инициализация
            _Section(
              title: 'Инициализация',
              child: Column(
                children: [
                  TextField(
                    controller: _appKeyController,
                    decoration: const InputDecoration(
                      labelText: 'App ID',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _initialized ? null : _initialize,
                    child: const Text('Initialize'),
                  ),
                ],
              ),
            ),

            // Get методы с отображением значений
            _Section(
              title: 'Get методы (текущие значения)',
              child: Column(
                children: [
                  _ValueRow(
                      label: 'Device ID',
                      value: _deviceId.isEmpty ? '—' : _deviceId),
                  _ValueRow(
                      label: 'SDK Version',
                      value: _sdkVersion.isEmpty ? '—' : _sdkVersion),
                  _ValueRow(
                      label: 'User ID', value: _userId.isEmpty ? '—' : _userId),
                  _ValueRow(
                      label: 'Current Level', value: _currentLevel.toString()),
                  _ValueRow(
                      label: 'Tracking',
                      value: _trackingAvailability ? 'Enabled' : 'Disabled'),
                  _ValueRow(
                    label: 'Obfuscated Account ID',
                    value: _obfuscatedAccountId ?? '—',
                  ),
                  _ValueRow(
                    label: 'Restore Required',
                    value: _restoreRequired?.toString() ?? '—',
                  ),
                ],
              ),
            ),

            // Set методы с полями ввода
            _Section(
              title: 'Set методы',
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _setUserIdController,
                          decoration: const InputDecoration(
                            labelText: 'User ID',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _initialized
                            ? () {
                                Devtodev.setUserId(_setUserIdController.text);
                                _showMessage('User ID set');
                                _refreshAllValues();
                              }
                            : null,
                        child: const Text('Set'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _setLevelController,
                          decoration: const InputDecoration(
                            labelText: 'Level',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _initialized
                            ? () {
                                final level =
                                    int.tryParse(_setLevelController.text) ?? 1;
                                Devtodev.setCurrentLevel(level);
                                _showMessage('Level set');
                                _refreshAllValues();
                              }
                            : null,
                        child: const Text('Set'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _initialized
                              ? () {
                                  Devtodev.setTrackingAvailability(true);
                                  _showMessage('Tracking enabled');
                                  _refreshAllValues();
                                }
                              : null,
                          child: const Text('Enable Tracking'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _initialized
                              ? () {
                                  Devtodev.setTrackingAvailability(false);
                                  _showMessage('Tracking disabled');
                                  _refreshAllValues();
                                }
                              : null,
                          child: const Text('Disable Tracking'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton(
                        onPressed: _initialized
                            ? () {
                                Devtodev.setLogLevel(DTDLogLevel.debug);
                                _showMessage('Log level: debug');
                              }
                            : null,
                        child: const Text('Set Log: Debug'),
                      ),
                      ElevatedButton(
                        onPressed: _initialized
                            ? () {
                                Devtodev.setLogLevel(DTDLogLevel.info);
                                _showMessage('Log level: info');
                              }
                            : null,
                        child: const Text('Set Log: Info'),
                      ),
                      ElevatedButton(
                        onPressed: _initialized
                            ? () {
                                Devtodev.coppaControlEnable();
                                _showMessage('COPPA enabled');
                              }
                            : null,
                        child: const Text('COPPA Enable'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Custom Event
            _Section(
              title: 'Custom Event',
              child: Column(
                children: [
                  TextField(
                    controller: _eventNameController,
                    decoration: const InputDecoration(
                      labelText: 'Event Name',
                      border: OutlineInputBorder(),
                      hintText: 'test_event',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _customEventKeyController,
                          decoration: const InputDecoration(
                            labelText: 'Parameter Key',
                            border: OutlineInputBorder(),
                            hintText: 'key1',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _customEventValueController,
                          decoration: const InputDecoration(
                            labelText: 'Parameter Value',
                            border: OutlineInputBorder(),
                            hintText: 'value1',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _initialized
                              ? () {
                                  final eventName =
                                      _eventNameController.text.isEmpty
                                          ? 'test_event'
                                          : _eventNameController.text;
                                  Devtodev.customEvent(eventName);
                                  _showMessage('Custom event sent');
                                }
                              : null,
                          child: const Text('Send (no params)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _initialized
                              ? () {
                                  final eventName =
                                      _eventNameController.text.isEmpty
                                          ? 'test_event'
                                          : _eventNameController.text;
                                  final key =
                                      _customEventKeyController.text.isEmpty
                                          ? 'key1'
                                          : _customEventKeyController.text;
                                  final value =
                                      _customEventValueController.text.isEmpty
                                          ? 'value1'
                                          : _customEventValueController.text;
                                  final params = DTDCustomEventParameters()
                                    ..addString(key, value);
                                  Devtodev.customEvent(eventName,
                                      parameters: params);
                                  _showMessage('Custom event with params sent');
                                }
                              : null,
                          child: const Text('Send (with params)'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Валюта
            _Section(
              title: 'Currency Accrual',
              child: Column(
                children: [
                  TextField(
                    controller: _currencyNameController,
                    decoration: const InputDecoration(
                      labelText: 'Currency Name',
                      border: OutlineInputBorder(),
                      hintText: 'coins',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _currencyAmountController,
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      border: OutlineInputBorder(),
                      hintText: '100',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _currencySourceController,
                    decoration: const InputDecoration(
                      labelText: 'Source',
                      border: OutlineInputBorder(),
                      hintText: 'quest',
                    ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<DTDAccrualType>(
                    segments: const [
                      ButtonSegment(
                          value: DTDAccrualType.earned, label: Text('Earned')),
                      ButtonSegment(
                          value: DTDAccrualType.bought, label: Text('Bought')),
                    ],
                    selected: {_accrualType},
                    onSelectionChanged: (Set<DTDAccrualType> newSelection) {
                      setState(() {
                        _accrualType = newSelection.first;
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _initialized
                        ? () {
                            final amount =
                                int.tryParse(_currencyAmountController.text) ??
                                    100;
                            Devtodev.currencyAccrual(
                              _currencyNameController.text.isEmpty
                                  ? 'coins'
                                  : _currencyNameController.text,
                              amount,
                              _currencySourceController.text.isEmpty
                                  ? 'quest'
                                  : _currencySourceController.text,
                              _accrualType,
                            );
                            _showMessage('Currency accrual sent');
                          }
                        : null,
                    child: const Text('Send Currency Accrual'),
                  ),
                ],
              ),
            ),

            // Прогрессия
            _Section(
              title: 'Progression Events',
              child: Column(
                children: [
                  TextField(
                    controller: _progressionNameController,
                    decoration: const InputDecoration(
                      labelText: 'Progression Name',
                      border: OutlineInputBorder(),
                      hintText: 'level_1',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _progressionSourceController,
                    decoration: const InputDecoration(
                      labelText: 'Source',
                      border: OutlineInputBorder(),
                      hintText: 'level_1',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _progressionDifficultyController,
                    decoration: const InputDecoration(
                      labelText: 'Difficulty',
                      border: OutlineInputBorder(),
                      hintText: '1',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _initialized
                              ? () {
                                  final name =
                                      _progressionNameController.text.isEmpty
                                          ? 'level_1'
                                          : _progressionNameController.text;
                                  final source =
                                      _progressionSourceController.text.isEmpty
                                          ? 'level_1'
                                          : _progressionSourceController.text;
                                  final difficulty = int.tryParse(
                                          _progressionDifficultyController
                                              .text) ??
                                      1;
                                  final params =
                                      DTDStartProgressionEventParameters()
                                        ..source = source
                                        ..setDifficulty(difficulty);
                                  Devtodev.startProgressionEvent(name,
                                      parameters: params);
                                  _showMessage('Progression started');
                                }
                              : null,
                          child: const Text('Start'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _initialized
                              ? () {
                                  final name =
                                      _progressionNameController.text.isEmpty
                                          ? 'level_1'
                                          : _progressionNameController.text;
                                  final duration = int.tryParse(
                                          _progressionDurationController
                                              .text) ??
                                      120;
                                  final params =
                                      DTDFinishProgressionEventParameters(
                                    successfulCompletion:
                                        _progressionSuccessful,
                                    duration: duration,
                                    spent: {'gold': 50},
                                    earned: {'exp': 100},
                                  );
                                  Devtodev.finishProgressionEvent(name,
                                      parameters: params);
                                  _showMessage('Progression finished');
                                }
                              : null,
                          child: const Text('Finish'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _progressionDurationController,
                          decoration: const InputDecoration(
                            labelText: 'Duration (seconds)',
                            border: OutlineInputBorder(),
                            hintText: '120',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Checkbox(
                        value: _progressionSuccessful,
                        onChanged: _initialized
                            ? (value) {
                                setState(() {
                                  _progressionSuccessful = value ?? true;
                                });
                              }
                            : null,
                      ),
                      const Text('Successful'),
                    ],
                  ),
                ],
              ),
            ),

            // UserCard
            _Section(
              title: 'UserCard',
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _userCardKeyController,
                          decoration: const InputDecoration(
                            labelText: 'Key',
                            border: OutlineInputBorder(),
                            hintText: 'custom_key',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _userCardValueController,
                          decoration: const InputDecoration(
                            labelText: 'Value',
                            border: OutlineInputBorder(),
                            hintText: 'custom_value',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton(
                        onPressed: _initialized
                            ? () {
                                final key = _userCardKeyController.text.isEmpty
                                    ? 'custom_key'
                                    : _userCardKeyController.text;
                                final value =
                                    _userCardValueController.text.isEmpty
                                        ? 'custom_value'
                                        : _userCardValueController.text;
                                Devtodev.userCard.set(key, value);
                                _showMessage('UserCard value set');
                              }
                            : null,
                        child: const Text('Set'),
                      ),
                      ElevatedButton(
                        onPressed: _initialized
                            ? () async {
                                final key = _userCardKeyController.text.isEmpty
                                    ? 'custom_key'
                                    : _userCardKeyController.text;
                                final value =
                                    await Devtodev.userCard.getValue(key);
                                setState(() {
                                  _userCardGetValue =
                                      value?.toString() ?? 'null';
                                });
                                _showMessage('UserCard value: $value');
                              }
                            : null,
                        child: const Text('Get Value'),
                      ),
                      ElevatedButton(
                        onPressed: _initialized
                            ? () {
                                final key = _userCardKeyController.text.isEmpty
                                    ? 'custom_key'
                                    : _userCardKeyController.text;
                                final amount = int.tryParse(
                                        _userCardValueController.text) ??
                                    10;
                                Devtodev.userCard.increment(key, amount);
                                _showMessage('UserCard incremented');
                              }
                            : null,
                        child: const Text('Increment'),
                      ),
                      ElevatedButton(
                        onPressed: _initialized
                            ? () {
                                final key = _userCardKeyController.text.isEmpty
                                    ? 'custom_key'
                                    : _userCardKeyController.text;
                                Devtodev.userCard.unset(key);
                                _showMessage('UserCard unset');
                              }
                            : null,
                        child: const Text('Unset'),
                      ),
                    ],
                  ),
                  if (_userCardGetValue != null) ...[
                    const SizedBox(height: 8),
                    Text('Last value: $_userCardGetValue'),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton(
                        onPressed: _initialized
                            ? () {
                                Devtodev.userCard.setName('John Doe');
                                _showMessage('Name set');
                              }
                            : null,
                        child: const Text('Set Name'),
                      ),
                      ElevatedButton(
                        onPressed: _initialized
                            ? () {
                                Devtodev.userCard.setEmail('test@example.com');
                                _showMessage('Email set');
                              }
                            : null,
                        child: const Text('Set Email'),
                      ),
                      ElevatedButton(
                        onPressed: _initialized
                            ? () {
                                Devtodev.userCard.setGender(DTDGender.male);
                                _showMessage('Gender set');
                              }
                            : null,
                        child: const Text('Set Gender'),
                      ),
                      ElevatedButton(
                        onPressed: _initialized
                            ? () {
                                Devtodev.userCard.setAge(30);
                                _showMessage('Age set');
                              }
                            : null,
                        child: const Text('Set Age'),
                      ),
                      ElevatedButton(
                        onPressed: _initialized
                            ? () {
                                Devtodev.userCard.clearUser();
                                _showMessage('User cleared');
                              }
                            : null,
                        child: const Text('Clear User'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Быстрые действия
            _Section(
              title: 'Быстрые действия',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton(
                    onPressed: _initialized
                        ? () {
                            Devtodev.sendBufferedEvents();
                            _showMessage('Buffered events sent');
                          }
                        : null,
                    child: const Text('Send Buffered Events'),
                  ),
                  ElevatedButton(
                    onPressed: _initialized
                        ? () {
                            Devtodev.tutorial(1);
                            _showMessage('Tutorial step 1');
                          }
                        : null,
                    child: const Text('Tutorial Step 1'),
                  ),
                  ElevatedButton(
                    onPressed: _initialized
                        ? () {
                            Devtodev.levelUp(10,
                                balances: {'gold': 100, 'silver': 50});
                            _showMessage('Level up');
                            _refreshAllValues();
                          }
                        : null,
                    child: const Text('Level Up'),
                  ),
                  ElevatedButton(
                    onPressed: _initialized
                        ? () {
                            Devtodev.currentBalance(
                                {'gold': 1000, 'silver': 500});
                            _showMessage('Current balance set');
                          }
                        : null,
                    child: const Text('Set Balance'),
                  ),
                  ElevatedButton(
                    onPressed: _initialized
                        ? () {
                            Devtodev.virtualCurrencyPayment(
                              'purchase_1',
                              'in_app',
                              500,
                              purchasePrice: 499,
                              purchaseCurrency: 'USD',
                              resources: {'gold': 100},
                            );
                            _showMessage('Virtual payment sent');
                          }
                        : null,
                    child: const Text('Virtual Payment'),
                  ),
                  ElevatedButton(
                    onPressed: _initialized
                        ? () {
                            Devtodev.realCurrencyPayment(
                                'order_1', 4.99, 'product_1', 'USD');
                            _showMessage('Real payment sent');
                          }
                        : null,
                    child: const Text('Real Payment'),
                  ),
                  ElevatedButton(
                    onPressed: _initialized
                        ? () {
                            Devtodev.socialNetworkConnect(
                                DTDSocialNetwork.facebook);
                            _showMessage('Facebook connected');
                          }
                        : null,
                    child: const Text('Facebook Connect'),
                  ),
                  ElevatedButton(
                    onPressed: _initialized
                        ? () {
                            Devtodev.referrer({
                              DTDReferralProperty.source: 'google',
                              DTDReferralProperty.campaign: 'summer2024',
                            });
                            _showMessage('Referrer sent');
                          }
                        : null,
                    child: const Text('Referrer'),
                  ),
                  ElevatedButton(
                    onPressed: _initialized
                        ? () {
                            Devtodev.adImpression('admob', 0.05,
                                placement: 'banner', unit: 'unit1');
                            _showMessage('Ad impression sent');
                          }
                        : null,
                    child: const Text('Ad Impression'),
                  ),
                  ElevatedButton(
                    onPressed: _initialized
                        ? () async {
                            try {
                              final response = await Devtodev.verifyPayment();
                              _showMessage(
                                  'Verify payment: ${response.receiptStatus}');
                            } catch (e) {
                              _showMessage('Error: $e');
                            }
                          }
                        : null,
                    child: const Text('Verify Payment'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  final String label;
  final String value;

  const _ValueRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 160,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: value == '—' ? Colors.grey : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
