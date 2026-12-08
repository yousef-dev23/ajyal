import 'package:get_storage/get_storage.dart';

/// Minimal key/value contract so storage can be swapped in tests.
abstract interface class KeyValueStore {
  T? read<T>(String key);
  Future<void> write(String key, Object? value);
  Future<void> remove(String key);
}

/// [KeyValueStore] backed by GetStorage (works on web and Android).
class GetStorageStore implements KeyValueStore {
  GetStorageStore([GetStorage? box]) : _box = box ?? GetStorage();
  final GetStorage _box;

  @override
  T? read<T>(String key) => _box.read<T>(key);

  @override
  Future<void> write(String key, Object? value) => _box.write(key, value);

  @override
  Future<void> remove(String key) => _box.remove(key);
}

/// In-memory [KeyValueStore], used by tests.
class MemoryStore implements KeyValueStore {
  final Map<String, Object?> _data = {};

  @override
  T? read<T>(String key) => _data[key] as T?;

  @override
  Future<void> write(String key, Object? value) async => _data[key] = value;

  @override
  Future<void> remove(String key) async => _data.remove(key);
}

/// Typed access to everything the app persists locally:
/// the JWT, theme and language. The user profile is always re-read from
/// `GET /auth/me`, never trusted from local storage.
class SessionStorage {
  SessionStorage(this._store);
  final KeyValueStore _store;

  static const _tokenKey = 'token';
  static const _themeKey = 'theme';
  static const _langKey = 'lang';

  String? get token => _store.read<String>(_tokenKey);
  bool get hasToken => (token ?? '').isNotEmpty;
  Future<void> saveToken(String token) => _store.write(_tokenKey, token);

  Future<void> clearSession() async {
    await _store.remove(_tokenKey);
  }

  String? get themeMode => _store.read<String>(_themeKey);
  Future<void> saveThemeMode(String mode) => _store.write(_themeKey, mode);

  String? get languageCode => _store.read<String>(_langKey);
  Future<void> saveLanguageCode(String code) => _store.write(_langKey, code);
}
