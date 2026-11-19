import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:toastification/toastification.dart';

import 'errors.dart';
import 'localization/app_ localization.dart';

/// Lets the user choose a photo from the gallery. Returns its file path, or
/// null if they cancel or the gallery can't be opened.
Future<String?> pickGalleryImage() async {
  try {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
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
    ApiErrorType.validation ||
    ApiErrorType.forbidden => error.serverMessage ?? t('error_unknown'),
    ApiErrorType.notFound || ApiErrorType.unknown => t('error_unknown'),
  };
}
