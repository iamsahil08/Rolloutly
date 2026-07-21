import 'dart:convert';
import 'package:flutter/foundation.dart';

/// Blueprints/Models for internal config mapping
class FeatureConfig {
  final bool enabled;
  final int rolloutPercentage;
  final bool killSwitch;

  FeatureConfig({
    required this.enabled,
    required this.rolloutPercentage,
    required this.killSwitch,
  });

  factory FeatureConfig.fromJson(Map<String, dynamic> json) {
    return FeatureConfig(
      enabled: json['enabled'] ?? false,
      rolloutPercentage: json['rolloutPercentage'] ?? 0,
      killSwitch: json['killSwitch'] ?? false,
    );
  }
}

/// The Core Feature Flag Gatekeeper Engine
class FeatureFlagManager {
  // 1. Thread-safe Singleton Implementation
  FeatureFlagManager._internal();
  static final FeatureFlagManager _instance = FeatureFlagManager._internal();
  factory FeatureFlagManager() => _instance;

  // Internal memory cache storing current active configurations
  Map<String, FeatureConfig> _features = {};

  /// 2. Entrypoint to ingest and update server configurations
  void updateConfig(dynamic configData) {
    try {
      final Map<String, dynamic> decoded;

      if (configData is String) {
        decoded = jsonDecode(configData) as Map<String, dynamic>;
      } else if (configData is Map) {
        decoded = Map<String, dynamic>.from(configData);
      } else {
        throw FormatException(
          'Unsupported config payload type: ${configData.runtimeType}',
        );
      }

      final featuresMap = decoded['features'];
      if (featuresMap is! Map) {
        _features = {};
        return;
      }

      _features = featuresMap.map(
        (key, value) => MapEntry(
          key.toString(),
          FeatureConfig.fromJson(Map<String, dynamic>.from(value as Map)),
        ),
      );
    } catch (e) {
      // Fail-safes: Prevent app crashing on malformed JSON payload responses
      debugPrint('Error parsing remote config: $e');
    }
  }

  /// 3. Synchronous Evaluator Logic
  /// Must be lightning fast since it is checked during UI Widget builds
  bool isEnabled(String userId, String featureKey) {
    final config = _features[featureKey];

    // Rule 1: Safe fallback defense if key is missing or server is unreachable
    if (config == null) return false;

    // Rule 2: Instant Emergency Kill-Switch Bypass
    if (config.killSwitch) return false;

    // Rule 3: Hard global flag check
    if (!config.enabled) return false;

    // Rule 4: Deterministic user assignment mapping
    final bucket = _getDeterministicBucket(userId, featureKey);
    return bucket < config.rolloutPercentage;
  }

  /// 4. Deterministic Hashing (DJB2 non-cryptographic distribution)
  /// Ensures that user X always lands in the exact same bucket bucket for feature Y
  int _getDeterministicBucket(String userId, String featureKey) {
    // Salt user token against specific feature key to randomize spread patterns across features
    final saltKey = "$userId:$featureKey";
    int hash = 5381;

    for (int i = 0; i < saltKey.length; i++) {
      hash = ((hash << 5) + hash) + saltKey.codeUnitAt(i);
    }

    // Map bounds strictly between a stable 0 - 99 range
    return (hash.abs()) % 100;
  }
}
