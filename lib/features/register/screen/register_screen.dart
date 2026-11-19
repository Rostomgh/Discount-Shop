import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/widgets/top_glow.dart';
import '../logic/register_cubit.dart';
import '../widget/register_form.dart';
import '../widget/register_header.dart';
import '../widget/sign_in_link.dart';

/// Creates a store-app account (first step of becoming a partner); the
/// emailed code is then typed on the confirm email screen.
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  void _onStateChanged(BuildContext context, RegisterState state) {
    if (state case RegisterSuccess(:final email, :final challengeId)) {
      // Replaces this screen: the account exists now, so back from the
      // code returns to the login instead of this form.
      Navigator.pushReplacementNamed(
        context,
        Routes.confirmEmail,
        arguments: (email: email, challengeId: challengeId),
      );
    } else if (state case RegisterFailure(:final error)) {
      showErrorToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);

    return BlocListener<RegisterCubit, RegisterState>(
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
                  padding.top + 26.h,
                  38.w,
                  padding.bottom + 20.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const RegisterHeader(),
                    SizedBox(height: 36.h),
                    const RegisterForm(),
                    SizedBox(height: 24.h),
                    const SignInLink(),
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
