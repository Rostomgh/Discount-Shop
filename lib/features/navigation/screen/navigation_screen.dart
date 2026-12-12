import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constant/enums.dart';
import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../logic/user_cubit/user_cubit.dart';
import '../../../shared/utils/dep_inj.dart';
import '../../../shared/utils/functions.dart';
import '../../become_partner/logic/onboarding_cubit.dart';
import '../../become_partner/model/become_partner_repository.dart';
import '../../become_partner/screen/onboarding_screen.dart';
import '../../discounts/logic/discounts_cubit.dart';
import '../../history/logic/history_cubit.dart';
import '../../history/screen/history_screen.dart';
import '../../home/logic/home_cubit.dart';
import '../../home/screen/home_screen.dart';
import '../../profile/logic/profile_cubit.dart';
import '../../profile/screen/profile_screen.dart';
import '../../scanner/logic/scanner_cubit.dart';
import '../../scanner/screen/scanner_screen.dart';
import '../logic/navigation_cubit.dart';
import '../widget/app_nav_bar.dart';

/// The main app after login: the selected tab above the navigation bar.
/// It loads the partner's account and store, and goes back to the login
/// once the session is gone (log out, or a token the server refuses). An
/// account without a store sees the store onboarding instead, until a
/// store gives it access.
class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  // Tabs are built the first time they're opened, so they load their data
  // and play their entrance animations when the partner actually sees them.
  final _opened = <NavTab>{};

  /// The tab shown when the session went away. The screen keeps showing it
  /// while the login comes in: building another tab now would load the
  /// previous partner's data again.
  NavTab? _leftOn;

  /// Whether the store onboarding was shown when the session went away;
  /// kept for the same reason.
  bool _leftOnboarding = false;

  @override
  void initState() {
    super.initState();
    // GET auth/me: shows who is signed in and checks the saved token.
    final user = context.read<UserCubit>();
    if (user.state is UserInitial) user.load();
    // The store and the branch cards are checked in: every tab uses them.
    final profile = context.read<ProfileCubit>();
    if (profile.state is ProfileInitial) profile.load();
  }

  void _onUserChanged(BuildContext context, UserState state) {
    if (state case UserSignedOut(:final error)) {
      // A refused token says why (session expired, account suspended).
      if (error != null) showErrorToast(context, error);

      // Read before leaving: this screen goes away with the login.
      _leftOn = context.read<NavigationCubit>().state.tab;
      _leftOnboarding = context.read<ProfileCubit>().state is ProfileNoStore;
      final user = context.read<UserCubit>();
      final profile = context.read<ProfileCubit>();
      final discounts = context.read<DiscountsCubit>();
      final home = context.read<HomeCubit>();
      final history = context.read<HistoryCubit>();
      final scanner = context.read<ScannerCubit>();
      final navigation = context.read<NavigationCubit>();
      Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
      // The next partner to log in starts on the home tab with fresh data.
      user.reset();
      profile.reset();
      discounts.reset();
      home.reset();
      history.reset();
      scanner.scanAgain();
      navigation.selectTab(NavTab.home);
    }
  }

  /// The API says a store gave the account access: loads it, which brings
  /// the tabs back. Not while leaving.
  void _openStore() {
    if (_leftOn == null) context.read<ProfileCubit>().load();
  }

  /// The account got its first store (its application was approved, or a
  /// store added it to its staff): the tabs start again with that store's
  /// data, since what they loaded before said there was no store.
  void _onStoreOpened(BuildContext context, ProfileState state) {
    context.read<HomeCubit>().reset();
    context.read<HistoryCubit>().reset();
    context.read<DiscountsCubit>().reset();
    context.read<NavigationCubit>().selectTab(NavTab.home);
    setState(_opened.clear);
  }

  Widget _tab(NavTab tab, NavTab current) {
    return switch (tab) {
      NavTab.home => const HomeScreen(),
      NavTab.history => const HistoryScreen(),
      NavTab.scanner => ScannerScreen(active: current == NavTab.scanner),
      NavTab.profile => const ProfileScreen(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final selected = context.select((NavigationCubit cubit) => cubit.state.tab);
    final current = _leftOn ?? selected;
    final noStore = context.select(
      (ProfileCubit cubit) => cubit.state is ProfileNoStore,
    );
    final onboarding = _leftOn == null ? noStore : _leftOnboarding;

    return MultiBlocListener(
      listeners: [
        BlocListener<UserCubit, UserState>(listener: _onUserChanged),
        BlocListener<ProfileCubit, ProfileState>(
          listenWhen: (previous, current) =>
              _leftOn == null &&
              previous is ProfileNoStore &&
              current is! ProfileNoStore,
          listener: _onStoreOpened,
        ),
      ],
      child: onboarding
          ? BlocProvider(
              create: (_) =>
                  OnboardingCubit(DepInj.locator<BecomePartnerRepository>()),
              child: OnboardingScreen(onStoreAccess: _openStore),
            )
          : _tabs(current),
    );
  }

  Widget _tabs(NavTab current) {
    _opened.add(current);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.white,
        // IndexedStack keeps opened tabs alive, so switching tabs doesn't lose
        // what was typed or scrolled.
        body: IndexedStack(
          index: current.index,
          children: [
            for (final tab in NavTab.values)
              _opened.contains(tab)
                  ? _tab(tab, current)
                  : const SizedBox.shrink(),
          ],
        ),
        bottomNavigationBar: const AppNavBar(),
      ),
    );
  }
}
