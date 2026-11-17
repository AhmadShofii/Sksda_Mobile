import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../storage/auth_storage.dart';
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
      headers.addAll(extraHeaders);
    }

    return headers;
  }

  static dynamic _handleResponse(http.Response response) {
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
      AuthStorage.clearSession();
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
      Uri uri = Uri.parse(url);
      if (queryParams != null && queryParams.isNotEmpty) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final response = await http
          .get(uri, headers: _buildHeaders(extraHeaders: headers))
          .timeout(defaultTimeout);

      return _handleResponse(response);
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
      final uri = Uri.parse(url);
      final response = await http
          .post(
            uri,
            headers: _buildHeaders(extraHeaders: headers),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(defaultTimeout);

      return _handleResponse(response);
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
      final uri = Uri.parse(url);
      final response = await http
          .put(
            uri,
            headers: _buildHeaders(extraHeaders: headers),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(defaultTimeout);

      return _handleResponse(response);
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
      final uri = Uri.parse(url);
      final response = await http
          .patch(
            uri,
            headers: _buildHeaders(extraHeaders: headers),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(defaultTimeout);

      return _handleResponse(response);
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
      final uri = Uri.parse(url);
      final response = await http
          .delete(uri, headers: _buildHeaders(extraHeaders: headers))
          .timeout(defaultTimeout);

      return _handleResponse(response);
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
      final uri = Uri.parse(url);
      final request = http.MultipartRequest('POST', uri);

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

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 45),
      );
      final response = await http.Response.fromStream(streamedResponse);

      return _handleResponse(response);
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
      final uri = Uri.parse(url);
      final response = await http
          .get(uri, headers: _buildHeaders(isJson: false))
          .timeout(const Duration(seconds: 45));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.bodyBytes;
      }

      if (response.statusCode == 401) {
        AuthStorage.clearSession();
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
