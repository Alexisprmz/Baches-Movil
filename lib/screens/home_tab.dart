import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/report.dart';
import '../models/report_enums.dart';
import '../providers/auth_provider.dart';
import '../providers/reports_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/live_road_map_sheet.dart';
import '../widgets/map/map_tile_presets.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.onReportTap,
    required this.onViewAll,
    required this.onCreateReport,
    this.userLocation,
  });

  final ValueChanged<String> onReportTap;
  final VoidCallback onViewAll;
  final VoidCallback onCreateReport;
  final LatLng? userLocation;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final reportsProvider = context.watch<CitizenReportsProvider>();

    final citizenName = auth.citizen?.fullName.trim();
    final firstName = (citizenName != null && citizenName.isNotEmpty)
        ? citizenName.split(' ').first
        : 'Sofía';

    return RefreshIndicator(
      onRefresh: () => context.read<CitizenReportsProvider>().refresh(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
        children: [
          // 1. Saludo y Encabezado SMA (sin icono de notificación duplicado abajo)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'SAN MIGUEL DE ALLENDE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: AppTheme.slateMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '¡Hola, $firstName! 👋',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.slateDark,
                  letterSpacing: -0.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 2. IMPACTO DEL PROGRAMA (En Tiempo Real)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'IMPACTO DEL PROGRAMA',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: AppTheme.slateMuted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: const [
                  Icon(Icons.circle, size: 8, color: Color(0xFF10B981)),
                  SizedBox(width: 5),
                  Text(
                    'En Tiempo Real',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Métrica 1: 24 hrs
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.access_time, color: AppTheme.primaryBlue, size: 18),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              '-4h vs oct',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF15803D),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '24 hrs',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.slateDark,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Tiempo promedio de inspección',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.slateMuted,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Métrica 2: 84%
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.verified_outlined, color: AppTheme.primaryBlue, size: 18),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEEF2FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              '+12%',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF4338CA),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '84%',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.slateDark,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Reportes atendidos este mes',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.slateMuted,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 4. Mis Reportes Recientes
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Mis Reportes Recientes',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.slateDark,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onViewAll,
                child: Row(
                  children: const [
                    Text(
                      'Ver todos',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.chevron_right, size: 16, color: AppTheme.primaryBlue),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Lista de Tarjetas de Reporte Recientes (Dinámica)
          if (reportsProvider.isLoading && !reportsProvider.hasLoadedOnce)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (reportsProvider.reports.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Text(
                'Aún no hay reportes registrados. ¡Crea tu primer reporte vial!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppTheme.slateMuted),
              ),
            )
          else ...[
            for (int i = 0; i < reportsProvider.reports.take(2).length; i++) ...[
              _buildDynamicRecentCard(reportsProvider.reports[i]),
              if (i < reportsProvider.reports.take(2).length - 1)
                const SizedBox(height: 12),
            ],
          ],
          const SizedBox(height: 24),

          // 5. Banner Interactivo de Atención Vial Activa
          _buildActiveRoadWorkSection(
            context,
            reportsProvider.allMapReports.isNotEmpty
                ? reportsProvider.allMapReports
                : reportsProvider.reports,
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicRecentCard(CitizenReportListItem report) {
    final dateFmt = DateFormat('dd/MM/yyyy HH:mm');
    final isRepaired = report.status == ReportStatus.reparado;
    final isInCrew = report.status == ReportStatus.enReparacion;
    final isInReview = report.status == ReportStatus.enRevision;

    final badge = isRepaired
        ? _buildStatusBadge(
            label: 'Reparado',
            icon: Icons.check,
            bgColor: const Color(0xFFDCFCE7),
            textColor: const Color(0xFF15803D),
          )
        : isInCrew
        ? _buildStatusBadge(
            label: 'En Cuadrilla',
            icon: Icons.group_outlined,
            bgColor: const Color(0xFFFEF3C7),
            textColor: const Color(0xFFB45309),
          )
        : isInReview
        ? _buildStatusBadge(
            label: 'En Revisión',
            icon: Icons.search,
            bgColor: const Color(0xFFFFEDD5),
            textColor: const Color(0xFFC2410C),
          )
        : _buildStatusBadge(
            label: report.urgency == Urgency.alta ? 'Urgente (3+)' : 'Nuevo',
            icon: report.urgency == Urgency.alta
                ? Icons.warning_amber_rounded
                : Icons.verified_outlined,
            bgColor: report.urgency == Urgency.alta
                ? const Color(0xFFFEE2E2)
                : const Color(0xFFE0E7FF),
            textColor: report.urgency == Urgency.alta
                ? const Color(0xFFB91C1C)
                : const Color(0xFF1D4ED8),
          );

    final progress = isRepaired
        ? 1.0
        : isInCrew
        ? 0.75
        : isInReview
        ? 0.50
        : 0.25;
    final barColor = isRepaired
        ? const Color(0xFF10B981)
        : isInCrew
        ? const Color(0xFFB45309)
        : isInReview
        ? const Color(0xFFEA580C)
        : AppTheme.primaryBlue;

    final fallbackImg = isRepaired
        ? 'https://images.unsplash.com/photo-1578916171728-46686eac8d58?w=200&fit=crop&q=80'
        : 'https://images.unsplash.com/photo-1515162816999-a0c47dc192f7?w=200&fit=crop&q=80';

    return _buildRecentCard(
      folio: report.displayFolio,
      statusBadge: badge,
      title: report.description,
      location: (report.address != null && report.address!.trim().isNotEmpty)
          ? report.address!
          : 'Ubicación registrada por GPS',
      timeAgo: dateFmt.format(report.updatedAt),
      imageUrl: (report.photoUrl != null && report.photoUrl!.isNotEmpty)
          ? report.photoUrl!
          : fallbackImg,
      progressRatio: progress,
      progressBarColor: barColor,
      onTap: () => onReportTap(report.id),
    );
  }

  Widget _buildActiveRoadWorkSection(
    BuildContext context,
    List<CitizenReportListItem> allReports,
  ) {
    final activeReports = allReports
        .where((r) => r.status != ReportStatus.reparado)
        .toList();
    final inWorkCount = allReports
        .where(
          (r) =>
              r.status == ReportStatus.enReparacion ||
              r.status == ReportStatus.enRevision ||
              r.urgency == Urgency.alta,
        )
        .length;
    final displayCount = inWorkCount > 0 ? inWorkCount : activeReports.length;
    final centerPoint = userLocation ??
        (activeReports.isNotEmpty
            ? LatLng(activeReports.first.latitude, activeReports.first.longitude)
            : const LatLng(20.9144, -100.7439));

    return InkWell(
      onTap: () => showLiveRoadMapSheet(
        context,
        onOpenReport: onReportTap,
        userLocation: userLocation,
      ),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFDBEAFE)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.traffic,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Atención Vial Activa',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.slateDark,
                        ),
                      ),
                      Text(
                        'DIRECCIÓN DE OBRAS PÚBLICAS',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.circle, size: 7, color: Color(0xFF10B981)),
                      SizedBox(width: 4),
                      Text(
                        'EN VIVO',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.slateDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Cuadrillas de bacheo y pavimentación activas hoy en Zona Centro y vialidades principales. Toca para explorar el mapa interactivo de obras y reportes.',
              style: TextStyle(
                fontSize: 12.5,
                color: AppTheme.slateMedium,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),

            // Mini Mapa en Vivo con Callout Interactivo
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 135,
                width: double.infinity,
                child: Stack(
                  children: [
                    IgnorePointer(
                      child: FlutterMap(
                        key: ValueKey(
                          'preview_${allReports.length}_${centerPoint.latitude.toStringAsFixed(3)}_${centerPoint.longitude.toStringAsFixed(3)}',
                        ),
                        options: MapOptions(
                          initialCenter: centerPoint,
                          initialZoom: 13.5,
                          initialCameraFit: allReports.length >= 2
                              ? CameraFit.coordinates(
                                  coordinates: [
                                    ...allReports.map(
                                      (r) => LatLng(r.latitude, r.longitude),
                                    ),
                                    if (userLocation != null) userLocation!,
                                  ],
                                  padding: const EdgeInsets.all(22),
                                  maxZoom: 15.0,
                                )
                              : null,
                        ),
                        children: [
                          CitizenMapStyle.roadmap.buildTileLayer(),
                          MarkerLayer(
                            markers: [
                              ...allReports.map((r) {
                                final color = r.status == ReportStatus.reparado
                                    ? const Color(0xFF16A34A)
                                    : r.urgency == Urgency.alta
                                    ? const Color(0xFFDC2626)
                                    : (r.status == ReportStatus.enReparacion ||
                                          r.status == ReportStatus.enRevision)
                                    ? const Color(0xFFEA580C)
                                    : AppTheme.primaryBlue;
                                return Marker(
                                  point: LatLng(r.latitude, r.longitude),
                                  width: 18,
                                  height: 18,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              if (userLocation != null)
                                Marker(
                                  point: userLocation!,
                                  width: 22,
                                  height: 22,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2563EB),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 3,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x552563EB),
                                          blurRadius: 8,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.62),
                              Colors.transparent,
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      bottom: 10,
                      right: 12,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                color: Colors.amber,
                                size: 16,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '$displayCount puntos en monitoreo vial',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(
                                  Icons.map_outlined,
                                  size: 13,
                                  color: AppTheme.primaryDarkBlue,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Ver mapa en vivo',
                                  style: TextStyle(
                                    color: AppTheme.primaryDarkBlue,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentCard({
    required String folio,
    required Widget statusBadge,
    required String title,
    required String location,
    required String timeAgo,
    required String imageUrl,
    required double progressRatio,
    required Color progressBarColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Fila superior: Folio y Badge de estatus
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Folio: $folio',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.slateDark,
                      ),
                    ),
                  ),
                  statusBadge,
                ],
              ),
              const SizedBox(height: 12),

              // Contenido: Foto y Detalles
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      imageUrl,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 64,
                        height: 64,
                        color: const Color(0xFFF1F5F9),
                        child: const Icon(Icons.broken_image, color: AppTheme.slateMuted),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.slateDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 13, color: AppTheme.slateMuted),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.slateMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.access_time, size: 13, color: AppTheme.slateMuted),
                            const SizedBox(width: 4),
                            Text(
                              timeAgo,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.slateMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Barra de progreso de avance
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progressRatio,
                  minHeight: 5,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor: AlwaysStoppedAnimation<Color>(progressBarColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge({
    required String label,
    required IconData icon,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
