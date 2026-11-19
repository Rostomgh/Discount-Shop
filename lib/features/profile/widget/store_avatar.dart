import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/endpointes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../model/shop_model.dart';

/// Round store logo with a white ring, over the store's initials (shown
/// while there is no logo, or while it loads). With [onEdit], a small
/// camera button sits on its edge.
class StoreAvatar extends StatelessWidget {
  const StoreAvatar({
    super.key,
    required this.shop,
    required this.size,
    this.localPhoto,
    this.uploading = false,
    this.onEdit,
  });

  final ShopModel shop;
  final double size;

  /// A picture just picked, shown instead of the logo while it's uploaded.
  final String? localPhoto;

  /// Darkens the picture under a spinner.
  final bool uploading;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final logo = shop.logo;
    final Widget? picture = localPhoto != null
        ? Image.file(
            File(localPhoto!),
            key: ValueKey(localPhoto),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          )
        : logo != null
        ? Image.network(
            Endpoints.mediaUrl(logo.url),
            key: ValueKey(logo.id),
            fit: BoxFit.cover,
            // Fades in over the initials once it has loaded.
            frameBuilder: (_, child, frame, synchronous) => synchronous
                ? child
                : AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: const Duration(milliseconds: 350),
                    child: child,
                  ),
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          )
        : null;

    final avatar = Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryLight, AppColors.primary],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: Text(
                  shop.initials,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: size * 0.34,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: picture ?? const SizedBox.shrink(),
              ),
              // Built only while uploading: a hidden spinner would still
              // redraw the screen all the time.
              IgnorePointer(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: uploading
                      ? ColoredBox(
                          color: Colors.black.withValues(alpha: 0.35),
                          child: Center(
                            child: SizedBox.square(
                              dimension: size * 0.28,
                              child: const CircularProgressIndicator(
                                color: AppColors.white,
                                strokeWidth: 3,
                              ),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (onEdit == null) return avatar;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        PositionedDirectional(
          end: 0,
          bottom: 4.h,
          child: AnimatedScale(
            // Hidden while the picture is being sent.
            scale: uploading ? 0 : 1,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutBack,
            child: Semantics(
              button: true,
              label: AppLocalization.translateKey(context, 'change_photo'),
              child: Material(
                color: AppColors.primary,
                shape: const CircleBorder(
                  side: BorderSide(color: AppColors.white, width: 3),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: uploading ? null : onEdit,
                  child: SizedBox.square(
                    dimension: 38.w,
                    child: Icon(
                      Icons.photo_camera_outlined,
                      color: AppColors.white,
                      size: 19.w,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
