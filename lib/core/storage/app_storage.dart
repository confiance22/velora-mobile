import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppStorage {
  AppStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const tokenKey = 'velora_jwt';
  static const onboardingKey = 'velora_onboarding_seen';
  static const rememberMeKey = 'velora_remember_me';
  static const themeKey = 'velora_theme_mode';

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  Future<void> delete(String key) => _storage.delete(key: key);

  Future<void> deleteAll() => _storage.deleteAll();
}

class TokenStorage {
  TokenStorage(this._storage);

  final AppStorage _storage;

  Future<String?> read() => _storage.read(AppStorage.tokenKey);

  Future<void> save(String token) => _storage.write(AppStorage.tokenKey, token);

  Future<void> clear() => _storage.delete(AppStorage.tokenKey);

  Future<bool> hasToken() async => (await read()) != null;
}
