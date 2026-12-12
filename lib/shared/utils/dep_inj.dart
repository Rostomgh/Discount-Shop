import 'package:get_it/get_it.dart';

import '../../features/auth/model/auth_api.dart';
import '../../features/auth/model/auth_repository.dart';
import '../../features/become_partner/model/become_partner_api.dart';
import '../../features/become_partner/model/become_partner_repository.dart';
import '../../features/discounts/model/discounts_api.dart';
import '../../features/discounts/model/discounts_repository.dart';
import '../../features/history/model/history_api.dart';
import '../../features/history/model/history_repository.dart';
import '../../features/member_validation/model/member_validation_api.dart';
import '../../features/member_validation/model/member_validation_repository.dart';
import '../../features/profile/model/profile_api.dart';
import '../../features/products/model/products_api.dart';
import '../../features/products/model/products_repository.dart';
import '../../features/profile/model/profile_repository.dart';
import '../../features/staff/model/staff_api.dart';
import '../../features/staff/model/staff_repository.dart';
import '../../features/statistics/model/statistics_api.dart';
import '../../features/statistics/model/statistics_repository.dart';
import '../../features/support/model/support_api.dart';
import '../../features/support/model/support_repository.dart';
import 'file_sharer.dart';

class DepInj {
  static final GetIt locator = GetIt.instance;

  static void setup() {
    locator.registerLazySingleton(() => AuthRepository(AuthApi()));
    // The store being used: the other repositories ask it for the store's
    // and the branch's ids.
    locator.registerLazySingleton(() => ProfileRepository(ProfileApi()));
    // The store onboarding, for an account without a store yet.
    locator.registerLazySingleton(
      () => BecomePartnerRepository(
        BecomePartnerApi(),
        locator<ProfileRepository>(),
      ),
    );
    locator.registerLazySingleton(
      () => ProductsRepository(ProductsApi(), locator<ProfileRepository>()),
    );
    locator.registerLazySingleton(
      () => DiscountsRepository(DiscountsApi(), locator<ProfileRepository>()),
    );
    locator.registerLazySingleton(
      () => HistoryRepository(HistoryApi(), locator<ProfileRepository>()),
    );
    locator.registerLazySingleton(
      () => StaffRepository(StaffApi(), locator<ProfileRepository>()),
    );
    locator.registerLazySingleton(
      () => StatisticsRepository(StatisticsApi(), locator<ProfileRepository>()),
    );
    // The account's messages to the support team (no store needed).
    locator.registerLazySingleton(() => SupportRepository(SupportApi()));
    // Hands files (the history as CSV) to the phone's share sheet.
    locator.registerLazySingleton(() => const FileSharer());
    locator.registerLazySingleton(
      () => MemberValidationRepository(
        MemberValidationApi(),
        locator<ProfileRepository>(),
        locator<DiscountsRepository>(),
        locator<ProductsRepository>(),
      ),
    );

    // Register shared services and blocs here, e.g.
    // locator.registerLazySingleton<AuthenticationBloc>(
    //   () => AuthenticationBloc(),
    // );
  }
}
