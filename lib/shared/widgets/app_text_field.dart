import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constant/theme/colors.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.hint,
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.obscureText = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.textCapitalization = TextCapitalization.none,
    this.keyboardType,
    this.textInputAction,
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

  final String? hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// False shows the value grayed out, without letting it change.
  final bool enabled;
  final bool obscureText;
  final bool autocorrect;
  final bool enableSuggestions;
  final TextCapitalization textCapitalization;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;

  /// Set to [TextDirection.ltr] for phone numbers so they don't get
  /// reordered in Arabic.
  final TextDirection? textDirection;

  /// Over 1 (or null to grow with the text) for long texts.
  final int? minLines;
  final int? maxLines;

  /// Used when the field is inside a [Form].
  final FormFieldValidator<String>? validator;

  /// An error to show whatever the [validator] says, e.g. one sent by the
  /// server. Set it back to null once the partner edits the field.
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final Widget? suffix;

  /// The look of the app's fields, also used by fields that aren't text
  /// (e.g. a choice that opens a list).
  static InputDecoration decoration({
    String? hint,
    Widget? suffix,
    String? errorText,
    bool enabled = true,
  }) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14.r),
      borderSide: BorderSide(color: color),
    );

    return InputDecoration(
      enabled: enabled,
      hintText: hint,
      hintStyle: TextStyle(color: AppColors.hint, fontSize: 16.sp),
      errorText: errorText,
      filled: true,
      fillColor: enabled ? AppColors.white : AppColors.background,
      isDense: true,
      // Vertical padding gives the 54 px field height from the design.
      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 15.h),
      suffixIcon: suffix == null
          ? null
          : Padding(
              padding: EdgeInsetsDirectional.only(end: 13.w),
              child: suffix,
            ),
      suffixIconConstraints: const BoxConstraints(),
      enabledBorder: border(AppColors.border),
      disabledBorder: border(AppColors.divider),
      focusedBorder: border(AppColors.primary),
      errorBorder: border(AppColors.error),
      focusedErrorBorder: border(AppColors.error),
      errorStyle: TextStyle(color: AppColors.error, fontSize: 12.sp),
      // Long messages (some come from the server) wrap instead of being cut.
      errorMaxLines: 3,
    );
  }

  @override
  Widget build(BuildContext context) {
    // 0 on Android's first frame, before the screen has a size, and a text
    // field asserts that its font size is positive.
    final fontSize = 16.sp;
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      validator: validator,
      forceErrorText: errorText,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      obscureText: obscureText,
      autocorrect: autocorrect,
      enableSuggestions: enableSuggestions,
      textCapitalization: textCapitalization,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      inputFormatters: inputFormatters,
      textDirection: textDirection,
      minLines: minLines,
      maxLines: maxLines,
      style: TextStyle(
        color: enabled ? AppColors.textPrimary : AppColors.textSecondary,
        fontSize: fontSize > 0 ? fontSize : null,
      ),
      decoration: decoration(hint: hint, suffix: suffix, enabled: enabled),
    );
  }
}
