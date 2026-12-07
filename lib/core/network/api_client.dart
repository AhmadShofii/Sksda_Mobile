import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../storage/auth_storage.dart';
import '../config/api_config.dart';
import 'api_exceptions.dart';

class ApiClient {
  ApiClient._();

  static const Duration defaultTimeout = Duration(seconds: 20);

  static Map<String, String> _buildHeaders({
    Map<String, String>? extraHeaders,
    bool isJson = true,
  }) {
    final headers = <String, String>{'Accept': 'application/json'};

    if (isJson) {
      headers['Content-Type'] = 'application/json';
    }

    final token = AuthStorage.token;
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    if (extraHeaders != null) {
      for (final entry in extraHeaders.entries) {
        if (entry.key.toLowerCase() != 'authorization') {
          headers[entry.key] = entry.value;
        }
      }
    }

    return headers;
  }

  static Future<http.Response> _send(
    String method, Uri uri, {
    required Map<String, String> headers,
    String? body,
  }) async {
    ApiConfig.validateRequestUrl(uri.toString());
    final client = http.Client();
    try {
      final request = http.Request(method, uri)
        ..followRedirects = false
        ..headers.addAll(headers);
      if (body != null) request.body = body;
      return await http.Response.fromStream(await client.send(request));
    } finally {
      client.close();
    }
  }

  static Future<dynamic> _handleResponse(http.Response response, int generation) async {
    dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      body = null;
    }

    final statusCode = response.statusCode;

    if (statusCode >= 200 && statusCode < 300) {
      return body;
    }

    final message = (body is Map && body['message'] != null)
        ? body['message'].toString()
        : 'Terjadi kesalahan (HTTP $statusCode)';

    if (statusCode == 401) {
      await AuthStorage.clearSessionIfCurrent(generation);
      throw SessionExpiredException(message);
    }

    if (statusCode == 403) {
      throw ForbiddenException(message);
    }

    throw ApiException(
      message,
      statusCode: statusCode,
      errors: body is Map ? body['errors'] : null,
    );
  }

  static Future<dynamic> get(
    String url, {
    Map<String, String>? queryParams,
    Map<String, String>? headers,
  }) async {
    try {
      final generation = AuthStorage.generation;
      Uri uri = ApiConfig.validateRequestUrl(url);
      if (queryParams != null && queryParams.isNotEmpty) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final response = await _send('GET', uri, headers: _buildHeaders(extraHeaders: headers))
          .timeout(defaultTimeout);

      return await _handleResponse(response, generation);
    } on TimeoutException {
      throw ApiException(
        'Koneksi timeout. Silakan periksa jaringan server backend.',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Gagal terhubung ke server backend: ${e.toString()}');
    }
  }

  static Future<dynamic> post(
    String url, {
    dynamic body,
    Map<String, String>? headers,
  }) async {
    try {
      final generation = AuthStorage.generation;
      final uri = ApiConfig.validateRequestUrl(url);
      final response = await _send('POST', uri,
            headers: _buildHeaders(extraHeaders: headers),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(defaultTimeout);

      return await _handleResponse(response, generation);
    } on TimeoutException {
      throw ApiException('Koneksi timeout.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Gagal mengirim data: ${e.toString()}');
    }
  }

  static Future<dynamic> put(
    String url, {
    dynamic body,
    Map<String, String>? headers,
  }) async {
    try {
      final generation = AuthStorage.generation;
      final uri = ApiConfig.validateRequestUrl(url);
      final response = await _send('PUT', uri,
            headers: _buildHeaders(extraHeaders: headers),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(defaultTimeout);

      return await _handleResponse(response, generation);
    } on TimeoutException {
      throw ApiException('Koneksi timeout.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Gagal memperbarui data: ${e.toString()}');
    }
  }

  static Future<dynamic> patch(
    String url, {
    dynamic body,
    Map<String, String>? headers,
  }) async {
    try {
      final generation = AuthStorage.generation;
      final uri = ApiConfig.validateRequestUrl(url);
      final response = await _send('PATCH', uri,
            headers: _buildHeaders(extraHeaders: headers),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(defaultTimeout);

      return await _handleResponse(response, generation);
    } on TimeoutException {
      throw ApiException('Koneksi timeout.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Gagal memproses data: ${e.toString()}');
    }
  }

  static Future<dynamic> delete(
    String url, {
    Map<String, String>? headers,
  }) async {
    try {
      final generation = AuthStorage.generation;
      final uri = ApiConfig.validateRequestUrl(url);
      final response = await _send('DELETE', uri, headers: _buildHeaders(extraHeaders: headers))
          .timeout(defaultTimeout);

      return await _handleResponse(response, generation);
    } on TimeoutException {
      throw ApiException('Koneksi timeout.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Gagal menghapus data: ${e.toString()}');
    }
  }

  static Future<dynamic> uploadMultipartBytes({
    required String url,
    required String fieldName,
    required String fileName,
    required Uint8List fileBytes,
    Map<String, String>? extraFields,
    Map<String, String>? extraHeaders,
  }) async {
    try {
      final generation = AuthStorage.generation;
      final uri = ApiConfig.validateRequestUrl(url);
      final request = http.MultipartRequest('POST', uri)
        ..followRedirects = false;

      // Add auth headers
      final headers = _buildHeaders(extraHeaders: extraHeaders, isJson: false);
      request.headers.addAll(headers);

      // Add text fields
      if (extraFields != null) {
        request.fields.addAll(extraFields);
      }

      // Add file
      final multipartFile = http.MultipartFile.fromBytes(
        fieldName,
        fileBytes,
        filename: fileName,
      );
      request.files.add(multipartFile);

      final client = http.Client();
      late final http.Response response;
      try {
        response = await client.send(request)
            .then(http.Response.fromStream)
            .timeout(const Duration(seconds: 45));
      } finally {
        client.close();
      }

      return await _handleResponse(response, generation);
    } on TimeoutException {
      throw ApiException(
        'Upload file timeout. Ukuran file mungkin terlalu besar.',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Gagal mengunggah file: ${e.toString()}');
    }
  }

  static Future<Uint8List> downloadBytes(String url) async {
    try {
      final generation = AuthStorage.generation;
      final uri = ApiConfig.validateRequestUrl(url);
      final response = await _send('GET', uri, headers: _buildHeaders(isJson: false))
          .timeout(const Duration(seconds: 45));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.bodyBytes;
      }

      if (response.statusCode == 401) {
        await AuthStorage.clearSessionIfCurrent(generation);
        throw SessionExpiredException();
      }

      throw ApiException('Gagal mengunduh file (HTTP ${response.statusCode})');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Gagal mengunduh berkas: ${e.toString()}');
    }
  }
}
