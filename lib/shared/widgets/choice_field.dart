import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constant/theme/colors.dart';
import 'app_text_field.dart';
import 'field_label.dart';

/// A choice that looks like the other fields, under its [label]; tapping it
/// opens the list to choose from (usually a ChoiceSheet).
class ChoiceField extends StatelessWidget {
  const ChoiceField({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.onTap,
    this.isRequired = false,
    this.errorText,
    this.enabled = true,
  });

  final String label;

  /// Shown while nothing is chosen.
  final String hint;

  /// The chosen item's name; null when nothing is chosen.
  final String? value;
  final VoidCallback onTap;
  final bool isRequired;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final value = this.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label, isRequired: isRequired),
        SizedBox(height: 10.h),
        Semantics(
          button: enabled,
          child: InkWell(
            borderRadius: BorderRadius.circular(14.r),
            onTap: enabled ? onTap : null,
            child: InputDecorator(
              isEmpty: value == null,
              decoration: AppTextField.decoration(
                hint: hint,
                errorText: errorText,
                enabled: enabled,
                suffix: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.icon,
                  size: 24.w,
                ),
              ),
              // A new choice slides in.
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SizeTransition(
                    sizeFactor: animation,
                    axisAlignment: -1,
                    child: child,
                  ),
                ),
                child: Text(
                  value ?? '',
                  key: ValueKey(value),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: enabled
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                    fontSize: 16.sp,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
