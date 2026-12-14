import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'api_config.dart';

/// Kesalahan yang berasal dari backend maupun jaringan.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode = 0, this.errors = const {}});

  final String message;
  final int statusCode;
  final Map<String, List<String>> errors;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Klien HTTP sederhana dengan dukungan token Bearer dan unggah berkas.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  String? _token;

  String? get token => _token;

  void setToken(String? token) => _token = token;

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (_token != null && _token!.isNotEmpty) 'Authorization': 'Bearer $_token',
      };

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final params = <String, String>{};
    query?.forEach((key, value) {
      if (value != null && value.toString().isNotEmpty) {
        params[key] = value.toString();
      }
    });
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    return params.isEmpty ? uri : uri.replace(queryParameters: params);
  }

  dynamic _decode(http.Response response) {
    dynamic body;
    if (response.bodyBytes.isNotEmpty) {
      try {
        body = jsonDecode(utf8.decode(response.bodyBytes));
      } catch (_) {
        body = null;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }
    throw _toException(response.statusCode, body);
  }

  ApiException _toException(int statusCode, dynamic body) {
    var message = 'Terjadi kesalahan (kode $statusCode).';
    final errors = <String, List<String>>{};

    if (body is Map) {
      if (body['errors'] is Map) {
        (body['errors'] as Map).forEach((key, value) {
          if (value is List) {
            errors[key.toString()] = value.map((e) => e.toString()).toList();
          }
        });
      }
      if (errors.isNotEmpty) {
        message = errors.values.first.first;
      } else if (body['message'] is String && (body['message'] as String).isNotEmpty) {
        message = body['message'] as String;
      }
    }

    if (statusCode == 401) {
      message = 'Sesi berakhir. Silakan masuk kembali.';
    }

    return ApiException(message, statusCode: statusCode, errors: errors);
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    final response = await http.get(_uri(path, query), headers: _headers);
    return _decode(response);
  }

  Future<dynamic> post(String path, {Map<String, dynamic>? body}) async {
    final response = await http.post(_uri(path), headers: _headers, body: jsonEncode(body ?? {}));
    return _decode(response);
  }

  Future<dynamic> put(String path, {Map<String, dynamic>? body}) async {
    final response = await http.put(_uri(path), headers: _headers, body: jsonEncode(body ?? {}));
    return _decode(response);
  }

  Future<dynamic> patch(String path, {Map<String, dynamic>? body}) async {
    final response = await http.patch(_uri(path), headers: _headers, body: jsonEncode(body ?? {}));
    return _decode(response);
  }

  Future<dynamic> delete(String path, {Map<String, dynamic>? body}) async {
    final response = await http.delete(
      _uri(path),
      headers: _headers,
      body: body == null ? null : jsonEncode(body),
    );
    return _decode(response);
  }

  /// Kirim permintaan multipart (unggah foto) untuk POST maupun PUT.
  /// Laravel tidak membaca berkas pada PUT, sehingga [method] PUT dipetakan
  /// menjadi POST dengan field `_method=PUT`.
  Future<dynamic> multipart(
    String path, {
    String method = 'POST',
    Map<String, dynamic> fields = const {},
    List<http.MultipartFile> files = const [],
  }) async {
    final actualMethod = method.toUpperCase() == 'GET' ? 'POST' : method.toUpperCase();
    final request = http.MultipartRequest(actualMethod, _uri(path));

    request.headers['Accept'] = 'application/json';
    if (_token != null && _token!.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $_token';
    }

    fields.forEach((key, value) {
      if (value != null) {
        request.fields[key] = value.toString();
      }
    });

    if (actualMethod == 'PUT' || actualMethod == 'PATCH') {
      request.fields['_method'] = actualMethod;
    }

    request.files.addAll(files);

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return _decode(response);
  }

  /// Bangun berkas multipart untuk unggahan foto.
  static http.MultipartFile fotoPart(
    String fieldName,
    List<int> bytes, {
    required String filename,
    String? mimeType,
  }) {
    return http.MultipartFile.fromBytes(
      fieldName,
      bytes,
      filename: filename,
      contentType: MediaType.parse(mimeType ?? 'image/jpeg'),
    );
  }
}
