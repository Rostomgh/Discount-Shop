import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/widgets/top_glow.dart';
import '../logic/forgot_password_cubit.dart';
import '../widget/back_to_sign_in_link.dart';
import '../widget/forgot_password_form.dart';
import '../widget/forgot_password_header.dart';

/// First step of a forgotten password: the API emails a code to the
/// account, then the reset password screen sets the new password.
class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key, this.email = ''});

  /// What was typed on the login, if anything.
  final String email;

  void _onStateChanged(BuildContext context, ForgotPasswordState state) {
    if (state case ForgotPasswordSent(:final email, :final challengeId)) {
      // Pushed, so back returns here to fix the email.
      Navigator.pushNamed(
        context,
        Routes.resetPassword,
        arguments: (email: email, challengeId: challengeId),
      );
    } else if (state case ForgotPasswordFailure(:final error)) {
      showErrorToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);

    return BlocListener<ForgotPasswordCubit, ForgotPasswordState>(
      listener: _onStateChanged,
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
              SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  38.w,
                  padding.top + 60.h,
                  38.w,
                  padding.bottom + 20.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const ForgotPasswordHeader(),
                    SizedBox(height: 36.h),
                    ForgotPasswordForm(initialEmail: email),
                    SizedBox(height: 24.h),
                    const BackToSignInLink(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
