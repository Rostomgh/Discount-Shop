import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../utils/localization/app_ localization.dart';

/// The end of a list loaded page after page: a spinner while there are
/// more items, Retry after a failed page, nothing once all are shown.
class LoadMoreFooter extends StatelessWidget {
  const LoadMoreFooter({
    super.key,
    required this.hasMore,
    required this.failed,
    required this.onRetry,
  });

  final bool hasMore;
  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (failed) {
      return Center(
        child: TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: Text(AppLocalization.translateKey(context, 'retry')),
        ),
      );
    }
    if (!hasMore) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.all(12.w),
      child: const Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
    );
  }
}
