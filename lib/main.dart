import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api_client.dart';
import 'core/config.dart';
import 'core/session_storage.dart';
import 'providers/auth_provider.dart';
import 'providers/reports_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_shell.dart';
import 'services/auth_service.dart';
import 'services/reports_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const BachesCitizenApp());
}

/// Raíz de la aplicación: inyección de dependencias y control de sesión.
class BachesCitizenApp extends StatelessWidget {
  const BachesCitizenApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiClient = ApiClient(baseUrl: AppConfig.apiBaseUrl);
    final storage = SessionStorage();

    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        Provider<CitizenReportsService>(
          create: (_) => CitizenReportsService(apiClient),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) =>
              AuthProvider(apiClient, AuthService(apiClient), storage)
                ..restoreSession(),
        ),
        ChangeNotifierProvider<CitizenReportsProvider>(
          create: (context) =>
              CitizenReportsProvider(context.read<CitizenReportsService>()),
        ),
      ],
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final status = context.watch<AuthProvider>().status;

    switch (status) {
      case AuthStatus.unknown:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      case AuthStatus.authenticated:
        return const HomeShell();
      case AuthStatus.unauthenticated:
        return const LoginScreen();
    }
  }
}
