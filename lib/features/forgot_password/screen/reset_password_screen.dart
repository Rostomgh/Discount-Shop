import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/top_glow.dart';
import '../logic/reset_password_cubit.dart';
import '../widget/back_to_sign_in_link.dart';
import '../widget/reset_password_form.dart';
import '../widget/reset_password_header.dart';

/// Second step of a forgotten password: the emailed code and the new
/// password. Then the login opens, with the email already typed.
class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  void _onStateChanged(BuildContext context, ResetPasswordState state) {
    String t(String key) => AppLocalization.translateKey(context, key);

    if (state is ResetPasswordDone) {
      showToast(context, t('password_changed'));
      // The API signed the account out everywhere: sign in again.
      Navigator.pushNamedAndRemoveUntil(
        context,
        Routes.login,
        (_) => false,
        arguments: context.read<ResetPasswordCubit>().email,
      );
    } else if (state is ResetPasswordCodeSent) {
      showToast(context, t('code_resent'));
    } else if (state case ResetPasswordFailure(:final error)) {
      showErrorToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final email = context.read<ResetPasswordCubit>().email;

    return BlocListener<ResetPasswordCubit, ResetPasswordState>(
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
                  padding.top + 40.h,
                  38.w,
                  padding.bottom + 20.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ResetPasswordHeader(email: email),
                    SizedBox(height: 32.h),
                    const ResetPasswordForm(),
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
