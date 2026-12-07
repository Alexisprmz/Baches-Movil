import 'package:flutter/foundation.dart';

/// Configuración estática de la aplicación.
///
/// La URL de la API puede sobreescribirse al compilar/ejecutar con:
/// `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5109`
class AppConfig {
  const AppConfig._();

  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_override.isNotEmpty) return _override;
    if (kIsWeb) {
      if (Uri.base.scheme == 'https') {
        return Uri.base.origin;
      }
      final host = Uri.base.host.isNotEmpty ? Uri.base.host : 'localhost';
      return 'http://$host:5109';
    }
    if (kReleaseMode) {
      return 'https://baches-api-ld44.onrender.com';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5109';
    }
    return 'http://localhost:5109';
  }

  static const String appName = 'Baches Ciudadano';
  static const String appVersion = 'Entrega 2';
}
