import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/price.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/product_photo.dart';
import '../../discounts/model/discount_model.dart';
import '../../products/model/product_model.dart';
import 'discount_badge.dart';
import 'product_status_chip.dart';

/// One product: photo, name, category, price, and its live [discount]
/// (a badge and the lower price), or its review status while it isn't
/// approved.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.categoryName,
    this.discount,
    this.onTap,
  });

  final ProductModel product;
  final String? categoryName;
  final DiscountModel? discount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final currency = t('currency');
    final discount = this.discount;
    final newPrice = discount?.unitPriceMinor(product.priceMinor);
    final label = discount?.valueLabel(currency) ?? '';
    final category = categoryName;
    final tag = product.tags.isEmpty ? null : product.tags.first;
    final radius = BorderRadius.circular(18.r);

    return Material(
      color: AppColors.white,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Ink(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: AppColors.divider),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              ProductPhoto(
                size: 72.w,
                url: product.image?.thumbnailUrl ?? product.image?.url,
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (category != null ||
                        !product.isApproved ||
                        tag != null) ...[
                      SizedBox(height: 5.h),
                      Row(
                        children: [
                          if (category != null)
                            Flexible(
                              child: Text(
                                category,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 13.sp,
                                ),
                              ),
                            ),
                          if (category != null) SizedBox(width: 8.w),
                          if (!product.isApproved)
                            Flexible(
                              child: ProductStatusChip(status: product.status),
                            )
                          else if (tag != null)
                            Flexible(child: _TagPill(tag)),
                        ],
                      ),
                    ],
                    SizedBox(height: 8.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: Text(
                            '${(newPrice ?? product.priceMinor).fromMinor.asPrice} $currency',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (newPrice != null) ...[
                          SizedBox(width: 8.w),
                          Flexible(
                            child: Text(
                              '${product.price.asPrice} $currency',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13.sp,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: AppColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (label.isNotEmpty) ...[
                SizedBox(width: 10.w),
                DiscountBadge(label: label),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: AppColors.chipBackground,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
