import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/fade_slide_in.dart';
import '../../../shared/widgets/load_more_footer.dart';
import '../logic/coupons_cubit.dart';
import '../model/discount_model.dart';
import 'coupon_card.dart';

/// The loaded coupon codes, their count first; a spinner (or Retry after
/// an error) at the end while more pages load.
class CouponList extends StatelessWidget {
  const CouponList({
    super.key,
    required this.state,
    required this.controller,
    required this.onCopy,
    required this.onActiveChanged,
    required this.onRetry,
  });

  final CouponsLoaded state;
  final ScrollController controller;
  final ValueChanged<CouponModel> onCopy;
  final void Function(CouponModel coupon, bool active) onActiveChanged;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final coupons = state.coupons;

    return ListView.separated(
      controller: controller,
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
      // The count, the codes, then a spinner or Retry while more pages
      // load.
      itemCount: coupons.length + 2,
      separatorBuilder: (_, _) => SizedBox(height: 10.h),
      itemBuilder: (context, i) {
        if (i == 0) {
          return Text(
            t(
              'codes_count',
            ).replaceAll('{count}', '${state.total}'.ltrIsolated),
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          );
        }
        if (i == coupons.length + 1) {
          return LoadMoreFooter(
            hasMore: state.hasMore,
            failed: state.loadMoreFailed,
            onRetry: onRetry,
          );
        }
        final coupon = coupons[i - 1];
        return FadeSlideIn(
          key: ValueKey(coupon.id),
          delay: Duration(milliseconds: 50 * (i - 1).clamp(0, 6)),
          child: CouponCard(
            coupon: coupon,
            busy: state.busy.contains(coupon.id),
            onCopy: () => onCopy(coupon),
            onActiveChanged: (active) => onActiveChanged(coupon, active),
          ),
        );
      },
    );
  }
}
