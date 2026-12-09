import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../core/api_exception.dart';
import '../core/image_compressor.dart';
import '../models/report_enums.dart';
import '../providers/reports_provider.dart';
import '../services/location_service.dart';
import '../services/reports_service.dart';
import '../theme/app_theme.dart';
import '../widgets/error_banner.dart';
import '../widgets/map/map_tile_presets.dart';
import 'report_detail_screen.dart';

class CreateReportScreen extends StatefulWidget {
  const CreateReportScreen({super.key});

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  static const _defaultCenter = LatLng(20.9142, -100.7437);

  final _formKey = GlobalKey<FormState>();
  final _referencesController = TextEditingController();
  final _customDamageController = TextEditingController();
  final _addressController = TextEditingController(
    text: 'Toca "Usar mi ubicación actual" o selecciona en el mapa',
  );
  final _mapController = MapController();
  final _locationService = LocationService();
  final _picker = ImagePicker();

  LatLng _position = _defaultCenter;
  String _selectedDamageType = 'Bache Profundo';
  Uint8List? _photoBytes;
  String? _photoName;
  bool _locating = false;
  bool _mapReady = false;
  bool _submitting = false;
  String? _error;

  final List<({String title, String subtitle, Urgency urgency})> _damageOptions = [
    (title: 'Bache Profundo', subtitle: 'Mayor a 7 cm', urgency: Urgency.alta),
    (title: 'Hundimiento', subtitle: 'Falla estructural', urgency: Urgency.media),
    (title: 'Socavón Peligro', subtitle: 'Riesgo inminente', urgency: Urgency.alta),
    (title: 'Rejilla o Registro', subtitle: 'Drenaje expuesto', urgency: Urgency.media),
    (title: 'Otra', subtitle: 'Escribir categoría', urgency: Urgency.media),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _locateIfAlreadyPermitted());
  }

  Future<void> _locateIfAlreadyPermitted() async {
    final pos = await _locationService.getCurrentPositionIfPermitted();
    if (!mounted || pos == null) return;
    final target = LatLng(pos.latitude, pos.longitude);
    setState(() => _position = target);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _mapReady) {
        _mapController.move(target, 16.5);
      }
    });
    await _reverseGeocode(target);
  }

  @override
  void dispose() {
    _referencesController.dispose();
    _customDamageController.dispose();
    _addressController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _locateUser() async {
    setState(() {
      _locating = true;
      _error = null;
    });

    try {
      final position = await _locationService.getCurrentPosition();
      if (!mounted) return;
      final target = LatLng(position.latitude, position.longitude);
      setState(() => _position = target);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _mapReady) {
          _mapController.move(target, 16.5);
        }
      });
      await _reverseGeocode(target);
    } on LocationException catch (e) {
      if (mounted) {
        setState(() => _error = e.message);
        if (e.openAppSettings || e.openLocationSettings) {
          ScaffoldMessenger.maybeOf(context)
            ?..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                content: Text(e.message, maxLines: 3, overflow: TextOverflow.ellipsis),
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                action: SnackBarAction(
                  label: 'Abrir ajustes',
                  onPressed: () {
                    if (e.openLocationSettings) {
                      Geolocator.openLocationSettings();
                    } else {
                      Geolocator.openAppSettings();
                    }
                  },
                ),
              ),
            );
        } else {
          ScaffoldMessenger.maybeOf(context)
            ?..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                content: Text(e.message, maxLines: 3, overflow: TextOverflow.ellipsis),
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              ),
            );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)
          ?..clearSnackBars()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'No se pudo obtener la señal GPS exacta. Toca el mapa para fijar el punto.',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.fromLTRB(16, 0, 16, 16),
            ),
          );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _reverseGeocode(LatLng point) async {
    try {
      final address = await context
          .read<CitizenReportsService>()
          .reverseGeocode(point.latitude, point.longitude);
      if (!mounted) return;
      if (address != null && address.isNotEmpty) {
        setState(() {
          _addressController.text = address;
        });
      } else if (_addressController.text == 'Obteniendo ubicación actual...') {
        setState(() {
          _addressController.text =
              'Ubicación (${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)})';
        });
      }
    } catch (_) {
      // Mantiene dirección por defecto
    }
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 1280,
      );
      if (file == null) return;
      final rawBytes = await file.readAsBytes();
      if (rawBytes.isEmpty) {
        if (!mounted) return;
        setState(() => _error = 'La imagen seleccionada está vacía. Intenta con otra.');
        return;
      }
      final compressed = await compressReportPhoto(rawBytes, file.name);
      if (!mounted) return;
      setState(() {
        _photoBytes = compressed.bytes;
        _photoName = compressed.fileName;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'No se pudo obtener la imagen seleccionada.');
    }
  }

  int _totalReportsAtCurrentLocation(BuildContext context) {
    final existing = context
        .read<CitizenReportsProvider>()
        .countReportsAtLocation(
          latitude: _position.latitude,
          longitude: _position.longitude,
          address: _addressController.text.trim(),
        );
    return existing + 1;
  }

  Urgency get _currentUrgency {
    final total = _totalReportsAtCurrentLocation(context);
    if (total >= 3) return Urgency.alta;
    if (total == 2) return Urgency.media;
    return Urgency.baja;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_photoBytes == null) {
      setState(() {
        _error = 'Por favor toma o selecciona una fotografía del bache antes de enviar el reporte.';
      });
      return;
    }
    final damageCategory = _selectedDamageType == 'Otra'
        ? _customDamageController.text.trim()
        : _selectedDamageType;
    if (_selectedDamageType == 'Otra' && damageCategory.isEmpty) {
      setState(() {
        _error = 'Por favor escribe la categoría del daño.';
      });
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final refs = _referencesController.text.trim();
      final desc = refs.isNotEmpty ? '$damageCategory: $refs' : damageCategory;
      final detail = await context.read<CitizenReportsProvider>().createReport(
        description: desc,
        damageType: damageCategory,
        references: refs,
        latitude: _position.latitude,
        longitude: _position.longitude,
        urgency: _currentUrgency,
        jurisdiction: Jurisdiction.municipal,
        address: _addressController.text.trim(),
        photoBytes: _photoBytes,
        photoName: _photoName,
      );

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ReportDetailScreen(
            reportId: detail.id,
            initialDetail: detail,
            initialPhotoBytes: _photoBytes,
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _submitting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudo enviar el reporte. Intenta de nuevo.';
        _submitting = false;
      });
    }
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
            border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.arrow_back, color: AppTheme.primaryBlue, size: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Evidencia y Ubicación',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.slateDark,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      'Cancelar',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.slateMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Barra de progreso del paso 1 de 3
          Container(
            height: 4,
            width: double.infinity,
            color: const Color(0xFFE2E8F0),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.33,
              child: Container(color: AppTheme.primaryBlue),
            ),
          ),

          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
                children: [
                  // SECCIÓN 1: Evidencia Fotográfica (Obligatorio)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.photo_camera_outlined, size: 18, color: AppTheme.primaryBlue),
                          SizedBox(width: 6),
                          Text(
                            '1. Evidencia Fotográfica',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.slateDark,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Obligatorio',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.primaryBlue),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Captura el bache con buena luz, manteniendo una distancia de 1.5 a 2 metros e incluyendo la banqueta como referencia.',
                    style: TextStyle(fontSize: 12, color: AppTheme.slateMuted, height: 1.35),
                  ),
                  const SizedBox(height: 12),

                  // Caja de vista previa de foto (vacía hasta que el ciudadano tome o seleccione una foto)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: _photoBytes == null
                          ? () => _pickPhoto(ImageSource.gallery)
                          : null,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        height: 190,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          border: Border.all(
                            color: _photoBytes != null
                                ? AppTheme.primaryBlue
                                : const Color(0xFFCBD5E1),
                            width: _photoBytes != null ? 1.5 : 1.2,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: _photoBytes != null
                            ? Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.memory(_photoBytes!, fit: BoxFit.cover),
                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: InkWell(
                                      onTap: () {
                                        setState(() {
                                          _photoBytes = null;
                                          _photoName = null;
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.65),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 12,
                                    left: 12,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.92),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        children: const [
                                          Icon(
                                            Icons.check,
                                            size: 14,
                                            color: Color(0xFF10B981),
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'Evidencia adjunta',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.slateDark,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 52,
                                    height: 52,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFEFF6FF),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.add_a_photo_outlined,
                                      size: 26,
                                      color: AppTheme.primaryBlue,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'Sin fotografía seleccionada',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.slateDark,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 24),
                                    child: Text(
                                      'Toca aquí o usa los botones de abajo para tomar una foto o elegir una imagen de tu galería.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: AppTheme.slateMuted,
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Botones Tomar foto y Galería
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _pickPhoto(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_outlined, size: 17, color: Colors.white),
                          label: Text(
                            _photoBytes == null ? 'Tomar foto' : 'Cambiar foto',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryBlue,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickPhoto(ImageSource.gallery),
                          icon: const Icon(Icons.image_outlined, size: 17, color: AppTheme.slateDark),
                          label: const Text(
                            'Galería',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.slateDark),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFEFF6FF),
                            side: const BorderSide(color: Color(0xFFBFDBFE)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // SECCIÓN 2: Ubicación Georreferenciada (GPS Activo ±3m)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.location_on_outlined, size: 18, color: AppTheme.primaryBlue),
                          SizedBox(width: 6),
                          Text(
                            '2. Ubicación Georreferenciada',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.slateDark,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.my_location, size: 11, color: AppTheme.primaryBlue),
                            SizedBox(width: 4),
                            Text(
                              'GPS Activo (±3m)',
                              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppTheme.primaryBlue),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Botón "Usar mi ubicación actual"
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _locating ? null : _locateUser,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: const Color(0xFFEFF6FF),
                        foregroundColor: AppTheme.primaryBlue,
                        side: const BorderSide(color: Color(0xFFBFDBFE), width: 1.2),
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: _locating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryBlue),
                            )
                          : const Icon(Icons.location_on, size: 18, color: AppTheme.primaryBlue),
                      label: Text(
                        _locating ? 'Obteniendo ubicación...' : 'Usar mi ubicación actual',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Mapa interactivo
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      height: 185,
                      child: Stack(
                        children: [
                          FlutterMap(
                            mapController: _mapController,
                            options: MapOptions(
                              initialCenter: _position,
                              initialZoom: 16.5,
                              onMapReady: () {
                                _mapReady = true;
                                _mapController.move(_position, 16.5);
                              },
                              onTap: (_, point) {
                                setState(() => _position = point);
                                _reverseGeocode(point);
                              },
                            ),
                            children: [
                              CitizenMapStyle.roadmap.buildTileLayer(),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    point: _position,
                                    width: 44,
                                    height: 44,
                                    alignment: Alignment.topCenter,
                                    child: const Icon(
                                      Icons.location_on,
                                      color: AppTheme.primaryBlue,
                                      size: 42,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Positioned(
                            top: 10,
                            left: 10,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.95),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(
                                    onTap: () {
                                      if (!_mapReady) return;
                                      final cam = _mapController.camera;
                                      _mapController.move(cam.center, (cam.zoom + 1).clamp(4.0, 18.0));
                                    },
                                    child: const SizedBox(
                                      width: 30,
                                      height: 30,
                                      child: Icon(Icons.add, size: 18, color: AppTheme.slateDark),
                                    ),
                                  ),
                                  const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),
                                  InkWell(
                                    onTap: () {
                                      if (!_mapReady) return;
                                      final cam = _mapController.camera;
                                      _mapController.move(cam.center, (cam.zoom - 1).clamp(4.0, 18.0));
                                    },
                                    child: const SizedBox(
                                      width: 30,
                                      height: 30,
                                      child: Icon(Icons.remove, size: 18, color: AppTheme.slateDark),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 10,
                            left: 16,
                            right: 16,
                            child: IgnorePointer(
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xE61E293B),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Text(
                                    'Toca el mapa para ajustar el punto exacto',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Cuadro Celeste de Dirección Detectada
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFDBEAFE)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on, color: AppTheme.primaryBlue, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Dirección aproximada detectada:',
                                style: TextStyle(fontSize: 11, color: AppTheme.slateMuted),
                              ),
                              const SizedBox(height: 2),
                                Text(
                                  _addressController.text.split(',').first.trim(),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.slateDark,
                                  ),
                                ),
                                Text(
                                  _addressController.text.contains(',')
                                      ? _addressController.text.substring(_addressController.text.indexOf(',') + 1).trim()
                                      : 'Ubicación detectada por GPS',
                                  style: const TextStyle(fontSize: 11.5, color: AppTheme.slateMedium),
                                ),
                              const SizedBox(height: 4),
                              Text(
                                'Coord: ${_position.latitude.toStringAsFixed(4)}° N, ${_position.longitude.toStringAsFixed(4)}° W',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.slateMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // SECCIÓN 3: Clasificación del Daño (Selecciona uno)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.warning_amber_rounded, size: 18, color: Color(0xFFEA580C)),
                          SizedBox(width: 6),
                          Text(
                            '3. Clasificación del Daño',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.slateDark,
                            ),
                          ),
                        ],
                      ),
                      const Text(
                        'Selecciona uno',
                        style: TextStyle(fontSize: 11.5, color: AppTheme.slateMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 4 Radio Cards (Grid 2x2)
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 2.1,
                    children: _damageOptions.map((opt) {
                      final isSelected = _selectedDamageType == opt.title;
                      return InkWell(
                        onTap: () => setState(() => _selectedDamageType = opt.title),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? AppTheme.primaryBlue : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? AppTheme.primaryBlue : const Color(0xFFE2E8F0),
                              width: 1.4,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                                size: 18,
                                color: isSelected ? Colors.white : AppTheme.slateMuted,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      opt.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: isSelected ? Colors.white : AppTheme.slateDark,
                                      ),
                                    ),
                                    Text(
                                      opt.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: isSelected ? Colors.white70 : AppTheme.slateMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  if (_selectedDamageType == 'Otra') ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _customDamageController,
                      textCapitalization: TextCapitalization.sentences,
                      maxLength: 60,
                      decoration: InputDecoration(
                        labelText: 'Especifica la categoría',
                        hintText: 'Ej. Tapa rota, adoquín suelto, grieta...',
                        counterText: '',
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: const Icon(
                          Icons.edit_note,
                          color: AppTheme.primaryBlue,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),

                  // Banner de Prioridad Calculada por Recurrencia en Ubicación (3+ reportes = Urgente)
                  Builder(
                    builder: (context) {
                      final existing = context
                          .watch<CitizenReportsProvider>()
                          .countReportsAtLocation(
                            latitude: _position.latitude,
                            longitude: _position.longitude,
                            address: _addressController.text.trim(),
                          );
                      final totalAtLocation = existing + 1;
                      final isUrgent = totalAtLocation >= 3;
                      final isMedium = totalAtLocation == 2;

                      final bg = isUrgent
                          ? const Color(0xFFFEF2F2)
                          : isMedium
                          ? const Color(0xFFFFF7ED)
                          : const Color(0xFFEFF6FF);
                      final border = isUrgent
                          ? const Color(0xFFFECACA)
                          : isMedium
                          ? const Color(0xFFFFEDD5)
                          : const Color(0xFFBFDBFE);
                      final fg = isUrgent
                          ? const Color(0xFFB91C1C)
                          : isMedium
                          ? const Color(0xFF9A3412)
                          : AppTheme.primaryDarkBlue;
                      final label = isUrgent
                          ? 'URGENTE ($totalAtLocation reportes en esta ubicación)'
                          : isMedium
                          ? 'MEDIA (2 reportes aquí · Urgente al 3er reporte)'
                          : 'BAJA (1er reporte aquí · Urgente con 3 o más reportes)';

                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: border),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isUrgent
                                  ? Icons.warning_amber_rounded
                                  : Icons.info_outline,
                              size: 18,
                              color: fg,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: TextStyle(fontSize: 11.5, color: fg),
                                  children: [
                                    const TextSpan(text: 'Prioridad por ubicación: '),
                                    TextSpan(
                                      text: label,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // SECCIÓN 4: Referencias adicionales (Opcional)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.notes, size: 18, color: AppTheme.primaryBlue),
                          SizedBox(width: 6),
                          Text(
                            '4. Referencias adicionales',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.slateDark,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Opcional',
                          style: TextStyle(fontSize: 11, color: AppTheme.slateMuted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _referencesController,
                    maxLines: 3,
                    style: const TextStyle(fontSize: 13.5),
                    decoration: const InputDecoration(
                      hintText: 'Añade referencias o detalles (ej. frente a la tienda de abarrotes, en sentido hacia libramiento)...',
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Tarjeta informativa de folio oficial
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFDBEAFE)),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.verified_outlined, size: 18, color: AppTheme.primaryBlue),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Tu reporte genera un folio oficial rastreable por la Dirección de Obras Públicas de San Miguel de Allende.',
                            style: TextStyle(fontSize: 11.5, color: AppTheme.slateMedium, height: 1.35),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    ErrorBanner(message: _error!),
                  ],
                  const SizedBox(height: 20),

                  // Botón Azul Principal: Continuar y Revisar Reporte ->
                  FilledButton(
                    onPressed: _submitting ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Text(
                                'Continuar y Revisar Reporte',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward, size: 18),
                            ],
                          ),
                  ),
                  const SizedBox(height: 14),

                  // Nota de seguridad al pie
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.lock_outline, size: 13, color: AppTheme.slateMuted),
                      SizedBox(width: 4),
                      Text(
                        'Folio protegido con validación ciudadana',
                        style: TextStyle(fontSize: 11, color: AppTheme.slateMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
