import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/enums.dart';
import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../logic/user_cubit/user_cubit.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/fade_slide_in.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/status_message.dart';
import '../../../shared/widgets/top_glow.dart';
import '../logic/onboarding_cubit.dart';
import '../model/onboarding_model.dart';
import '../model/store_application_model.dart';
import '../widget/application_status_card.dart';
import '../widget/onboarding_choice_card.dart';
import '../widget/onboarding_header.dart';
import '../widget/onboarding_skeleton.dart';
import '../widget/staff_email_box.dart';

/// What an account without a store sees instead of the tabs: open its own
/// store (the business application), or work at a store whose owner adds
/// its email to the staff. Asks again when the partner comes back to the
/// app; once a store gives access, [onStoreAccess] opens it. Needs an
/// OnboardingCubit.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onStoreAccess});

  /// Called when the API says a store gave the account access.
  final VoidCallback onStoreAccess;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<OnboardingCubit>();
    if (cubit.state is OnboardingInitial) cubit.load();
    // The application may be approved, or a store may add the account,
    // while the partner is away: an email tells them, then they come back.
    _lifecycle = AppLifecycleListener(onResume: () => _check(quiet: true));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  String t(String key) => AppLocalization.translateKey(context, key);

  /// Asks the API again. Unless [quiet], says so when nothing changed or
  /// it couldn't be asked.
  Future<void> _check({bool quiet = false}) async {
    if (_checking) return;
    final cubit = context.read<OnboardingCubit>();
    setState(() => _checking = true);
    try {
      await cubit.refresh();
      if (!mounted || quiet) return;
      if (cubit.state case OnboardingLoaded(
        :final onboarding,
      ) when !onboarding.hasStoreAccess) {
        showToast(context, t('no_store_access_yet'));
      }
    } catch (e) {
      if (mounted && !quiet) showErrorToast(context, e);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _apply() async {
    final application = await Navigator.pushNamed<StoreApplicationModel>(
      context,
      Routes.becomePartner,
    );
    if (application != null && mounted) {
      context.read<OnboardingCubit>().applicationSent(application);
    }
  }

  Future<void> _logout() async {
    final confirmed = await ConfirmDialog.show(
      context,
      icon: Icons.logout,
      title: t('log_out_title'),
      message: t('log_out_message'),
      confirmText: t('log_out_confirm'),
    );
    if (!confirmed || !mounted) return;
    // NavigationScreen then opens the login and resets the app's data.
    await context.read<UserCubit>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<OnboardingCubit>().state;
    final user = context.select(
      (UserCubit cubit) => switch (cubit.state) {
        UserLoaded(:final user) => user,
        _ => null,
      },
    );
    final gap = SizedBox(height: 16.h);

    final content = switch (state) {
      OnboardingInitial() ||
      OnboardingLoading() => [const OnboardingSkeleton()],
      OnboardingError(:final error) => [
        StatusMessage(
          icon: Icons.cloud_off_outlined,
          title: t('onboarding_load_error'),
          subtitle: errorMessage(context, error),
          action: TextButton(
            onPressed: context.read<OnboardingCubit>().load,
            child: Text(t('retry')),
          ),
        ),
      ],
      OnboardingLoaded(:final onboarding) => [
        for (final (i, card) in _cards(onboarding, user?.email).indexed)
          Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: FadeSlideIn(
              delay: Duration(milliseconds: 80 * i),
              child: card,
            ),
          ),
        OutlinedButton.icon(
          onPressed: _checking ? null : _check,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary),
            minimumSize: Size.fromHeight(52.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13.r),
            ),
          ),
          icon: _checking
              ? SizedBox.square(
                  dimension: 18.w,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(Icons.refresh_rounded, size: 20.w),
          label: Text(
            t('check_again'),
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    };

    return BlocListener<OnboardingCubit, OnboardingState>(
      listener: (context, state) {
        if (state case OnboardingLoaded(
          :final onboarding,
        ) when onboarding.hasStoreAccess) {
          widget.onStoreAccess();
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColors.background,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              const TopGlow(),
              SafeArea(
                child: RefreshIndicator(
                  onRefresh: _check,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(24.w, 30.h, 24.w, 16.h),
                    children: [
                      FadeSlideIn(
                        child: OnboardingHeader(firstName: user?.firstName),
                      ),
                      SizedBox(height: 28.h),
                      ...content,
                      gap,
                      // A question about an application, or a problem.
                      Center(
                        child: TextButton.icon(
                          onPressed: () =>
                              Navigator.pushNamed(context, Routes.support),
                          icon: Icon(Icons.support_agent_outlined, size: 18.w),
                          label: Text(
                            t('contact_support'),
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      Center(
                        child: TextButton.icon(
                          onPressed: _logout,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.danger,
                          ),
                          icon: Icon(Icons.logout, size: 18.w),
                          label: Text(
                            t('log_out_confirm'),
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The latest application, then the ways to get a store.
  List<Widget> _cards(OnboardingModel onboarding, String? email) {
    final application = onboarding.application;
    final status = application?.status;
    return [
      if (application != null) ApplicationStatusCard(application: application),
      // One application at a time: wait for its review.
      if (status != ApplicationStatus.pending &&
          status != ApplicationStatus.approved)
        OnboardingChoiceCard(
          icon: Icons.storefront_outlined,
          title: t('open_own_store'),
          text: t('open_own_store_text'),
          child: GradientButton(
            text: t(
              status == ApplicationStatus.rejected
                  ? 'apply_again'
                  : 'apply_now',
            ),
            onPressed: _apply,
          ),
        ),
      OnboardingChoiceCard(
        icon: Icons.badge_outlined,
        title: t('work_at_store'),
        text: t('work_at_store_text'),
        child: email == null ? null : StaffEmailBox(email: email),
      ),
    ];
  }
}
