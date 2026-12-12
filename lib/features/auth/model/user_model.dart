/// The signed-in partner's account (GET auth/me).
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.locale,
    this.firstName,
    this.lastName,
    this.phone,
    this.phoneVerifiedAt,
    this.emailVerifiedAt,
  });

  /// [json] is the "data" object of the response.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      phone: json['phone'] as String?,
      phoneVerifiedAt: _date(json['phone_verified_at']),
      email: json['email'] as String,
      locale: json['locale'] as String? ?? '',
      emailVerifiedAt: _date(json['email_verified_at']),
    );
  }

  final int id;

  /// First and last name together, as the API stores it.
  final String name;

  /// Null for accounts created without them (e.g. by an administrator).
  final String? firstName;
  final String? lastName;

  /// As the API saved it: +213XXXXXXXXX.
  final String? phone;
  final DateTime? phoneVerifiedAt;
  final String email;

  /// en, fr or ar: the language of the emails the API sends.
  final String locale;
  final DateTime? emailVerifiedAt;

  /// "Amina Benali", or [name] when the first and last names are missing.
  String get fullName {
    final parts = [firstName, lastName]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty);
    return parts.isEmpty ? name : parts.join(' ');
  }

  /// "Amina Benali" → "AB".
  String get initials => fullName
      .split(' ')
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}
