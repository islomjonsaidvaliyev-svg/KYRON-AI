import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores provider credentials using Android's encrypted secure-storage backend.
/// Never print, log, or include returned values in diagnostics.
class ApiCredentialStore {
  ApiCredentialStore({FlutterSecureStorage? storage})
      : _storage = storage ?? FlutterSecureStorage();

  static const _geminiKeyName = 'provider.google_gemini.api_key';
  final FlutterSecureStorage _storage;

  Future<String?> readGeminiApiKey() => _storage.read(key: _geminiKeyName);

  Future<bool> hasGeminiApiKey() async {
    final value = await readGeminiApiKey();
    return value != null && value.trim().isNotEmpty;
  }

  Future<void> saveGeminiApiKey(String value) async {
    final key = value.trim();
    if (key.isEmpty) {
      throw ArgumentError.value(value, 'value', 'API key cannot be empty');
    }
    await _storage.write(key: _geminiKeyName, value: key);
  }

  Future<void> deleteGeminiApiKey() => _storage.delete(key: _geminiKeyName);
}
