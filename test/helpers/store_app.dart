import 'package:discount_shop/features/auth/model/auth_repository.dart';
import 'package:discount_shop/features/become_partner/model/become_partner_repository.dart';
import 'package:discount_shop/features/discounts/logic/discounts_cubit.dart';
import 'package:discount_shop/features/discounts/model/discounts_repository.dart';
import 'package:discount_shop/features/history/logic/history_cubit.dart';
import 'package:discount_shop/features/history/model/history_repository.dart';
import 'package:discount_shop/features/home/logic/home_cubit.dart';
import 'package:discount_shop/features/member_validation/model/member_validation_repository.dart';
import 'package:discount_shop/features/navigation/logic/navigation_cubit.dart';
import 'package:discount_shop/features/products/model/products_repository.dart';
import 'package:discount_shop/features/profile/logic/profile_cubit.dart';
import 'package:discount_shop/features/profile/model/profile_repository.dart';
import 'package:discount_shop/features/scanner/logic/scanner_cubit.dart';
import 'package:discount_shop/features/staff/model/staff_repository.dart';
import 'package:discount_shop/features/statistics/model/statistics_repository.dart';
import 'package:discount_shop/features/support/model/support_repository.dart';
import 'package:discount_shop/logic/lang_cubit/lang_cubit.dart';
import 'package:discount_shop/logic/user_cubit/user_cubit.dart';
import 'package:discount_shop/shared/utils/app_router.dart';
import 'package:discount_shop/shared/utils/dep_inj.dart';
import 'package:discount_shop/shared/utils/file_sharer.dart';
import 'package:discount_shop/shared/utils/localization/app_ localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

import 'fake_auth_api.dart';
import 'fake_become_partner_api.dart';
import 'fake_discounts_api.dart';
import 'fake_file_sharer.dart';
import 'fake_history_api.dart';
import 'fake_member_validation_api.dart';
import 'fake_products_api.dart';
import 'fake_profile_api.dart';
import 'fake_staff_api.dart';
import 'fake_statistics_api.dart';
import 'fake_support_api.dart';

/// Every API the partner's app calls, faked, and the repositories on top
/// of them. [register] makes the app's routes use them.
class FakeApis {
  final auth = FakeAuthApi()
    ..answers['me'] = meResponse()
    ..answers['logout'] = apiResponse(200, {'message': 'Déconnecté.'});
  final profileApi = FakeProfileApi();
  final productsApi = FakeProductsApi();
  final discountsApi = FakeDiscountsApi();
  final historyApi = FakeHistoryApi();
  final memberApi = FakeMemberValidationApi();
  final becomePartnerApi = FakeBecomePartnerApi();
  final staffApi = FakeStaffApi();
  final statisticsApi = FakeStatisticsApi();
  final supportApi = FakeSupportApi();

  /// What the history's export shared.
  final fileSharer = FakeFileSharer();

  late final profile = ProfileRepository(profileApi);
  late final products = ProductsRepository(productsApi, profile);
  late final discounts = DiscountsRepository(discountsApi, profile);
  late final history = HistoryRepository(historyApi, profile);
  late final member = MemberValidationRepository(
    memberApi,
    profile,
    discounts,
    products,
  );
  late final becomePartner = BecomePartnerRepository(becomePartnerApi, profile);
  late final staff = StaffRepository(staffApi, profile);
  late final statistics = StatisticsRepository(statisticsApi, profile);
  late final support = SupportRepository(supportApi);

  /// Puts the repositories in DepInj, as the app's routes read them there.
  void register() {
    void put<T extends Object>(T repository) {
      if (DepInj.locator.isRegistered<T>()) DepInj.locator.unregister<T>();
      DepInj.locator.registerSingleton<T>(repository);
    }

    put(AuthRepository(auth));
    put(profile);
    put(products);
    put(discounts);
    put(history);
    put(member);
    put(becomePartner);
    put(staff);
    put(statistics);
    put(support);
    put<FileSharer>(fileSharer);
  }
}

/// New fake APIs, registered for the app's routes.
FakeApis useFakeApis() => FakeApis()..register();

/// The app-wide cubits (as main.dart creates them) on top of [apis].
class AppCubits {
  AppCubits(this.apis);

  final FakeApis apis;
  final lang = LangCubit()..changeLang(const Locale('fr'));
  late final user = UserCubit(DepInj.locator<AuthRepository>());
  final navigation = NavigationCubit();
  late final home = HomeCubit(apis.products);
  late final history = HistoryCubit(apis.history);
  final scanner = ScannerCubit();
  late final profile = ProfileCubit(apis.profile);
  late final discounts = DiscountsCubit(apis.discounts);
}

/// [home] with the app's cubits, routes and toasts, in French unless the
/// language is changed.
Widget storeApp(AppCubits cubits, {required Widget home}) {
  return MultiBlocProvider(
    providers: [
      BlocProvider.value(value: cubits.lang),
      BlocProvider.value(value: cubits.user),
      BlocProvider.value(value: cubits.navigation),
      BlocProvider.value(value: cubits.home),
      BlocProvider.value(value: cubits.history),
      BlocProvider.value(value: cubits.scanner),
      BlocProvider.value(value: cubits.profile),
      BlocProvider.value(value: cubits.discounts),
    ],
    child: ScreenUtilInit(
      designSize: const Size(430, 932),
      builder: (_, _) => ToastificationWrapper(
        child: BlocBuilder<LangCubit, LangState>(
          builder: (_, state) => MaterialApp(
            locale: state.locale,
            supportedLocales: AppLocalizationSetup.supportedLocales,
            localizationsDelegates: AppLocalizationSetup.localizationsDelegates,
            onGenerateRoute: AppRouter().onGenerateRoute,
            onUnknownRoute: AppRouter().onUnknownRoute,
            home: home,
          ),
        ),
      ),
    ),
  );
}
