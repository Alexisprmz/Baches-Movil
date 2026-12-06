import 'dart:typed_data';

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
    final data = await _client.get(
      '/api/reports/geocode/reverse',
      query: {'lat': latitude.toString(), 'lng': longitude.toString()},
    );
    if (data is Map<String, dynamic>) {
      return data['address'] as String?;
    }
    return null;
  }
}
