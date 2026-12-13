import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constant/routes.dart';
import '../../features/add_product/logic/add_product_cubit.dart';
import '../../features/add_product/screen/add_product_screen.dart';
import '../../features/auth/model/auth_repository.dart';
import '../../features/become_partner/logic/become_partner_cubit.dart';
import '../../features/become_partner/model/become_partner_repository.dart';
import '../../features/become_partner/model/store_application_model.dart';
import '../../features/become_partner/screen/become_partner_screen.dart';
import '../../features/confirm_email/logic/confirm_email_cubit.dart';
import '../../features/confirm_email/screen/confirm_email_screen.dart';
import '../../features/discounts/logic/coupons_cubit.dart';
import '../../features/discounts/model/discount_model.dart';
import '../../features/discounts/model/discounts_repository.dart';
import '../../features/discounts/screen/add_discount_screen.dart';
import '../../features/discounts/screen/coupons_screen.dart';
import '../../features/discounts/screen/manage_discounts_screen.dart';
import '../../features/forgot_password/logic/forgot_password_cubit.dart';
import '../../features/forgot_password/logic/reset_password_cubit.dart';
import '../../features/forgot_password/screen/forgot_password_screen.dart';
import '../../features/forgot_password/screen/reset_password_screen.dart';
import '../../features/history/model/redemption_model.dart';
import '../../features/login/logic/login_cubit.dart';
import '../../features/login/screen/login_screen.dart';
import '../../features/member_validation/logic/member_validation_cubit.dart';
import '../../features/member_validation/model/member_validation_repository.dart';
import '../../features/member_validation/screen/member_validation_screen.dart';
import '../../features/navigation/screen/navigation_screen.dart';
import '../../features/products/model/product_model.dart';
import '../../features/products/model/products_repository.dart';
import '../../features/profile/model/branch_model.dart';
import '../../features/profile/screen/add_branch_screen.dart';
import '../../features/profile/screen/change_branch_screen.dart';
import '../../features/profile/screen/store_information_screen.dart';
import '../../features/register/logic/register_cubit.dart';
import '../../features/register/screen/register_screen.dart';
import '../../features/splash/screen/splash_screen.dart';
import '../../features/staff/logic/staff_cubit.dart';
import '../../features/staff/logic/staff_member_cubit.dart';
import '../../features/staff/model/staff_model.dart';
import '../../features/staff/model/staff_repository.dart';
import '../../features/staff/screen/staff_member_screen.dart';
import '../../features/staff/screen/staff_screen.dart';
import '../../features/statistics/logic/statistics_cubit.dart';
import '../../features/statistics/model/statistics_repository.dart';
import '../../features/statistics/screen/statistics_screen.dart';
import '../../features/support/logic/new_support_request_cubit.dart';
import '../../features/support/logic/support_cubit.dart';
import '../../features/support/model/support_repository.dart';
import '../../features/support/model/support_request_model.dart';
import '../../features/support/screen/new_support_request_screen.dart';
import '../../features/support/screen/support_screen.dart';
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
      // The argument of login and forgot password is an email to type in.
      case Routes.login:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => LoginCubit(DepInj.locator<AuthRepository>()),
            child: LoginScreen(email: _email(settings)),
          ),
          settings: settings,
        );
      case Routes.forgotPassword:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) =>
                ForgotPasswordCubit(DepInj.locator<AuthRepository>()),
            child: ForgotPasswordScreen(email: _email(settings)),
          ),
          settings: settings,
        );
      case Routes.resetPassword:
        // The argument is the email and the id of the code sent to it.
        if (settings.arguments case (
          email: final String email,
          challengeId: final String challengeId,
        )) {
          return MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (_) => ResetPasswordCubit(
                DepInj.locator<AuthRepository>(),
                email: email,
                challengeId: challengeId,
              ),
              child: const ResetPasswordScreen(),
            ),
            settings: settings,
          );
        }
        return null;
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
      // The business application ("Open my own store"), opened from the
      // store onboarding. Pops with the StoreApplicationModel once sent.
      case Routes.becomePartner:
        return MaterialPageRoute<StoreApplicationModel>(
          builder: (_) => BlocProvider(
            create: (_) =>
                BecomePartnerCubit(DepInj.locator<BecomePartnerRepository>()),
            child: const BecomePartnerScreen(),
          ),
          settings: settings,
        );
      case Routes.home:
        // The main app: the navigation bar, starting on the Home tab.
        return MaterialPageRoute(
          builder: (_) => const NavigationScreen(),
          settings: settings,
        );
      case Routes.addProduct:
        // The argument is the product to edit, or the path of a photo
        // already picked from the gallery for a new product; none to start
        // with the camera. The cubit is created here so every visit starts
        // with a fresh form. Pops with the saved ProductModel.
        final argument = settings.arguments;
        return MaterialPageRoute<ProductModel>(
          builder: (_) => BlocProvider(
            create: (_) => AddProductCubit(
              DepInj.locator<ProductsRepository>(),
              product: argument is ProductModel ? argument : null,
              imagePath: argument is String ? argument : null,
            ),
            child: const AddProductScreen(),
          ),
          settings: settings,
        );
      case Routes.memberValidation:
        // The argument is the 20 digits of the member's code and whether it
        // was scanned (false when it was typed). Pops with the
        // RedemptionModel once a discount is applied.
        final (:code, :scanned) =
            settings.arguments as ({String code, bool scanned});
        return MaterialPageRoute<RedemptionModel>(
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
        // The argument is a missing setup step to go to at once (from the
        // home tab); none from the profile.
        return MaterialPageRoute(
          builder: (_) => StoreInformationScreen(
            step: switch (settings.arguments) {
              final String step => step,
              _ => null,
            },
          ),
          settings: settings,
        );
      case Routes.changeBranch:
        return MaterialPageRoute(
          builder: (_) => const ChangeBranchScreen(),
          settings: settings,
        );
      case Routes.addBranch:
        // The argument is the branch to change; none for a new branch.
        return MaterialPageRoute(
          builder: (_) => AddBranchScreen(
            branch: switch (settings.arguments) {
              final BranchModel branch => branch,
              _ => null,
            },
          ),
          settings: settings,
        );
      case Routes.addDiscount:
        // The argument is the discount to change, or the product a new
        // discount is about; none for a new discount. Pops with the saved
        // DiscountModel.
        return MaterialPageRoute<DiscountModel>(
          builder: (_) => AddDiscountScreen(
            loadProducts:
                DepInj.locator<ProductsRepository>().getApprovedProducts,
            discount: switch (settings.arguments) {
              final DiscountModel discount => discount,
              _ => null,
            },
            product: switch (settings.arguments) {
              final ProductModel product => product,
              _ => null,
            },
          ),
          settings: settings,
        );
      case Routes.manageDiscounts:
        return MaterialPageRoute(
          builder: (_) => const ManageDiscountsScreen(),
          settings: settings,
        );
      case Routes.discountCoupons:
        // The argument is the discount whose codes are shown.
        if (settings.arguments case final DiscountModel discount) {
          return MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (_) => CouponsCubit(
                DepInj.locator<DiscountsRepository>(),
                discount: discount,
              ),
              child: const CouponsScreen(),
            ),
            settings: settings,
          );
        }
        return null;
      case Routes.staff:
        // The people who work in the store; loaded again at every visit.
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => StaffCubit(DepInj.locator<StaffRepository>()),
            child: const StaffScreen(),
          ),
          settings: settings,
        );
      case Routes.staffMember:
        // The argument is the member to change; none to add one. Pops with
        // the saved StaffModel.
        final member = switch (settings.arguments) {
          final StaffModel member => member,
          _ => null,
        };
        return MaterialPageRoute<StaffModel>(
          builder: (_) => BlocProvider(
            create: (_) => StaffMemberCubit(
              DepInj.locator<StaffRepository>(),
              member: member,
            ),
            child: const StaffMemberScreen(),
          ),
          settings: settings,
        );
      case Routes.statistics:
        // The store's statistics; the last 30 days at every visit.
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) =>
                StatisticsCubit(DepInj.locator<StatisticsRepository>()),
            child: const StatisticsScreen(),
          ),
          settings: settings,
        );
      case Routes.support:
        // The account's messages to the support team and their replies.
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => SupportCubit(DepInj.locator<SupportRepository>()),
            child: const SupportScreen(),
          ),
          settings: settings,
        );
      case Routes.newSupportRequest:
        // Pops with the sent SupportRequestModel.
        return MaterialPageRoute<SupportRequestModel>(
          builder: (_) => BlocProvider(
            create: (_) =>
                NewSupportRequestCubit(DepInj.locator<SupportRepository>()),
            child: const NewSupportRequestScreen(),
          ),
          settings: settings,
        );
      default:
        // Falls through to onUnknownRoute.
        return null;
    }
  }

  static String _email(RouteSettings settings) => switch (settings.arguments) {
    final String email => email,
    _ => '',
  };

  Route<dynamic> onUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (_) =>
          const Scaffold(body: Center(child: Text('Page not found'))),
      settings: settings,
    );
  }
}
