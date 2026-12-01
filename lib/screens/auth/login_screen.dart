import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/sma_logo.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'ciudadano@sma.gob.mx');
  final _passwordController = TextEditingController(text: 'Ciudadano123!');
  bool _obscurePassword = true;
  bool _keepSessionActive = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    await context.read<AuthProvider>().login(
      _emailController.text,
      _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Badge superior
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBF2FE),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.circle, size: 8, color: AppTheme.primaryBlue),
                        SizedBox(width: 8),
                        Text(
                          'PORTAL CIUDADANO OFICIAL',
                          style: TextStyle(
                            color: AppTheme.primaryBlue,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Logotipo Baches SMA
                  const SmaLogo(size: 88),
                  const SizedBox(height: 18),

                  // Título y Subtítulo
                  const Text(
                    'Bienvenido Ciudadano',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.slateDark,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Ingresa para reportar incidencias y dar seguimiento al estado de las vialidades en San Miguel de Allende.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.slateMuted,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Tarjeta del Formulario
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Campo Correo Electrónico
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: const [
                                Text(
                                  'Correo Electrónico',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.slateDark,
                                  ),
                                ),
                                Text(
                                  'Requerido',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.slateMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              style: const TextStyle(fontSize: 14),
                              decoration: const InputDecoration(
                                hintText: 'ej. ciudadano@sma.gob.mx',
                              ),
                              validator: (value) {
                                final text = value?.trim() ?? '';
                                if (text.isEmpty) return 'Ingresa tu correo electrónico.';
                                final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                                if (!emailRegex.hasMatch(text)) {
                                  return 'Ingresa un correo válido (ej. usuario@dominio.com).';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 18),

                            // Campo Contraseña
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Contraseña',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.slateDark,
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Para recuperar tu contraseña comunicate al 072 o a la Dirección de Infraestructura.',
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    '¿Olvidaste tu contraseña?',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.primaryBlue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              style: const TextStyle(fontSize: 14),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.lock_outline, size: 20, color: AppTheme.slateMuted),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                  icon: Icon(
                                    _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                    size: 20,
                                    color: AppTheme.slateMuted,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                if ((value ?? '').isEmpty) return 'Ingresa tu contraseña.';
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),

                            // Checkbox Mantener sesión activa
                            Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: Checkbox(
                                    value: _keepSessionActive,
                                    activeColor: AppTheme.primaryBlue,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                    onChanged: (val) => setState(() => _keepSessionActive = val ?? true),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Expanded(
                                  child: Text(
                                    'Mantener sesión activa en este dispositivo',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: AppTheme.slateMedium,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            if (auth.errorMessage != null) ...[
                              const SizedBox(height: 14),
                              ErrorBanner(message: auth.errorMessage!),
                            ],

                            const SizedBox(height: 18),

                            // Botón Iniciar Sesión ->
                            FilledButton(
                              onPressed: auth.isSubmitting ? null : _submit,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.primaryBlue,
                                minimumSize: const Size(double.infinity, 48),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              child: auth.isSubmitting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                                    )
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: const [
                                        Text(
                                          'Iniciar Sesión',
                                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                        ),
                                        SizedBox(width: 8),
                                        Icon(Icons.arrow_forward, size: 18),
                                      ],
                                    ),
                            ),
                            const SizedBox(height: 16),

                            // Link Registro
                            Center(
                              child: InkWell(
                                onTap: auth.isSubmitting
                                    ? null
                                    : () {
                                        auth.clearError();
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => const RegisterScreen(),
                                          ),
                                        );
                                      },
                                child: RichText(
                                  text: const TextSpan(
                                    text: '¿No tienes una cuenta aún? ',
                                    style: TextStyle(fontSize: 13, color: AppTheme.slateMedium),
                                    children: [
                                      TextSpan(
                                        text: 'Registrarme',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.primaryBlue,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Footer institucional
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.verified_user_outlined, size: 14, color: AppTheme.slateMuted),
                      SizedBox(width: 6),
                      Text(
                        'PLATAFORMA CIFRADA SSL 256-BIT',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: AppTheme.slateMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Gobierno Municipal de San Miguel de Allende · Dirección de Infraestructura',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text('Aviso de Privacidad', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      Text('   ·   ', style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                      Text('Términos del Servicio', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      Text('   ·   ', style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                      Text('Atención 072', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
