import 'package:flutter/foundation.dart';

class AppConstants {
  /// An Algerian number as the API accepts it: 0XXXXXXXXX or +213XXXXXXXXX,
  /// where the first X is not 0.
  static final RegExp phonePattern = RegExp(
    r'^(?:0[1-9][0-9]{8}|\+213[1-9][0-9]{8})$',
  );
  static final RegExp emailPattern = RegExp(r'^\S+@\S+\.\S+$');

  /// The API takes up to 75 characters for each name.
  static const int nameMaxLength = 75;
  static const int emailMaxLength = 254;

  /// The API takes any password up to 72 bytes (the bcrypt limit); the app
  /// asks for at least 8 characters for new ones.
  static const int passwordMinLength = 8;
  static const int passwordMaxBytes = 72;

  /// Digits of the code the API emails to confirm an account.
  static const int emailCodeLength = 6;

  /// Wait before the code can be sent again.
  static const Duration resendCodeDelay = Duration(seconds: 60);

  /// Names the session in the partner's list of signed-in devices.
  static String get deviceName =>
      'Discount Shop (${defaultTargetPlatform.name})';
}
