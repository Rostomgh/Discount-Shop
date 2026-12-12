import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// The kinds of discount the partner can make, as chips, with a line that
/// explains the chosen one.
class DiscountTypeSelector extends StatelessWidget {
  const DiscountTypeSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final DiscountType selected;
  final ValueChanged<DiscountType> onSelected;

  /// Bundles are made outside the app.
  static const types = [
    DiscountType.percentage,
    DiscountType.fixed,
    DiscountType.productPercentage,
    DiscountType.productFixed,
    DiscountType.specialPrice,
    DiscountType.buyGet,
    DiscountType.descriptive,
  ];

  static IconData icon(DiscountType type) => switch (type) {
    DiscountType.percentage => Icons.percent_rounded,
    DiscountType.fixed => Icons.payments_outlined,
    DiscountType.productPercentage => Icons.sell_outlined,
    DiscountType.productFixed => Icons.local_offer_outlined,
    DiscountType.specialPrice => Icons.price_change_outlined,
    DiscountType.buyGet => Icons.add_shopping_cart_rounded,
    DiscountType.bundle => Icons.inventory_2_outlined,
    DiscountType.descriptive => Icons.card_giftcard_rounded,
  };

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final type in types)
              _TypeChip(
                icon: icon(type),
                label: t('discount_type_${type.apiName}'),
                selected: type == selected,
                onTap: () => onSelected(type),
              ),
          ],
        ),
        SizedBox(height: 10.h),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            t('discount_type_${selected.apiName}_hint'),
            key: ValueKey(selected),
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 13.sp,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12.r);
    final color = selected ? AppColors.white : AppColors.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : AppColors.white,
              borderRadius: radius,
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 18.w),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 14.sp,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
