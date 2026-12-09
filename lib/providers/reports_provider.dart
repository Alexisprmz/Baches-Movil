import 'package:flutter/foundation.dart';

import '../core/api_exception.dart';
import '../core/notification_sound.dart';
import '../models/report.dart';
import '../models/report_enums.dart';
import '../services/reports_service.dart';

class CitizenNotificationItem {
  const CitizenNotificationItem({
    required this.id,
    required this.reportId,
    required this.folio,
    required this.title,
    required this.body,
    required this.status,
    required this.urgency,
    required this.timestamp,
    required this.isRead,
  });

  final String id;
  final String reportId;
  final String folio;
  final String title;
  final String body;
  final ReportStatus status;
  final Urgency urgency;
  final DateTime timestamp;
  final bool isRead;
}

/// Estado del historial de reportes y notificaciones del ciudadano.
class CitizenReportsProvider extends ChangeNotifier {
  CitizenReportsProvider(this._service);

  final CitizenReportsService _service;

  List<CitizenReportListItem> _reports = const [];
  List<CitizenReportListItem> _allMapReports = const [];
  bool _loadingMapReports = false;
  final Set<String> _readNotificationIds = <String>{};
  final Set<String> _knownNotificationIds = <String>{};
  bool _notificationsInitialized = false;
  CitizenNotificationItem? _latestAlert;
  ReportStatus? _filter;
  bool _loading = false;
  bool _hasLoadedOnce = false;
  String? _errorMessage;
  int _generation = 0;

  List<CitizenReportListItem> get reports => _reports;
  List<CitizenReportListItem> get allMapReports => _allMapReports;
  bool get isLoadingMapReports => _loadingMapReports;
  ReportStatus? get filter => _filter;
  bool get isLoading => _loading;
  bool get hasLoadedOnce => _hasLoadedOnce;
  String? get errorMessage => _errorMessage;

  List<CitizenNotificationItem> get notifications {
    final items = <CitizenNotificationItem>[];
    for (final r in _reports) {
      final id = '${r.id}_${r.status.name}_${r.urgency.name}';
      final address = (r.address != null && r.address!.trim().isNotEmpty)
          ? r.address!.split(',').first.trim()
          : 'Ubicación registrada por GPS';

      String title;
      String body;

      if (r.status == ReportStatus.reparado) {
        title = 'Bache reparado (${r.displayFolio})';
        body =
            'Concluyeron los trabajos de bacheo en $address por ${r.assignedCrew ?? "Cuadrilla de Obras Públicas"}.';
      } else if (r.status == ReportStatus.enReparacion) {
        title = 'Cuadrilla asignada en sitio (${r.displayFolio})';
        body =
            '${r.assignedCrew ?? "Cuadrilla de Obras Públicas"} se encuentra reparando el reporte en $address.';
      } else if (r.urgency == Urgency.alta) {
        title = 'Prioridad Urgente activada (${r.displayFolio})';
        body =
            'Se acumularon 3 o más reportes en $address. Tu reporte subió a Urgencia Alta.';
      } else if (r.status == ReportStatus.enRevision) {
        title = 'Reporte en revisión técnica (${r.displayFolio})';
        body =
            'El reporte en $address está en evaluación por la Dirección de Obras Públicas.';
      } else {
        title = 'Reporte registrado (${r.displayFolio})';
        body =
            'Tu reporte de ${r.damageType} en $address quedó registrado correctamente.';
      }

      items.add(
        CitizenNotificationItem(
          id: id,
          reportId: r.id,
          folio: r.displayFolio,
          title: title,
          body: body,
          status: r.status,
          urgency: r.urgency,
          timestamp: r.updatedAt,
          isRead: _readNotificationIds.contains(id),
        ),
      );
    }

    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items;
  }

  int get unreadNotificationsCount =>
      notifications.where((n) => !n.isRead).length;

  CitizenNotificationItem? consumeLatestAlert() {
    final alert = _latestAlert;
    _latestAlert = null;
    return alert;
  }

  void markNotificationAsRead(String id) {
    if (_readNotificationIds.add(id)) {
      notifyListeners();
    }
  }

