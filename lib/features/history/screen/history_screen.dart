import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/status_message.dart';
import '../../profile/logic/profile_cubit.dart';
import '../logic/history_cubit.dart';
import '../model/redemption_model.dart';
import '../widget/cancel_transaction_dialog.dart';
import '../widget/history_title.dart';
import '../widget/transaction_details_sheet.dart';
import '../widget/transaction_list.dart';
import '../widget/transaction_search_bar.dart';
import '../widget/transactions_header.dart';

/// Second tab of the navigation bar: the discounts applied in the store,
/// with a search, a day filter, and cancelling a recent one.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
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

  Future<void> _clearDate() async {
    try {
      await context.read<HistoryCubit>().selectDate(null);
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HistoryCubit>().state;
    final profile = context.watch<ProfileCubit>().state;
    final access = profile is ProfileLoaded ? profile.access : null;
    // Branch names only help when there are several branches.
    final branchNames = profile is ProfileLoaded && profile.branches.length > 1
        ? {for (final branch in profile.branches) branch.id: branch.name}
        : const <int, String>{};
    final loaded = state is HistoryLoaded ? state : null;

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
              SizedBox(height: 22.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: const TransactionSearchBar(),
              ),
              SizedBox(height: 16.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 22.w),
                child: TransactionsHeader(
                  date: loaded?.date,
                  total: loaded == null || loaded.filtering
                      ? null
                      : loaded.total,
                  onClearDate: loaded?.date == null ? null : _clearDate,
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
