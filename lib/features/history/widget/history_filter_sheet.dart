import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/select_chip.dart';
import '../../discounts/model/discount_model.dart';
import '../../profile/model/branch_model.dart';
import '../model/history_filter_model.dart';

/// The history's filters: the period, completed or cancelled, the branch
/// and the discount (each when the store has several). [show] returns the
/// chosen filter, or null when the sheet is closed without applying.
class HistoryFilterSheet extends StatefulWidget {
  const HistoryFilterSheet({
    super.key,
    required this.filter,
    this.branches = const [],
    this.discounts = const [],
  });

  final HistoryFilterModel filter;
  final List<BranchModel> branches;

  /// The discounts that may have been applied.
  final List<DiscountModel> discounts;

  static Future<HistoryFilterModel?> show(
    BuildContext context, {
    required HistoryFilterModel filter,
    List<BranchModel> branches = const [],
    List<DiscountModel> discounts = const [],
  }) {
    return showModalBottomSheet<HistoryFilterModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => HistoryFilterSheet(
        filter: filter,
        branches: branches,
        discounts: discounts,
      ),
    );
  }

  @override
  State<HistoryFilterSheet> createState() => _HistoryFilterSheetState();
}

class _HistoryFilterSheetState extends State<HistoryFilterSheet> {
  late HistoryFilterModel _filter = widget.filter;

  String t(String key) => AppLocalization.translateKey(context, key);

  Future<void> _selectPeriod(HistoryPeriod period) async {
    final today = DateTime.now();
    if (period != HistoryPeriod.custom) {
      setState(() => _filter = _filter.withPreset(period, today));
      return;
    }
    final from = _filter.from;
    final to = _filter.to;
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: today,
      initialDateRange: from != null && to != null
          ? DateTimeRange(start: from, end: to)
          : null,
    );
    if (range == null || !mounted) return;
    setState(() => _filter = _filter.withPeriod(range.start, range.end));
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final period = _filter.period(DateTime.now());
    final branches = widget.branches;
    final discounts = widget.discounts;

    Widget section(String title, List<Widget> chips) => Padding(
      padding: EdgeInsets.only(top: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          SizedBox(height: 10.h),
          Wrap(spacing: 8.w, runSpacing: 8.h, children: chips),
        ],
      ),
    );

    String periodLabel(HistoryPeriod value) => switch (value) {
      HistoryPeriod.all => t('all_days'),
      HistoryPeriod.today => t('today'),
      HistoryPeriod.yesterday => t('yesterday'),
      HistoryPeriod.week => t('period_week'),
      HistoryPeriod.month => t('period_month'),
      // The chosen dates once there are some.
      HistoryPeriod.custom when period == HistoryPeriod.custom =>
        _filter.datesLabel(locale),
      HistoryPeriod.custom => t('period_custom'),
    };

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.boxBorder,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      t('filters'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _filter.isEmpty
                        ? null
                        : () => setState(
                            () => _filter = const HistoryFilterModel(),
                          ),
                    child: Text(t('clear_filters')),
                  ),
                ],
              ),
              section(t('period'), [
                for (final value in HistoryPeriod.values)
                  SelectChip(
                    label: periodLabel(value),
                    selected: value == period,
                    onTap: () => _selectPeriod(value),
                  ),
              ]),
              section(t('status'), [
                SelectChip(
                  label: t('all_statuses'),
                  selected: _filter.status == null,
                  onTap: () =>
                      setState(() => _filter = _filter.withStatus(null)),
                ),
                for (final status in RedemptionStatus.values)
                  SelectChip(
                    label: t('redemption_${status.name}'),
                    selected: _filter.status == status,
                    onTap: () =>
                        setState(() => _filter = _filter.withStatus(status)),
                  ),
              ]),
              if (branches.length > 1)
                section(t('branch'), [
                  SelectChip(
                    label: t('all_branches'),
                    selected: _filter.branchId == null,
                    onTap: () =>
                        setState(() => _filter = _filter.withBranch(null)),
                  ),
                  for (final branch in branches)
                    SelectChip(
                      label: branch.name,
                      selected: _filter.branchId == branch.id,
                      onTap: () => setState(
                        () => _filter = _filter.withBranch(branch.id),
                      ),
                    ),
                ]),
              if (discounts.length > 1)
                section(t('filter_discount'), [
                  SelectChip(
                    label: t('all_discounts'),
                    selected: _filter.offerId == null,
                    onTap: () =>
                        setState(() => _filter = _filter.withOffer(null)),
                  ),
                  for (final discount in discounts)
                    SelectChip(
                      label: discount.title,
                      selected: _filter.offerId == discount.id,
                      onTap: () => setState(
                        () => _filter = _filter.withOffer(discount.id),
                      ),
                    ),
                ]),
              SizedBox(height: 28.h),
              GradientButton(
                text: t('show_results'),
                onPressed: () => Navigator.pop(context, _filter),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
