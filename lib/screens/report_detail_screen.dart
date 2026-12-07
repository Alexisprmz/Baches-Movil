import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../core/api_exception.dart';
import '../models/report.dart';
import '../models/report_enums.dart';
import '../providers/reports_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/error_banner.dart';
import '../widgets/map/map_tile_presets.dart';
import '../widgets/notifications_sheet.dart';
import 'create_report_screen.dart';

class ReportDetailScreen extends StatefulWidget {
  const ReportDetailScreen({
    super.key,
    required this.reportId,
    this.initialDetail,
    this.initialPhotoBytes,
  });

  final String reportId;
  final CitizenReportDetail? initialDetail;
  final Uint8List? initialPhotoBytes;

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen>
    with WidgetsBindingObserver {
  static final _dateFormat = DateFormat('dd/MM/yyyy HH:mm');
  static const _fallbackPotholeImage =
      'https://images.unsplash.com/photo-1515162816999-a0c47dc192f7?w=800&fit=crop&q=80';

  CitizenReportDetail? _detail;
  bool _loading = true;
  bool _refreshing = false;
  String? _error;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _detail = widget.initialDetail;
    _loading = _detail == null;
    if (_detail == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
    _refreshTimer = Timer.periodic(const Duration(seconds: 12), (_) {
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent != true) return;
      _load(silent: true);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _load(silent: true);
    }
  }

  Future<void> _load({bool silent = false}) async {
    if (_refreshing) return;
    _refreshing = true;

    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final detail = await context.read<CitizenReportsProvider>().fetchDetail(
        widget.reportId,
      );
      if (!mounted) return;

      final previousStatus = _detail?.status;
      setState(() {
        _detail = detail;
        _loading = false;
        _error = null;
      });

      if (silent && previousStatus != null && previousStatus != detail.status) {
        ScaffoldMessenger.maybeOf(context)
          ?..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'El estatus cambió a ${detail.status.label}.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      if (!silent || _detail == null) {
        setState(() {
          _error = error.message;
          _loading = false;
        });
      }
    } catch (_) {
      if (!mounted) return;
      if (!silent || _detail == null) {
        setState(() {
          _error = 'No se pudo cargar el reporte.';
          _loading = false;
        });
      }
    } finally {
      _refreshing = false;
    }
  }

