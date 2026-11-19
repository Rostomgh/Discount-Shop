import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// The branch cards are checked in; tapping it opens the branch list.
class ScannerBranchChip extends StatelessWidget {
  const ScannerBranchChip({super.key, required this.name, this.onTap});

  final String name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: AppColors.chipBackground,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.storefront_outlined,
                  color: AppColors.primary,
                  size: 18.w,
                ),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    '${AppLocalization.translateKey(context, 'branch')}: $name',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (onTap != null) ...[
                  SizedBox(width: 2.w),
                  Icon(
                    Icons.expand_more_rounded,
                    color: AppColors.primary,
                    size: 18.w,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
