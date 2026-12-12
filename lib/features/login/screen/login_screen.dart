import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/widgets/grid_background.dart';
import '../logic/login_cubit.dart';
import '../widget/login_card.dart';
import '../widget/login_header.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, this.email = ''});

  /// Typed in the email field, e.g. after a new password was chosen.
  final String email;

  void _onStateChanged(BuildContext context, LoginState state) {
    if (state is LoginSuccess) {
      // Clears the login from the stack, so back doesn't return to it.
      Navigator.pushNamedAndRemoveUntil(context, Routes.home, (_) => false);
    } else if (state case LoginFailure(:final error)) {
      showErrorToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    // Dark status bar icons on the light top, blue navigation bar at the bottom.
    return BlocListener<LoginCubit, LoginState>(
      listener: _onStateChanged,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColors.primary,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: 90.h),
                      const LoginHeader(),
                      SizedBox(height: 30.h),
                      Expanded(
                        child: Stack(
                          alignment: Alignment.topCenter,
                          children: [
                            // The blue starts behind the middle of the card
                            // and fills the rest of the screen.
                            Positioned.fill(
                              top: 143.h,
                              child: const GridBackground(),
                            ),
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                24.w,
                                0,
                                24.w,
                                bottomInset + 12.h,
                              ),
                              child: LoginCard(initialEmail: email),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
