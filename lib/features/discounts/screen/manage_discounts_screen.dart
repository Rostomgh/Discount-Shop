import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/status_message.dart';
import '../../profile/logic/profile_cubit.dart';
import '../logic/discounts_cubit.dart';
import '../model/discount_model.dart';
import '../widget/discount_list.dart';
import '../widget/discount_list_skeleton.dart';

/// The store's discounts (from the API): pause or reactivate them, change
/// them, see their coupon codes, add new ones. Read only for staff without
/// the "manage offers" permission.
class ManageDiscountsScreen extends StatefulWidget {
  const ManageDiscountsScreen({super.key});

  @override
  State<ManageDiscountsScreen> createState() => _ManageDiscountsScreenState();
}

class _ManageDiscountsScreenState extends State<ManageDiscountsScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<DiscountsCubit>();
    if (cubit.state is DiscountsInitial || cubit.state is DiscountsError) {
      cubit.load();
    }
  }

  String t(String key) => AppLocalization.translateKey(context, key);

  Future<void> _refresh() async {
    try {
      await context.read<DiscountsCubit>().refresh();
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    }
  }

  Future<void> _setPaused(DiscountModel discount, bool paused) async {
    try {
      await context.read<DiscountsCubit>().setPaused(discount, paused);
      if (mounted) {
        showToast(
          context,
          t(paused ? 'discount_paused' : 'discount_reactivated'),
        );
      }
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DiscountsCubit>();
    final state = context.watch<DiscountsCubit>().state;
    final canManage = context.select(
      (ProfileCubit profile) => switch (profile.state) {
        ProfileLoaded(:final access) => access.canManageOffers,
        _ => false,
      },
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 10.h),
              PageHeader(
                title: t('manage_discounts'),
                subtitle: t('manage_discounts_subtitle'),
              ),
              SizedBox(height: 20.h),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: switch (state) {
                    DiscountsLoaded(:final discounts) when discounts.isEmpty =>
                      RefreshIndicator(
                        onRefresh: _refresh,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            StatusMessage(
                              icon: Icons.local_offer_outlined,
                              title: t('no_discounts'),
                              subtitle: canManage
                                  ? t('no_discounts_hint')
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    DiscountsLoaded(:final discounts, :final busy) =>
                      DiscountList(
                        discounts: discounts,
                        busy: busy,
                        onRefresh: _refresh,
                        onPausedChanged: canManage ? _setPaused : null,
                        onEdit: canManage
                            ? (discount) => Navigator.pushNamed(
                                context,
                                Routes.addDiscount,
                                arguments: discount,
                              )
                            : null,
                        onCoupons: canManage
                            ? (discount) => Navigator.pushNamed(
                                context,
                                Routes.discountCoupons,
                                arguments: discount,
                              )
                            : null,
                      ),
                    DiscountsError(:final error) => SingleChildScrollView(
                      child: StatusMessage(
                        icon: Icons.cloud_off_outlined,
                        title: t('discounts_load_error'),
                        subtitle: errorMessage(context, error),
                        action: TextButton(
                          onPressed: cubit.load,
                          child: Text(t('retry')),
                        ),
                      ),
                    ),
                    _ => SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: const DiscountListSkeleton(),
                    ),
                  },
                ),
              ),
              if (canManage)
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 12.h),
                  child: GradientButton(
                    text: t('add_a_discount'),
                    onPressed: () =>
                        Navigator.pushNamed(context, Routes.addDiscount),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
