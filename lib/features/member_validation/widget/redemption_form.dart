import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/constant.dart';
import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../core/extensions/price.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/field_label.dart';
import '../../../shared/widgets/labeled_text_field.dart';
import '../../discounts/model/discount_model.dart';
import '../../products/model/product_model.dart';
import '../model/redemption_input_model.dart';
import 'quantity_stepper.dart';

/// What the partner says about the purchase the picked [offer] is applied
/// to (its amount, or the quantities bought, and the member's coupon), and
/// what the member will pay. Put it inside a [Form].
class RedemptionForm extends StatelessWidget {
  const RedemptionForm({
    super.key,
    required this.offer,
    required this.products,
    required this.amountController,
    required this.couponController,
    required this.quantity,
    required this.onQuantityChanged,
    required this.input,
    required this.onChanged,
    this.serverErrors = const {},
  });

  final DiscountModel offer;

  /// The offer's products, once loaded (for their names and prices).
  final Map<int, ProductModel> products;
  final TextEditingController amountController;
  final TextEditingController couponController;

  /// Units of the discount's product, or sets of a bundle's products.
  final int quantity;
  final ValueChanged<int> onQuantityChanged;

  /// The purchase as typed so far, for the summary.
  final RedemptionInputModel input;

  /// Called with the API's name of the field that changed.
  final ValueChanged<String> onChanged;
  final Map<String, String> serverErrors;

  /// The discount is computed on the purchase amount (or needs it for its
  /// minimum).
  static bool asksAmount(DiscountModel offer) => switch (offer.type) {
    DiscountType.percentage || DiscountType.fixed => true,
    DiscountType.descriptive => offer.minimumMinor > 0,
    _ => false,
  };

  /// The discount is computed on the products bought.
  static bool asksItems(DiscountModel offer) => switch (offer.type) {
    DiscountType.percentage ||
    DiscountType.fixed ||
    DiscountType.descriptive => false,
    _ => true,
  };

  /// The quantity first shown: enough for the discount to apply.
  static int startQuantity(DiscountModel offer) =>
      offer.type == DiscountType.buyGet
      ? ((offer.buyQuantity ?? 0) + (offer.freeQuantity ?? 0)).clamp(
          1,
          AppConstants.maxQuantity,
        )
      : 1;

  /// Product id → quantity bought, for [quantity] units (or sets).
  static Map<int, int> itemsOf(DiscountModel offer, int quantity) {
    if (offer.type == DiscountType.bundle) {
      return {
        for (final item in offer.bundleItems)
          item.productId: item.quantity * quantity,
      };
    }
    final id = offer.productId;
    return id == null ? const {} : {id: quantity};
  }

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final currency = t('currency');
    final prices = {
      for (final MapEntry(:key, :value) in products.entries)
        key: value.priceMinor,
    };
    final total = input.purchaseTotal(prices);
    final discount = input.estimateDiscount(offer, prices);
    String name(int id) => products[id]?.name ?? '${t('product')} #$id';
    String price(int minor) => '${minor.fromMinor.asPrice} $currency';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (asksAmount(offer))
          LabeledTextField(
            label: t('purchase_amount'),
            isRequired: true,
            hint: '2500',
            controller: amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textDirection: TextDirection.ltr,
            textInputAction: offer.couponRequired
                ? TextInputAction.next
                : TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]')),
              LengthLimitingTextInputFormatter(12),
            ],
            suffix: Text(
              currency,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            validator: (text) {
              if ((text ?? '').trim().isEmpty) return t('field_required');
              final amount = parseAmount(text!);
              if (amount == null ||
                  amount < 0.01 ||
                  amount > AppConstants.maxAmount) {
                return t('invalid_amount');
              }
              if (toMinor(amount) < offer.minimumMinor) {
                return t(
                  'minimum_purchase_is',
                ).replaceAll('{amount}', price(offer.minimumMinor));
              }
              return null;
            },
            errorText: serverErrors['purchase_minor'],
            onChanged: (_) => onChanged('purchase_minor'),
          ),
        if (asksItems(offer)) ...[
          FieldLabel(
            t(
              offer.type == DiscountType.bundle
                  ? 'bundles_bought'
                  : 'quantity_bought',
            ),
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  offer.type == DiscountType.bundle
                      ? [
                          for (final item in offer.bundleItems)
                            '${'${item.quantity}'.ltrIsolated} × ${name(item.productId)}',
                        ].join('\n')
                      : [
                          name(offer.productId ?? 0),
                          if (products[offer.productId] case final product?)
                            price(product.priceMinor),
                        ].join(' · '),
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15.sp,
                    height: 1.35,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              QuantityStepper(
                value: quantity,
                max: AppConstants.maxQuantity,
                onChanged: onQuantityChanged,
              ),
            ],
          ),
          if (serverErrors['items'] case final error?) ...[
            SizedBox(height: 6.h),
            Text(
              error,
              style: TextStyle(color: AppColors.error, fontSize: 12.sp),
            ),
          ],
        ],
        if (offer.couponRequired) ...[
          if (asksAmount(offer) || asksItems(offer)) SizedBox(height: 18.h),
          LabeledTextField(
            label: t('coupon_code'),
            isRequired: true,
            hint: t('coupon_code_hint'),
            controller: couponController,
            autocorrect: false,
            textCapitalization: TextCapitalization.characters,
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9-]')),
              LengthLimitingTextInputFormatter(64),
            ],
            validator: (text) {
              final code = (text ?? '').trim().toUpperCase();
              if (code.isEmpty) return t('field_required');
              return AppConstants.couponCodePattern.hasMatch(code)
                  ? null
                  : t('invalid_coupon_code');
            },
            errorText: serverErrors['coupon_code'],
            onChanged: (_) => onChanged('coupon_code'),
          ),
        ],
        if (total != null && discount != null) ...[
          SizedBox(height: 18.h),
          _Summary(
            lines: [
              (t('purchase'), price(total), false),
              (
                t('discount'),
                '${(-discount).fromMinor.asPrice} $currency',
                false,
              ),
              (t('to_pay'), price(total - discount), true),
            ],
          ),
        ],
      ],
    );
  }
}

/// The purchase, the discount and what the member pays.
class _Summary extends StatelessWidget {
  const _Summary({required this.lines});

  /// Label, amount, and whether it's the total.
  final List<(String, String, bool)> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.chipBackground,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        children: [
          for (final (label, amount, strong) in lines)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 3.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: strong
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                        fontSize: strong ? 16.sp : 14.sp,
                        fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                  Text(
                    amount,
                    style: TextStyle(
                      color: strong ? AppColors.primary : AppColors.textPrimary,
                      fontSize: strong ? 18.sp : 14.sp,
                      fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
