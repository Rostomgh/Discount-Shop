import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../logic/user_cubit/user_cubit.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/fade_slide_in.dart';
import '../../../shared/widgets/status_message.dart';
import '../logic/profile_cubit.dart';
import '../widget/account_card.dart';
import '../widget/app_version_text.dart';
import '../widget/language_switch.dart';
import '../widget/logout_button.dart';
import '../widget/profile_header.dart';
import '../widget/profile_header_skeleton.dart';
import '../widget/settings_section.dart';
import '../widget/settings_tile.dart';

/// Fourth tab of the navigation bar: the store, its settings and log out.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<ProfileCubit>();
    if (cubit.state is ProfileInitial) cubit.load();
    // Usually loaded already by NavigationScreen.
    final user = context.read<UserCubit>();
    if (user.state is UserInitial) user.load();
  }

  String t(String key) => AppLocalization.translateKey(context, key);

  void _open(String route) => Navigator.pushNamed(context, route);

  Future<void> _logout() async {
    final confirmed = await ConfirmDialog.show(
      context,
      icon: Icons.logout,
      title: t('log_out_title'),
      message: t('log_out_message'),
      confirmText: t('log_out_confirm'),
    );
    if (!confirmed || !mounted) return;

    // Forgets the token (the server is told in the background); then
    // NavigationScreen opens the login and resets the app's data.
    await context.read<UserCubit>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProfileCubit>().state;
    // The store screens edit the loaded store, so they wait for it.
    final loaded = state is ProfileLoaded;
    final canManageOffers = state is ProfileLoaded
        ? state.access.canManageOffers
        : false;
    final canManageStaff = state is ProfileLoaded
        ? state.access.canManageStaff
        : false;
    final canViewHistory = state is ProfileLoaded
        ? state.access.canViewHistory
        : false;
    // The branch the partner works in.
    final branchName = switch (state) {
      ProfileLoaded(:final branches, :final branchId) =>
        branches.where((b) => b.id == branchId).firstOrNull?.name ??
            t('no_branch_yet'),
      _ => null,
    };

    // Entrance animation of the sections, one after another.
    var index = 0;
    Widget item(Widget child) => FadeSlideIn(
      delay: Duration(milliseconds: 150 + 70 * index++),
      child: child,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: ColoredBox(
        color: AppColors.white,
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(24.w, 30.h, 24.w, 24.h),
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: switch (state) {
                  ProfileLoaded(:final shop) => ProfileHeader(shop: shop),
                  ProfileNoStore() => StatusMessage(
                    icon: Icons.storefront_outlined,
                    title: t('no_store_title'),
                    subtitle: t('no_store_subtitle'),
                  ),
                  ProfileError(:final error) => StatusMessage(
                    icon: Icons.storefront_outlined,
                    title: t('profile_load_error'),
                    subtitle: errorMessage(context, error),
                    action: TextButton(
                      onPressed: context.read<ProfileCubit>().load,
                      child: Text(t('retry')),
                    ),
                  ),
                  _ => const ProfileHeaderSkeleton(),
                },
              ),
              SizedBox(height: 34.h),
              item(
                SettingsSection(
                  title: t('section_account'),
                  children: [
                    const AccountCard(),
                    const Divider(height: 1, color: AppColors.divider),
                    SettingsTile(
                      icon: Icons.storefront_outlined,
                      title: t('store_information'),
                      onTap: loaded
                          ? () => _open(Routes.storeInformation)
                          : null,
                    ),
                    SettingsTile(
                      icon: Icons.alt_route_outlined,
                      title: t('change_branch'),
                      value: branchName,
                      onTap: loaded ? () => _open(Routes.changeBranch) : null,
                    ),
                    if (canManageStaff)
                      SettingsTile(
                        icon: Icons.groups_outlined,
                        title: t('staff'),
                        onTap: () => _open(Routes.staff),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),
              item(
                SettingsSection(
                  title: t('section_discounts'),
                  children: [
                    SettingsTile(
                      icon: Icons.discount_outlined,
                      title: t('add_discounts'),
                      onTap: canManageOffers
                          ? () => _open(Routes.addDiscount)
                          : null,
                    ),
                    SettingsTile(
                      icon: Icons.local_offer_outlined,
                      title: t('manage_discounts'),
                      onTap: () => _open(Routes.manageDiscounts),
                    ),
                    if (canViewHistory)
                      SettingsTile(
                        icon: Icons.insights_outlined,
                        title: t('statistics'),
                        onTap: () => _open(Routes.statistics),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),
              item(
                SettingsSection(
                  title: t('section_app_settings'),
                  children: [
                    SettingsTile(
                      icon: Icons.language,
                      title: t('language'),
                      showChevron: false,
                      trailing: const LanguageSwitch(),
                    ),
                    const Divider(height: 1, color: AppColors.divider),
                    SettingsTile(
                      icon: Icons.dark_mode_outlined,
                      title: t('appearance'),
                      value: t('appearance_light'),
                      showChevron: false,
                      onTap: () => showToast(
                        context,
                        t('dark_mode_soon'),
                        type: ToastificationType.info,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),
              item(
                SettingsSection(
                  title: t('section_help'),
                  children: [
                    SettingsTile(
                      icon: Icons.support_agent_outlined,
                      title: t('contact_support'),
                      onTap: () => _open(Routes.support),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 32.h),
              item(LogoutButton(onPressed: _logout)),
              SizedBox(height: 16.h),
              item(const AppVersionText()),
            ],
          ),
        ),
      ),
    );
  }
}
