import 'package:flutter_test/flutter_test.dart';
import 'package:rolloutly/core/services/feature_flag_manager.dart';

void main() {
  test('updateConfig accepts a parsed JSON map', () {
    final manager = FeatureFlagManager();

    manager.updateConfig({
      'features': {
        'dark_mode': {
          'enabled': true,
          'rolloutPercentage': 100,
          'killSwitch': false,
        },
      },
    });

    expect(manager.isEnabled('user_001', 'dark_mode'), isTrue);
  });
}
