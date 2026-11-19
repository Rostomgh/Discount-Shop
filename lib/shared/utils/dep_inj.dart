import 'package:get_it/get_it.dart';

import '../../features/auth/model/auth_api.dart';
import '../../features/auth/model/auth_repository.dart';
import '../../features/discounts/model/discounts_repository.dart';
import '../../features/history/model/history_repository.dart';
import '../../features/home/model/home_repository.dart';
import '../../features/member_validation/model/member_validation_repository.dart';
import '../../features/profile/model/profile_repository.dart';

class DepInj {
  static final GetIt locator = GetIt.instance;

  static void setup() {
    locator.registerLazySingleton(() => AuthRepository(AuthApi()));
    locator.registerLazySingleton(() => HomeRepository());
    locator.registerLazySingleton(() => HistoryRepository());
    locator.registerLazySingleton(() => MemberValidationRepository());
    locator.registerLazySingleton(() => ProfileRepository());
    locator.registerLazySingleton(() => DiscountsRepository());

    // Register shared services and blocs here, e.g.
    // locator.registerLazySingleton<AuthenticationBloc>(
    //   () => AuthenticationBloc(),
    // );
  }
}
