import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/app_text_field.dart';

/// Asks why a discount is cancelled (the API keeps the reason). Pops with
/// the reason, or null.
class CancelTransactionDialog extends StatefulWidget {
  const CancelTransactionDialog({super.key});

  static Future<String?> show(BuildContext context) => showDialog<String>(
    context: context,
    builder: (_) => const CancelTransactionDialog(),
  );

  @override
  State<CancelTransactionDialog> createState() =>
      _CancelTransactionDialogState();
}

class _CancelTransactionDialogState extends State<CancelTransactionDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);

    return AlertDialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22.r)),
      title: Text(
        t('cancel_transaction_title'),
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 19.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t('cancel_transaction_message'),
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14.sp,
              height: 1.4,
            ),
          ),
          SizedBox(height: 14.h),
          AppTextField(
            hint: t('cancel_reason_hint'),
            controller: _reason,
            textCapitalization: TextCapitalization.sentences,
            minLines: 2,
            maxLines: 4,
            inputFormatters: [LengthLimitingTextInputFormatter(1000)],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t('keep')),
        ),
        ValueListenableBuilder(
          valueListenable: _reason,
          builder: (_, value, _) => TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: value.text.trim().isEmpty
                ? null
                : () => Navigator.pop(context, value.text.trim()),
            child: Text(t('cancel_transaction')),
          ),
        ),
      ],
    );
  }
}
