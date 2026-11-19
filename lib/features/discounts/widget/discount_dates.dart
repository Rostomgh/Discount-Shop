import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import 'date_field.dart';

/// The first and last days of a discount, side by side. A discount
/// starting today starts now; it ends at the end of its last day.
class DiscountDates extends StatelessWidget {
  const DiscountDates({
    super.key,
    required this.startsAt,
    required this.endsAt,
    required this.onChanged,
    this.originalStart,
    this.errorText,
  });

  final DateTime startsAt;
  final DateTime endsAt;
  final void Function(DateTime startsAt, DateTime endsAt) onChanged;

  /// The start of the discount being changed, which may be past: it can be
  /// kept.
  final DateTime? originalStart;
  final String? errorText;

  static DateTime _clamp(DateTime day, DateTime first, DateTime last) =>
      day.isBefore(first) ? first : (day.isAfter(last) ? last : day);

  Future<void> _pickStart(BuildContext context) async {
    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    final original = originalStart;
    final first = original != null && original.isBefore(today)
        ? DateUtils.dateOnly(original)
        : today;
    final last = today.add(const Duration(days: 365 * 2));
    final picked = await showDatePicker(
      context: context,
      initialDate: _clamp(DateUtils.dateOnly(startsAt), first, last),
      firstDate: first,
      lastDate: last,
    );
    if (picked == null) return;

    final start = original != null && DateUtils.isSameDay(picked, original)
        ? original
        : (DateUtils.isSameDay(picked, now) ? now : picked);
    // The end moves along when it would come first.
    final end = endsAt.isAfter(start)
        ? endsAt
        : DateTime(picked.year, picked.month, picked.day + 30, 23, 59, 59);
    onChanged(start, end);
  }

  Future<void> _pickEnd(BuildContext context) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final startDay = DateUtils.dateOnly(startsAt);
    final first = startDay.isAfter(today) ? startDay : today;
    final last = first.add(const Duration(days: 365 * 3));
    final picked = await showDatePicker(
      context: context,
      initialDate: _clamp(DateUtils.dateOnly(endsAt), first, last),
      firstDate: first,
      lastDate: last,
    );
    if (picked == null) return;
    onChanged(
      startsAt,
      DateTime(picked.year, picked.month, picked.day, 23, 59, 59),
    );
  }

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final hasError = errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: DateField(
                label: t('start_date'),
                date: startsAt,
                hasError: hasError,
                onTap: () => _pickStart(context),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: DateField(
                label: t('end_date'),
                date: endsAt,
                hasError: hasError,
                onTap: () => _pickEnd(context),
              ),
            ),
          ],
        ),
        if (hasError)
          Padding(
            padding: EdgeInsets.only(top: 8.h),
            child: Text(
              errorText!,
              style: TextStyle(color: AppColors.error, fontSize: 12.sp),
            ),
          ),
      ],
    );
  }
}
