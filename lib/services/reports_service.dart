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
      final nomUri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': latitude.toString(),
        'lon': longitude.toString(),
        'zoom': '18',
        'addressdetails': '1',
        'accept-language': 'es',
      });
      final nomRes = await http.get(nomUri).timeout(const Duration(seconds: 6));
      if (nomRes.statusCode == 200 && nomRes.body.isNotEmpty) {
        final json = jsonDecode(nomRes.body) as Map<String, dynamic>;
        final addr = json['address'] as Map<String, dynamic>?;
        if (addr != null) {
          final road = (addr['road'] ?? addr['pedestrian'] ?? addr['residential']) as String?;
          final house = addr['house_number'] as String?;
          final hood = (addr['neighbourhood'] ?? addr['suburb'] ?? addr['quarter']) as String?;
          final city = (addr['city'] ?? addr['town'] ?? addr['village'] ?? addr['municipality']) as String?;
          final state = addr['state'] as String?;
          final streetPart = (road != null && road.trim().isNotEmpty)
              ? (house != null && house.trim().isNotEmpty ? '${road.trim()} #${house.trim()}' : road.trim())
              : null;
          final parts = <String>[
            if (streetPart != null) streetPart,
            if (hood != null && hood.trim().isNotEmpty) hood.trim(),
            if (city != null && city.trim().isNotEmpty) city.trim(),
            if (state != null && state.trim().isNotEmpty) state.trim(),
          ];
          if (parts.isNotEmpty) return parts.join(', ');
        }
        final display = json['display_name'] as String?;
        if (display != null && display.trim().isNotEmpty) return display.trim();
      }
    } catch (_) {}

    try {
      final photonUri = Uri.https('photon.komoot.io', '/reverse', {
        'lat': latitude.toString(),
        'lon': longitude.toString(),
      });
      final pRes = await http.get(photonUri).timeout(const Duration(seconds: 6));
      if (pRes.statusCode == 200 && pRes.body.isNotEmpty) {
        final json = jsonDecode(pRes.body) as Map<String, dynamic>;
        final features = json['features'] as List?;
        if (features != null && features.isNotEmpty) {
          final props = (features.first as Map<String, dynamic>)['properties'] as Map<String, dynamic>?;
          if (props != null) {
            final street = (props['street'] ?? props['name']) as String?;
            final house = props['housenumber'] as String?;
            final hood = (props['district'] ?? props['locality']) as String?;
            final city = props['city'] as String?;
            final state = props['state'] as String?;
            final streetPart = (street != null && street.trim().isNotEmpty)
                ? (house != null && house.trim().isNotEmpty ? '${street.trim()} #${house.trim()}' : street.trim())
                : null;
            final parts = <String>[
              if (streetPart != null) streetPart,
              if (hood != null && hood.trim().isNotEmpty) hood.trim(),
              if (city != null && city.trim().isNotEmpty) city.trim(),
              if (state != null && state.trim().isNotEmpty) state.trim(),
            ];
            if (parts.isNotEmpty) return parts.join(', ');
          }
        }
      }
    } catch (_) {}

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
