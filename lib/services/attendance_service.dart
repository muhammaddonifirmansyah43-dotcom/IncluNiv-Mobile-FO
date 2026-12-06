import '../core/api/api_client.dart';

class AttendanceService {
  /// Mengonfirmasi kehadiran dan menyelesaikan penugasan.
  static Future<Map<String, dynamic>> confirmAttendance(
    int assignmentId, {
    String? notes,
  }) async {
    final response = await ApiClient.post(
      '/api/attendance/$assignmentId/confirm',
      {if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim()},
    );

    final data = response['data'];

    if (data is! Map<String, dynamic>) {
      throw ApiException(
        500,
        'Format respons konfirmasi kehadiran tidak valid',
      );
    }

    return data;
  }

  /// Mengambil riwayat pelaksanaan milik pendamping yang login.
  static Future<List<Map<String, dynamic>>> getMyAttendanceHistory() async {
    final response = await ApiClient.get('/api/attendance/my-history');

    final data = response['data'];

    if (data is! List) {
      throw ApiException(500, 'Format riwayat pelaksanaan tidak valid');
    }

    return data.whereType<Map<String, dynamic>>().toList();
  }
}
