import 'package:flutter/material.dart';

import '../../../core/constant/theme/colors.dart';

/// One square of the code input; shows a single digit.
class OtpBox extends StatelessWidget {
  const OtpBox({
    super.key,
    required this.size,
    this.digit,
    this.isActive = false,
  });

  /// Width and height, already scaled to the screen.
  final double size;
  final String? digit;

  /// True for the box the next digit will go into.
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final highlighted = isActive || digit != null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: highlighted ? AppColors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(size * 0.22),
        border: Border.all(
          color: isActive ? AppColors.primary : AppColors.boxBorder,
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: Text(
        digit ?? '',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: size * 0.38,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
