import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/constant.dart';
import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/errors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/otp_input.dart';
import '../../../shared/widgets/resend_code_row.dart';
import '../logic/confirm_email_cubit.dart';
import '../widget/code_sent_text.dart';
import '../widget/confirm_button.dart';
import '../widget/confirm_email_header.dart';

/// Confirms a new account with the 6-digit code the API emailed, then
/// opens the app signed in.
class ConfirmEmailScreen extends StatefulWidget {
  const ConfirmEmailScreen({super.key});

  @override
  State<ConfirmEmailScreen> createState() => _ConfirmEmailScreenState();
}

class _ConfirmEmailScreenState extends State<ConfirmEmailScreen> {
  static const _codeLength = AppConstants.emailCodeLength;

  final _code = TextEditingController();

  /// Codes sent from this screen; a new value restarts the resend countdown.
  int _codesSent = 0;

  String t(String key) => AppLocalization.translateKey(context, key);

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _onStateChanged(BuildContext context, ConfirmEmailState state) {
    if (state is ConfirmEmailVerified) {
      showToast(context, t('email_confirmed'));
      // The account is ready: the partner can't come back to the forms.
      Navigator.pushNamedAndRemoveUntil(context, Routes.home, (_) => false);
    } else if (state is ConfirmEmailCodeSent) {
      _code.clear();
      setState(() => _codesSent++);
      showToast(context, t('code_resent'));
    } else if (state case ConfirmEmailFailure(:final error)) {
      // A wrong or expired code is cleared so the next one can be typed.
      if (error is ApiException && error.fieldErrors.containsKey('code')) {
        _code.clear();
      }
      showErrorToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ConfirmEmailCubit>();
    final state = context.watch<ConfirmEmailCubit>().state;

    return BlocListener<ConfirmEmailCubit, ConfirmEmailState>(
      listener: _onStateChanged,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColors.background,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 38.w),
                  child: Column(
                    children: [
                      SizedBox(height: 114.h),
                      const ConfirmEmailHeader(),
                      SizedBox(height: 16.h),
                      ResendCodeRow(
                        key: ValueKey(_codesSent),
                        isSending: state is ConfirmEmailResending,
                        onResend: cubit.resend,
                      ),
                      SizedBox(height: 47.h),
                      CodeSentText(email: cubit.email),
                      SizedBox(height: 58.h),
                      OtpInput(
                        length: _codeLength,
                        controller: _code,
                        // Hide the keyboard so the whole screen and the
                        // button are visible.
                        onCompleted: (_) => FocusScope.of(context).unfocus(),
                      ),
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),
              // Outside the scroll view so it stays at the bottom, above the
              // keyboard when it's open.
              SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(29.w, 0, 29.w, 40.h),
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _code,
                    builder: (context, value, _) => ConfirmButton(
                      visible: value.text.length == _codeLength,
                      isLoading: state is ConfirmEmailVerifying,
                      onPressed: () => cubit.verify(value.text),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
