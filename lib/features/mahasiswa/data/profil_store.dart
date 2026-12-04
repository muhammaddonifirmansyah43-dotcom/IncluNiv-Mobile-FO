
import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';

class ProfilStore extends ChangeNotifier {
  ProfilStore._();

  static final ProfilStore instance = ProfilStore._();

  String nama = '';
  String nim = '';
  String email = '';
  String telepon = '';
  String prodi = '';
  String disabilitas = '';
  String kebutuhanDukungan = '';
  String? fotoUrl;

  bool loading = false;
  String? error;

  String get panggilan {
    final namaBersih = nama.trim();
    if (namaBersih.isEmpty) return 'Mahasiswa';
    return namaBersih.split(RegExp(r'\s+')).first;
  }

  Future<void> ambilProfil() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      final response = await ApiClient.get('/api/students/me');
      final data = response['data'];

      if (data is! Map<String, dynamic>) {
        throw Exception('Data profil tidak valid');
      }

      final profile = data['student'] ?? data['profile'] ?? data;

      if (profile is! Map<String, dynamic>) {
        throw Exception('Format profil mahasiswa tidak valid');
      }

      nama = profile['fullName']?.toString() ?? '';
      nim = profile['studentCode']?.toString() ?? '';
      email = profile['email']?.toString() ?? '';
      telepon = profile['phoneNumber']?.toString() ?? '';
      prodi = profile['department']?.toString() ?? '';
      disabilitas = profile['disabilityType']?.toString() ?? '';
      kebutuhanDukungan = profile['supportNeeds']?.toString() ?? '';
      fotoUrl = profile['photoUrl']?.toString();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
