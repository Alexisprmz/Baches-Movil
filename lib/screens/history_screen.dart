import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/report.dart';
import '../models/report_enums.dart';
import '../providers/reports_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/live_road_map_sheet.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.onReportTap,
    this.onCreateReport,
  });

  final ValueChanged<String> onReportTap;
  final VoidCallback? onCreateReport;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _selectedFilterIndex = 0; // 0: Todos, 1: En proceso, 2: Concluidos
  Urgency? _urgencyFilter;

  void _openFilterOptions(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.tune, color: AppTheme.primaryBlue, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'Opciones de Seguimiento Vial',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.slateDark,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _urgencyFilter = null;
                          _selectedFilterIndex = 0;
                        });
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Limpiar'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'FILTRAR POR URGENCIA',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: AppTheme.slateMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Todas'),
                      selected: _urgencyFilter == null,
                      onSelected: (_) {
                        setState(() => _urgencyFilter = null);
                        Navigator.of(ctx).pop();
                      },
                    ),
                    ChoiceChip(
                      label: const Text('Urgente (3+ reportes)'),
                      selected: _urgencyFilter == Urgency.alta,
                      onSelected: (_) {
                        setState(() => _urgencyFilter = Urgency.alta);
                        Navigator.of(ctx).pop();
                      },
                    ),
                    ChoiceChip(
                      label: const Text('Urgencia Media (2)'),
                      selected: _urgencyFilter == Urgency.media,
                      onSelected: (_) {
                        setState(() => _urgencyFilter = Urgency.media);
                        Navigator.of(ctx).pop();
                      },
                    ),
                    ChoiceChip(
                      label: const Text('Urgencia Baja (1)'),
                      selected: _urgencyFilter == Urgency.baja,
                      onSelected: (_) {
                        setState(() => _urgencyFilter = Urgency.baja);
                        Navigator.of(ctx).pop();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      showLiveRoadMapSheet(
                        context,
                        onOpenReport: widget.onReportTap,
                      );
                    },
                    icon: const Icon(Icons.map_outlined, size: 18),
                    label: const Text('Abrir Mapa Vial en Vivo'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final reportsProvider = context.watch<CitizenReportsProvider>();
    final allReports = reportsProvider.reports;

    // Métricas reales del ciudadano actual
    final int countTotal = allReports.length;
    final int countInProcess = allReports.where((r) => r.status != ReportStatus.reparado).length;
    final int countCompleted = allReports.where((r) => r.status == ReportStatus.reparado).length;

    // Filtrado por urgencia y pestaña
    final filteredReports = allReports.where((r) {
      if (_selectedFilterIndex == 1 && r.status == ReportStatus.reparado) {
        return false;
      }
      if (_selectedFilterIndex == 2 && r.status != ReportStatus.reparado) {
        return false;
      }
      if (_urgencyFilter != null && r.urgency != _urgencyFilter) {
        return false;
      }
      return true;
    }).toList();

    return RefreshIndicator(
      onRefresh: () => context.read<CitizenReportsProvider>().refresh(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 40),
        children: [
          // 1. Título y Subtítulo
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'ATENCIÓN CIUDADANA SMA',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Seguimiento Vial',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.slateDark,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Mantente al tanto de la reparación de tus vialidades reportadas en San Miguel.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.slateMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => _openFilterOptions(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _urgencyFilter != null
                        ? AppTheme.primaryBlue
                        : const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFDBEAFE)),
                  ),
                  child: Icon(
                    Icons.tune,
                    color: _urgencyFilter != null
                        ? Colors.white
                        : AppTheme.primaryBlue,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 2. Counters Strip Interactivo (REGISTRADOS | EN PROCESO | CONCLUIDOS)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _selectedFilterIndex = 0),
                    child: _buildCounterItem(
                      count: '$countTotal',
                      label: 'REGISTRADOS',
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ),
                Container(width: 1, height: 32, color: const Color(0xFFE2E8F0)),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _selectedFilterIndex = 1),
                    child: _buildCounterItem(
                      count: '$countInProcess',
                      label: 'EN PROCESO',
                      color: const Color(0xFFEA580C),
                    ),
                  ),
                ),
                Container(width: 1, height: 32, color: const Color(0xFFE2E8F0)),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _selectedFilterIndex = 2),
                    child: _buildCounterItem(
                      count: '$countCompleted',
                      label: 'CONCLUIDOS',
                      color: const Color(0xFF10B981),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3. Filtros de Pestañas (Todos | En proceso | Concluidos)
          Row(
            children: [
              _buildFilterTab(
                index: 0,
                label: 'Todos',
                count: countTotal,
                isSelected: _selectedFilterIndex == 0,
              ),
              const SizedBox(width: 8),
              _buildFilterTab(
                index: 1,
                label: 'En proceso',
                count: countInProcess,
                isSelected: _selectedFilterIndex == 1,
              ),
              const SizedBox(width: 8),
              _buildFilterTab(
                index: 2,
                label: 'Concluidos',
                count: countCompleted,
                isSelected: _selectedFilterIndex == 2,
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 5. Lista de Reportes Detallados
          if (reportsProvider.isLoading && !reportsProvider.hasLoadedOnce) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            ),
          ] else if (filteredReports.isEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEFF6FF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.assignment_outlined,
                      color: AppTheme.primaryBlue,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    allReports.isEmpty
                        ? 'Aún no tienes reportes'
                        : 'No hay reportes con este filtro',
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.slateDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    allReports.isEmpty
                        ? 'Cuando crees un reporte de bache o daño vial, aparecerá aquí para darle seguimiento en tiempo real.'
                        : 'Prueba cambiando de pestaña o limpiando el filtro de urgencia.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.slateMuted,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ] else ...[
            for (int i = 0; i < filteredReports.length; i++) ...[
              _buildDynamicReportCard(filteredReports[i], i),
              const SizedBox(height: 16),
            ],
          ],

          const SizedBox(height: 10),

          // Botón Sticky Azul: Reportar Nuevo Baches o Daño Vial
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: widget.onCreateReport,
              icon: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 20),
              label: const Text(
                'Reportar Nuevo Baches o Daño Vial',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCounterItem({
    required String count,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          count,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: color,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
            color: AppTheme.slateMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterTab({
    required int index,
    required String label,
    required int count,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () => setState(() => _selectedFilterIndex = index),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlue : const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primaryBlue : const Color(0xFFDBEAFE),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : AppTheme.slateMedium,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.25)
                    : const Color(0xFFDBEAFE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? Colors.white : AppTheme.primaryBlue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicReportCard(CitizenReportListItem report, int index) {
    if (report.status == ReportStatus.enReparacion ||
        report.status == ReportStatus.enRevision) {
      return _buildSampleCard1(
        report: report,
        onTap: () => widget.onReportTap(report.id),
      );
    }
    if (report.status == ReportStatus.reparado) {
      return _buildSampleCard2(
        report: report,
        onTap: () => widget.onReportTap(report.id),
      );
    }
    return _buildSampleCard3(
      report: report,
      onTap: () => widget.onReportTap(report.id),
    );
  }

  // Tarjeta 1: #REP-SMA-0891 (En Cuadrilla / Intervención / Revisión)
  Widget _buildSampleCard1({CitizenReportListItem? report, required VoidCallback onTap}) {
    final folio = report?.displayFolio ?? '#REP-SMA-0891';
    final address = report?.address ?? 'Calle Cardón #64, Palmita de Landeta';
    final desc = report?.description ?? 'Bache profundo en arroyo vehicular';
    final dateFmt = DateFormat('dd/MM/yyyy HH:mm');
    final timeLabel = report != null
        ? '● ${dateFmt.format(report.updatedAt)}'
        : '● Hace 2 horas';
    final isAssignedCrew = report?.status == ReportStatus.enReparacion ||
        (report?.assignedCrew != null && report!.assignedCrew!.isNotEmpty);
    final crewName = (report?.assignedCrew != null && report!.assignedCrew!.isNotEmpty)
        ? report.assignedCrew!
        : 'Cuadrilla de Obras Públicas SMA';
    final stepNum = report?.progressStep ?? (isAssignedCrew ? 3 : 2);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Fila superior: Folio y Fecha
            Row(
              children: [
                Text(
                  folio,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  timeLabel,
                  style: const TextStyle(fontSize: 12, color: AppTheme.slateMuted),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Título y Dirección
            Text(
              desc,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.slateDark,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 14, color: AppTheme.slateMuted),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5, color: AppTheme.slateMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Foto y Cuadro En Intervención
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Miniatura con badge 1 foto
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    children: [
                      Image.network(
                        report?.photoUrl ?? 'https://images.unsplash.com/photo-1515162816999-a0c47dc192f7?w=200&fit=crop&q=80',
                        width: 84,
                        height: 84,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 84,
                          height: 84,
                          color: const Color(0xFFF1F5F9),
                          child: const Icon(Icons.broken_image, color: AppTheme.slateMuted),
                        ),
                      ),
                      Positioned(
                        bottom: 4,
                        left: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: const [
                              Icon(Icons.photo_camera, size: 10, color: Colors.white),
                              SizedBox(width: 3),
                              Text(
                                '1 foto',
                                style: TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Cuadro celeste de intervención
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.circle, size: 8, color: Color(0xFFEA580C)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                isAssignedCrew
                                    ? 'En Intervención / Cuadrilla en sitio'
                                    : 'En Revisión Técnica',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.slateDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isAssignedCrew
                              ? '$crewName asignada para reparación en sitio.'
                              : 'Dirección de Obras Públicas evaluando reporte para despacho de cuadrilla.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: AppTheme.slateMedium),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isAssignedCrew
                              ? 'Cuadrilla: $crewName'
                              : 'Pendiente de asignación de cuadrilla',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryDarkBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Avance de Gestión
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Avance de Gestión',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.slateDark,
                  ),
                ),
                Text(
                  'Paso $stepNum de 4',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Tracker de 4 pasos con iconos y líneas
            _buildProgressTracker(step: stepNum),
            const SizedBox(height: 16),

            // Botones de acción: Bitácora y Ubicación
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onTap,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.menu_book_outlined, size: 16, color: AppTheme.slateDark),
                        SizedBox(width: 6),
                        Text(
                          'Ver Bitácora de Obra',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.slateDark),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () {
                    showLiveRoadMapSheet(
                      context,
                      onOpenReport: widget.onReportTap,
                      initialReport: report,
                    );
                  },
                  icon: const Icon(Icons.near_me_outlined, size: 16, color: Colors.white),
                  label: const Text(
                    'Ubicación',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Tarjeta 2: #REP-SMA-0830 (Finalizado / Reparado con Mezcla Asfáltica)
  Widget _buildSampleCard2({CitizenReportListItem? report, required VoidCallback onTap}) {
    final folio = report?.displayFolio ?? '#REP-SMA-0830';
    final address = report?.address ?? 'Calle Hidalgo #65, Zona Centro';
    final desc = report?.description ?? 'Socavón peatonal';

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
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    folio,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.primaryBlue),
                  ),
                  const SizedBox(width: 8),
                  const Text('● Finalizado', style: TextStyle(fontSize: 12, color: Color(0xFF10B981), fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                desc,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.slateDark),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: AppTheme.slateMuted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(address, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: AppTheme.slateMuted)),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      report?.photoUrl ?? 'https://images.unsplash.com/photo-1578916171728-46686eac8d58?w=200&fit=crop&q=80',
                      width: 84,
                      height: 84,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.check_circle, size: 14, color: Color(0xFF10B981)),
                              SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Reparado con Mezcla Asfáltica',
                                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppTheme.slateDark),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            report?.assignedCrew != null && report!.assignedCrew!.isNotEmpty
                                ? 'Reparación concluida por ${report.assignedCrew}.'
                                : 'Trabajo auditado con pruebas de compactación dinámica aprobadas.',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, color: AppTheme.slateMedium),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            report != null
                                ? 'Concluido el ${DateFormat('dd/MM/yyyy HH:mm').format(report.updatedAt)}'
                                : 'Concluido recientemente',
                            style: const TextStyle(fontSize: 10.5, color: AppTheme.slateMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              const Text(
                'Garantía municipal activa (6 meses)',
                style: TextStyle(fontSize: 11, color: AppTheme.slateMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Tarjeta 3: #REP-SMA-0810 (Nuevo / En Validación Técnica)
  Widget _buildSampleCard3({CitizenReportListItem? report, required VoidCallback onTap}) {
    final folio = report?.displayFolio ?? '#REP-SMA-0810';
    final address = report?.address ?? 'Av. Independencia #52, San Rafael';
    final desc = report?.description ?? 'Hundimiento severo';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(folio, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.primaryBlue)),
                    const SizedBox(width: 8),
                    Text(
                      report != null
                          ? '● ${DateFormat('dd/MM/yyyy HH:mm').format(report.createdAt)}'
                          : '● Reciente',
                      style: const TextStyle(fontSize: 12, color: AppTheme.slateMuted),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: report?.urgency == Urgency.alta
                        ? const Color(0xFFFEE2E2)
                        : report?.urgency == Urgency.media
                        ? const Color(0xFFFEF3C7)
                        : const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    report?.urgency == Urgency.alta
                        ? 'Urgente (3+)'
                        : report?.urgency == Urgency.media
                        ? 'Prioridad Media'
                        : 'Prioridad Baja',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: report?.urgency == Urgency.alta
                          ? const Color(0xFFB91C1C)
                          : report?.urgency == Urgency.media
                          ? const Color(0xFFB45309)
                          : AppTheme.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(desc, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.slateDark)),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 14, color: AppTheme.slateMuted),
                const SizedBox(width: 4),
                Expanded(child: Text(address, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: AppTheme.slateMuted))),
              ],
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.assignment_outlined, size: 15, color: AppTheme.primaryBlue),
                      SizedBox(width: 6),
                      Text(
                        'Nuevo / En Validación Técnica',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.slateDark),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Técnico asignado para inspección topográfica preliminar.',
                    style: TextStyle(fontSize: 11.5, color: AppTheme.slateMedium),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.access_time, size: 13, color: AppTheme.slateMuted),
                          SizedBox(width: 4),
                          Text('Respuesta esperada: 24 hrs', style: TextStyle(fontSize: 11, color: AppTheme.slateMuted)),
                        ],
                      ),
                      InkWell(
                        onTap: onTap,
                        child: const Text(
                          'Detalles >',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.primaryBlue),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressTracker({required int step}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildStepNode(label: 'Reporte', isDone: step >= 1, isActive: step == 1, isWorker: false),
        Expanded(child: Container(height: 2, color: step >= 2 ? AppTheme.primaryBlue : const Color(0xFFE2E8F0))),
        _buildStepNode(label: 'Inspección', isDone: step >= 2, isActive: step == 2, isWorker: false),
        Expanded(child: Container(height: 2, color: step >= 3 ? AppTheme.primaryBlue : const Color(0xFFE2E8F0))),
        _buildStepNode(label: 'Cuadrilla', isDone: step >= 4, isActive: step == 3, isWorker: true),
        Expanded(child: Container(height: 2, color: step >= 4 ? const Color(0xFF10B981) : const Color(0xFFE2E8F0))),
        _buildStepNode(label: 'Listo', isDone: step >= 4, isActive: step == 4, isWorker: false),
      ],
    );
  }

  Widget _buildStepNode({
    required String label,
    required bool isDone,
    required bool isActive,
    required bool isWorker,
  }) {
    Widget iconWidget;
    if (isActive && isWorker) {
      iconWidget = Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: Color(0xFFFEF3C7),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.engineering, size: 16, color: Color(0xFFB45309)),
      );
    } else if (isDone) {
      iconWidget = Container(
        width: 24,
        height: 24,
        decoration: const BoxDecoration(
          color: AppTheme.primaryBlue,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check, size: 14, color: Colors.white),
      );
    } else {
      iconWidget = Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFCBD5E1)),
        ),
        child: const Icon(Icons.check, size: 14, color: Color(0xFFCBD5E1)),
      );
    }

    return Column(
      children: [
        iconWidget,
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: (isActive || isDone) ? FontWeight.w700 : FontWeight.w500,
            color: isActive
                ? (isWorker ? const Color(0xFFB45309) : AppTheme.primaryBlue)
                : (isDone ? AppTheme.slateDark : AppTheme.slateMuted),
          ),
        ),
      ],
    );
  }
}
