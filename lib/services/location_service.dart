import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:geolocator/geolocator.dart';

/// Servicio de geolocalización del dispositivo.
class LocationService {
  /// Obtiene la ubicación actual sin solicitar permiso (solo si ya fue concedido).
  Future<Position?> getCurrentPositionIfPermitted() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return null;
      }
      return await _getPrecisePosition();
    } catch (_) {
      return null;
    }
  }

  Future<Position> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationException(
        'Activa el GPS o servicio de ubicación de tu dispositivo.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const LocationException(
        'Se necesita permiso de ubicación para registrar el bache.',
      );
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        'El permiso de ubicación fue bloqueado. Habilítalo en los ajustes del dispositivo.',
      );
    }

    return _getPrecisePosition();
  }

  Future<Position> _getPrecisePosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          timeLimit: Duration(seconds: 12),
        ),
      );
    } catch (_) {
      try {
        return await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 6),
          ),
        );
      } catch (_) {
        if (!kIsWeb) {
          try {
            final last = await Geolocator.getLastKnownPosition();
            if (last != null) return last;
          } catch (_) {}
        }
        return Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 5),
          ),
        );
      }
    }
  }
}

class LocationException implements Exception {
  const LocationException(this.message);

  final String message;

  @override
  String toString() => message;
}
