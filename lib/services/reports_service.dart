import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../core/api_client.dart';
import '../core/api_exception.dart';
import '../models/paged_result.dart';
import '../models/report.dart';
import '../models/report_enums.dart';

/// Servicio de reportes del ciudadano contra `/api/citizen/reports`.
class CitizenReportsService {
  CitizenReportsService(this._client);

  final ApiClient _client;

  Future<PagedResult<CitizenReportListItem>> fetchReports({
    ReportStatus? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    final data = await _client.get(
      '/api/citizen/reports',
      query: {
        'page': '$page',
        'pageSize': '$pageSize',
        if (status != null) 'status': status.apiName,
      },
    );
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Respuesta inválida al cargar tus reportes.');
    }
    return PagedResult.fromJson(data, CitizenReportListItem.fromJson);
  }

  Future<CitizenReportDetail> fetchReport(String id) async {
    final data = await _client.get('/api/citizen/reports/$id');
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Respuesta inválida al cargar el reporte.');
    }
    return CitizenReportDetail.fromJson(data);
  }

  Future<CitizenReportDetail> createReport({
    required String description,
    required double latitude,
    required double longitude,
    required Urgency urgency,
    required Jurisdiction jurisdiction,
    String? address,
    String? damageType,
    String? references,
    Uint8List? photoBytes,
    String? photoName,
  }) async {
    final data = await _client.postMultipart(
      '/api/citizen/reports',
      fields: {
        'Description': description.trim(),
        'Latitude': latitude.toString(),
        'Longitude': longitude.toString(),
        'Urgency': urgency.name,
        'Jurisdiction': jurisdiction.name,
        if (damageType != null && damageType.trim().isNotEmpty)
          'DamageType': damageType.trim(),
        if (references != null && references.trim().isNotEmpty)
          'References': references.trim(),
        if (address != null && address.trim().isNotEmpty)
          'Address': address.trim(),
      },
      fileBytes: photoBytes,
      fileName: photoName,
    );

    if (data is! Map<String, dynamic>) {
      throw const ApiException('Respuesta inválida al crear el reporte.');
    }
    return CitizenReportDetail.fromJson(data);
  }

  Future<List<CitizenReportListItem>> fetchAllMapReports() async {
    final data = await _client.get('/api/citizen/reports/map');
    if (data is! List) {
      throw const ApiException('Respuesta inválida al cargar el mapa.');
    }
    return data
        .whereType<Map<String, dynamic>>()
        .map(CitizenReportListItem.fromJson)
        .toList();
  }

  Future<String?> reverseGeocode(double latitude, double longitude) async {
    try {
      final data = await _client.get(
        '/api/reports/geocode/reverse',
        query: {'lat': latitude.toString(), 'lng': longitude.toString()},
      );
      if (data is Map<String, dynamic>) {
        final addr = data['address'] as String?;
        if (addr != null &&
            addr.trim().isNotEmpty &&
            !addr.startsWith('Ubicación (')) {
          return addr;
        }
      }
    } catch (_) {
      // Fallback directo abajo
    }

    try {
      final uri = Uri.https('api.bigdatacloud.net', '/data/reverse-geocode-client', {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'localityLanguage': 'es',
      });
      final res = await http.get(uri).timeout(const Duration(seconds: 5));
      if (res.statusCode == 200 && res.body.isNotEmpty) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final parts = <String>[
          if ((json['locality'] as String?)?.trim().isNotEmpty == true)
            (json['locality'] as String).trim(),
          if ((json['city'] as String?)?.trim().isNotEmpty == true &&
              json['city'] != json['locality'])
            (json['city'] as String).trim(),
          if ((json['principalSubdivision'] as String?)?.trim().isNotEmpty == true)
            (json['principalSubdivision'] as String).trim(),
        ];
        if (parts.isNotEmpty) return parts.join(', ');
      }
    } catch (_) {}

    return null;
  }

  Future<List<({String displayName, double latitude, double longitude})>> searchAddress(
    String query,
  ) async {
    final data = await _client.get(
      '/api/reports/geocode/search',
      query: {'q': query},
    );
    if (data is! List) return const [];
    return data.whereType<Map<String, dynamic>>().map((item) {
      return (
        displayName: (item['displayName'] as String?) ?? '',
        latitude: (item['latitude'] as num).toDouble(),
        longitude: (item['longitude'] as num).toDouble(),
      );
    }).toList();
  }
}
