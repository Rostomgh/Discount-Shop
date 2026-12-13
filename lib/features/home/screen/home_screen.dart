import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constant/constant.dart';
import '../../../core/constant/enums.dart';
import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/store_setup_card.dart';
import '../../discounts/logic/discounts_cubit.dart';
import '../../discounts/model/discount_model.dart';
import '../../products/model/product_model.dart';
import '../../profile/logic/profile_cubit.dart';
import '../logic/home_cubit.dart';
import '../widget/add_product_button.dart';
import '../widget/add_product_options.dart';
import '../widget/home_header.dart';
import '../widget/product_details_sheet.dart';
import '../widget/products_section.dart';

/// First tab of the navigation bar: the store's products and their
/// discounts.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showAddButton = true;

  @override
  void initState() {
    super.initState();
    final home = context.read<HomeCubit>();
    if (home.state is HomeInitial || home.state is HomeError) home.load();
    final discounts = context.read<DiscountsCubit>();
    if (discounts.state is DiscountsInitial ||
        discounts.state is DiscountsError) {
      discounts.load();
    }
    final profile = context.read<ProfileCubit>();
    if (profile.state is ProfileInitial) profile.load();
  }

  String t(String key) => AppLocalization.translateKey(context, key);

  /// Pull to refresh: products, discounts, and the store if it failed.
  Future<void> _refresh() async {
    final profile = context.read<ProfileCubit>();
    if (profile.state is ProfileError) profile.load();
    try {
      await Future.wait([
        context.read<HomeCubit>().refresh(),
        context.read<DiscountsCubit>().refresh(),
      ]);
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    }
  }

  /// Camera or gallery, then the product form.
  Future<void> _addProduct() async {
    final source = await AddProductOptions.show(context);
    if (source == null || !mounted) return;

    String? imagePath;
    if (source == ImageSource.gallery) {
      imagePath = await pickGalleryImage(
        maxWidth: AppConstants.maxPictureSize,
        maxHeight: AppConstants.maxPictureSize,
      );
      if (imagePath == null || !mounted) return;
    }

    final product = await Navigator.pushNamed<ProductModel>(
      context,
      Routes.addProduct,
      arguments: imagePath,
    );
    if (product != null && mounted) {
      context.read<HomeCubit>().addProduct(product);
    }
  }

  /// The product's details, then what the partner chose there.
  Future<void> _openProduct(ProductModel product, String? categoryName) async {
    final discountsState = context.read<DiscountsCubit>().state;
    final discounts = discountsState is DiscountsLoaded
        ? (discountsState.discounts
              .where((d) => d.concerns(product.id))
              .toList()
            // Live ones first.
            ..sort(
              (a, b) => b.displayStatus.index.compareTo(a.displayStatus.index),
            ))
        : const <DiscountModel>[];
    final access = switch (context.read<ProfileCubit>().state) {
      ProfileLoaded(:final access) => access,
      _ => null,
    };

    final action = await ProductDetailsSheet.show(
      context,
      product: product,
      discounts: discounts,
      categoryName: categoryName,
      canManageProducts: access?.canManageProducts ?? false,
      canManageOffers: access?.canManageOffers ?? false,
    );
    if (action == null || !mounted) return;

    switch (action) {
      case ProductAction.addDiscount:
        // The discount list updates itself once it's saved.
        await Navigator.pushNamed(
          context,
          Routes.addDiscount,
          arguments: product,
        );
      case ProductAction.edit:
        final edited = await Navigator.pushNamed<ProductModel>(
          context,
          Routes.addProduct,
          arguments: product,
        );
        if (edited == null || !mounted) return;
        context.read<HomeCubit>().replaceProduct(edited);
        // The API suspends discounts that its new price makes invalid.
        if (discounts.isNotEmpty) await _refreshDiscountsQuietly();
      case ProductAction.archive:
        await _archive(product, hasDiscounts: discounts.isNotEmpty);
    }
  }

  Future<void> _archive(
    ProductModel product, {
    required bool hasDiscounts,
  }) async {
    final confirmed = await ConfirmDialog.show(
      context,
      icon: Icons.archive_outlined,
      title: t('archive_product_title'),
      message: t('archive_product_message').replaceAll('{name}', product.name),
      confirmText: t('archive_product'),
    );
    if (!confirmed || !mounted) return;

    try {
      await context.read<HomeCubit>().archive(product);
    } catch (e) {
      if (mounted) showErrorToast(context, e);
      return;
    }
    if (!mounted) return;
    showToast(context, t('product_archived'));
    // The API suspends the discounts about it.
    if (hasDiscounts) await _refreshDiscountsQuietly();
  }

  Future<void> _refreshDiscountsQuietly() async {
    try {
      await context.read<DiscountsCubit>().refresh();
    } catch (e) {
      debugPrint('Reloading discounts failed: $e');
    }
  }

  /// A step of the setup card: the store information page, at that step.
  void _openSetupStep(String step) =>
      Navigator.pushNamed(context, Routes.storeInformation, arguments: step);

  bool _onScroll(ScrollNotification notification) {
    // Only the list itself, not the row of categories inside it.
    if (notification.depth != 0) return false;

    // Hide the button while scrolling down, show it when going back up.
    if (notification is UserScrollNotification) {
      final show = switch (notification.direction) {
        ScrollDirection.reverse => false,
        ScrollDirection.forward => true,
        ScrollDirection.idle => _showAddButton,
      };
      if (show != _showAddButton) setState(() => _showAddButton = show);
    }

    // The next page before the end is reached.
    if (notification.metrics.extentAfter < 400) {
      context.read<HomeCubit>().loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HomeCubit>().state;
    final discountsState = context.watch<DiscountsCubit>().state;
    final profile = context.watch<ProfileCubit>().state;
    final store = profile is ProfileLoaded ? profile : null;
    final canAdd = store?.access.canManageProducts ?? false;

    final live = discountsState is DiscountsLoaded
        ? discountsState.discounts.where((d) => d.isLive).toList()
        : const <DiscountModel>[];
    final bestPercent = live.fold<num>(
      0,
      (best, d) => d.percent != null && d.percent! > best ? d.percent! : best,
    );

    // White status bar icons over the blue header.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: ColoredBox(
        color: AppColors.background,
        child: Stack(
          children: [
            NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: RefreshIndicator(
                onRefresh: _refresh,
                edgeOffset: MediaQuery.paddingOf(context).top,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: HomeHeader(
                        products: state is HomeLoaded ? state.total : 0,
                        liveDiscounts: live.length,
                        bestPercent: bestPercent,
                      ),
                    ),
                    // Until members can see the store, they don't see its
                    // products and discounts either: what it misses first.
                    if (store != null &&
                        !store.shop.setup.isPublic &&
                        store.shop.setup.missing.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 0),
                          child: StoreSetupCard(
                            setup: store.shop.setup,
                            subtitle: t('setup_hidden_subtitle'),
                            onStepTap: store.access.canEditProfile
                                ? _openSetupStep
                                : null,
                            canAddBranch: store.access.canManageBranches,
                            showDone: false,
                          ),
                        ),
                      ),
                    ProductsSection(onProductTap: _openProduct),
                    // Room for the floating button under the last product.
                    SliverToBoxAdapter(child: SizedBox(height: 96.h)),
                  ],
                ),
              ),
            ),
            if (canAdd)
              Positioned(
                left: 20.w,
                right: 20.w,
                bottom: 14.h,
                child: Center(
                  child: AnimatedSlide(
                    offset: _showAddButton ? Offset.zero : const Offset(0, 2),
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    child: AnimatedOpacity(
                      opacity: _showAddButton ? 1 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: IgnorePointer(
                        ignoring: !_showAddButton,
                        child: AddProductButton(onPressed: _addProduct),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
