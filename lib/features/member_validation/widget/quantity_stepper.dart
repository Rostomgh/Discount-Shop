import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';

/// "−  2  +": a number between [min] and [max].
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 1000,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    Widget button(IconData icon, int? next) => Material(
      color: next == null ? AppColors.divider : AppColors.chipBackground,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: next == null ? null : () => onChanged(next),
        child: SizedBox.square(
          dimension: 38.w,
          child: Icon(
            icon,
            size: 20.w,
            color: next == null ? AppColors.hint : AppColors.primary,
          ),
        ),
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(Icons.remove_rounded, value > min ? value - 1 : null),
        SizedBox(
          width: 48.w,
          child: Text(
            '$value'.ltrIsolated,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        button(Icons.add_rounded, value < max ? value + 1 : null),
      ],
    );
  }
}
