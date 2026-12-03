import 'package:shared_preferences/shared_preferences.dart';

import '../models/citizen.dart';

/// Manejo de sesión sin persistencia local (requiere login al reiniciar).
class SessionStorage {
  static const _tokenKey = 'citizen.token';
  static const _citizenKey = 'citizen.profile';

  Future<void> save(String token, Citizen citizen) async {
    // No persistir sesión entre recargas/reinicios
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_citizenKey);
  }

  Future<String?> readToken() async {
    await clear();
    return null;
  }

  Future<Citizen?> readCitizen() async {
    return null;
  }
}
