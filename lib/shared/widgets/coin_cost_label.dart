import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constant/theme/colors.dart';
import '../../core/extensions/bidi.dart';
import '../utils/localization/app_ localization.dart';

/// What applying a discount takes from the member's coins, e.g.
/// "Coin cost: 50". [coins] is null until an administrator approves the
/// discount and sets it: the label then says so.
class CoinCostLabel extends StatelessWidget {
  const CoinCostLabel({super.key, required this.coins, this.color});

  final int? coins;

  /// Defaults to the warning color when a cost is set, muted otherwise.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final coins = this.coins;
    final text = coins == null
        ? t('coin_cost_unset')
        : t('coin_cost_is').replaceAll('{coins}', '$coins'.ltrIsolated);
    final color =
        this.color ?? (coins == null ? AppColors.textMuted : AppColors.warning);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.toll_outlined, color: color, size: 16.w),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 13.sp,
              fontWeight: coins == null ? FontWeight.w400 : FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
