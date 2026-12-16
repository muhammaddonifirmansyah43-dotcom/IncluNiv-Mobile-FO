
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'api_config.dart';
import 'token_storage.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

class ApiClient {
  static final http.Client _client = http.Client();

  static Future<Map<String, dynamic>> request(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
    Map<String, String>? extraHeaders,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');

    final token = requiresAuth
        ? await TokenStorage.getToken()
        : null;

    if (requiresAuth && token == null) {
      throw ApiException(401, 'Silakan login terlebih dahulu');
    }

    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    if (extraHeaders != null) {
      headers.addAll(extraHeaders);
    }

    final request = http.Request(method, uri);
    request.headers.addAll(headers);

    if (body != null) {
      request.body = jsonEncode(body);
    }

    final streamedResponse = await _client.send(request).timeout(
      const Duration(seconds: 20),
    );

    final response = await http.Response.fromStream(streamedResponse);

    return _parseResponse(response);
  }

  // UPDATE PROFIL DENGAN MULTIPART DAN FOTO OPSIONAL
  static Future<Map<String, dynamic>> putMultipart(
    String endpoint, {
    required Map<String, String> fields,
    Uint8List? photoBytes,
    String photoFileName = 'profile.jpg',
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');

    final token = await TokenStorage.getToken();

    if (token == null) {
      throw ApiException(401, 'Silakan login terlebih dahulu');
    }

    final request = http.MultipartRequest('PUT', uri);

    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });

    request.fields.addAll(fields);

    // Kirim foto dengan MIME type sesuai ekstensi file.
    if (photoBytes != null) {
      final extension = photoFileName.split('.').last.toLowerCase();

      final MediaType contentType;

      if (extension == 'jpg' || extension == 'jpeg') {
        contentType = MediaType('image', 'jpeg');
      } else if (extension == 'png') {
        contentType = MediaType('image', 'png');
      } else if (extension == 'webp') {
        contentType = MediaType('image', 'webp');
      } else {
        throw ApiException(
          400,
          'Format foto harus JPG, PNG, atau WEBP',
        );
      }

      request.files.add(
        http.MultipartFile.fromBytes(
          'photo',
          photoBytes,
          filename: photoFileName,
          contentType: contentType,
        ),
      );
    }

    final streamedResponse = await _client.send(request).timeout(
      const Duration(seconds: 30),
    );

    final response = await http.Response.fromStream(streamedResponse);

    return _parseResponse(response);
  }

  static Map<String, dynamic> _parseResponse(
    http.Response response,
  ) {
    Map<String, dynamic> data;

    try {
      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException();
      }

      data = decoded;
    } catch (_) {
      throw ApiException(
        response.statusCode,
        'Format respons server tidak valid',
      );
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw ApiException(
        response.statusCode,
        data['message']?.toString() ?? 'Terjadi kesalahan',
      );
    }

    return data;
  }

  static Future<Map<String, dynamic>> get(
    String endpoint, {
    bool requiresAuth = true,
  }) {
    return request(
      'GET',
      endpoint,
      requiresAuth: requiresAuth,
    );
  }

  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    bool requiresAuth = true,
    String? idempotencyKey,
  }) {
    return request(
      'POST',
      endpoint,
      body: body,
      requiresAuth: requiresAuth,
      extraHeaders: idempotencyKey == null
          ? null
          : {'Idempotency-Key': idempotencyKey},
    );

    }

  static Future<Map<String, dynamic>> patch(
    String endpoint, {
    Map<String, dynamic>? body,
  }) {
    return request(
      'PATCH',
      endpoint,
      body: body,
    );
  }

  static Future<Map<String, dynamic>> delete(
    String endpoint,
  ) {
    return request('DELETE', endpoint);
  }
}



