import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// Round calendar button next to the search field; blue while a day is
/// chosen.
class DateFilterButton extends StatelessWidget {
  const DateFilterButton({super.key, required this.active, this.onPressed});

  final bool active;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalization.translateKey(context, 'filter_by_day'),
      child: Material(
        color: active ? AppColors.primary : AppColors.white,
        shape: CircleBorder(
          side: BorderSide(
            color: active ? AppColors.primary : AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: 48.w,
            child: Icon(
              Icons.calendar_month_outlined,
              color: active ? AppColors.white : AppColors.primary,
              size: 22.w,
            ),
          ),
        ),
      ),
    );
  }
}
