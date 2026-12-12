import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/load_more_footer.dart';
import '../../../shared/widgets/select_chip.dart';
import '../model/statistics_model.dart';
import 'breakdown_row.dart';

/// The comparison: each discount (or branch, when the store has several
/// and the partner chooses it), the most used first.
class BreakdownSection extends StatelessWidget {
  const BreakdownSection({
    super.key,
    required this.group,
    required this.rows,
    this.canCompareBranches = false,
    this.onGroup,
    this.hasMore = false,
    this.failed = false,
    required this.onRetry,
  });

  final StatisticsGroup group;
  final List<StatisticsRowModel> rows;

  /// Shows "By discount" and "By branch" to choose from.
  final bool canCompareBranches;
  final ValueChanged<StatisticsGroup>? onGroup;
  final bool hasMore;
  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    String title(StatisticsGroup value) => t(switch (value) {
      StatisticsGroup.offer => 'by_discount',
      StatisticsGroup.branch => 'by_branch',
    });
    final most = rows.fold(
      0,
      (most, row) => max(most, row.figures.transactions),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canCompareBranches)
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final value in StatisticsGroup.values)
                SelectChip(
                  label: title(value),
                  selected: group == value,
                  onTap: () => onGroup?.call(value),
                ),
            ],
          )
        else
          Text(
            title(group),
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        SizedBox(height: 12.h),
        for (var i = 0; i < rows.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: BreakdownRow(
              row: rows[i],
              group: group,
              rank: i + 1,
              most: most,
            ),
          ),
        LoadMoreFooter(hasMore: hasMore, failed: failed, onRetry: onRetry),
      ],
    );
  }
}
