// Simplified storage service without external dependencies
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  // In-memory storage for demo purposes
  final Map<String, dynamic> _storage = {};

  static Future<void> init() async {
    // Initialize storage - no external dependencies needed
  }

  Future<void> setString(String key, String value) async {
    _storage[key] = value;
  }

  Future<String?> getString(String key) async {
    return _storage[key] as String?;
  }

  Future<void> setBool(String key, bool value) async {
    _storage[key] = value;
  }

  Future<bool?> getBool(String key) async {
    return _storage[key] as bool?;
  }

  Future<void> setInt(String key, int value) async {
    _storage[key] = value;
  }

  Future<int?> getInt(String key) async {
    return _storage[key] as int?;
  }

  Future<void> remove(String key) async {
    _storage.remove(key);
  }

  Future<void> clear() async {
    _storage.clear();
  }

  Future<void> setObject(String key, Map<String, dynamic> value) async {
    _storage[key] = value;
  }

  Future<Map<String, dynamic>?> getObject(String key) async {
    return _storage[key] as Map<String, dynamic>?;
  }
}
