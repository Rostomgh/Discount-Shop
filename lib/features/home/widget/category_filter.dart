import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/select_chip.dart';
import '../../products/model/product_model.dart';

/// Scrollable row of category filters, starting with "All".
class CategoryFilter extends StatelessWidget {
  const CategoryFilter({
    super.key,
    required this.categories,
    this.selected,
    required this.onSelected,
  });

  final List<ProductCategoryModel> categories;

  /// The selected category's id; null means "All".
  final int? selected;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    final items = <ProductCategoryModel?>[null, ...categories];

    return SizedBox(
      height: 40.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        itemCount: items.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (context, i) => Center(
          child: SelectChip(
            label:
                items[i]?.name ??
                AppLocalization.translateKey(context, 'all_categories'),
            selected: items[i]?.id == selected,
            onTap: () => onSelected(items[i]?.id),
          ),
        ),
      ),
    );
  }
}
