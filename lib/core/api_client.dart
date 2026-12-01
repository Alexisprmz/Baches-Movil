import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'api_exception.dart';

/// Cliente HTTP delgado sobre `package:http` que centraliza la URL base,
/// el token JWT, las peticiones multipart y el manejo uniforme de errores.
class ApiClient {
  ApiClient({required this.baseUrl, http.Client? httpClient})
    : _http = httpClient ?? http.Client();

  final String baseUrl;
  final http.Client _http;

  String? token;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json; charset=utf-8',
    'Accept': 'application/json',
    'X-Pinggy-No-Screen': 'true',
    if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
  };

  Uri _uri(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('$baseUrl$path');
    if (query == null || query.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: {...uri.queryParameters, ...query});
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    try {
      final response = await _http.get(_uri(path, query), headers: _headers);
      return _decode(response);
    } on ApiException {
      rethrow;
    } catch (error) {
      throw ApiException('No se pudo conectar con el servidor. $error');
    }
  }

  Future<dynamic> post(String path, {Object? body}) async {
    try {
      final response = await _http.post(
        _uri(path),
        headers: _headers,
        body: body == null ? null : jsonEncode(body),
      );
      return _decode(response);
    } on ApiException {
      rethrow;
    } catch (error) {
      throw ApiException('No se pudo conectar con el servidor. $error');
    }
  }

  Future<dynamic> postMultipart(
    String path, {
    required Map<String, String> fields,
    Uint8List? fileBytes,
    String? fileName,
  }) async {
    try {
      final request = http.MultipartRequest('POST', _uri(path))
        ..headers['Accept'] = 'application/json'
        ..headers['X-Pinggy-No-Screen'] = 'true'
        ..fields.addAll(fields);

      if (token != null && token!.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      if (fileBytes != null && fileName != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'Photo',
            fileBytes,
            filename: fileName,
            contentType: _mediaTypeFor(fileName),
          ),
        );
      }

      final streamed = await _http.send(request);
      final response = await http.Response.fromStream(streamed);
      return _decode(response);
    } on ApiException {
      rethrow;
    } catch (error) {
      throw ApiException('No se pudo conectar con el servidor. $error');
    }
  }

  MediaType _mediaTypeFor(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'png':
        return MediaType('image', 'png');
      case 'webp':
        return MediaType('image', 'webp');
      case 'heic':
        return MediaType('image', 'heic');
      case 'jpeg':
      case 'jpg':
      default:
        return MediaType('image', 'jpeg');
    }
  }

  dynamic _decode(http.Response response) {
    final status = response.statusCode;
    final hasBody = response.body.isNotEmpty;
    dynamic payload;

    if (hasBody) {
      try {
        payload = jsonDecode(response.body);
      } catch (_) {
        payload = response.body;
      }
    }

    if (status >= 200 && status < 300) {
      return payload;
    }

    final message = _extractMessage(payload) ?? _defaultMessage(status);
    throw ApiException(message, statusCode: status);
  }

  String? _extractMessage(dynamic payload) {
    if (payload is Map && payload['message'] is String) {
      return payload['message'] as String;
    }
    if (payload is Map && payload['title'] is String) {
      return payload['title'] as String;
    }
    if (payload is String && payload.trim().isNotEmpty) {
      return payload;
    }
    return null;
  }

  String _defaultMessage(int status) {
    switch (status) {
      case 400:
        return 'La solicitud no es válida.';
      case 401:
        return 'Tu sesión expiró o las credenciales son inválidas.';
      case 403:
        return 'No tienes permisos para realizar esta acción.';
      case 404:
        return 'El recurso solicitado no existe.';
      default:
        return 'Ocurrió un error inesperado ($status).';
    }
  }
}