  void markAllNotificationsAsRead() {
    for (final n in notifications) {
      _readNotificationIds.add(n.id);
    }
    notifyListeners();
  }

  /// Cuenta cuántos reportes activos existen ya en la misma ubicación (~55 m o misma calle/número).
  int countReportsAtLocation({
    required double latitude,
    required double longitude,
    String? address,
  }) {
    const threshold = 0.0005;
    final addrKey = address?.split(',').first.trim().toLowerCase() ?? '';
    return _reports.where((r) {
      if (r.status == ReportStatus.reparado) return false;
      final byCoords =
          (r.latitude - latitude).abs() <= threshold &&
          (r.longitude - longitude).abs() <= threshold;
      final byAddress =
          addrKey.isNotEmpty &&
          r.address != null &&
          r.address!.toLowerCase().startsWith(addrKey);
      return byCoords || byAddress;
    }).length;
  }

  void reset() {
    _generation++;
    _reports = const [];
    _allMapReports = const [];
    _loadingMapReports = false;
    _readNotificationIds.clear();
    _knownNotificationIds.clear();
    _notificationsInitialized = false;
    _latestAlert = null;
    _filter = null;
    _loading = false;
    _hasLoadedOnce = false;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> load({bool showSpinner = true}) async {
    final generation = ++_generation;

    if (showSpinner) {
      _loading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final page = await _service.fetchReports(status: _filter);
      if (generation != _generation) return;
      _reports = page.items;
      _errorMessage = null;
      _hasLoadedOnce = true;

      final currentNotifications = notifications;
      if (!_notificationsInitialized) {
        for (final item in currentNotifications) {
          _knownNotificationIds.add(item.id);
        }
        _notificationsInitialized = true;
      } else {
        final fresh = currentNotifications
            .where((item) => !_knownNotificationIds.contains(item.id))
            .toList();
        if (fresh.isNotEmpty) {
          for (final item in fresh) {
            _knownNotificationIds.add(item.id);
          }
          final newest = fresh.first;
          _latestAlert = newest;
          playCitizenNotificationSound(
            title: newest.title,
            body: newest.body,
          );
        }
      }
    } on ApiException catch (error) {
      if (generation != _generation) return;
      _errorMessage = error.message;
    } catch (_) {
      if (generation != _generation) return;
      _errorMessage = 'No se pudieron cargar tus reportes.';
    } finally {
      if (generation == _generation) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> refresh() async {
    await Future.wait([
      load(showSpinner: false),
      loadAllMapReports(),
    ]);
  }

  Future<void> loadAllMapReports() async {
    _loadingMapReports = true;
    notifyListeners();
    try {
      _allMapReports = await _service.fetchAllMapReports();
    } catch (_) {
      // Mantiene la lista previa si falla la red
    } finally {
      _loadingMapReports = false;
      notifyListeners();
    }
  }

  Future<void> setFilter(ReportStatus? status) async {
    if (_filter == status) return;
    _filter = status;
    await load();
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
    final detail = await _service.createReport(
      description: description,
      latitude: latitude,
      longitude: longitude,
      urgency: urgency,
      jurisdiction: jurisdiction,
      address: address,
      damageType: damageType,
      references: references,
      photoBytes: photoBytes,
      photoName: photoName,
    );

    final optimisticItem = CitizenReportListItem(
      id: detail.id,
      description: detail.description,
      latitude: detail.latitude,
      longitude: detail.longitude,
      address: detail.address,
      photoUrl: detail.photoUrl,
      status: detail.status,
      urgency: detail.urgency,
      jurisdiction: detail.jurisdiction,
      createdAt: detail.createdAt,
      updatedAt: detail.updatedAt,
      folio: detail.folio,
      damageType: detail.damageType,
      assignedCrew: detail.assignedCrew,
      progressStep: detail.progressStep,
      estimatedTime: detail.estimatedTime,
      rating: detail.rating,
    );
    _reports = [optimisticItem, ..._reports];
    _hasLoadedOnce = true;
    notifyListeners();
    refresh();
    return detail;
  }

  Future<CitizenReportDetail> fetchDetail(String id) =>
      _service.fetchReport(id);
}
