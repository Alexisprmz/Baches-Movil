import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/error_banner.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key, required this.email});

  final String email;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final List<TextEditingController> _digitControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  int _resendCountdown = 60;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNodes[0].requestFocus();
      }
    });
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    _resendCountdown = 60;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_resendCountdown > 0) {
        setState(() => _resendCountdown--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    for (final c in _digitControllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _currentCode =>
      _digitControllers.map((c) => c.text.trim()).join();

  void _applyFullCode(String sixDigits) {
    for (int i = 0; i < 6; i++) {
      _digitControllers[i].value = TextEditingValue(
        text: sixDigits[i],
        selection: const TextSelection.collapsed(offset: 1),
      );
    }
    _focusNodes[5].requestFocus();
    setState(() {});
    TextInput.finishAutofillContext();
    _submit();
  }

  void _onDigitChanged(int index, String rawValue) {
    final digits = rawValue.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.isEmpty) {
      if (_digitControllers[index].text.isNotEmpty) {
        _digitControllers[index].clear();
      }
      if (index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
      setState(() {});
      return;
    }

    // Si se pegó o autocompletó un código completo (6 o más dígitos, ej. cuando ya había 1 dígito escrito)
    if (digits.length >= 6) {
      final sixDigits = digits.substring(digits.length - 6);
      _applyFullCode(sixDigits);
      return;
    }

    // Si se pegaron varios dígitos parciales (2 a 5 dígitos)
    if (digits.length > 1) {
      final startIdx = (index + digits.length > 6) ? 0 : index;
      for (int i = 0; i < digits.length && (startIdx + i) < 6; i++) {
        _digitControllers[startIdx + i].value = TextEditingValue(
          text: digits[i],
          selection: const TextSelection.collapsed(offset: 1),
        );
      }
      final nextIndex = (startIdx + digits.length).clamp(0, 5);
      _focusNodes[nextIndex].requestFocus();
      setState(() {});
      if (_currentCode.length == 6) {
        _submit();
      }
      return;
    }

    // Entrada de un solo dígito
    final single = digits[digits.length - 1];
    if (_digitControllers[index].text != single) {
      _digitControllers[index].value = TextEditingValue(
        text: single,
        selection: const TextSelection.collapsed(offset: 1),
      );
    }
    if (index < 5) {
      _focusNodes[index + 1].requestFocus();
    }
    setState(() {});
    if (_currentCode.length == 6) {
      _submit();
    }
  }

  Future<void> _handleResend() async {
    if (_resendCountdown > 0) return;
    _startTimer();
    final ok = await context.read<AuthProvider>().resendCode(widget.email);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok
              ? 'Código reenviado con éxito a ${widget.email}. Revisa tu bandeja de entrada.'
              : 'Error al reenviar el código. Intenta de nuevo.'),
        ),
      );
    }
  }

  Future<void> _submit() async {
    final code = _currentCode;
    if (code.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor introduce los 6 dígitos del código.')),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    final success = await context.read<AuthProvider>().verifyCode(
      email: widget.email,
      code: code,
    );

    if (success && mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Fila superior: botón de regreso y badge oficial
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.arrow_back, color: AppTheme.primaryBlue, size: 20),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEBF2FE),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.check, size: 14, color: AppTheme.primaryBlue),
                          SizedBox(width: 6),
                          Text(
                            'PORTAL OFICIAL SMA',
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
                  ],
                ),
                const SizedBox(height: 28),

                // Ícono central de correo
                Center(
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryBlue.withValues(alpha: 0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.mail_outline, color: Colors.white, size: 38),
                  ),
                ),
                const SizedBox(height: 22),

                // Título
                const Text(
                  'Verifica tu Correo Electrónico',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.slateDark,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Hemos enviado un código numérico de 6 dígitos para validar tu identidad ciudadana a:',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.slateMuted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),

                // Pill con el correo del ciudadano
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.email,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryDarkBlue,
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          child: Row(
                            children: const [
                              Text(
                                '¿Correo incorrecto? Cambiar',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.primaryBlue,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 3),
                              Icon(Icons.edit, size: 12, color: AppTheme.primaryBlue),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // Etiqueta del código
                const Text(
                  'INTRODUCE EL CÓDIGO DE 6 DÍGITOS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: AppTheme.slateDark,
                  ),
                ),
                const SizedBox(height: 14),

                // 6 Casillas Numéricas con soporte de Autocompletado OTP y Pegado Inteligente
                AutofillGroup(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (index) {
                      return SizedBox(
                        width: 48,
                        height: 56,
                        child: Focus(
                          onKeyEvent: (node, event) {
                            if (event is KeyDownEvent &&
                                event.logicalKey == LogicalKeyboardKey.backspace &&
                                _digitControllers[index].text.isEmpty &&
                                index > 0) {
                              _digitControllers[index - 1].clear();
                              _focusNodes[index - 1].requestFocus();
                              setState(() {});
                              return KeyEventResult.handled;
                            }
                            return KeyEventResult.ignored;
                          },
                          child: TextFormField(
                            controller: _digitControllers[index],
                            focusNode: _focusNodes[index],
                            keyboardType: TextInputType.number,
                            textInputAction: index < 5 ? TextInputAction.next : TextInputAction.done,
                            autofillHints: const [AutofillHints.oneTimeCode],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.slateDark,
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              filled: true,
                              fillColor: _digitControllers[index].text.isNotEmpty
                                  ? const Color(0xFFEFF6FF)
                                  : Colors.white,
                              contentPadding: EdgeInsets.zero,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: _digitControllers[index].text.isNotEmpty
                                      ? AppTheme.primaryBlue
                                      : const Color(0xFFCBD5E1),
                                  width: 1.4,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 2),
                              ),
                            ),
                            onChanged: (value) => _onDigitChanged(index, value),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 20),

                // Reenviar código
                Center(
                  child: InkWell(
                    onTap: _resendCountdown == 0 ? _handleResend : null,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.access_time, size: 16, color: AppTheme.primaryBlue),
                        const SizedBox(width: 6),
                        Text(
                          _resendCountdown > 0
                              ? 'Reenviar código en (${_resendCountdown}s)'
                              : 'Reenviar código ahora',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _resendCountdown > 0 ? AppTheme.slateMuted : AppTheme.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                if (auth.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  ErrorBanner(message: auth.errorMessage!),
                ],
                const SizedBox(height: 24),

                // Botón Confirmar y Activar Cuenta ->
                FilledButton(
                  onPressed: auth.isSubmitting ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                              'Confirmar y Activar Cuenta',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward, size: 18),
                          ],
                        ),
                ),
                const SizedBox(height: 22),

                // Tarjeta Validez de Reportes Viales
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFDBEAFE)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.shield_outlined, color: AppTheme.primaryBlue, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Validez de Reportes Viales',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.slateDark,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'La confirmación de correo garantiza la autenticidad de tus reportes viales y te permite recibir folios oficiales y bitácoras de obra en tiempo real.',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.slateMedium,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Footer institucional
                Column(
                  children: const [
                    Icon(Icons.account_balance, size: 28, color: AppTheme.slateMuted),
                    SizedBox(height: 8),
                    Text(
                      'GOBIERNO MUNICIPAL DE SAN MIGUEL DE ALLENDE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: AppTheme.slateDark,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Dirección de Infraestructura y Obras Públicas',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, color: AppTheme.slateMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
