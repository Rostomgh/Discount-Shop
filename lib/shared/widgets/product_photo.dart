import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constant/endpointes.dart';
import '../../core/constant/theme/colors.dart';

/// A product's picture in a rounded square: [url] from the API, or a
/// [file] on the phone (a photo just taken); a bag icon when there's
/// neither, while it loads, or if it can't be shown.
class ProductPhoto extends StatelessWidget {
  const ProductPhoto({super.key, required this.size, this.url, this.file});

  final double size;

  /// As the API sends it; shown through [Endpoints.mediaUrl].
  final String? url;
  final String? file;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: size,
      height: size,
      color: AppColors.chipBackground,
      child: Icon(
        Icons.shopping_bag_outlined,
        color: AppColors.primary,
        size: size * 0.42,
      ),
    );
    final url = this.url;
    final file = this.file;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: SizedBox(
        width: size,
        height: size,
        child: file != null
            ? Image.file(
                File(file),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => placeholder,
              )
            : url != null
            ? Stack(
                fit: StackFit.expand,
                children: [
                  placeholder,
                  Image.network(
                    Endpoints.mediaUrl(url),
                    fit: BoxFit.cover,
                    // Fades in over the icon once it has loaded.
                    frameBuilder: (_, child, frame, synchronous) => synchronous
                        ? child
                        : AnimatedOpacity(
                            opacity: frame == null ? 0 : 1,
                            duration: const Duration(milliseconds: 300),
                            child: child,
                          ),
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ],
              )
            : placeholder,
      ),
    );
  }
}
