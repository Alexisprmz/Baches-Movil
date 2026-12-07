import 'dart:async';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../providers/reports_provider.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';
import '../widgets/notifications_sheet.dart';
import 'create_report_screen.dart';
import 'history_screen.dart';
import 'home_tab.dart';
import 'profile_screen.dart';
import 'report_detail_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _currentIndex = 0;
  Timer? _refreshTimer;
  CitizenReportsProvider? _reportsProvider;
  final _locationService = LocationService();
  LatLng? _userLocation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final reports = context.read<CitizenReportsProvider>();
      _reportsProvider = reports;
      reports.addListener(_onReportsChanged);
      reports.reset();
      reports.load();
      reports.loadAllMapReports();
      _loadUserLocation();
    });
    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent != true) return;
      final provider = context.read<CitizenReportsProvider>();
      provider.refresh();
      provider.loadAllMapReports();
    });
  }

  Future<void> _loadUserLocation() async {
    try {
      final pos = await _locationService.getCurrentPosition();
      if (!mounted) return;
      setState(() => _userLocation = LatLng(pos.latitude, pos.longitude));
    } catch (_) {
      // Mantiene centro por defecto si el usuario rechaza ubicación
    }
  }

  void _onReportsChanged() {
    if (!mounted) return;
    final alert = _reportsProvider?.consumeLatestAlert();
    if (alert == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      if (messenger == null) return;
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${alert.title}\n${alert.body}',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            dismissDirection: DismissDirection.horizontal,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 4),
          ),
        );
    });
  }

  @override
  void dispose() {
    _reportsProvider?.removeListener(_onReportsChanged);
    _refreshTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refresh();
    }
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    await context.read<CitizenReportsProvider>().refresh();
  }

  Future<void> _openCreateReport() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CreateReportScreen()),
    );
    await _refresh();
  }

  Future<void> _openReport(String id) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ReportDetailScreen(reportId: id)),
    );
    await _refresh();
  }

  String get _pageTitle {
    switch (_currentIndex) {
      case 0:
        return 'Inicio';
      case 1:
        return 'Mis Reportes';
      case 2:
        return 'Mi Perfil';
      default:
        return 'Inicio';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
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
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'GOBIERNO SMA',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: AppTheme.slateMuted,
                          ),
                        ),
                        Text(
                          _pageTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.slateDark,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Campana con punto rojo de notificación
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
                                onOpenReport: _openReport,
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
                    onTap: () => setState(() => _currentIndex = 2),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.5),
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
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeTab(
            onReportTap: _openReport,
            onViewAll: () => setState(() => _currentIndex = 1),
            onCreateReport: _openCreateReport,
            userLocation: _userLocation,
          ),
          HistoryScreen(
            onReportTap: _openReport,
            onCreateReport: _openCreateReport,
          ),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
        ),
        padding: const EdgeInsets.only(top: 6, bottom: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // 1. Inicio
            _buildNavItem(
              index: 0,
              icon: Icons.grid_view_rounded,
              label: 'Inicio',
              isSelected: _currentIndex == 0,
              onTap: () => setState(() => _currentIndex = 0),
            ),

            // 2. Reportar (+) Botón circular flotante azul en el centro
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

            // 3. Mis Reportes
            _buildNavItem(
              index: 1,
              icon: Icons.format_list_bulleted_rounded,
              label: 'Mis Reportes',
              isSelected: _currentIndex == 1,
              onTap: () => setState(() => _currentIndex = 1),
            ),

            // 4. Perfil
            _buildNavItem(
              index: 2,
              icon: Icons.person_outline,
              label: 'Perfil',
              isSelected: _currentIndex == 2,
              onTap: () => setState(() => _currentIndex = 2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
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
