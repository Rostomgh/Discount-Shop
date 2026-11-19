/// What the partner fills in to create a store-app account.
class RegisterModel {
  const RegisterModel({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.password,
    required this.passwordConfirmation,
    required this.locale,
  });

  final String firstName;
  final String lastName;
  final String email;

  /// 0XXXXXXXXX or +213XXXXXXXXX (see normalizePhone).
  final String phone;
  final String password;
  final String passwordConfirmation;

  /// en, fr or ar: the language of the emails the API sends.
  final String locale;

  /// The body of POST auth/register-store.
  Map<String, dynamic> toJson() => {
    'first_name': firstName,
    'last_name': lastName,
    'phone': phone,
    'email': email,
    'password': password,
    'password_confirmation': passwordConfirmation,
    'locale': locale,
  };
}
