import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/price.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/info_notice.dart';
import '../../../shared/widgets/product_photo.dart';
import '../../discounts/model/discount_model.dart';
import '../../products/model/product_model.dart';
import 'product_status_chip.dart';

/// A product's details in a bottom sheet: photo, price, status,
/// description, tags and its discounts, with the actions the partner may
/// take. Pops with the chosen [ProductAction].
class ProductDetailsSheet extends StatelessWidget {
  const ProductDetailsSheet({
    super.key,
    required this.product,
    required this.discounts,
    this.categoryName,
    this.canManageProducts = false,
    this.canManageOffers = false,
  });

  final ProductModel product;

  /// Every discount about it, whatever its status.
  final List<DiscountModel> discounts;
  final String? categoryName;
  final bool canManageProducts;
  final bool canManageOffers;

  static Future<ProductAction?> show(
    BuildContext context, {
    required ProductModel product,
    required List<DiscountModel> discounts,
    String? categoryName,
    bool canManageProducts = false,
    bool canManageOffers = false,
  }) {
    return showModalBottomSheet<ProductAction>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => ProductDetailsSheet(
        product: product,
        discounts: discounts,
        categoryName: categoryName,
        canManageProducts: canManageProducts,
        canManageOffers: canManageOffers,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final currency = t('currency');
    final description = product.description;
    final reason = product.reviewReason;
    final sectionTitle = TextStyle(
      color: AppColors.textPrimary,
      fontSize: 15.sp,
      fontWeight: FontWeight.w700,
    );

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.boxBorder,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              SizedBox(height: 18.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProductPhoto(size: 96.w, url: product.image?.url),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (categoryName != null) ...[
                          SizedBox(height: 3.h),
                          Text(
                            categoryName!,
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13.sp,
                            ),
                          ),
                        ],
                        SizedBox(height: 6.h),
                        Text(
                          '${product.price.asPrice} $currency',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (!product.isApproved) ...[
                          SizedBox(height: 6.h),
                          ProductStatusChip(status: product.status),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (product.isRejected &&
                  reason != null &&
                  reason.trim().isNotEmpty) ...[
                SizedBox(height: 12.h),
                Text(
                  '${t('review_reason')} $reason',
                  style: TextStyle(color: AppColors.error, fontSize: 13.sp),
                ),
              ],
              if (description != null) ...[
                SizedBox(height: 16.h),
                Text(
                  description,
                  style: TextStyle(
                    color: AppColors.textBody,
                    fontSize: 14.sp,
                    height: 1.4,
                  ),
                ),
              ],
              if (product.tags.isNotEmpty) ...[
                SizedBox(height: 12.h),
                Wrap(
                  spacing: 6.w,
                  runSpacing: 6.h,
                  children: [
                    for (final tag in product.tags)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.chipBackground,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          tag,
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              SizedBox(height: 20.h),
              Text(t('product_discounts'), style: sectionTitle),
              SizedBox(height: 8.h),
              if (discounts.isEmpty)
                Text(
                  t('no_product_discounts'),
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13.sp),
                )
              else
                for (final discount in discounts)
                  _DiscountRow(discount: discount, currency: currency),
              if (!product.isApproved) ...[
                SizedBox(height: 12.h),
                InfoNotice(text: t('product_review_notice')),
              ],
              SizedBox(height: 20.h),
              if (canManageOffers && product.isApproved)
                GradientButton(
                  text: t('add_a_discount'),
                  onPressed: () =>
                      Navigator.pop(context, ProductAction.addDiscount),
                ),
              if (canManageProducts) ...[
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            Navigator.pop(context, ProductAction.edit),
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(t('edit_product')),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            Navigator.pop(context, ProductAction.archive),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                        ),
                        icon: const Icon(Icons.archive_outlined),
                        label: Text(t('archive_product')),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One discount of the product: what it gives, its title and status.
class _DiscountRow extends StatelessWidget {
  const _DiscountRow({required this.discount, required this.currency});

  final DiscountModel discount;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final label = discount.valueLabel(currency);
    final live = discount.isLive;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Row(
        children: [
          Container(
            constraints: BoxConstraints(minWidth: 56.w),
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: live ? AppColors.primary : AppColors.divider,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: label.isEmpty
                ? Icon(
                    Icons.card_giftcard_rounded,
                    color: live ? AppColors.white : AppColors.textMuted,
                    size: 18.w,
                  )
                : Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: live ? AppColors.white : AppColors.textSecondary,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  discount.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  AppLocalization.translateKey(
                    context,
                    'discount_status_${discount.displayStatus.name}',
                  ),
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
