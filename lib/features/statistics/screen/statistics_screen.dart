import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/fade_slide_in.dart';
import '../../../shared/widgets/info_notice.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/status_message.dart';
import '../../profile/logic/profile_cubit.dart';
import '../../profile/model/branch_model.dart';
import '../logic/statistics_cubit.dart';
import '../model/statistics_filter_model.dart';
import '../widget/breakdown_section.dart';
import '../widget/hourly_chart.dart';
import '../widget/statistics_filters.dart';
import '../widget/statistics_skeleton.dart';
import '../widget/summary_grid.dart';

/// The store's statistics: the figures of a period (the last 30 days to
/// start with), the busiest hours, and the discounts (or branches) that
/// work best. Uses the StatisticsCubit of the route.
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final _scroll = ScrollController();

  String t(String key) => AppLocalization.translateKey(context, key);

  @override
  void initState() {
    super.initState();
    context.read<StatisticsCubit>().load();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Loads the comparison's next page a little before the end.
  void _onScroll() {
    if (_scroll.position.extentAfter < 300) {
      context.read<StatisticsCubit>().loadMore();
    }
  }

  /// Runs [change]; the partner is told when it fails.
  Future<void> _run(Future<void> Function() change) async {
    try {
      await change();
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    }
  }

  Future<void> _selectPeriod(StatisticsPeriod period) async {
    final cubit = context.read<StatisticsCubit>();
    if (period != StatisticsPeriod.custom) {
      return _run(() => cubit.selectPeriod(period));
    }
    final filter = cubit.state.filter;
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: filter.from, end: filter.to),
    );
    if (range == null || !mounted) return;
    final days = StatisticsFilterModel.daysBetween(range.start, range.end);
    if (days > StatisticsFilterModel.maxDays) {
      showToast(
        context,
        t('statistics_range_too_long'),
        type: ToastificationType.error,
      );
      return;
    }
    await _run(() => cubit.selectDays(range.start, range.end));
  }

  Future<void> _refresh() => _run(context.read<StatisticsCubit>().refresh);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StatisticsCubit>();
    final state = context.watch<StatisticsCubit>().state;
    final profile = context.watch<ProfileCubit>().state;
    final branches = profile is ProfileLoaded
        ? profile.branches
        : const <BranchModel>[];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 10.h),
              PageHeader(
                title: t('statistics'),
                subtitle: t('statistics_subtitle'),
              ),
              SizedBox(height: 16.h),
              StatisticsFilters(
                filter: state.filter,
                branches: branches,
                onPeriod: _selectPeriod,
                onBranch: (branch) => _run(() => cubit.selectBranch(branch)),
              ),
              SizedBox(height: 8.h),
              SizedBox(
                height: 2,
                child: state is StatisticsLoaded && state.reloading
                    ? const LinearProgressIndicator(minHeight: 2)
                    : null,
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: switch (state) {
                    StatisticsLoaded loaded => RefreshIndicator(
                      onRefresh: _refresh,
                      child: _figures(
                        loaded,
                        canCompareBranches: branches.length > 1,
                      ),
                    ),
                    StatisticsError(:final error) => SingleChildScrollView(
                      child: StatusMessage(
                        icon: Icons.cloud_off_outlined,
                        title: t('statistics_load_error'),
                        subtitle: errorMessage(context, error),
                        action: TextButton(
                          onPressed: cubit.load,
                          child: Text(t('retry')),
                        ),
                      ),
                    ),
                    _ => const StatisticsSkeleton(),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _figures(StatisticsLoaded loaded, {required bool canCompareBranches}) {
    final cubit = context.read<StatisticsCubit>();
    final statistics = loaded.statistics;
    final summary = statistics.summary;

    return ListView(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
      children: [
        if (summary.transactions == 0)
          StatusMessage(
            icon: Icons.insights_outlined,
            title: t('no_statistics'),
            subtitle: t('no_statistics_hint'),
          )
        else ...[
          FadeSlideIn(child: SummaryGrid(summary: summary)),
          if (summary.unpricedTransactions > 0) ...[
            SizedBox(height: 12.h),
            InfoNotice(
              text: t('unpriced_transactions').replaceAll(
                '{count}',
                '${summary.unpricedTransactions}'.ltrIsolated,
              ),
            ),
          ],
          SizedBox(height: 20.h),
          FadeSlideIn(
            delay: const Duration(milliseconds: 80),
            child: HourlyChart(
              hourly: statistics.hourly,
              peakHours: statistics.peakHours,
            ),
          ),
          SizedBox(height: 24.h),
          FadeSlideIn(
            delay: const Duration(milliseconds: 160),
            child: BreakdownSection(
              group: loaded.filter.group,
              rows: loaded.rows,
              canCompareBranches: canCompareBranches,
              onGroup: (group) => _run(() => cubit.selectGroup(group)),
              hasMore: loaded.hasMore,
              failed: loaded.loadMoreFailed,
              onRetry: cubit.loadMore,
            ),
          ),
        ],
      ],
    );
  }
}
