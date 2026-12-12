import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/info_notice.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/status_message.dart';
import '../logic/coupons_cubit.dart';
import '../model/discount_model.dart';
import '../widget/coupon_list.dart';
import '../widget/coupon_list_skeleton.dart';
import '../widget/create_coupons_sheet.dart';

/// The coupon codes of a discount members can only use with one: copy
/// them, turn them off, make new ones. Uses the [CouponsCubit] of the
/// route.
class CouponsScreen extends StatefulWidget {
  const CouponsScreen({super.key});

  @override
  State<CouponsScreen> createState() => _CouponsScreenState();
}

class _CouponsScreenState extends State<CouponsScreen> {
  final _scroll = ScrollController();

  String t(String key) => AppLocalization.translateKey(context, key);

  @override
  void initState() {
    super.initState();
    context.read<CouponsCubit>().load();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Loads the next page a little before the end of the list.
  void _onScroll() {
    if (_scroll.position.extentAfter < 300) {
      context.read<CouponsCubit>().loadMore();
    }
  }

  void _copy(CouponModel coupon) {
    Clipboard.setData(ClipboardData(text: coupon.code));
    showToast(context, t('code_copied'));
  }

  Future<void> _setActive(CouponModel coupon, bool active) async {
    try {
      await context.read<CouponsCubit>().setActive(coupon, active);
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    }
  }

  Future<void> _create() async {
    final created = await CreateCouponsSheet.show(
      context,
      create: context.read<CouponsCubit>().create,
    );
    if (created == null || !mounted) return;
    showToast(
      context,
      t('codes_created').replaceAll('{count}', '${created.length}'.ltrIsolated),
    );
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CouponsCubit>();
    final discount = cubit.discount;
    final state = context.watch<CouponsCubit>().state;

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
              PageHeader(title: t('coupon_codes'), subtitle: discount.title),
              if (!discount.couponRequired)
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                  child: InfoNotice(text: t('coupons_not_required')),
                ),
              SizedBox(height: 16.h),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: switch (state) {
                    CouponsLoaded(:final coupons) when coupons.isEmpty =>
                      SingleChildScrollView(
                        child: StatusMessage(
                          icon: Icons.confirmation_number_outlined,
                          title: t('no_coupons'),
                          subtitle: t('no_coupons_hint'),
                        ),
                      ),
                    CouponsLoaded loaded => CouponList(
                      state: loaded,
                      controller: _scroll,
                      onCopy: _copy,
                      onActiveChanged: _setActive,
                      onRetry: cubit.loadMore,
                    ),
                    CouponsError(:final error) => SingleChildScrollView(
                      child: StatusMessage(
                        icon: Icons.cloud_off_outlined,
                        title: t('coupons_load_error'),
                        subtitle: errorMessage(context, error),
                        action: TextButton(
                          onPressed: cubit.load,
                          child: Text(t('retry')),
                        ),
                      ),
                    ),
                    _ => const CouponListSkeleton(),
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 12.h),
                child: GradientButton(
                  text: t('create_codes'),
                  onPressed: discount.couponRequired ? _create : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
