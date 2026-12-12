import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// "Back to sign in": returns to the login below, keeping what was typed
/// there, or opens it when the app was started on this screen.
class BackToSignInLink extends StatelessWidget {
  const BackToSignInLink({super.key});

  void _openLogin(BuildContext context) {
    final navigator = Navigator.of(context);
    var loginFound = false;
    navigator.popUntil((route) {
      loginFound = route.settings.name == Routes.login;
      return loginFound || route.isFirst;
    });
    if (!loginFound) navigator.pushReplacementNamed(Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: () => _openLogin(context),
        child: Text(
          AppLocalization.translateKey(context, 'back_to_sign_in'),
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            decoration: TextDecoration.underline,
            decorationColor: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
