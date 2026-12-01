import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../core/api_exception.dart';
import '../core/session_storage.dart';
import '../models/citizen.dart';
import '../services/auth_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// Estado global de la sesión del ciudadano.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._client, this._authService, this._storage);

  final ApiClient _client;
  final AuthService _authService;
  final SessionStorage _storage;

  AuthStatus _status = AuthStatus.unknown;
  Citizen? _citizen;
  bool _submitting = false;
  String? _errorMessage;

  AuthStatus get status => _status;
  Citizen? get citizen => _citizen;
  bool get isSubmitting => _submitting;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  Future<void> restoreSession() async {
    final token = await _storage.readToken();
    final citizen = await _storage.readCitizen();

    if (token == null || citizen == null) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    _client.token = token;
    _citizen = citizen;
    _status = AuthStatus.authenticated;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    return _submit(() => _authService.login(email, password));
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? colonia,
  }) async {
    _submitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.register(
        fullName: fullName,
        email: email,
        password: password,
        phone: phone,
        colonia: colonia,
      );
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo completar el registro. Intenta de nuevo.';
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  Future<bool> verifyCode({
    required String email,
    required String code,
  }) async {
    return _submit(
      () => _authService.verifyCode(email: email, code: code),
    );
  }

  Future<bool> resendCode(String email) async {
    try {
      await _authService.resendCode(email);
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo reenviar el código. Intenta nuevamente.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> _submit(Future<AuthResult> Function() action) async {
    _submitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await action();
      _client.token = result.token;
      _citizen = result.citizen;
      _status = AuthStatus.authenticated;
      await _storage.save(result.token, result.citizen);
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo completar la operación. Intenta de nuevo.';
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _storage.clear();
    _client.token = null;
    _citizen = null;
    _errorMessage = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }
}
