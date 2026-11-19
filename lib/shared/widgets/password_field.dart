import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constant/theme/colors.dart';
import 'app_text_field.dart';

/// A password field with an eye button that shows or hides what's typed.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    this.hint,
    this.controller,
    this.validator,
    this.errorText,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
    this.onChanged,
    this.onFieldSubmitted,
  });

  final String? hint;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;

  /// An error from the server, shown until the field changes.
  final String? errorText;
  final TextInputAction? textInputAction;

  /// [AutofillHints.newPassword] when choosing one, so password managers
  /// offer to save it.
  final Iterable<String> autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      hint: widget.hint,
      controller: widget.controller,
      validator: widget.validator,
      errorText: widget.errorText,
      obscureText: _obscure,
      // Passwords must not be learned or corrected by the keyboard.
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      suffix: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _obscure = !_obscure),
        child: Icon(
          _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: AppColors.icon,
          size: 20.sp,
        ),
      ),
    );
  }
}
