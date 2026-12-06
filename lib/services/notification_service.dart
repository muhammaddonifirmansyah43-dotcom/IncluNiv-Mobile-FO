
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/notification_model.dart';

class NotificationPageResult {
  final List<NotificationModel> items;
  final int page;
  final int totalPages;
  final int total;

  NotificationPageResult({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.total,
  });
}

class NotificationService {
  final String baseUrl;

  NotificationService({
  this.baseUrl = const String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000',
  ),
});

  Future<dynamic> _request({
    required String token,
    required String path,
    String method = 'GET',
  }) async {
    if (token.trim().isEmpty) {
      throw Exception('Silakan login kembali.');
    }

    final uri = Uri.parse('$baseUrl/api/notifications$path');

    late http.Response response;

    final headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };

    if (method == 'PATCH') {
      response = await http.patch(
        uri,
        headers: headers,
      ).timeout(const Duration(seconds: 15));
    } else {
      response = await http.get(
        uri,
        headers: headers,
      ).timeout(const Duration(seconds: 15));
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Respons Backend tidak valid.');
    }

    if (response.statusCode == 401) {
      throw Exception(
        'Sesi login berakhir. Silakan login kembali.',
      );
    }

    if (response.statusCode >= 400 ||
        decoded['success'] != true) {
      throw Exception(
        decoded['message']?.toString() ??
            'Gagal mengakses notifikasi.',
      );
    }

    return decoded['data'];
  }

  Future<NotificationPageResult> getNotifications({
    required String token,
    int page = 1,
    int limit = 20,
  }) async {
    final data = await _request(
      token: token,
      path: '?page=$page&limit=$limit',
    );

    final result = data as Map<String, dynamic>;
    final pagination =
        result['pagination'] as Map<String, dynamic>;

    final rawItems = result['items'] as List<dynamic>;

    return NotificationPageResult(
      items: rawItems
          .map(
            (item) => NotificationModel.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
      page: (pagination['page'] as num).toInt(),
      totalPages:
          (pagination['totalPages'] as num).toInt(),
      total: (pagination['total'] as num).toInt(),
    );
  }

  Future<NotificationModel> markAsRead({
    required String token,
    required int notificationId,
  }) async {
    final data = await _request(
      token: token,
      method: 'PATCH',
      path: '/$notificationId/read',
    );

    return NotificationModel.fromJson(
      data as Map<String, dynamic>,
    );
  }

  Future<NotificationModel> markAsUnread({
    required String token,
    required int notificationId,
  }) async {
    final data = await _request(
      token: token,
      method: 'PATCH',
      path: '/$notificationId/unread',
    );

    return NotificationModel.fromJson(
      data as Map<String, dynamic>,
    );
  }
}
