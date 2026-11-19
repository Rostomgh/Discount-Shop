import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/constant.dart';
import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/price.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/discount_selector.dart';
import '../../../shared/widgets/labeled_text_field.dart';
import '../logic/discounts_cubit.dart';

/// What the member gets, as the [type] needs it: a percentage (with quick
/// choices), an amount, or the quantities to buy and get. Nothing for
/// descriptive discounts. Put it inside a [Form].
class DiscountValueFields extends StatelessWidget {
  const DiscountValueFields({
    super.key,
    required this.type,
    required this.valueController,
    required this.buyController,
    required this.freeController,
    required this.onChanged,
    this.productPrice,
    this.serverErrors = const {},
  });

  final DiscountType type;

  /// The percentage, or the amount in dinars.
  final TextEditingController valueController;
  final TextEditingController buyController;
  final TextEditingController freeController;

  /// Called with the API's name of the field the partner changed.
  final ValueChanged<String> onChanged;

  /// The chosen product's price in dinars: a special price must be lower.
  final double? productPrice;
  final Map<String, String> serverErrors;

  static final _decimal = FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'));

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    Widget suffix(String text) => Text(
      text,
      style: TextStyle(
        color: AppColors.textMuted,
        fontSize: 15.sp,
        fontWeight: FontWeight.w600,
      ),
    );

    if (type.isPercent) {
      return ValueListenableBuilder(
        valueListenable: valueController,
        builder: (context, value, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabeledTextField(
              label: t('discount_percent'),
              isRequired: true,
              hint: '15',
              controller: valueController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textDirection: TextDirection.ltr,
              inputFormatters: [_decimal, LengthLimitingTextInputFormatter(6)],
              suffix: suffix('%'),
              validator: (text) {
                final percent = parseAmount(text ?? '');
                if ((text ?? '').trim().isEmpty) return t('field_required');
                return percent == null || percent < 0.01 || percent > 100
                    ? t('invalid_percent')
                    : null;
              },
              errorText: serverErrors['value'],
              onChanged: (_) => onChanged('value'),
            ),
            SizedBox(height: 12.h),
            DiscountSelector(
              discounts: DiscountsCubit.percents,
              selected: int.tryParse(value.text.trim()),
              onSelected: (percent) {
                valueController.text = '$percent';
                onChanged('value');
              },
            ),
          ],
        ),
      );
    }

    if (type.isAmount) {
      final productPrice = this.productPrice;
      final special = type == DiscountType.specialPrice;
      return LabeledTextField(
        label: t(special ? 'special_price' : 'amount_off'),
        isRequired: true,
        hint: special && productPrice != null
            ? '${t('product_price_is')} ${productPrice.asPrice} ${t('currency')}'
            : '500',
        controller: valueController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textDirection: TextDirection.ltr,
        inputFormatters: [_decimal, LengthLimitingTextInputFormatter(12)],
        suffix: suffix(t('currency')),
        validator: (text) {
          if ((text ?? '').trim().isEmpty) return t('field_required');
          final amount = parseAmount(text ?? '');
          if (amount == null ||
              amount < 0.01 ||
              amount > AppConstants.maxAmount) {
            return t('invalid_amount');
          }
          if (special && productPrice != null && amount >= productPrice) {
            return t('special_price_too_high');
          }
          return null;
        },
        errorText: serverErrors['value'],
        onChanged: (_) => onChanged('value'),
      );
    }

    if (type == DiscountType.buyGet) {
      String? quantity(String? text) {
        if ((text ?? '').trim().isEmpty) return t('field_required');
        final number = int.tryParse(text!.trim());
        return number == null || number < 1 || number > AppConstants.maxQuantity
            ? t('invalid_number_range')
                  .replaceAll('{min}', '1')
                  .replaceAll('{max}', '${AppConstants.maxQuantity}')
            : null;
      }

      Widget field(
        String key,
        String field,
        TextEditingController controller,
        String hint,
      ) => LabeledTextField(
        label: t(key),
        isRequired: true,
        hint: hint,
        controller: controller,
        keyboardType: TextInputType.number,
        textDirection: TextDirection.ltr,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(4),
        ],
        validator: quantity,
        errorText: serverErrors[field],
        onChanged: (_) => onChanged(field),
      );

      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: field('buy_quantity', 'buy_quantity', buyController, '2'),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: field('free_quantity', 'free_quantity', freeController, '1'),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }
}
