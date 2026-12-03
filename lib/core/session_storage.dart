import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/citizen.dart';

/// Persistencia de sesión para sobrevivir recargas de página.
class SessionStorage {
  static const _tokenKey = 'citizen.token';
  static const _citizenKey = 'citizen.profile';

  Future<void> save(String token, Citizen citizen) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_citizenKey, jsonEncode(citizen.toJson()));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_citizenKey);
  }

  Future<String?> readToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<Citizen?> readCitizen() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_citizenKey);
    if (raw == null) return null;
    try {
      return Citizen.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}
