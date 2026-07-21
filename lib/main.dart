import 'package:flutter/material.dart';
import 'package:rolloutly/core/constants/mock_configs.dart' as mock_configs;
import 'package:rolloutly/core/services/feature_flag_manager.dart';

void main() => runApp(const ExperimentApp());

class ExperimentApp extends StatefulWidget {
  const ExperimentApp({super.key});

  @override
  State<ExperimentApp> createState() => _ExperimentAppState();
}

class _ExperimentAppState extends State<ExperimentApp> {
  final FeatureFlagManager _flagManager = FeatureFlagManager();

  // App States for the demonstration panel
  String _currentConfigName = 'Production Config';
  String _selectedUserId = 'user_001'; // Try user_001, user_002, user_003

  final List<String> _mockUsers = [
    'user_001',
    'user_002',
    'user_003',
    'user_004',
    'user_005',
  ];

  @override
  void initState() {
    super.initState();
    // Default load Production Configuration
    _loadConfig(mock_configs.mockConfigProduction);
  }

  void _loadConfig(String configJson) {
    setState(() {
      _flagManager.updateConfig(configJson);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Check flags for current context
    final isDarkMode = _flagManager.isEnabled(_selectedUserId, 'dark_mode');
    final isPaymentV2 = _flagManager.isEnabled(_selectedUserId, 'payment_v2');
    final isAiChat = _flagManager.isEnabled(_selectedUserId, 'ai_chat');

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: isDarkMode ? ThemeData.dark() : ThemeData.light(),
      home: Scaffold(
        appBar: AppBar(title: const Text('Scaleable Feature Flag Engine')),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- DEVELOPER ADMIN TESTING PANEL ---
              Card(
                color: Colors.blueGrey.withAlpha(40),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '🔬 Developer Remote Config Mock Controller',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Config Swapper
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Active Config: $_currentConfigName',
                            style: const TextStyle(fontSize: 12),
                          ),
                          Row(
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  _loadConfig(
                                    mock_configs.mockConfigProduction,
                                  );
                                  setState(
                                    () => _currentConfigName =
                                        'Production Config',
                                  );
                                },
                                child: const Text('Prod JSON'),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () {
                                  _loadConfig(mock_configs.mockConfigQA);
                                  setState(
                                    () => _currentConfigName = 'QA Config',
                                  );
                                },
                                child: const Text('QA JSON'),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(),
                      // User ID Swapper
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Simulate User ID:'),
                          DropdownButton<String>(
                            value: _selectedUserId,
                            items: _mockUsers.map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                            onChanged: (newValue) {
                              setState(() => _selectedUserId = newValue!);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // --- APP CONTENT DRIVEN BY REMOTE CONFIG ---
              const Text(
                'Dynamic Application Interface',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // Feature 1 Display: Dynamic Theme
              ListTile(
                leading: Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode),
                title: const Text('App Theme Mode'),
                subtitle: Text(
                  isDarkMode
                      ? 'Theme variant: Dark Mode Activated'
                      : 'Theme variant: Light Mode Activated',
                ),
              ),
              const Divider(),

              // Feature 2 Display: Percentage Rollout
              Card(
                color: isPaymentV2
                    ? Colors.green.withAlpha(30)
                    : Colors.amber.withAlpha(30),
                child: ListTile(
                  leading: Icon(
                    isPaymentV2 ? Icons.credit_score : Icons.credit_card,
                  ),
                  title: Text(
                    isPaymentV2
                        ? 'Payment Checkout V2 ✨'
                        : 'Standard Payment Checkout',
                  ),
                  subtitle: Text(
                    isPaymentV2
                        ? 'User rolled into 30% bucket. Modern experience visible.'
                        : 'User outside rollout bucket or on old configuration. Legacy UI visible.',
                  ),
                ),
              ),
              const Divider(),

              // Feature 3 Display: Instant Kill-Switch Demo
              Card(
                color: isAiChat
                    ? Colors.purple.withAlpha(30)
                    : Colors.red.withAlpha(30),
                child: ListTile(
                  leading: Icon(isAiChat ? Icons.psychology : Icons.block),
                  title: Text(
                    isAiChat
                        ? 'AI Support Chat Bot Active'
                        : 'AI Assistant Disabled',
                  ),
                  subtitle: Text(
                    isAiChat
                        ? 'Feature functional.'
                        : 'CRITICAL WARNING: This feature has been killed instantly via remote-config killSwitch parameter.',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
