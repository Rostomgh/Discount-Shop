import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// "We emailed a 6-digit code to" followed by the address.
class CodeSentText extends StatelessWidget {
  const CodeSentText({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: AppLocalization.translateKey(context, 'email_code_sent'),
        children: [
          if (email.isNotEmpty)
            TextSpan(
              // Isolated so the address stays in order inside Arabic text.
              text: ' ${email.ltrIsolated}',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
      textAlign: TextAlign.center,
      style: TextStyle(color: AppColors.textBody, fontSize: 18.sp, height: 1.6),
    );
  }
}
