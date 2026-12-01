import '../core/config.dart';
import 'report_enums.dart';

String? _normalizePhotoUrl(String? url) {
  if (url == null || url.trim().isEmpty) return url;
  final uploadsIdx = url.indexOf('/uploads/');
  if (uploadsIdx != -1) {
    return '${AppConfig.apiBaseUrl}${url.substring(uploadsIdx)}';
  }
  return url
      .replaceFirst('http://localhost:5109', AppConfig.apiBaseUrl)
      .replaceFirst('http://127.0.0.1:5109', AppConfig.apiBaseUrl)
      .replaceFirst('http://10.0.2.2:5109', AppConfig.apiBaseUrl);
}

/// Elemento del historial de reportes del ciudadano.
class CitizenReportListItem {
  const CitizenReportListItem({
    required this.id,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.photoUrl,
    required this.status,
    required this.urgency,
    required this.jurisdiction,
    required this.createdAt,
    required this.updatedAt,
    this.folio,
    this.damageType,
    this.assignedCrew,
    this.progressStep = 1,
    this.estimatedTime,
    this.rating,
  });

  final String id;
  final String description;
  final double latitude;
  final double longitude;
  final String? address;
  final String? photoUrl;
  final ReportStatus status;
  final Urgency urgency;
  final Jurisdiction jurisdiction;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Campos visuales extendidos alineados a los mockups
  final String? folio;
  final String? damageType;
  final String? assignedCrew;
  final int progressStep; // 1: Reporte, 2: Inspección, 3: Cuadrilla, 4: Listo
  final String? estimatedTime;
  final double? rating;

  String get displayFolio {
    if (folio != null && folio!.isNotEmpty) return folio!;
    final hex = id.replaceAll('-', '');
    final suffix = hex.length >= 4 ? hex.substring(0, 4).toUpperCase() : '0891';
    return '#REP-SMA-$suffix';
  }

  String get displayDamageType {
    if (damageType != null && damageType!.isNotEmpty) return damageType!;
    if (description.toLowerCase().contains('socav')) return 'Socavón en calzada';
    if (description.toLowerCase().contains('hundim')) return 'Hundimiento severo';
    if (description.toLowerCase().contains('adoqu')) return 'Desprendimiento de adoquín';
    return 'Bache profundo';
  }

  factory CitizenReportListItem.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] as String? ?? '';
    final parsedStatus = ReportStatus.tryParse(json['status'] as String?) ?? ReportStatus.nuevo;

    // Calcular paso por defecto según estatus si no viene
    int defaultStep = 1;
    if (parsedStatus == ReportStatus.enRevision) defaultStep = 2;
    if (parsedStatus == ReportStatus.enReparacion) defaultStep = 3;
    if (parsedStatus == ReportStatus.reparado) defaultStep = 4;

    return CitizenReportListItem(
      id: rawId,
      description: json['description'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      address: json['address'] as String?,
      photoUrl: _normalizePhotoUrl(json['photoUrl'] as String?),
      status: parsedStatus,
      urgency: Urgency.tryParse(json['urgency'] as String?) ?? Urgency.media,
      jurisdiction:
          Jurisdiction.tryParse(json['jurisdiction'] as String?) ??
          Jurisdiction.municipal,
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),
      folio: json['folio'] as String?,
      damageType: json['damageType'] as String?,
      assignedCrew: json['assignedCrew'] as String?,
      progressStep: (json['progressStep'] as num?)?.toInt() ?? defaultStep,
      estimatedTime: json['estimatedTime'] as String?,
      rating: (json['rating'] as num?)?.toDouble(),
    );
  }
}

/// Entrada del historial de seguimiento de un reporte.
class CitizenReportHistory {
  const CitizenReportHistory({
    required this.status,
    required this.text,
    required this.createdAt,
  });

  final ReportStatus status;
  final String text;
  final DateTime createdAt;

  factory CitizenReportHistory.fromJson(Map<String, dynamic> json) {
    return CitizenReportHistory(
      status:
          ReportStatus.tryParse(json['status'] as String?) ??
          ReportStatus.nuevo,
      text: json['text'] as String? ?? '',
      createdAt: _parseDateTime(json['createdAt']),
    );
  }
}

/// Detalle completo de un reporte con su historial.
class CitizenReportDetail {
  const CitizenReportDetail({
    required this.id,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.photoUrl,
    required this.status,
    required this.urgency,
    required this.jurisdiction,
    required this.createdAt,
    required this.updatedAt,
    required this.history,
    this.folio,
    this.damageType,
    this.assignedCrew,
    this.progressStep = 1,
    this.estimatedTime,
    this.rating,
    this.references,
  });

  final String id;
  final String description;
  final double latitude;
  final double longitude;
  final String? address;
  final String? photoUrl;
  final ReportStatus status;
  final Urgency urgency;
  final Jurisdiction jurisdiction;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<CitizenReportHistory> history;
  final String? folio;
  final String? damageType;
  final String? assignedCrew;
  final int progressStep;
  final String? estimatedTime;
  final double? rating;
  final String? references;

  String get displayFolio {
    if (folio != null && folio!.isNotEmpty) return folio!;
    final hex = id.replaceAll('-', '');
    final suffix = hex.length >= 4 ? hex.substring(0, 4).toUpperCase() : '0891';
    return '#REP-SMA-$suffix';
  }

  factory CitizenReportDetail.fromJson(Map<String, dynamic> json) {
    final rawHistory = json['history'] as List<dynamic>? ?? const [];
    final parsedStatus = ReportStatus.tryParse(json['status'] as String?) ?? ReportStatus.nuevo;
    int defaultStep = 1;
    if (parsedStatus == ReportStatus.enRevision) defaultStep = 2;
    if (parsedStatus == ReportStatus.enReparacion) defaultStep = 3;
    if (parsedStatus == ReportStatus.reparado) defaultStep = 4;

    return CitizenReportDetail(
      id: json['id'] as String? ?? '',
      description: json['description'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      address: json['address'] as String?,
      photoUrl: _normalizePhotoUrl(json['photoUrl'] as String?),
      status: parsedStatus,
      urgency: Urgency.tryParse(json['urgency'] as String?) ?? Urgency.media,
      jurisdiction:
          Jurisdiction.tryParse(json['jurisdiction'] as String?) ??
          Jurisdiction.municipal,
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),
      history: rawHistory
          .whereType<Map<String, dynamic>>()
          .map(CitizenReportHistory.fromJson)
          .toList(growable: false),
      folio: json['folio'] as String?,
      damageType: json['damageType'] as String?,
      assignedCrew: json['assignedCrew'] as String?,
      progressStep: (json['progressStep'] as num?)?.toInt() ?? defaultStep,
      estimatedTime: json['estimatedTime'] as String?,
      rating: (json['rating'] as num?)?.toDouble(),
      references: json['references'] as String?,
    );
  }
}

DateTime _parseDateTime(dynamic value) {
  if (value is String) {
    return DateTime.tryParse(value)?.toLocal() ?? DateTime.now();
  }
  return DateTime.now();
}
