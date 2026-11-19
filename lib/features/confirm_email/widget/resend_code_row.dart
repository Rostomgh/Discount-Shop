import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/constant.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// "Didn't receive a code? Resend". The link waits
/// [AppConstants.resendCodeDelay] before it can be used, counting down the
/// seconds; give the row a new key when a new code is sent to restart it.
class ResendCodeRow extends StatefulWidget {
  const ResendCodeRow({super.key, this.onResend, this.isSending = false});

  final VoidCallback? onResend;

  /// True while a new code is being requested.
  final bool isSending;

  @override
  State<ResendCodeRow> createState() => _ResendCodeRowState();
}

class _ResendCodeRowState extends State<ResendCodeRow> {
  late int _secondsLeft = AppConstants.resendCodeDelay.inSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final waiting = _secondsLeft > 0;
    final enabled = !waiting && !widget.isSending;

    final style = TextStyle(
      color: AppColors.primary,
      fontSize: 14.sp,
      fontWeight: FontWeight.w500,
    );

    // Wrap moves "Resend" to the next line if a translation is too long.
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6.w,
      children: [
        Text(t('code_not_received'), style: style),
        GestureDetector(
          onTap: enabled ? widget.onResend : null,
          child: Text(
            waiting
                ? t(
                    'resend_in',
                  ).replaceAll('{seconds}', '$_secondsLeft'.ltrIsolated)
                : t('resend'),
            style: style.copyWith(
              color: enabled ? AppColors.primary : AppColors.hint,
              fontWeight: FontWeight.w700,
              decoration: enabled ? TextDecoration.underline : null,
              decorationColor: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
