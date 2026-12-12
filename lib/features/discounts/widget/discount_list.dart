import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../shared/widgets/fade_slide_in.dart';
import '../model/discount_model.dart';
import 'discount_card.dart';

/// The discounts, arriving one after another; pull down to load them
/// again. Without [onPausedChanged] and [onEdit] (the partner may not
/// change discounts), they can only be read.
class DiscountList extends StatelessWidget {
  const DiscountList({
    super.key,
    required this.discounts,
    required this.onRefresh,
    this.busy = const {},
    this.onPausedChanged,
    this.onEdit,
    this.onCoupons,
  });

  final List<DiscountModel> discounts;
  final Future<void> Function() onRefresh;

  /// Ids of the discounts being paused or reactivated.
  final Set<int> busy;
  final void Function(DiscountModel discount, bool paused)? onPausedChanged;
  final ValueChanged<DiscountModel>? onEdit;
  final ValueChanged<DiscountModel>? onCoupons;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
        itemCount: discounts.length,
        separatorBuilder: (_, _) => SizedBox(height: 12.h),
        itemBuilder: (context, i) {
          final discount = discounts[i];
          final onPausedChanged = this.onPausedChanged;
          final onEdit = this.onEdit;
          final onCoupons = this.onCoupons;
          // Keyed by id, so the others don't animate again when one is
          // added.
          return FadeSlideIn(
            key: ValueKey(discount.id),
            delay: Duration(milliseconds: 70 * i.clamp(0, 6)),
            child: DiscountCard(
              discount: discount,
              busy: busy.contains(discount.id),
              onPausedChanged: onPausedChanged == null
                  ? null
                  : (paused) => onPausedChanged(discount, paused),
              onTap: onEdit == null || !discount.isEditable
                  ? null
                  : () => onEdit(discount),
              onCoupons: onCoupons == null || !discount.couponRequired
                  ? null
                  : () => onCoupons(discount),
            ),
          );
        },
      ),
    );
  }
}
