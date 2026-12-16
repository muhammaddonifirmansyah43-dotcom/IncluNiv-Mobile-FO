
import '../core/api/api_client.dart';

class PermissionService {
  // Mengajukan izin pendamping.
  static Future<Map<String, dynamic>> createPermission({
    required String reason,
    required int assignmentId,
  }) async {
    final body = <String, dynamic>{
      'reason': reason.trim(),
      'assignmentId': assignmentId,
    };

    final response = await ApiClient.post(
      '/api/permissions',
      body,
    );

    final data = response['data'];

    if (data is! Map<String, dynamic>) {
      throw ApiException(
        500,
        'Format respons pengajuan izin tidak valid',
      );
    }

    return data;
  }
}

