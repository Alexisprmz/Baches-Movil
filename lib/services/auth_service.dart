import '../core/api_client.dart';
import '../core/api_exception.dart';
import '../models/citizen.dart';

class AuthResult {
  const AuthResult({
    required this.token,
    required this.citizen,
  });

  final String token;
  final Citizen citizen;
}

/// Servicio de autenticación de ciudadanos contra `/api/citizen/auth`.
class AuthService {
  AuthService(this._client);

  final ApiClient _client;

  Future<AuthResult> login(String email, String password) async {
    final data = await _client.post(
      '/api/citizen/auth/login',
      body: {'email': email.trim(), 'password': password},
    );
    return _parse(data);
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? colonia,
  }) async {
    await _client.post(
      '/api/citizen/auth/register',
      body: {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'password': password,
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        if (colonia != null && colonia.trim().isNotEmpty)
          'colonia': colonia.trim(),
      },
    );
  }

  Future<AuthResult> verifyCode({
    required String email,
    required String code,
  }) async {
    final data = await _client.post(
      '/api/citizen/auth/verify-code',
      body: {'email': email.trim(), 'code': code.trim()},
    );
    return _parse(data);
  }

  Future<void> resendCode(String email) async {
    await _client.post(
      '/api/citizen/auth/resend-code',
      body: {'email': email.trim()},
    );
  }

  AuthResult _parse(dynamic data) {
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Respuesta inesperada del servidor.');
    }

    final token = data['token'] as String?;
    final rawCitizen = data['citizen'];

    if (token == null || rawCitizen is! Map<String, dynamic>) {
      throw const ApiException('Respuesta de autenticación inválida.');
    }

    return AuthResult(
      token: token,
      citizen: Citizen.fromJson(rawCitizen),
    );
  }
}
