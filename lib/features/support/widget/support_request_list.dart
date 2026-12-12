import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../shared/widgets/fade_slide_in.dart';
import '../../../shared/widgets/load_more_footer.dart';
import '../logic/support_cubit.dart';
import 'support_request_card.dart';

/// The loaded messages, newest first; a spinner (or Retry after an error)
/// at the end while more pages load.
class SupportRequestList extends StatelessWidget {
  const SupportRequestList({
    super.key,
    required this.state,
    required this.controller,
    required this.onRetry,
  });

  final SupportLoaded state;
  final ScrollController controller;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final requests = state.requests;

    return ListView.separated(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
      itemCount: requests.length + 1,
      separatorBuilder: (_, _) => SizedBox(height: 12.h),
      itemBuilder: (context, i) {
        if (i == requests.length) {
          return LoadMoreFooter(
            hasMore: state.hasMore,
            failed: state.loadMoreFailed,
            onRetry: onRetry,
          );
        }
        final request = requests[i];
        return FadeSlideIn(
          key: ValueKey(request.id),
          delay: Duration(milliseconds: 50 * i.clamp(0, 6)),
          child: SupportRequestCard(request: request),
        );
      },
    );
  }
}
