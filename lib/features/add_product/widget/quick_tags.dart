import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/constant.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../logic/add_product_cubit.dart';
import 'add_tag_button.dart';
import 'tag_chip.dart';

/// The suggested tags (tapping one selects or unselects it), then the
/// product's other tags (tapping one removes it), then "+" to type one.
class QuickTags extends StatelessWidget {
  const QuickTags({super.key, this.onAddTag});

  final VoidCallback? onAddTag;

  @override
  Widget build(BuildContext context) {
    final tags = context.select((AddProductCubit c) => c.state.tags);
    final cubit = context.read<AddProductCubit>();
    final quick = [
      for (final key in AddProductCubit.quickTags)
        AppLocalization.translateKey(context, key),
    ];
    bool isQuick(String tag) =>
        quick.any((q) => q.toLowerCase() == tag.toLowerCase());

    return Wrap(
      spacing: 10.w,
      runSpacing: 10.h,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final tag in quick)
          TagChip(
            label: tag,
            selected: cubit.hasTag(tag),
            onTap: () => cubit.toggleTag(tag),
          ),
        for (final tag in tags.where((t) => !isQuick(t)))
          TagChip(
            label: tag,
            selected: true,
            removable: true,
            onTap: () => cubit.toggleTag(tag),
          ),
        if (tags.length < AppConstants.productMaxTags)
          AddTagButton(onPressed: onAddTag),
      ],
    );
  }
}
