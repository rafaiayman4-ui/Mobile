import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppConfig {
  static const String _override = String.fromEnvironment('API_BASE_URL');
  static const String _defaultUrl = 'http://192.168.1.2:3000/api';
  static const String _storageKey = 'api_base_url';

  static String _runtime = _override.isNotEmpty ? _override : _defaultUrl;
  static const _storage = FlutterSecureStorage();

  static String get baseUrl => _runtime;

  static String get defaultUrl => _defaultUrl;

  static bool get hasOverride => _override.isNotEmpty;

  static bool hasPromptedForIp = false;

  static Future<void> init() async {
    if (_override.isNotEmpty) return;
    final saved = await _storage.read(key: _storageKey);
    if (saved != null && saved.isNotEmpty) {
      _runtime = saved;
    }
  }

  static Future<void> setBaseUrl(String url) async {
    final clean = url.trim();
    _runtime = clean;
    await _storage.write(key: _storageKey, value: clean);
  }

  static Future<void> reset() async {
    await _storage.delete(key: _storageKey);
    _runtime = _defaultUrl;
  }

  static Future<bool> hasSavedConfig() async {
    if (_override.isNotEmpty) return true;
    final saved = await _storage.read(key: _storageKey);
    return saved != null && saved.isNotEmpty;
  }
}
