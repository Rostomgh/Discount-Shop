import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/fade_slide_in.dart';
import '../../../shared/widgets/load_more_footer.dart';
import '../../../shared/widgets/status_message.dart';
import '../../discounts/logic/discounts_cubit.dart';
import '../../discounts/model/discount_model.dart';
import '../../products/model/product_model.dart';
import '../logic/home_cubit.dart';
import 'category_filter.dart';
import 'product_card.dart';
import 'product_list_skeleton.dart';

/// Slivers under the header: title, category filter and the product list
/// (or its loading, empty and error states).
class ProductsSection extends StatelessWidget {
  const ProductsSection({super.key, required this.onProductTap});

  final void Function(ProductModel product, String? categoryName) onProductTap;

  /// The live discount that lowers [product]'s price the most, else any
  /// live discount about it (e.g. "buy 2, get 1").
  static DiscountModel? bestDiscount(
    ProductModel product,
    List<DiscountModel> discounts,
  ) {
    DiscountModel? best;
    int? bestPrice;
    for (final discount in discounts) {
      if (!discount.isLive || !discount.concerns(product.id)) continue;
      final price = discount.unitPriceMinor(product.priceMinor);
      if (best == null ||
          (price != null && (bestPrice == null || price < bestPrice))) {
        best = discount;
        bestPrice = price;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final state = context.watch<HomeCubit>().state;
    final discountsState = context.watch<DiscountsCubit>().state;
    final discounts = discountsState is DiscountsLoaded
        ? discountsState.discounts
        : const <DiscountModel>[];
    final padding = EdgeInsets.symmetric(horizontal: 20.w);

    final Widget body = switch (state) {
      HomeInitial() || HomeLoading() => SliverPadding(
        padding: padding,
        sliver: const SliverToBoxAdapter(child: ProductListSkeleton()),
      ),
      HomeError(:final error) => SliverToBoxAdapter(
        child: StatusMessage(
          icon: Icons.cloud_off_outlined,
          title: t('load_error'),
          subtitle: errorMessage(context, error),
          action: TextButton(
            onPressed: context.read<HomeCubit>().load,
            child: Text(t('retry')),
          ),
        ),
      ),
      HomeLoaded(filtering: true) => SliverPadding(
        padding: padding,
        sliver: const SliverToBoxAdapter(child: ProductListSkeleton()),
      ),
      HomeLoaded(:final products, :final categoryId) when products.isEmpty =>
        SliverToBoxAdapter(
          child: StatusMessage(
            icon: Icons.inventory_2_outlined,
            title: t(categoryId == null ? 'no_products' : 'no_products_here'),
            subtitle: categoryId == null ? t('no_products_hint') : null,
          ),
        ),
      HomeLoaded(:final products, :final categories) => SliverPadding(
        padding: padding,
        sliver: SliverList.separated(
          itemCount: products.length,
          separatorBuilder: (_, _) => SizedBox(height: 12.h),
          itemBuilder: (_, i) {
            final product = products[i];
            final category = categories
                .where((c) => c.id == product.categoryId)
                .firstOrNull
                ?.name;
            return FadeSlideIn(
              key: ValueKey(product.id),
              // Items arrive one after another, the first few at least.
              delay: Duration(milliseconds: 70 * min(i, 6)),
              child: ProductCard(
                product: product,
                categoryName: category,
                discount: bestDiscount(product, discounts),
                onTap: () => onProductTap(product, category),
              ),
            );
          },
        ),
      ),
    };

    final loaded = state is HomeLoaded ? state : null;

    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 14.h),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    t('my_products'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 19.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                if (loaded != null && !loaded.filtering)
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Container(
                      key: ValueKey(loaded.total),
                      padding: EdgeInsets.symmetric(
                        horizontal: 9.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.chipBackground,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        '${loaded.total}'.ltrIsolated,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (loaded != null && loaded.categories.isNotEmpty)
          SliverPadding(
            padding: EdgeInsets.only(bottom: 16.h),
            sliver: SliverToBoxAdapter(
              child: CategoryFilter(
                categories: loaded.categories,
                selected: loaded.categoryId,
                onSelected: (id) => _selectCategory(context, id),
              ),
            ),
          ),
        body,
        if (loaded != null && !loaded.filtering && loaded.products.isNotEmpty)
          SliverPadding(
            padding: EdgeInsets.only(top: 8.h),
            sliver: SliverToBoxAdapter(
              child: LoadMoreFooter(
                hasMore: loaded.hasMore,
                failed: loaded.loadMoreFailed,
                onRetry: context.read<HomeCubit>().loadMore,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _selectCategory(BuildContext context, int? categoryId) async {
    try {
      await context.read<HomeCubit>().selectCategory(categoryId);
    } catch (e) {
      if (context.mounted) showErrorToast(context, e);
    }
  }
}
