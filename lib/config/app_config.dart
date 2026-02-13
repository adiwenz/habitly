import 'dart:io';

/// Configuration manager for loading environment variables
class AppConfig {
  static final AppConfig _instance = AppConfig._internal();
  factory AppConfig() => _instance;
  AppConfig._internal();

  late Map<String, String> _config;
  bool _isInitialized = false;

  /// Initialize the config by loading from .env file
  Future<void> initialize() async {
    if (_isInitialized) return;

    _config = {};
    
    try {
      // Try to load .env file from project root
      final envFile = File('.env');
      
      if (await envFile.exists()) {
        final lines = await envFile.readAsLines();
        
        for (var line in lines) {
          line = line.trim();
          
          // Skip empty lines and comments
          if (line.isEmpty || line.startsWith('#')) continue;
          
          // Parse key=value pairs
          final separatorIndex = line.indexOf('=');
          if (separatorIndex != -1) {
            final key = line.substring(0, separatorIndex).trim();
            final value = line.substring(separatorIndex + 1).trim();
            _config[key] = value;
          }
        }
        
        _isInitialized = true;
      } else {
        // If .env doesn't exist, use default values
        _setDefaults();
        _isInitialized = true;
      }
    } catch (e) {
      // If there's an error reading the file, use defaults
      _setDefaults();
      _isInitialized = true;
    }
  }

  void _setDefaults() {
    // Default values for testing
    _config = {
      'REVENUECAT_API_KEY': 'test_XDbBvNXZFKESEsGAzjYnPheQwjV',
      'REVENUECAT_ENTITLEMENT_ID': 'Happybit Pro',
    };
  }

  /// Get a configuration value by key
  String get(String key, {String defaultValue = ''}) {
    if (!_isInitialized) {
      throw StateError('AppConfig not initialized. Call initialize() first.');
    }
    return _config[key] ?? defaultValue;
  }

  /// Get RevenueCat API key
  String get revenueCatApiKey => get('REVENUECAT_API_KEY');

  /// Get RevenueCat entitlement ID
  String get revenueCatEntitlementId => get('REVENUECAT_ENTITLEMENT_ID');

  /// Check if a key exists
  bool has(String key) {
    return _config.containsKey(key);
  }

  /// Get all config keys
  Iterable<String> get keys => _config.keys;
}
