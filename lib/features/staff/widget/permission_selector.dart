import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/field_label.dart';

/// What a staff member may do: one box to tick per [permissions] (the API
/// names, e.g. "redeem"), with a line saying what it allows.
class PermissionSelector extends StatelessWidget {
  const PermissionSelector({
    super.key,
    required this.permissions,
    required this.selected,
    required this.onChanged,
    this.errorText,
  });

  /// The permissions the partner can give: their own.
  final List<String> permissions;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(t('staff_permissions'), isRequired: true),
        SizedBox(height: 8.h),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: errorText == null ? AppColors.border : AppColors.error,
            ),
          ),
          child: Column(
            children: [
              for (final (i, permission) in permissions.indexed) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.divider),
                CheckboxListTile(
                  value: selected.contains(permission),
                  onChanged: (checked) => onChanged(
                    checked == true
                        ? {...selected, permission}
                        : ({...selected}..remove(permission)),
                  ),
                  activeColor: AppColors.primary,
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsetsDirectional.only(
                    start: 4.w,
                    end: 12.w,
                  ),
                  title: Text(
                    t('permission_$permission'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    t('permission_${permission}_hint'),
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13.sp,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (errorText != null)
          Padding(
            padding: EdgeInsets.only(top: 8.h),
            child: Text(
              errorText!,
              style: TextStyle(color: AppColors.error, fontSize: 12.sp),
            ),
          ),
      ],
    );
  }
}
