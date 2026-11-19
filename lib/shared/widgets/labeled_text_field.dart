import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_text_field.dart';
import 'field_label.dart';
import 'password_field.dart';

/// A [FieldLabel] above an [AppTextField], or above a [PasswordField] when
/// [isPassword] is true.
class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    super.key,
    required this.label,
    this.isRequired = false,
    this.isPassword = false,
    this.hint,
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.keyboardType,
    this.autocorrect = true,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.inputFormatters,
    this.textDirection,
    this.minLines,
    this.maxLines = 1,
    this.validator,
    this.errorText,
    this.onChanged,
    this.onFieldSubmitted,
    this.suffix,
  });

  final String label;
  final bool isRequired;
  final bool isPassword;
  final String? hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// See [AppTextField.enabled]; password fields are always enabled.
  final bool enabled;
  final TextInputType? keyboardType;

  /// Turn it off for emails, which the keyboard would "correct".
  final bool autocorrect;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final TextDirection? textDirection;

  /// See [AppTextField.maxLines].
  final int? minLines;
  final int? maxLines;
  final FormFieldValidator<String>? validator;

  /// An error from the server; see [AppTextField.errorText].
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;

  /// Shown at the end of the field, e.g. "%" or the currency.
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label, isRequired: isRequired),
        SizedBox(height: 10.h),
        if (isPassword)
          PasswordField(
            hint: hint,
            controller: controller,
            validator: validator,
            errorText: errorText,
            textInputAction: textInputAction,
            autofillHints: autofillHints ?? const [AutofillHints.password],
            onChanged: onChanged,
            onFieldSubmitted: onFieldSubmitted,
          )
        else
          AppTextField(
            hint: hint,
            controller: controller,
            focusNode: focusNode,
            enabled: enabled,
            keyboardType: keyboardType,
            autocorrect: autocorrect,
            textCapitalization: textCapitalization,
            textInputAction: textInputAction,
            autofillHints: autofillHints,
            inputFormatters: inputFormatters,
            textDirection: textDirection,
            minLines: minLines,
            maxLines: maxLines,
            validator: validator,
            errorText: errorText,
            onChanged: onChanged,
            onFieldSubmitted: onFieldSubmitted,
            suffix: suffix,
          ),
      ],
    );
  }
}
