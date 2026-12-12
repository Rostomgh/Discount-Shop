import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../../core/constant/constant.dart';

/// Turns what the partner typed into the form the API expects:
/// "0555 12 34 56" becomes "0555123456" and "00213..." becomes "+213...".
/// Arabic-Indic digits become 0-9; spaces, dots, dashes, brackets and
/// invisible direction marks (copied with numbers from Arabic text) are
/// removed.
String normalizePhone(String phone) {
  final buffer = StringBuffer();
  for (final unit in phone.codeUnits) {
    final char = String.fromCharCode(unit);
    if (unit >= 0x0660 && unit <= 0x0669) {
      // Arabic-Indic digits.
      buffer.writeCharCode(0x30 + unit - 0x0660);
    } else if (unit >= 0x06F0 && unit <= 0x06F9) {
      // Eastern Arabic-Indic (Persian) digits.
      buffer.writeCharCode(0x30 + unit - 0x06F0);
    } else if (char.trim().isNotEmpty &&
        !'.-()'.contains(char) &&
        !_isDirectionMark(unit)) {
      buffer.writeCharCode(unit);
    }
  }
  final cleaned = buffer.toString();
  return cleaned.startsWith('00') ? '+${cleaned.substring(2)}' : cleaned;
}

/// Adds "https://" when the partner left it out: the API only takes full
/// http(s) addresses. Empty stays empty.
String normalizeWebsite(String website) {
  final trimmed = website.trim();
  if (trimmed.isEmpty) return '';
  final lower = trimmed.toLowerCase();
  return lower.startsWith('http://') || lower.startsWith('https://')
      ? trimmed
      : 'https://$trimmed';
}

/// "35.1899, -0.6308" (as Google Maps copies them, or with spaces, or with
/// decimal commas) -> its latitude and longitude; null if it isn't a place
/// on Earth.
({double latitude, double longitude})? parseCoordinates(String text) {
  var parts = text
      .trim()
      .split(RegExp(r'[\s,;]+'))
      .where((part) => part.isNotEmpty)
      .toList();
  // "35,1899, -0,6308": decimal commas.
  if (parts.length == 4) {
    parts = ['${parts[0]}.${parts[1]}', '${parts[2]}.${parts[3]}'];
  }
  if (parts.length != 2) return null;
  final latitude = double.tryParse(parts[0]);
  final longitude = double.tryParse(parts[1]);
  if (latitude == null ||
      longitude == null ||
      latitude.abs() > 90 ||
      longitude.abs() > 180) {
    return null;
  }
  return (latitude: latitude, longitude: longitude);
}

/// Left-to-right/right-to-left marks and the isolates (U+2066 to U+2069).
bool _isDirectionMark(int unit) =>
    unit == 0x200E || unit == 0x200F || (unit >= 0x2066 && unit <= 0x2069);

/// Form field checks that follow the API's rules, so most mistakes are
/// caught before anything is sent. [t] translates a text key.
class Validators {
  const Validators(this.t);

  final String Function(String key) t;

  String? required(String? value) =>
      (value ?? '').trim().isEmpty ? t('field_required') : null;

  String? email(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return t('field_required');
    if (email.length > AppConstants.emailMaxLength ||
        !AppConstants.emailPattern.hasMatch(email)) {
      return t('invalid_email');
    }
    return null;
  }

  String? phone(String? value) {
    final phone = normalizePhone(value ?? '');
    if (phone.isEmpty) return t('field_required');
    return AppConstants.phonePattern.hasMatch(phone)
        ? null
        : t('invalid_phone');
  }

  /// Like [phone], but an empty value is fine.
  String? optionalPhone(String? value) =>
      normalizePhone(value ?? '').isEmpty ? null : phone(value);

  /// Like [email], but an empty value is fine.
  String? optionalEmail(String? value) =>
      (value ?? '').trim().isEmpty ? null : email(value);

  /// An optional web address; "example.com" is fine (see
  /// [normalizeWebsite]).
  String? website(String? value) {
    final website = normalizeWebsite(value ?? '');
    if (website.isEmpty) return null;
    final uri = Uri.tryParse(website);
    final valid =
        uri != null &&
        uri.host.contains('.') &&
        !uri.host.startsWith('.') &&
        !uri.host.endsWith('.') &&
        website.length <= AppConstants.websiteMaxLength;
    return valid ? null : t('invalid_website');
  }

  /// A password the partner is choosing.
  String? newPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return t('field_required');
    if (password.runes.length < AppConstants.passwordMinLength) {
      return t('password_too_short');
    }
    if (utf8.encode(password).length > AppConstants.passwordMaxBytes) {
      return t('password_too_long');
    }
    return null;
  }

  /// The password typed a second time; [password] reads the first one.
  FormFieldValidator<String> samePassword(String Function() password) {
    return (value) {
      if ((value ?? '').isEmpty) return t('field_required');
      return value == password() ? null : t('passwords_dont_match');
    };
  }
}
