import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constant/routes.dart';
import '../../features/add_product/logic/add_product_cubit.dart';
import '../../features/add_product/screen/add_product_screen.dart';
import '../../features/auth/model/auth_repository.dart';
import '../../features/become_partner/screen/become_partner_screen.dart';
import '../../features/confirm_email/logic/confirm_email_cubit.dart';
import '../../features/confirm_email/screen/confirm_email_screen.dart';
import '../../features/discounts/screen/add_discount_screen.dart';
import '../../features/discounts/screen/manage_discounts_screen.dart';
import '../../features/home/model/product_model.dart';
import '../../features/login/logic/login_cubit.dart';
import '../../features/login/screen/login_screen.dart';
import '../../features/member_validation/logic/member_validation_cubit.dart';
import '../../features/member_validation/model/member_validation_repository.dart';
import '../../features/member_validation/screen/member_validation_screen.dart';
import '../../features/navigation/screen/navigation_screen.dart';
import '../../features/profile/screen/change_branch_screen.dart';
import '../../features/profile/screen/store_information_screen.dart';
import '../../features/register/logic/register_cubit.dart';
import '../../features/register/screen/register_screen.dart';
import '../../features/splash/screen/splash_screen.dart';
import 'dep_inj.dart';

class AppRouter {
  Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.splash:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );
      // The auth cubits are created here, so every visit starts empty.
      case Routes.login:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => LoginCubit(DepInj.locator<AuthRepository>()),
            child: const LoginScreen(),
          ),
          settings: settings,
        );
      case Routes.register:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => RegisterCubit(DepInj.locator<AuthRepository>()),
            child: const RegisterScreen(),
          ),
          settings: settings,
        );
      case Routes.confirmEmail:
        // The argument is the new account's email and the id of the code
        // the API emailed to it.
        if (settings.arguments case (
          email: final String email,
          challengeId: final String challengeId,
        )) {
          return MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (_) => ConfirmEmailCubit(
                DepInj.locator<AuthRepository>(),
                email: email,
                challengeId: challengeId,
              ),
              child: const ConfirmEmailScreen(),
            ),
            settings: settings,
          );
        }
        // Without them there is no code to check.
        return null;
      // The business application ("Open my own store"), sent once the email
      // is confirmed. TODO: open it from the store onboarding.
      case Routes.becomePartner:
        return MaterialPageRoute(
          builder: (_) => const BecomePartnerScreen(),
          settings: settings,
        );
      case Routes.home:
        // The main app: the navigation bar, starting on the Home tab.
        return MaterialPageRoute(
          builder: (_) => const NavigationScreen(),
          settings: settings,
        );
      case Routes.addProduct:
        // The argument is a photo already picked from the gallery, if any.
        // The cubit is created here so every visit starts with an empty form.
        // Pops with the new ProductModel.
        return MaterialPageRoute<ProductModel>(
          builder: (_) => BlocProvider(
            create: (_) =>
                AddProductCubit(imagePath: settings.arguments as String?),
            child: const AddProductScreen(),
          ),
          settings: settings,
        );
      case Routes.memberValidation:
        // The argument is the card number and whether its QR code was
        // scanned (false when it was typed). Pops with true once validated.
        final (:code, :scanned) =
            settings.arguments as ({String code, bool scanned});
        return MaterialPageRoute<bool>(
          builder: (_) => BlocProvider(
            create: (_) => MemberValidationCubit(
              DepInj.locator<MemberValidationRepository>(),
              code: code,
            )..load(),
            child: MemberValidationScreen(scanned: scanned),
          ),
          settings: settings,
        );
      // The store and discount pages use the app-wide ProfileCubit and
      // DiscountsCubit, so their changes show on the profile tab.
      case Routes.storeInformation:
        return MaterialPageRoute(
          builder: (_) => const StoreInformationScreen(),
          settings: settings,
        );
      case Routes.changeBranch:
        return MaterialPageRoute(
          builder: (_) => const ChangeBranchScreen(),
          settings: settings,
        );
      case Routes.addDiscount:
        return MaterialPageRoute(
          builder: (_) => const AddDiscountScreen(),
          settings: settings,
        );
      case Routes.manageDiscounts:
        return MaterialPageRoute(
          builder: (_) => const ManageDiscountsScreen(),
          settings: settings,
        );
      default:
        // Falls through to onUnknownRoute.
        return null;
    }
  }

  Route<dynamic> onUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (_) =>
          const Scaffold(body: Center(child: Text('Page not found'))),
      settings: settings,
    );
  }
}
