import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the Delta Exchange API key/secret in the platform secure
/// storage (Android Keystore-backed EncryptedSharedPreferences). Nothing
/// touching the key/secret is ever written to plain SharedPreferences,
/// logs, or crash reports.
class CredentialsStore {
  static const _keyApiKey = 'delta_api_key';
  static const _keyApiSecret = 'delta_api_secret';

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<void> save({required String apiKey, required String apiSecret}) async {
    await _storage.write(key: _keyApiKey, value: apiKey.trim());
    await _storage.write(key: _keyApiSecret, value: apiSecret.trim());
  }

  Future<(String?, String?)> read() async {
    final key = await _storage.read(key: _keyApiKey);
    final secret = await _storage.read(key: _keyApiSecret);
    return (key, secret);
  }

  Future<bool> hasCredentials() async {
    final (key, secret) = await read();
    return (key?.isNotEmpty ?? false) && (secret?.isNotEmpty ?? false);
  }

  Future<void> clear() async {
    await _storage.delete(key: _keyApiKey);
    await _storage.delete(key: _keyApiSecret);
  }
}
