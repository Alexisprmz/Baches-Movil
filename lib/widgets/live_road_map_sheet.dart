import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/report.dart';
import '../models/report_enums.dart';
import '../providers/reports_provider.dart';
import '../theme/app_theme.dart';
import 'map/map_tile_presets.dart';

void showLiveRoadMapSheet(
  BuildContext context, {
  required ValueChanged<String> onOpenReport,
  CitizenReportListItem? initialReport,
  LatLng? userLocation,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _LiveRoadMapSheet(
      onOpenReport: onOpenReport,
      initialReport: initialReport,
      userLocation: userLocation,
    ),
  );
}

class _LiveRoadMapSheet extends StatefulWidget {
  const _LiveRoadMapSheet({
    required this.onOpenReport,
    this.initialReport,
    this.userLocation,
  });

  final ValueChanged<String> onOpenReport;
  final CitizenReportListItem? initialReport;
  final LatLng? userLocation;

  @override
  State<_LiveRoadMapSheet> createState() => _LiveRoadMapSheetState();
}

class _LiveRoadMapSheetState extends State<_LiveRoadMapSheet> {
  static const _smaCenter = LatLng(20.9144, -100.7439);
  static final _dateFormat = DateFormat('dd/MM/yyyy HH:mm');

  final MapController _mapController = MapController();
  int _filterIndex = 0; // 0: Todos, 1: En obra/revisión, 2: Urgentes (3+), 3: Reparados
  CitizenReportListItem? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialReport;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CitizenReportsProvider>().loadAllMapReports();
      }
    });
  }

  List<CitizenReportListItem> _filtered(List<CitizenReportListItem> all) {
    switch (_filterIndex) {
      case 1:
        return all
            .where(
              (r) =>
                  r.status == ReportStatus.enReparacion ||
                  r.status == ReportStatus.enRevision,
            )
            .toList();
      case 2:
        return all.where((r) => r.urgency == Urgency.alta).toList();
      case 3:
        return all.where((r) => r.status == ReportStatus.reparado).toList();
      default:
        return all;
    }
  }

  Color _markerColor(CitizenReportListItem r) {
    if (r.status == ReportStatus.reparado) return const Color(0xFF16A34A);
    if (r.urgency == Urgency.alta) return const Color(0xFFDC2626);
    if (r.status == ReportStatus.enReparacion ||
        r.status == ReportStatus.enRevision) {
      return const Color(0xFFEA580C);
    }
    return AppTheme.primaryBlue;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CitizenReportsProvider>();
    final all = provider.allMapReports.isNotEmpty
        ? provider.allMapReports
        : provider.reports;
    final filtered = _filtered(all);
    final selected = _selected ?? (filtered.isNotEmpty ? filtered.first : null);
    final initialCenter = widget.initialReport != null
        ? LatLng(widget.initialReport!.latitude, widget.initialReport!.longitude)
        : (widget.userLocation ??
              (selected != null
                  ? LatLng(selected.latitude, selected.longitude)
                  : _smaCenter));

    return Container(
      height: MediaQuery.of(context).size.height * 0.86,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 12, 10),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.traffic,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Mapa Vial en Vivo · SMA',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.slateDark,
                        ),
                      ),
                      Text(
                        'Monitoreo de obras, cuadrillas y reportes ciudadanos',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.slateMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: AppTheme.slateMuted),
                ),
              ],
            ),
          ),

          // Filtros del mapa en vivo
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                _buildFilterChip(0, 'Todos (${all.length})'),
                const SizedBox(width: 8),
                _buildFilterChip(
                  1,
                  'En Obra / Revisión (${all.where((r) => r.status == ReportStatus.enReparacion || r.status == ReportStatus.enRevision).length})',
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  2,
                  'Urgentes 3+ (${all.where((r) => r.urgency == Urgency.alta).length})',
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  3,
                  'Reparados (${all.where((r) => r.status == ReportStatus.reparado).length})',
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Mapa interactivo
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: initialCenter,
                    initialZoom: widget.initialReport != null ? 16 : 14.2,
                  ),
                  children: [
                    CitizenMapStyle.roadmap.buildTileLayer(),
                    MarkerLayer(
                      markers: filtered.map((report) {
                        final isSelected = selected?.id == report.id;
                        final color = _markerColor(report);
                        return Marker(
                          point: LatLng(report.latitude, report.longitude),
                          width: isSelected ? 48 : 38,
                          height: isSelected ? 48 : 38,
                          child: GestureDetector(
                            onTap: () {
                              setState(() => _selected = report);
                              _mapController.move(
                                LatLng(report.latitude, report.longitude),
                                15.8,
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: isSelected ? 3 : 2,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x33000000),
                                    blurRadius: 6,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Icon(
                                report.status == ReportStatus.reparado
                                    ? Icons.check
                                    : report.urgency == Urgency.alta
                                    ? Icons.priority_high
                                    : Icons.construction,
                                color: Colors.white,
                                size: isSelected ? 22 : 17,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    if (widget.userLocation != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: widget.userLocation!,
                            width: 26,
                            height: 26,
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
                                    blurRadius: 10,
                                    spreadRadius: 3,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),

                // Leyenda flotante arriba
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _legendDot(const Color(0xFFDC2626), 'Urgente (3+)'),
                        const SizedBox(width: 10),
                        _legendDot(const Color(0xFFEA580C), 'En Obra'),
                        const SizedBox(width: 10),
                        _legendDot(const Color(0xFF16A34A), 'Reparado'),
                      ],
                    ),
                  ),
                ),

                // Tarjeta inferior del reporte seleccionado en el mapa
                if (selected != null)
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 16,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1F000000),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  selected.displayFolio,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.primaryBlue,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: _markerColor(
                                    selected,
                                  ).withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  selected.status.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: _markerColor(selected),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _dateFormat.format(selected.updatedAt),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.slateMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            selected.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.slateDark,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 14,
                                color: AppTheme.slateMuted,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  (selected.address != null &&
                                          selected.address!.trim().isNotEmpty)
                                      ? selected.address!
                                      : 'Ubicación registrada por GPS',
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
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () {
                                Navigator.of(context).pop();
                                widget.onOpenReport(selected.id);
                              },
                              icon: const Icon(
                                Icons.open_in_new,
                                size: 16,
                                color: Colors.white,
                              ),
                              label: const Text(
                                'Ver Expediente y Seguimiento Vial',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.primaryBlue,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(int index, String label) {
    final isSelected = _filterIndex == index;
    return InkWell(
      onTap: () => setState(() {
        _filterIndex = index;
        _selected = null;
      }),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlue : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : AppTheme.slateDark,
          ),
        ),
      ),
    );
  }

  Widget _legendDot(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: AppTheme.slateDark,
          ),
        ),
      ],
    );
  }
}
