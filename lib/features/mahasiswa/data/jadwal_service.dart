
import '../../../core/api/api_client.dart';

class JadwalService {
  static const String _endpoint = '/api/students/me/schedules';

  // Mengambil seluruh jadwal mahasiswa dari backend.
  static Future<List<Map<String, dynamic>>> ambilJadwal() async {
    final response = await ApiClient.get(_endpoint);
    final data = response['data'];

    if (data is! List) {
      throw Exception('Format data jadwal tidak valid');
    }

    return data
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  // Menyimpan jadwal mahasiswa ke backend.
  static Future<Map<String, dynamic>> tambahJadwal({
    required String mataKuliah,
    required int hari,
    required String jamMulai,
    required String jamSelesai,
    String? lokasi,
  }) async {
    final response = await ApiClient.post(
      _endpoint,
      {
        'courseName': mataKuliah,
        'dayOfWeek': hari,
        'startTime': jamMulai,
        'endTime': jamSelesai,
        'location': lokasi,
      },
    );

    final data = response['data'];

    if (data is! Map) {
      throw Exception('Format respons jadwal tidak valid');
    }

    return Map<String, dynamic>.from(data);
  }

  // Menghapus jadwal mahasiswa dari backend.
  static Future<void> hapusJadwal(String id) async {
    await ApiClient.delete('$_endpoint/$id');
  }
}
