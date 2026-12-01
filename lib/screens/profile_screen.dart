import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/config.dart';
import '../core/layout.dart';
import '../providers/auth_provider.dart';
import '../providers/reports_provider.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final citizen = auth.citizen;

    return ContentWidth(
      maxWidth: AppLayout.formMaxWidth,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 96),
        children: [
          // Tarjeta de Perfil
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFEFF6FF),
                    border: Border.all(color: AppTheme.primaryBlue, width: 2),
                  ),
                  child: const Icon(
                    Icons.person,
                    color: AppTheme.primaryBlue,
                    size: 42,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  citizen?.fullName ?? 'Sofía Morales',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.slateDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  citizen?.email ?? 'ciudadano@sma.gob.mx',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.slateMuted,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.verified, size: 14, color: Color(0xFF15803D)),
                      SizedBox(width: 5),
                      Text(
                        'Ciudadano Verificado SMA',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF15803D),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Información de Contacto y Colonia
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.phone_outlined, color: AppTheme.primaryBlue),
                  title: const Text('Número de Teléfono', style: TextStyle(fontSize: 12, color: AppTheme.slateMuted)),
                  subtitle: Text(
                    citizen?.phone ?? '+52 415 123 4567',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.slateDark),
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                ListTile(
                  leading: const Icon(Icons.security_outlined, color: AppTheme.primaryBlue),
                  title: const Text('Seguridad', style: TextStyle(fontSize: 12, color: AppTheme.slateMuted)),
                  subtitle: const Text(
                    'Cifrado SSL 256-bit y folios auditados con Geo-Audit',
                    style: TextStyle(fontSize: 13, color: AppTheme.slateMedium),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Detalles y Privacidad
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline, color: AppTheme.slateMuted),
                  title: const Text('Versión del Sistema', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  trailing: Text(
                    '${AppConfig.appVersion} (v4.2.1)',
                    style: const TextStyle(fontSize: 12, color: AppTheme.slateMuted),
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined, color: AppTheme.slateMuted),
                  title: const Text('Aviso de Privacidad Integral', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.chevron_right, size: 18, color: AppTheme.slateMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Botón Cerrar sesión
          OutlinedButton.icon(
            onPressed: auth.isSubmitting ? null : () => _confirmLogout(context, auth),
            icon: const Icon(Icons.logout, size: 18, color: Color(0xFFEF4444)),
            label: const Text(
              'Cerrar Sesión',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFFEF4444)),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFFCA5A5)),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, AuthProvider auth) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Deseas salir del portal ciudadano?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            child: const Text('Salir'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (context.mounted) {
        context.read<CitizenReportsProvider>().reset();
      }
      await auth.logout();
    }
  }
}
