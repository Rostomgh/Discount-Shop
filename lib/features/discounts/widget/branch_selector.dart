import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/field_label.dart';
import '../../profile/model/branch_model.dart';

/// The branches where the discount can be used, as chips to tick.
class BranchSelector extends StatelessWidget {
  const BranchSelector({
    super.key,
    required this.branches,
    required this.selected,
    required this.onChanged,
    this.errorText,
  });

  final List<BranchModel> branches;
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final allSelected = branches.every((b) => selected.contains(b.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: FieldLabel(t('discount_branches'), isRequired: true),
            ),
            if (branches.length > 1)
              TextButton(
                onPressed: () => onChanged(
                  allSelected ? <int>{} : {for (final b in branches) b.id},
                ),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(
                  t(allSelected ? 'select_none' : 'select_all'),
                  style: TextStyle(fontSize: 13.sp),
                ),
              ),
          ],
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final branch in branches)
              _BranchChip(
                branch: branch,
                selected: selected.contains(branch.id),
                onTap: () => onChanged(
                  selected.contains(branch.id)
                      ? ({...selected}..remove(branch.id))
                      : {...selected, branch.id},
                ),
              ),
          ],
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

class _BranchChip extends StatelessWidget {
  const _BranchChip({
    required this.branch,
    required this.selected,
    required this.onTap,
  });

  final BranchModel branch;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12.r);
    final color = selected ? AppColors.primary : AppColors.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
            decoration: BoxDecoration(
              color: selected ? AppColors.chipBackground : AppColors.white,
              borderRadius: radius,
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.storefront_outlined,
                  color: color,
                  size: 18.w,
                ),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    branch.active
                        ? branch.name
                        : '${branch.name} (${AppLocalization.translateKey(context, 'branch_inactive')})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 14.sp,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
