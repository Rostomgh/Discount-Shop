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

  /// The name a staff member is added with (the API takes 150).
  static const int staffNameMaxLength = 150;

  /// The API's limits for a store's details.
  static const int storeNameMaxLength = 200;
  static const int storeDescriptionMaxLength = 5000;
  static const int websiteMaxLength = 2048;

  /// The API takes any password up to 72 bytes (the bcrypt limit); the app
  /// asks for at least 8 characters for new ones.
  static const int passwordMinLength = 8;
  static const int passwordMaxBytes = 72;

  /// The API's limits for a product.
  static const int productNameMaxLength = 200;
  static const int productDescriptionMaxLength = 5000;
  static const int productMaxTags = 20;
  static const int tagMaxLength = 50;

  /// The largest amount the API takes, in dinars (1 000 000 000 centimes).
  static const double maxAmount = 10000000;

  /// The API takes pictures up to 2048 px on each side.
  static const double maxPictureSize = 2048;

  /// The API's limits for a discount.
  static const int discountTitleMaxLength = 200;
  static const int discountConditionsMaxLength = 5000;
  static const int maxQuantity = 1000;

  /// The API's limits for coupon codes: up to 500 made at once; a chosen
  /// code is 8 to 64 capital letters, digits or dashes.
  static const int maxCouponsAtOnce = 500;
  static final RegExp couponCodePattern = RegExp(r'^[A-Z0-9][A-Z0-9-]{7,63}$');

  /// The API's limits for a branch.
  static const int branchNameMaxLength = 200;
  static const int branchAddressMaxLength = 255;
  static const int wilayaMaxLength = 80;

  /// A member's card number, printed under its QR code.
  static const int cardNumberLength = 12;

  /// What the card's QR code holds: the card number followed by an 8-digit
  /// code that changes every 30 seconds.
  static const int cardCodeLength = 20;

  /// A redemption can be cancelled this long after it was made.
  static const Duration cancelWindow = Duration(minutes: 15);

  /// The API's limits for a message to the support team.
  static const int supportTopicMaxLength = 150;
  static const int supportMessageMaxLength = 5000;

  /// Digits of the code the API emails to confirm an account.
  static const int emailCodeLength = 6;

  /// Wait before the code can be sent again.
  static const Duration resendCodeDelay = Duration(seconds: 60);

  /// Names the session in the partner's list of signed-in devices.
  static String get deviceName =>
      'Discount Shop (${defaultTargetPlatform.name})';
}
