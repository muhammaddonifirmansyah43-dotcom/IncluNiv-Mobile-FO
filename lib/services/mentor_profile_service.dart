
import 'dart:typed_data';

import '../core/api/api_client.dart';

class MentorProfileService {
  static const String profileEndpoint = '/api/mentors/me';

  // MENGAMBIL PROFIL PENDAMPING
  static Future<Map<String, dynamic>> getMyProfile() async {
    final response = await ApiClient.get(
      profileEndpoint,
    );

    final data = response['data'];

    if (data is! Map<String, dynamic>) {
      throw Exception('Data profil tidak valid');
    }

    final nested = data['mentor'] ?? data['profile'];

    if (nested is Map<String, dynamic>) {
      return nested;
    }

    return data;
  }

  // UPDATE PROFIL PENDAMPING
  static Future<Map<String, dynamic>> updateMyProfile({
    required String email,
    required String phoneNumber,
    required String skills,
    Uint8List? photoBytes,
    String photoFileName = 'profile.jpg',
  }) async {
    final response = await ApiClient.putMultipart(
      profileEndpoint,
      fields: {
        'email': email,
        'phoneNumber': phoneNumber,
        'skills': skills,
      },
      photoBytes: photoBytes,
      photoFileName: photoFileName,
    );

    final data = response['data'];

    if (data is! Map<String, dynamic>) {
      throw Exception('Data profil hasil update tidak valid');
    }

    final nested = data['mentor'] ?? data['profile'];

    if (nested is Map<String, dynamic>) {
      return nested;
    }

    return data;
  }
}
