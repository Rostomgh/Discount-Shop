import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/constant.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/price.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/labeled_text_field.dart';

/// The optional rules of a discount, folded under "More options": the
/// smallest purchase, the largest discount, how many times it can be used,
/// and whether members need a coupon code. Put it inside a [Form]: folded
/// fields are still checked.
class DiscountOptions extends StatelessWidget {
  const DiscountOptions({
    super.key,
    required this.minimumController,
    required this.capController,
    required this.totalLimitController,
    required this.memberLimitController,
    required this.couponRequired,
    required this.onCouponRequiredChanged,
    required this.expanded,
    required this.onExpandedChanged,
    required this.onChanged,
    this.showCap = true,
    this.serverErrors = const {},
  });

  /// Amounts in dinars.
  final TextEditingController minimumController;
  final TextEditingController capController;
  final TextEditingController totalLimitController;
  final TextEditingController memberLimitController;
  final bool couponRequired;
  final ValueChanged<bool> onCouponRequiredChanged;
  final bool expanded;
  final ValueChanged<bool> onExpandedChanged;

  /// Called with the API's name of the field the partner changed.
  final ValueChanged<String> onChanged;

  /// Descriptive discounts have no largest amount.
  final bool showCap;
  final Map<String, String> serverErrors;

  /// The API's names of the fields inside.
  static const fields = [
    'minimum_minor',
    'cap_minor',
    'total_limit',
    'member_limit',
    'coupon_required',
  ];

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final errors = serverErrors;
    final currency = Text(
      t('currency'),
      style: TextStyle(
        color: AppColors.textMuted,
        fontSize: 15.sp,
        fontWeight: FontWeight.w600,
      ),
    );

    String? amount(String? text) {
      if ((text ?? '').trim().isEmpty) return null;
      final value = parseAmount(text!);
      return value == null || value < 0 || value > AppConstants.maxAmount
          ? t('invalid_amount')
          : null;
    }

    String? limit(String? text) {
      if ((text ?? '').trim().isEmpty) return null;
      final value = int.tryParse(text!.trim());
      return value == null || value < 1 ? t('invalid_quantity') : null;
    }

    Widget amountField(
      String key,
      String field,
      TextEditingController controller,
    ) => LabeledTextField(
      label: t(key),
      hint: t('optional'),
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textDirection: TextDirection.ltr,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
        LengthLimitingTextInputFormatter(12),
      ],
      suffix: currency,
      validator: amount,
      errorText: errors[field],
      onChanged: (_) => onChanged(field),
    );

    Widget limitField(
      String key,
      String field,
      TextEditingController controller,
    ) => LabeledTextField(
      label: t(key),
      hint: t('unlimited'),
      controller: controller,
      keyboardType: TextInputType.number,
      textDirection: TextDirection.ltr,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(9),
      ],
      validator: limit,
      errorText: errors[field],
      onChanged: (_) => onChanged(field),
    );

    final gap = SizedBox(height: 18.h);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: () => onExpandedChanged(!expanded),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Row(
              children: [
                Icon(Icons.tune_rounded, color: AppColors.primary, size: 20.w),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    t('more_options'),
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.primary,
                    size: 24.w,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          // Kept (hidden) while folded, so the form still checks them.
          child: Visibility(
            visible: expanded,
            maintainState: true,
            child: Padding(
              padding: EdgeInsets.only(top: 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  amountField(
                    'minimum_purchase',
                    'minimum_minor',
                    minimumController,
                  ),
                  if (showCap) ...[
                    gap,
                    amountField('maximum_discount', 'cap_minor', capController),
                  ],
                  gap,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: limitField(
                          'total_limit',
                          'total_limit',
                          totalLimitController,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: limitField(
                          'member_limit',
                          'member_limit',
                          memberLimitController,
                        ),
                      ),
                    ],
                  ),
                  gap,
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: couponRequired,
                    onChanged: onCouponRequiredChanged,
                    activeTrackColor: AppColors.primary,
                    title: Text(
                      t('coupon_required'),
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      t('coupon_required_hint'),
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
