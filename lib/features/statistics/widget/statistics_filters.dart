import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/date.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/select_chip.dart';
import '../../profile/model/branch_model.dart';
import '../model/statistics_filter_model.dart';

/// The period chips (today, 7, 30 or 90 days, 12 months, chosen dates),
/// the branch chips when the store has several, and the days counted.
class StatisticsFilters extends StatelessWidget {
  const StatisticsFilters({
    super.key,
    required this.filter,
    this.branches = const [],
    required this.onPeriod,
    required this.onBranch,
  });

  final StatisticsFilterModel filter;
  final List<BranchModel> branches;
  final ValueChanged<StatisticsPeriod> onPeriod;
  final ValueChanged<int?> onBranch;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final locale = Localizations.localeOf(context).languageCode;

    Widget chips(List<Widget> children) => SizedBox(
      height: 40.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        itemCount: children.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (_, i) => Center(child: children[i]),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        chips([
          for (final period in StatisticsPeriod.values)
            SelectChip(
              label: switch (period) {
                StatisticsPeriod.today => t('today'),
                StatisticsPeriod.week => t('period_week'),
                StatisticsPeriod.month => t('period_month'),
                StatisticsPeriod.quarter => t('period_quarter'),
                StatisticsPeriod.year => t('period_year'),
                StatisticsPeriod.custom => t('period_custom'),
              },
              selected: filter.period == period,
              onTap: () => onPeriod(period),
            ),
        ]),
        if (branches.length > 1) ...[
          SizedBox(height: 8.h),
          chips([
            SelectChip(
              label: t('all_branches'),
              selected: filter.branchId == null,
              onTap: () => onBranch(null),
            ),
            for (final branch in branches)
              SelectChip(
                label: branch.name,
                selected: filter.branchId == branch.id,
                onTap: () => onBranch(branch.id),
              ),
          ]),
        ],
        SizedBox(height: 10.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 22.w),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 15.w,
                color: AppColors.textMuted,
              ),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  daysLabel(filter.from, filter.to, locale),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
