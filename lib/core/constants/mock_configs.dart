// lib/core/constants/mock_configs.dart

/// CONFIG PAYLOAD 1: Production Environment Simulation
/// - 'dark_mode' is globally active (100%).
/// - 'payment_v2' is locked to a restrictive 25% user experiment rollout.
/// - 'ai_chat' has an active killSwitch, overriding its 50% rollout completely.
const String mockConfigProduction = '''
{
  "features": {
    "dark_mode": { 
      "enabled": true, 
      "rolloutPercentage": 100, 
      "killSwitch": false 
    },
    "payment_v2": { 
      "enabled": true, 
      "rolloutPercentage": 25, 
      "killSwitch": false 
    },
    "ai_chat": { 
      "enabled": true, 
      "rolloutPercentage": 50, 
      "killSwitch": true 
    }
  }
}
''';

/// CONFIG PAYLOAD 2: QA / Testing & Emergency Simulation
/// Same build, but produces a completely different feature set when loaded:
/// - 'payment_v2' is forced to 100% so testers can validate the UI.
/// - 'ai_chat' has its killSwitch removed (false) and rollout set to 100% for testing.
const String mockConfigQA = '''
{
  "features": {
    "dark_mode": { 
      "enabled": false, 
      "rolloutPercentage": 100, 
      "killSwitch": false 
    },
    "payment_v2": { 
      "enabled": true, 
      "rolloutPercentage": 100, 
      "killSwitch": false 
    },
    "ai_chat": { 
      "enabled": true, 
      "rolloutPercentage": 100, 
      "killSwitch": false 
    }
  }
}
''';
