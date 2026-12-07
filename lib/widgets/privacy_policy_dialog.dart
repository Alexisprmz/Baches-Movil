import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

void showPrivacyPolicyDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Row(
        children: const [
          Icon(Icons.privacy_tip_outlined, color: AppTheme.primaryBlue, size: 22),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Aviso de Privacidad',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'Baches Ciudadano (mx.gob.baches.citizen_app)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.slateMuted,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'En Baches Ciudadano protegemos tus datos personales y los usamos únicamente para recibir y dar seguimiento a tus reportes viales.',
                style: TextStyle(fontSize: 13.5, color: AppTheme.slateDark, height: 1.45),
              ),
              SizedBox(height: 12),
              Text(
                '1. Datos que recopilamos',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppTheme.slateDark),
              ),
              SizedBox(height: 4),
              Text(
                '• Cuenta y contacto: nombre completo, correo electrónico, teléfono y colonia.\n'
                '• Ubicación (aproximada y precisa): para situar el bache en el mapa.\n'
                '• Fotografías: evidencia visual capturada o seleccionada por ti.',
                style: TextStyle(fontSize: 13, color: AppTheme.slateMedium, height: 1.45),
              ),
              SizedBox(height: 12),
              Text(
                '2. Permisos y seguridad',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppTheme.slateDark),
              ),
              SizedBox(height: 4),
              Text(
                'Solo solicitamos permisos de ubicación y cámara/fotos. Toda la información viaja cifrada por HTTPS y no se vende ni comparte con terceros con fines comerciales.',
                style: TextStyle(fontSize: 13, color: AppTheme.slateMedium, height: 1.45),
              ),
              SizedBox(height: 12),
              Text(
                '3. Eliminación de cuenta y datos',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppTheme.slateDark),
              ),
              SizedBox(height: 4),
              Text(
                'Puedes solicitar la eliminación total de tu cuenta y datos asociados escribiendo desde tu correo registrado a alexis9999ramirez@gmail.com.',
                style: TextStyle(fontSize: 13, color: AppTheme.slateMedium, height: 1.45),
              ),
            ],
          ),
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.primaryBlue,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Cerrar'),
        ),
      ],
    ),
  );
}
