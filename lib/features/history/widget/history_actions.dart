import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// "Statistics" and "Export" under the history's title. [onExport] gets
/// where the button is on the screen (iPads point the share sheet at it).
class HistoryActions extends StatelessWidget {
  const HistoryActions({
    super.key,
    this.onStatistics,
    this.onExport,
    this.exporting = false,
  });

  final VoidCallback? onStatistics;
  final ValueChanged<Rect?>? onExport;

  /// The export is being prepared: its button shows a spinner.
  final bool exporting;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final onExport = this.onExport;

    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            icon: Icons.insights_outlined,
            label: t('statistics'),
            onTap: onStatistics,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Builder(
            builder: (button) => _ActionButton(
              icon: Icons.file_download_outlined,
              label: t('export_csv'),
              loading: exporting,
              onTap: onExport == null || exporting
                  ? null
                  : () {
                      final box = button.findRenderObject();
                      onExport(
                        box is RenderBox && box.hasSize
                            ? box.localToGlobal(Offset.zero) & box.size
                            : null,
                      );
                    },
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.loading = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14.r);
    final enabled = onTap != null || loading;

    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Material(
        color: AppColors.white,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (loading)
                  SizedBox(
                    width: 18.w,
                    height: 18.w,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                else
                  Icon(
                    icon,
                    size: 20.w,
                    color: enabled ? AppColors.primary : AppColors.icon,
                  ),
                SizedBox(width: 8.w),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: enabled
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
