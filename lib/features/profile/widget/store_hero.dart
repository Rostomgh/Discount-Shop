import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../model/shop_model.dart';
import 'store_avatar.dart';
import 'store_status_chip.dart';

/// Top of the store information page: the logo (which pops in), the name,
/// the status and whether members can see the store.
class StoreHero extends StatelessWidget {
  const StoreHero({
    super.key,
    required this.shop,
    this.localPhoto,
    this.uploading = false,
    this.onEditLogo,
  });

  final ShopModel shop;

  /// See [StoreAvatar.localPhoto].
  final String? localPhoto;
  final bool uploading;
  final VoidCallback? onEditLogo;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.6, end: 1),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) => Opacity(
            opacity: ((scale - 0.6) / 0.4).clamp(0, 1),
            child: Transform.scale(scale: scale, child: child),
          ),
          child: StoreAvatar(
            shop: shop,
            size: 108.w,
            localPhoto: localPhoto,
            uploading: uploading,
            onEdit: onEditLogo,
          ),
        ),
        SizedBox(height: 14.h),
        // Animates a new name in after saving.
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(
            shop.name,
            key: ValueKey(shop.name),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        SizedBox(height: 10.h),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8.w,
          runSpacing: 6.h,
          children: [
            StoreStatusChip(status: shop.status),
            _VisibilityChip(visible: shop.setup.isPublic),
          ],
        ),
      ],
    );
  }
}

/// "Visible to members" or "Not visible yet".
class _VisibilityChip extends StatelessWidget {
  const _VisibilityChip({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    final color = visible ? AppColors.success : AppColors.textSecondary;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            visible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            color: color,
            size: 15.w,
          ),
          SizedBox(width: 5.w),
          Flexible(
            child: Text(
              AppLocalization.translateKey(
                context,
                visible ? 'store_visible' : 'store_not_visible',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
