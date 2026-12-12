import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:toastification/toastification.dart';

import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/dep_inj.dart';
import '../../../shared/utils/file_sharer.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/status_message.dart';
import '../../discounts/logic/discounts_cubit.dart';
import '../../discounts/model/discount_model.dart';
import '../../profile/logic/profile_cubit.dart';
import '../logic/history_cubit.dart';
import '../model/history_filter_model.dart';
import '../model/redemption_model.dart';
import '../widget/cancel_transaction_dialog.dart';
import '../widget/history_actions.dart';
import '../widget/history_filter_sheet.dart';
import '../widget/history_title.dart';
import '../widget/transaction_details_sheet.dart';
import '../widget/transaction_list.dart';
import '../widget/transaction_search_bar.dart';
import '../widget/transactions_header.dart';

/// Second tab of the navigation bar: the discounts applied in the store,
/// with a search, filters (period, status, branch, discount), cancelling a
/// recent one, the statistics and an export as CSV.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<HistoryCubit>();
    if (cubit.state is HistoryInitial || cubit.state is HistoryError) {
      cubit.load();
    }
  }

  String t(String key) => AppLocalization.translateKey(context, key);

  Future<void> _open(
    RedemptionModel redemption, {
    String? branchName,
    required bool canCancel,
  }) async {
    final cancel = await TransactionDetailsSheet.show(
      context,
      redemption: redemption,
      branchName: branchName,
      canCancel: canCancel,
    );
    if (!cancel || !mounted) return;
    final reason = await CancelTransactionDialog.show(context);
    if (reason == null || !mounted) return;
    try {
      await context.read<HistoryCubit>().cancel(redemption, reason);
      if (mounted) showToast(context, t('transaction_cancelled'));
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    }
  }

  Future<void> _applyFilter(HistoryFilterModel filter) async {
    try {
      await context.read<HistoryCubit>().applyFilter(filter);
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    }
  }

  /// The store's discounts (loaded by the home tab) that may have been
  /// applied: approved, even if suspended later. The others never were.
  List<DiscountModel> _appliedDiscounts() =>
      switch (context.read<DiscountsCubit>().state) {
        DiscountsLoaded(:final discounts) => [
          for (final discount in discounts)
            if (discount.status == 'approved' || discount.status == 'suspended')
              discount,
        ],
        _ => const [],
      };

  Future<void> _openFilters() async {
    final profile = context.read<ProfileCubit>().state;
    final filter = await HistoryFilterSheet.show(
      context,
      filter: context.read<HistoryCubit>().filter,
      branches: profile is ProfileLoaded ? profile.branches : const [],
      discounts: _appliedDiscounts(),
    );
    if (filter != null && mounted) await _applyFilter(filter);
  }

  /// Shares the history the filters keep as a CSV file.
  Future<void> _export(Rect? origin) async {
    final cubit = context.read<HistoryCubit>();
    if (_exporting) return;
    if (cubit.state case HistoryLoaded(total: 0, filtering: false)) {
      showToast(context, t('nothing_to_export'), type: ToastificationType.info);
      return;
    }
    final name = cubit.filter.exportName;
    setState(() => _exporting = true);
    try {
      final file = await cubit.export();
      await DepInj.locator<FileSharer>().share(
        file,
        name: name,
        mimeType: 'text/csv',
        origin: origin,
      );
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HistoryCubit>().state;
    final profile = context.watch<ProfileCubit>().state;
    final discountsState = context.watch<DiscountsCubit>().state;
    final access = profile is ProfileLoaded ? profile.access : null;
    // Branch names only help when there are several branches.
    final branchNames = profile is ProfileLoaded && profile.branches.length > 1
        ? {for (final branch in profile.branches) branch.id: branch.name}
        : const <int, String>{};
    final loaded = state is HistoryLoaded ? state : null;
    // The title of the filter's discount.
    String? discountTitle(int id) {
      if (discountsState case DiscountsLoaded(:final discounts)) {
        final discount = discounts.where((d) => d.id == id).firstOrNull;
        if (discount != null) return discount.title;
      }
      // Not in the list: the title it was applied with.
      final redemptions = loaded?.redemptions ?? const <RedemptionModel>[];
      return redemptions.where((r) => r.offerId == id).firstOrNull?.offerTitle;
    }

    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 24.h),
            const HistoryTitle(),
            if (access != null && !access.canViewHistory)
              Expanded(
                child: Center(
                  child: StatusMessage(
                    icon: Icons.lock_outline_rounded,
                    title: t('cannot_view_history'),
                  ),
                ),
              )
            else ...[
              SizedBox(height: 18.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: HistoryActions(
                  onStatistics: () =>
                      Navigator.pushNamed(context, Routes.statistics),
                  onExport: loaded == null || loaded.filtering ? null : _export,
                  exporting: _exporting,
                ),
              ),
              SizedBox(height: 14.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: TransactionSearchBar(
                  onFilter: loaded == null ? null : _openFilters,
                ),
              ),
              SizedBox(height: 16.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 22.w),
                child: TransactionsHeader(
                  filter: loaded?.filter ?? const HistoryFilterModel(),
                  branchName: switch (profile) {
                    ProfileLoaded(:final branches) =>
                      branches
                          .where((b) => b.id == loaded?.filter.branchId)
                          .firstOrNull
                          ?.name,
                    _ => null,
                  },
                  discountTitle: switch (loaded?.filter.offerId) {
                    final id? => discountTitle(id),
                    null => null,
                  },
                  total: loaded == null || loaded.filtering
                      ? null
                      : loaded.total,
                  onClear: loaded == null || loaded.filter.isEmpty
                      ? null
                      : () => _applyFilter(const HistoryFilterModel()),
                ),
              ),
              SizedBox(height: 8.h),
              Expanded(
                child: TransactionList(
                  branchNames: branchNames,
                  onOpen: (redemption) => _open(
                    redemption,
                    branchName: branchNames[redemption.branchId],
                    canCancel: access?.canCancelRedemptions ?? false,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