  void _openCreateReport() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const CreateReportScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  // Logo / Escudo SMA
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      'assets/images/logo.jpg',
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'GOBIERNO SMA',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: AppTheme.slateMuted,
                        ),
                      ),
                      Text(
                        'Mis Reportes',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.slateDark,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),

                  // Campana de notificaciones
                  Builder(
                    builder: (context) {
                      final unread = context
                          .watch<CitizenReportsProvider>()
                          .unreadNotificationsCount;
                      return Stack(
                        children: [
                          IconButton(
                            tooltip: 'Notificaciones',
                            icon: const Icon(
                              Icons.notifications_none,
                              color: AppTheme.slateDark,
                              size: 24,
                            ),
                            onPressed: () {
                              showCitizenNotificationsSheet(
                                context,
                                onOpenReport: (id) {
                                  if (id == widget.reportId) return;
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          ReportDetailScreen(reportId: id),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                          if (unread > 0)
                            Positioned(
                              top: 10,
                              right: 12,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEF4444),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(width: 4),

                  // Icono de perfil ciudadano
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFBFDBFE),
                          width: 1.5,
                        ),
                        color: const Color(0xFFEFF6FF),
                      ),
                      child: const Icon(
                        Icons.person,
                        color: AppTheme.primaryBlue,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final detail = _detail;
    if (detail == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ErrorBanner(
            message: _error ?? 'Reporte no disponible.',
            onRetry: () => _load(),
          ),
        ),
      );
    }

    final timeline = _timeline(detail);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Sub-header: Flecha atrás | Reporte #REP-SMA-XXXX | Botón refrescar
                _buildReportHeaderBar(detail),
                const SizedBox(height: 16),

                if (_error != null) ...[
                  ErrorBanner(message: _error!, onRetry: () => _load()),
                  const SizedBox(height: 14),
                ],

                // Tarjeta 1: Chips, título y fotografía de evidencia
                _buildSummaryCard(detail),
                const SizedBox(height: 14),

                // Tarjeta 2: Ubicación, Creado y Última actualización
                _buildInfoCard(detail),
                const SizedBox(height: 14),

                // Mapa de ubicación
                _buildMapPreview(detail),
                const SizedBox(height: 18),

                // Sección Seguimiento
                _buildTimeline(detail, timeline),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReportHeaderBar(CitizenReportDetail detail) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: () => Navigator.of(context).pop(),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x06000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back,
              color: AppTheme.slateDark,
              size: 20,
            ),
          ),
        ),
        Expanded(
          child: Text(
            'Reporte ${detail.displayFolio}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.slateDark,
              letterSpacing: -0.2,
            ),
          ),
        ),
        InkWell(
          onTap: _loading ? null : () => _load(),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x06000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.refresh,
              color: AppTheme.primaryDarkBlue,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(CitizenReportDetail detail) {
    final hasPhotoUrl =
        detail.photoUrl != null && detail.photoUrl!.trim().isNotEmpty;
    final hasLocalBytes =
        widget.initialPhotoBytes != null && widget.initialPhotoBytes!.isNotEmpty;
    final imageUrl = hasPhotoUrl ? detail.photoUrl! : _fallbackPotholeImage;

    Widget fallbackWidget() {
      if (hasLocalBytes) {
        return Image.memory(
          widget.initialPhotoBytes!,
          height: 215,
          width: double.infinity,
          fit: BoxFit.cover,
        );
      }
      return Image.network(
        _fallbackPotholeImage,
        height: 215,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          height: 180,
          alignment: Alignment.center,
          color: const Color(0xFFF1F5F9),
          child: const Icon(
            Icons.broken_image_outlined,
            color: AppTheme.slateMuted,
            size: 36,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildStatusPill(detail.status),
              _buildUrgencyPill(detail.urgency),
              _buildJurisdictionPill(detail.jurisdiction),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            detail.description,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AppTheme.slateDark,
              letterSpacing: -0.3,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: !hasPhotoUrl && hasLocalBytes
                ? Image.memory(
                    widget.initialPhotoBytes!,
                    height: 215,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Image.network(
                    imageUrl,
                    headers: const {'X-Pinggy-No-Screen': 'true'},
                    height: 215,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => fallbackWidget(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill(ReportStatus status) {
    final style = _statusPalette(status);
    return _PillBadge(
      icon: style.icon,
      label: status.label,
      backgroundColor: style.bg,
      foregroundColor: style.fg,
    );
  }

  Widget _buildUrgencyPill(Urgency urgency) {
    Color bg;
    Color fg;
    IconData icon;

    switch (urgency) {
      case Urgency.alta:
        bg = const Color(0xFFFEE2E2);
        fg = const Color(0xFFB91C1C);
        icon = Icons.warning_amber_rounded;
        break;
      case Urgency.media:
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFB45309);
        icon = Icons.error_outline;
        break;
      case Urgency.baja:
        bg = const Color(0xFFE0F2FE);
        fg = const Color(0xFF0369A1);
        icon = Icons.info_outline;
        break;
    }

    return _PillBadge(
      icon: icon,
      label: 'Urgencia ${urgency.label.toLowerCase()}',
      backgroundColor: bg,
      foregroundColor: fg,
    );
  }

  Widget _buildJurisdictionPill(Jurisdiction jurisdiction) {
    return _PillBadge(
      icon: Icons.apartment_rounded,
      label: jurisdiction.label,
      backgroundColor: const Color(0xFFE0E7FF),
      foregroundColor: const Color(0xFF3730A3),
    );
  }

  Widget _buildInfoCard(CitizenReportDetail detail) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.location_on_outlined,
            iconBg: const Color(0xFFEEF2FF),
            iconColor: const Color(0xFF1D4ED8),
            label: 'Ubicación',
            value: detail.address ?? 'Ubicación registrada por GPS',
          ),
          const SizedBox(height: 14),
          _InfoRow(
            icon: Icons.access_time,
            iconBg: const Color(0xFFF1F5F9),
            iconColor: const Color(0xFF475569),
            label: 'Creado',
            value: _dateFormat.format(detail.createdAt),
            isMonospace: true,
          ),
          const SizedBox(height: 14),
          _InfoRow(
            icon: Icons.history,
            iconBg: const Color(0xFFF1F5F9),
            iconColor: const Color(0xFF475569),
            label: 'Última actualización',
            value: _dateFormat.format(detail.updatedAt),
            isMonospace: true,
          ),
        ],
      ),
    );
  }

  Widget _buildMapPreview(CitizenReportDetail detail) {
    return Container(
      height: 205,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: _ReportMapPreview(
        latitude: detail.latitude,
        longitude: detail.longitude,
      ),
    );
  }

  Widget _buildTimeline(
    CitizenReportDetail detail,
    List<CitizenReportHistory> timeline,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Seguimiento',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppTheme.slateDark,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Se actualiza automáticamente.',
          style: TextStyle(
            fontSize: 12.5,
            color: AppTheme.slateMuted,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x06000000),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              for (var i = 0; i < timeline.length; i++) ...[
                _TimelineTile(entry: timeline[i], dateFormat: _dateFormat),
                if (i < timeline.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ],
    );
  }

  List<CitizenReportHistory> _timeline(CitizenReportDetail detail) {
    final entries = <CitizenReportHistory>[
      ...detail.history,
      CitizenReportHistory(
        status: ReportStatus.nuevo,
        text: 'Reporte registrado por el ciudadano.',
        createdAt: detail.createdAt,
      ),
    ];
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  Widget _buildBottomBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
      ),
      padding: const EdgeInsets.only(top: 6, bottom: 8),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              icon: Icons.grid_view_rounded,
              label: 'Inicio',
              isSelected: false,
              onTap: () => Navigator.of(context).pop(),
            ),
            InkWell(
              onTap: _openCreateReport,
              borderRadius: BorderRadius.circular(30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryBlue.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 26),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Reportar',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ],
              ),
            ),
            _buildNavItem(
              icon: Icons.format_list_bulleted_rounded,
              label: 'Mis Reportes',
              isSelected: true,
              onTap: () => Navigator.of(context).pop(),
            ),
            _buildNavItem(
              icon: Icons.person_outline,
              label: 'Perfil',
              isSelected: false,
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final color = isSelected ? AppTheme.primaryBlue : AppTheme.slateMuted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusStyle {
  const _StatusStyle({
    required this.bg,
    required this.fg,
    required this.icon,
  });

  final Color bg;
  final Color fg;
  final IconData icon;
}

_StatusStyle _statusPalette(ReportStatus status) {
  switch (status) {
    case ReportStatus.nuevo:
      return const _StatusStyle(
        bg: Color(0xFFE0E7FF),
        fg: Color(0xFF1D4ED8),
        icon: Icons.verified_outlined,
      );
    case ReportStatus.enRevision:
      return const _StatusStyle(
        bg: Color(0xFFFFEDD5),
        fg: Color(0xFFC2410C),
        icon: Icons.search,
      );
    case ReportStatus.enReparacion:
      return const _StatusStyle(
        bg: Color(0xFFFEF3C7),
        fg: Color(0xFFB45309),
        icon: Icons.engineering_outlined,
      );
    case ReportStatus.reparado:
      return const _StatusStyle(
        bg: Color(0xFFDCFCE7),
        fg: Color(0xFF15803D),
        icon: Icons.check_circle_outline,
      );
  }
}

class _PillBadge extends StatelessWidget {
  const _PillBadge({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foregroundColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: foregroundColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportMapPreview extends StatelessWidget {
  const _ReportMapPreview({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  @override
  Widget build(BuildContext context) {
    final point = LatLng(latitude, longitude);
    return FlutterMap(
      options: MapOptions(
        initialCenter: point,
        initialZoom: 14.5,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
        ),
      ),
      children: [
        CitizenMapStyle.roadmap.buildTileLayer(),
        MarkerLayer(
          markers: [
            Marker(
              point: point,
              width: 40,
              height: 40,
              alignment: Alignment.topCenter,
              child: const Icon(
                Icons.location_on,
                color: AppTheme.primaryBlue,
                size: 38,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
    this.isMonospace = false,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;
  final bool isMonospace;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 19, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.slateMuted,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.slateDark,
                  fontFamily: isMonospace ? 'monospace' : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({required this.entry, required this.dateFormat});

  final CitizenReportHistory entry;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    final style = _statusPalette(entry.status);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: style.bg,
              shape: BoxShape.circle,
            ),
            child: Icon(style.icon, color: style.fg, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: style.bg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        entry.status.label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: style.fg,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      dateFormat.format(entry.createdAt),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.slateMedium,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  entry.text,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.slateDark,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
