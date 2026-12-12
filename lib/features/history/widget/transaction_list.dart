import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/fade_slide_in.dart';
import '../../../shared/widgets/load_more_footer.dart';
import '../../../shared/widgets/status_message.dart';
import '../logic/history_cubit.dart';
import '../model/redemption_model.dart';
import 'transaction_card.dart';
import 'transaction_list_skeleton.dart';

/// The transactions matching the search, page after page (pull to
/// refresh), or the loading, empty and error states.
class TransactionList extends StatelessWidget {
  const TransactionList({
    super.key,
    required this.onOpen,
    this.branchNames = const {},
  });

  final ValueChanged<RedemptionModel> onOpen;

  /// Branch id → name, when the store has several branches.
  final Map<int, String> branchNames;

  /// [redemption] has [query] in its title, coupon, products or amounts.
  static bool matches(RedemptionModel redemption, String query) {
    final text = query.trim().toLowerCase();
    if (text.isEmpty) return true;
    return [
      redemption.offerTitle,
      ?redemption.couponCode,
      for (final line in redemption.lines) line.productName,
      if (redemption.purchaseMinor case final purchase?) '${purchase ~/ 100}',
      if (redemption.discountMinor case final discount?) '${discount ~/ 100}',
    ].any((value) => value.toLowerCase().contains(text));
  }

  Future<void> _refresh(BuildContext context) async {
    try {
      await context.read<HistoryCubit>().refresh();
    } catch (e) {
      if (context.mounted) showErrorToast(context, e);
    }
  }

  /// [child] that can be pulled to refresh even when it's not a list.
  Widget _pullable(BuildContext context, Widget child) => RefreshIndicator(
    onRefresh: () => _refresh(context),
    child: LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: child,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final state = context.watch<HistoryCubit>().state;

    final Widget child = switch (state) {
      HistoryInitial() || HistoryLoading() || HistoryLoaded(filtering: true) =>
        const TransactionListSkeleton(key: ValueKey('loading')),
      HistoryError(:final error) => StatusMessage(
        key: const ValueKey('error'),
        icon: Icons.cloud_off_outlined,
        title: t('history_load_error'),
        subtitle: errorMessage(context, error),
        action: TextButton(
          onPressed: context.read<HistoryCubit>().load,
          child: Text(t('retry')),
        ),
      ),
      HistoryLoaded(:final redemptions, :final filter)
          when redemptions.isEmpty =>
        _pullable(
          context,
          StatusMessage(
            key: const ValueKey('empty'),
            icon: Icons.receipt_long_outlined,
            title: t(
              filter.isEmpty ? 'no_transactions' : 'no_filtered_transactions',
            ),
            subtitle: filter.isEmpty ? t('no_transactions_hint') : null,
          ),
        ),
      HistoryLoaded(
        :final redemptions,
        :final query,
        :final hasMore,
        :final loadMoreFailed,
      ) =>
        () {
          final shown = redemptions.where((r) => matches(r, query)).toList();
          if (shown.isEmpty) {
            return _pullable(
              context,
              StatusMessage(
                key: const ValueKey('no-results'),
                icon: Icons.search_off,
                title: t('no_search_results'),
              ),
            );
          }
          return RefreshIndicator(
            key: const ValueKey('list'),
            onRefresh: () => _refresh(context),
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                // The next page before the end is reached.
                if (notification.metrics.extentAfter < 400) {
                  context.read<HistoryCubit>().loadMore();
                }
                return false;
              },
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                itemCount: shown.length + 1,
                itemBuilder: (context, i) {
                  if (i == shown.length) {
                    return LoadMoreFooter(
                      // A search only filters the loaded pages.
                      hasMore: hasMore && query.trim().isEmpty,
                      failed: loadMoreFailed,
                      onRetry: context.read<HistoryCubit>().loadMore,
                    );
                  }
                  final redemption = shown[i];
                  return Padding(
                    key: ValueKey(redemption.id),
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: FadeSlideIn(
                      delay: Duration(milliseconds: 70 * min(i, 6)),
                      child: TransactionCard(
                        redemption: redemption,
                        branchName: branchNames[redemption.branchId],
                        onTap: () => onOpen(redemption),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        }(),
    };

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, if (current != null) current],
      ),
      child: child,
    );
  }
}
