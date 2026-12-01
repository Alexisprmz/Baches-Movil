/// Ciudadano autenticado en la aplicación.
class Citizen {
  const Citizen({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.colonia,
    this.isVerified = true,
  });

  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final String? colonia;
  final bool isVerified;

  factory Citizen.fromJson(Map<String, dynamic> json) {
    return Citizen(
      id: json['id'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      colonia: json['colonia'] as String?,
      isVerified: json['isVerified'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'phone': phone,
    'colonia': colonia,
    'isVerified': isVerified,
  };
}
