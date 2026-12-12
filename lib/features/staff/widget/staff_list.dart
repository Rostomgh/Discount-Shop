import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/fade_slide_in.dart';
import '../../../shared/widgets/load_more_footer.dart';
import '../logic/staff_cubit.dart';
import '../model/staff_model.dart';
import 'staff_card.dart';

/// The loaded staff, their count first; a spinner (or Retry after an
/// error) at the end while more pages load.
class StaffList extends StatelessWidget {
  const StaffList({
    super.key,
    required this.state,
    required this.controller,
    required this.onOpen,
    required this.onRetry,
    this.userId,
  });

  final StaffLoaded state;
  final ScrollController controller;
  final ValueChanged<StaffModel> onOpen;
  final VoidCallback onRetry;

  /// The signed-in partner's account: their own access can't be changed
  /// here.
  final int? userId;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final members = state.members;

    return ListView.separated(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
      // The count, the members, then a spinner or Retry while more pages
      // load.
      itemCount: members.length + 2,
      separatorBuilder: (_, _) => SizedBox(height: 10.h),
      itemBuilder: (context, i) {
        if (i == 0) {
          return Text(
            t(
              'staff_count',
            ).replaceAll('{count}', '${state.total}'.ltrIsolated),
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          );
        }
        if (i == members.length + 1) {
          return LoadMoreFooter(
            hasMore: state.hasMore,
            failed: state.loadMoreFailed,
            onRetry: onRetry,
          );
        }
        final member = members[i - 1];
        final isYou = member.userId == userId;
        return FadeSlideIn(
          key: ValueKey(member.userId),
          delay: Duration(milliseconds: 50 * (i - 1).clamp(0, 6)),
          child: StaffCard(
            member: member,
            isYou: isYou,
            onTap: isYou ? null : () => onOpen(member),
          ),
        );
      },
    );
  }
}
