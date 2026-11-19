import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../shared/widgets/fade_slide_in.dart';
import '../model/shop_model.dart';
import 'store_avatar.dart';
import 'store_status_chip.dart';

/// Store logo with the status badge, the store name and its public email
/// (its category when it has none).
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.shop});

  final ShopModel shop;

  @override
  Widget build(BuildContext context) {
    final avatarSize = 124.w;
    final email = shop.publicEmail;
    final subtitle = email != null
        ? email.ltrIsolated
        : shop.businessCategory?.name ?? '';

    return Column(
      children: [
        // The badge hangs over the bottom of the logo.
        SizedBox(
          width: avatarSize + 40.w,
          height: avatarSize + 14.h,
          child: Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutBack,
                builder: (context, scale, child) => Opacity(
                  opacity: ((scale - 0.6) / 0.4).clamp(0, 1),
                  child: Transform.scale(scale: scale, child: child),
                ),
                child: StoreAvatar(shop: shop, size: avatarSize),
              ),
              Positioned(
                bottom: 0,
                child: FadeSlideIn(
                  delay: const Duration(milliseconds: 250),
                  child: StoreStatusChip(status: shop.status, bordered: true),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        FadeSlideIn(
          delay: const Duration(milliseconds: 120),
          child: Column(
            children: [
              Text(
                shop.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle.isNotEmpty) ...[
                SizedBox(height: 6.h),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15.sp,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
