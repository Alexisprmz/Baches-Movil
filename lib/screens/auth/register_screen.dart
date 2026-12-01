import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/sma_logo.dart';
import 'verify_email_screen.dart';

class _CountryLada {
  const _CountryLada({
    required this.iso,
    required this.name,
    required this.dialCode,
    this.minDigits = 8,
    this.maxDigits = 10,
  });

  final String iso;
  final String name;
  final String dialCode;
  final int minDigits;
  final int maxDigits;
}

const List<_CountryLada> _countryLadas = [
  _CountryLada(iso: 'MX', name: 'México', dialCode: '+52', minDigits: 10, maxDigits: 10),
  _CountryLada(iso: 'US', name: 'Estados Unidos', dialCode: '+1', minDigits: 10, maxDigits: 10),
  _CountryLada(iso: 'CA', name: 'Canadá', dialCode: '+1', minDigits: 10, maxDigits: 10),
  _CountryLada(iso: 'ES', name: 'España', dialCode: '+34', minDigits: 9, maxDigits: 9),
  _CountryLada(iso: 'CO', name: 'Colombia', dialCode: '+57', minDigits: 10, maxDigits: 10),
  _CountryLada(iso: 'AR', name: 'Argentina', dialCode: '+54', minDigits: 10, maxDigits: 10),
  _CountryLada(iso: 'CL', name: 'Chile', dialCode: '+56', minDigits: 9, maxDigits: 9),
  _CountryLada(iso: 'PE', name: 'Perú', dialCode: '+51', minDigits: 9, maxDigits: 9),
  _CountryLada(iso: 'GT', name: 'Guatemala', dialCode: '+502', minDigits: 8, maxDigits: 8),
  _CountryLada(iso: 'CR', name: 'Costa Rica', dialCode: '+506', minDigits: 8, maxDigits: 8),
  _CountryLada(iso: 'EC', name: 'Ecuador', dialCode: '+593', minDigits: 9, maxDigits: 10),
  _CountryLada(iso: 'VE', name: 'Venezuela', dialCode: '+58', minDigits: 10, maxDigits: 10),
  _CountryLada(iso: 'BR', name: 'Brasil', dialCode: '+55', minDigits: 10, maxDigits: 11),
  _CountryLada(iso: 'UY', name: 'Uruguay', dialCode: '+598', minDigits: 8, maxDigits: 9),
  _CountryLada(iso: 'PA', name: 'Panamá', dialCode: '+507', minDigits: 8, maxDigits: 8),
  _CountryLada(iso: 'DO', name: 'República Dominicana', dialCode: '+1', minDigits: 10, maxDigits: 10),
  _CountryLada(iso: 'GB', name: 'Reino Unido', dialCode: '+44', minDigits: 10, maxDigits: 10),
  _CountryLada(iso: 'FR', name: 'Francia', dialCode: '+33', minDigits: 9, maxDigits: 9),
  _CountryLada(iso: 'DE', name: 'Alemania', dialCode: '+49', minDigits: 10, maxDigits: 11),
  _CountryLada(iso: 'IT', name: 'Italia', dialCode: '+39', minDigits: 9, maxDigits: 10),
];

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  _CountryLada _selectedLada = _countryLadas.first;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  int _calculatePasswordStrength(String password) {
    if (password.isEmpty) return 0;
    int score = 0;
    if (password.length >= 8) score++;
    if (password.contains(RegExp(r'[A-Z]'))) score++;
    if (password.contains(RegExp(r'[0-9]'))) score++;
    if (password.contains(RegExp(r'[!@#\$&*~]'))) score++;
    return score == 0 ? 1 : score;
  }

  void _openCountryLadaPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        String search = '';
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final filtered = _countryLadas.where((item) {
              if (search.isEmpty) return true;
              final q = search.toLowerCase();
              return item.name.toLowerCase().contains(q) ||
                  item.iso.toLowerCase().contains(q) ||
                  item.dialCode.contains(q);
            }).toList();

            return SafeArea(
              child: SizedBox(
                height: MediaQuery.of(ctx).size.height * 0.65,
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 12, 10),
                      child: Row(
                        children: [
                          const Icon(Icons.public, color: AppTheme.primaryBlue, size: 20),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Seleccionar Lada del País',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.slateDark,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(sheetCtx).pop(),
                            icon: const Icon(Icons.close, size: 20, color: AppTheme.slateMuted),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        onChanged: (val) => setModalState(() => search = val.trim()),
                        style: const TextStyle(fontSize: 14),
                        decoration: const InputDecoration(
                          hintText: 'Buscar país o código (ej. México, +52, +1)...',
                          prefixIcon: Icon(Icons.search, size: 20, color: AppTheme.slateMuted),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                        itemBuilder: (_, idx) {
                          final item = filtered[idx];
                          final isSelected = item.iso == _selectedLada.iso &&
                              item.dialCode == _selectedLada.dialCode;
                          return ListTile(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            tileColor: isSelected ? const Color(0xFFEFF6FF) : null,
                            leading: Container(
                              width: 40,
                              height: 32,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected ? AppTheme.primaryBlue : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                item.iso,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected ? Colors.white : AppTheme.slateDark,
                                ),
                              ),
                            ),
                            title: Text(
                              item.name,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                color: AppTheme.slateDark,
                              ),
                            ),
                            trailing: Text(
                              item.dialCode,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: isSelected ? AppTheme.primaryBlue : AppTheme.slateMedium,
                              ),
                            ),
                            onTap: () {
                              setState(() {
                                _selectedLada = item;
                                if (_phoneController.text.length > item.maxDigits) {
                                  _phoneController.text =
                                      _phoneController.text.substring(0, item.maxDigits);
                                }
                              });
                              Navigator.of(sheetCtx).pop();
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final fullName = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final phone = _phoneController.text.trim();

    final auth = context.read<AuthProvider>();
    final success = await auth.register(
      fullName: fullName,
      email: email,
      password: password,
      phone: phone.isNotEmpty ? '${_selectedLada.dialCode} $phone' : null,
    );

    if (success && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => VerifyEmailScreen(email: email),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final strength = _calculatePasswordStrength(_passwordController.text);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Fila Superior
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(12),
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
                          Icon(Icons.circle, size: 7, color: AppTheme.primaryBlue),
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
                const SizedBox(height: 16),

                // Logo SMA
                const Center(child: SmaLogo(size: 80)),
                const SizedBox(height: 14),

                // Tag Dirección de Infraestructura
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFC7D2FE)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.verified_user_outlined, size: 14, color: Color(0xFF4338CA)),
                        SizedBox(width: 6),
                        Text(
                          'DIRECCIÓN DE INFRAESTRUCTURA',
                          style: TextStyle(
                            color: Color(0xFF4338CA),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Título y Subtítulo
                const Text(
                  'Crear Cuenta Ciudadana',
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
                  'Únete para reportar y transformar la infraestructura vial de tu colonia en San Miguel de Allende.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.slateMuted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 22),

                // Tarjeta de Formulario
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
                          // 1. NOMBRE COMPLETO
                          const Text(
                            'NOMBRE COMPLETO',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: AppTheme.slateDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            style: const TextStyle(fontSize: 14),
                            decoration: const InputDecoration(
                              hintText: 'Ej. María Elena Morales',
                              prefixIcon: Icon(Icons.person_outline, size: 20, color: AppTheme.slateMuted),
                            ),
                            validator: (v) {
                              final text = v?.trim() ?? '';
                              if (text.isEmpty) return 'Ingresa tu nombre completo.';
                              if (text.length < 3) return 'El nombre debe tener al menos 3 caracteres.';
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),

                          // 2. NÚMERO DE TELÉFONO CON SELECTOR DE LADA DEL PAÍS
                          const Text(
                            'NÚMERO DE TELÉFONO',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: AppTheme.slateDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InkWell(
                                onTap: () => _openCountryLadaPicker(context),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  height: 50,
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: const Color(0xFFBFDBFE)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${_selectedLada.iso} ${_selectedLada.dialCode}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.primaryDarkBlue,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 18,
                                        color: AppTheme.primaryDarkBlue,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextFormField(
                                  controller: _phoneController,
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.next,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(_selectedLada.maxDigits),
                                  ],
                                  style: const TextStyle(fontSize: 14),
                                  decoration: InputDecoration(
                                    hintText: _selectedLada.minDigits == _selectedLada.maxDigits
                                        ? '${'41512345678'.substring(0, _selectedLada.maxDigits)} (${_selectedLada.maxDigits} dígitos)'
                                        : 'Número (${_selectedLada.minDigits}-${_selectedLada.maxDigits} dígitos)',
                                    prefixIcon: const Icon(Icons.phone_outlined, size: 20, color: AppTheme.slateMuted),
                                  ),
                                  validator: (v) {
                                    final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                                    if (digits.isEmpty) {
                                      return 'Ingresa tu número de teléfono.';
                                    }
                                    if (digits.length < _selectedLada.minDigits ||
                                        digits.length > _selectedLada.maxDigits) {
                                      if (_selectedLada.minDigits == _selectedLada.maxDigits) {
                                        return 'El teléfono para ${_selectedLada.name} debe tener ${_selectedLada.maxDigits} dígitos.';
                                      }
                                      return 'Ingresa entre ${_selectedLada.minDigits} y ${_selectedLada.maxDigits} dígitos.';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          // 3. CORREO ELECTRÓNICO
                          const Text(
                            'CORREO ELECTRÓNICO',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: AppTheme.slateDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            style: const TextStyle(fontSize: 14),
                            decoration: const InputDecoration(
                              hintText: 'ciudadano@ejemplo.mx',
                              prefixIcon: Icon(Icons.alternate_email, size: 20, color: AppTheme.slateMuted),
                            ),
                            validator: (v) {
                              final text = v?.trim() ?? '';
                              if (text.isEmpty) return 'Ingresa tu correo electrónico.';
                              final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                              if (!emailRegex.hasMatch(text)) {
                                return 'Ingresa un correo válido (ej. usuario@dominio.com).';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),

                          // 3. CONTRASEÑA
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text(
                                'CONTRASEÑA',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: AppTheme.slateDark,
                                ),
                              ),
                              Text(
                                'Mínimo 8 caracteres',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.slateMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            onChanged: (_) => setState(() {}),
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
                            validator: (v) {
                              if ((v ?? '').length < 8) return 'Usa al menos 8 caracteres.';
                              return null;
                            },
                          ),
                          const SizedBox(height: 8),

                          // Medidor de fuerza de 4 barras
                          Row(
                            children: List.generate(4, (index) {
                              final active = index < strength;
                              Color barColor = const Color(0xFFE2E8F0);
                              if (active) {
                                if (strength <= 1) {
                                  barColor = const Color(0xFFEF4444);
                                } else if (strength == 2) {
                                  barColor = const Color(0xFFF59E0B);
                                } else if (strength == 3) {
                                  barColor = const Color(0xFF3B82F6);
                                } else {
                                  barColor = const Color(0xFF10B981);
                                }
                              }
                              return Expanded(
                                child: Container(
                                  margin: EdgeInsets.only(right: index < 3 ? 6 : 0),
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: barColor,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              );
                            }),
                          ),

                          if (auth.errorMessage != null) ...[
                            const SizedBox(height: 14),
                            ErrorBanner(message: auth.errorMessage!),
                          ],
                          const SizedBox(height: 22),

                          // Botón Crear mi Cuenta ->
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
                                        'Crear mi Cuenta',
                                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                      ),
                                      SizedBox(width: 8),
                                      Icon(Icons.arrow_forward, size: 18),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Link Iniciar Sesión ->]
                Center(
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    child: Column(
                      children: const [
                        Text(
                          '¿Ya tienes una cuenta registrada?',
                          style: TextStyle(fontSize: 13, color: AppTheme.slateMedium),
                        ),
                        SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Iniciar Sesión',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.login, size: 16, color: AppTheme.primaryBlue),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
