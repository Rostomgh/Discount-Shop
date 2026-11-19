import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:toastification/toastification.dart';

import 'errors.dart';
import 'localization/app_ localization.dart';

/// Lets the user choose a photo from the gallery, at most [maxWidth] wide
/// (and [maxHeight] high, when given). Returns its file path, or null if
/// they cancel or the gallery can't be opened.
Future<String?> pickGalleryImage({
  double maxWidth = 1600,
  double? maxHeight,
}) async {
  try {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: 85,
    );
    return file?.path;
  } on PlatformException catch (e) {
    debugPrint('Gallery not available: $e');
    return null;
  }
}

void showToast(
  BuildContext context,
  String message, {
  ToastificationType type = ToastificationType.success,
  Duration duration = const Duration(seconds: 3),
}) {
  toastification.show(
    context: context,
    type: type,
    style: ToastificationStyle.flatColored,
    title: Text(message),
    alignment: Alignment.topCenter,
    autoCloseDuration: duration,
    showProgressBar: false,
  );
}

/// Shows [error] in a red toast, worded for the partner.
void showErrorToast(BuildContext context, Object error) {
  showToast(
    context,
    errorMessage(context, error),
    type: ToastificationType.error,
    duration: const Duration(seconds: 4),
  );
}

/// The text to show for [error], in the app language. Validation errors use
/// the server's own text, which is already translated; technical texts
/// (server crashes, timeouts...) are replaced by the app's.
String errorMessage(BuildContext context, Object error) {
  String t(String key) => AppLocalization.translateKey(context, key);
  if (error is! ApiException) return t('error_unknown');

  return switch (error.type) {
    ApiErrorType.noConnection => t('error_no_connection'),
    ApiErrorType.timeout => t('error_timeout'),
    ApiErrorType.tooManyAttempts => t('error_too_many_attempts'),
    ApiErrorType.unauthorized => t('error_session_expired'),
    ApiErrorType.server => t('error_server'),
    ApiErrorType.unavailable => error.serverMessage ?? t('error_server'),
    ApiErrorType.noStore => t('error_no_store'),
    ApiErrorType.noBranch => t('error_no_branch'),
    ApiErrorType.validation ||
    ApiErrorType.forbidden ||
    ApiErrorType.conflict => error.serverMessage ?? t('error_unknown'),
    ApiErrorType.notFound || ApiErrorType.unknown => t('error_unknown'),
  };
}

/// A new random UUID (version 4). The API asks for one with requests that
/// must not be done twice (a redemption, a coupon batch): a retry sends the
/// same key, so the server returns the first result instead.
String newIdempotencyKey() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40; // version 4
  bytes[8] = (bytes[8] & 0x3f) | 0x80; // RFC 4122 variant
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
