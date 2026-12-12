import 'package:flutter/material.dart';

import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/gradient_button.dart';

/// "Apply the discount"; it slides in once a discount is picked.
class ValidateAccessButton extends StatelessWidget {
  const ValidateAccessButton({
    super.key,
    required this.visible,
    this.isLoading = false,
    this.onPressed,
  });

  final bool visible;
  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.3),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: visible
          ? GradientButton(
              text: AppLocalization.translateKey(context, 'apply_discount'),
              isLoading: isLoading,
              onPressed: onPressed,
            )
          : const SizedBox.shrink(),
    );
  }
}
