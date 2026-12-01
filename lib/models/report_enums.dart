import 'package:flutter/material.dart';

/// Jurisdicción responsable del reporte.
enum Jurisdiction {
  municipal('Municipal'),
  estatal('Estatal'),
  federal('Federal');

  const Jurisdiction(this.label);

  final String label;

  static Jurisdiction? tryParse(String? value) {
    if (value == null) return null;
    final normalized = value.toLowerCase();
    for (final item in Jurisdiction.values) {
      if (item.name == normalized) return item;
    }
    return null;
  }

  Color get color {
    switch (this) {
      case Jurisdiction.municipal:
        return const Color(0xFF1565C0);
      case Jurisdiction.estatal:
        return const Color(0xFF6A1B9A);
      case Jurisdiction.federal:
        return const Color(0xFF00695C);
    }
  }

  IconData get icon {
    switch (this) {
      case Jurisdiction.municipal:
        return Icons.location_city_outlined;
      case Jurisdiction.estatal:
        return Icons.route_outlined;
      case Jurisdiction.federal:
        return Icons.add_road_outlined;
    }
  }
}

/// Estado del ciclo de vida de un reporte.
enum ReportStatus {
  nuevo('Nuevo'),
  enRevision('En revisión'),
  enReparacion('En reparación'),
  reparado('Reparado');

  const ReportStatus(this.label);

  final String label;

  static const Map<ReportStatus, String> _apiValues = {
    ReportStatus.nuevo: 'Nuevo',
    ReportStatus.enRevision: 'EnRevision',
    ReportStatus.enReparacion: 'EnReparacion',
    ReportStatus.reparado: 'Reparado',
  };

  String get apiName => _apiValues[this]!;

  static ReportStatus? tryParse(String? value) {
    if (value == null) return null;
    final normalized = value.toLowerCase().replaceAll('_', '');
    for (final item in ReportStatus.values) {
      if (item.apiName.toLowerCase() == normalized ||
          item.name.toLowerCase() == normalized) {
        return item;
      }
    }
    return null;
  }

  Color get color {
    switch (this) {
      case ReportStatus.nuevo:
        return const Color(0xFF3B82F6);
      case ReportStatus.enRevision:
        return const Color(0xFFF59E0B);
      case ReportStatus.enReparacion:
        return const Color(0xFFEA580C);
      case ReportStatus.reparado:
        return const Color(0xFF10B981);
    }
  }

  IconData get icon {
    switch (this) {
      case ReportStatus.nuevo:
        return Icons.fiber_new_outlined;
      case ReportStatus.enRevision:
        return Icons.search_outlined;
      case ReportStatus.enReparacion:
        return Icons.construction_outlined;
      case ReportStatus.reparado:
        return Icons.check_circle_outline;
    }
  }
}

/// Nivel de urgencia declarado por el ciudadano.
enum Urgency {
  baja('Baja'),
  media('Media'),
  alta('Alta');

  const Urgency(this.label);

  final String label;

  static Urgency? tryParse(String? value) {
    if (value == null) return null;
    final normalized = value.toLowerCase();
    for (final item in Urgency.values) {
      if (item.name == normalized) return item;
    }
    return null;
  }

  Color get color {
    switch (this) {
      case Urgency.baja:
        return const Color(0xFF2E7D32);
      case Urgency.media:
        return const Color(0xFFF9A825);
      case Urgency.alta:
        return const Color(0xFFC62828);
    }
  }

  IconData get icon {
    switch (this) {
      case Urgency.baja:
        return Icons.sentiment_satisfied_outlined;
      case Urgency.media:
        return Icons.sentiment_neutral_outlined;
      case Urgency.alta:
        return Icons.warning_amber_outlined;
    }
  }
}
