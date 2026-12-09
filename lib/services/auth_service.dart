
import '../core/api/api_client.dart';
import '../core/api/token_storage.dart';

class AuthService {
  // =====================================================
  // LOGIN
  // =====================================================

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    required String expectedRole,
  }) async {
    final response = await ApiClient.post(
      '/api/auth/login',
      {
        'email': email.trim(),
        'password': password,
      },
      requiresAuth: false,
    );

    final data = response['data'];

    if (data is! Map<String, dynamic>) {
      throw Exception('Data login tidak valid');
    }

    final token = data['token'];
    final user = data['user'];

    if (token is! String ||
        token.isEmpty ||
        user is! Map<String, dynamic>) {
      throw Exception('Respons login tidak lengkap');
    }

    final role = user['role'];

    if (role != 'STUDENT' && role != 'MENTOR') {
      throw Exception(
        'Akun ini tidak memiliki akses ke aplikasi mobile',
      );
    }

    if (role != expectedRole) {
      throw Exception(
        'Akun tidak sesuai dengan jenis pengguna yang dipilih',
      );
    }

    // Simpan token dan role setelah seluruh validasi berhasil
    await TokenStorage.saveToken(token);
    await TokenStorage.saveRole(role);

    return user;
  }

  // =====================================================
  // FORGOT PASSWORD
  // =====================================================

  static Future<void> forgotPassword({
    required String email,
  }) async {
    await ApiClient.post(
      '/api/auth/forgot-password',
      {
        'email': email.trim(),
        'client': 'mobile',
      },
      requiresAuth: false,
    );
  }

  // =====================================================
  // RESET PASSWORD
  // =====================================================

static Future<void> resetPassword({
  required String token,
  required String password,
  required String confirmPassword,
}) async {
  if (token.trim().isEmpty) {
    throw Exception('Token reset password tidak ditemukan');
  }

  await ApiClient.post(
    '/api/auth/reset-password',
    {
      'token': token,
      'newPassword': password,
      'confirmPassword': confirmPassword,
    },
    requiresAuth: false,
  );
}


  // =====================================================
  // LOGOUT
  // =====================================================

  static Future<void> logout() async {
    await TokenStorage.clearToken();
  }
}
