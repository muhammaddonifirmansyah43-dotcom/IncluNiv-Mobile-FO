
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _storage = FlutterSecureStorage();

  static Future<void> saveToken(String token) async {
    await _storage.write(
      key: 'access_token',
      value: token,
    );
  }

  static Future<String?> getToken() async {
    return _storage.read(key: 'access_token');
  }

  static Future<void> saveRole(String role) async {
    await _storage.write(
      key: 'user_role',
      value: role,
    );
  }

  static Future<String?> getRole() async {
    return _storage.read(key: 'user_role');
  }

  static Future<void> clearToken() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'user_role');
  }
}
