import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

import '../../../core/constant/constant.dart';
import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/utils/validators.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/password_field.dart';
import '../logic/login_cubit.dart';
import 'become_partner_link.dart';
import 'encrypted_note.dart';
import 'google_button.dart';
import 'or_divider.dart';
import 'remember_me_row.dart';

/// The white card with the sign-in form.
class LoginCard extends StatefulWidget {
  const LoginCard({super.key, this.initialEmail = ''});

  /// E.g. the email whose password was just changed.
  final String initialEmail;

  @override
  State<LoginCard> createState() => _LoginCardState();
}

class _LoginCardState extends State<LoginCard> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  final _password = TextEditingController();
  bool _remember = false;

  /// Fields are checked while typing once the partner tried to sign in.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  String t(String key) => AppLocalization.translateKey(context, key);

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final cubit = context.read<LoginCubit>();
    if (cubit.state is LoginLoading) return;
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      showToast(context, t('check_fields'), type: ToastificationType.error);
      return;
    }
    cubit.login(
      email: _email.text.trim(),
      // Passwords are sent as typed: spaces can be part of them.
      password: _password.text,
      remember: _remember,
    );
  }

  void _comingSoon() =>
      showToast(context, t('coming_soon'), type: ToastificationType.info);

  @override
  Widget build(BuildContext context) {
    final validators = Validators(t);
    final isLoading = context.select(
      (LoginCubit cubit) => cubit.state is LoginLoading,
    );

    return Container(
      padding: EdgeInsets.fromLTRB(30.w, 29.h, 30.w, 30.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(13.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: AutofillGroup(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // TODO: Google sign-in isn't in the API yet.
              GoogleButton(onPressed: _comingSoon),
              SizedBox(height: 30.h),
              const OrDivider(),
              SizedBox(height: 30.h),
              AppTextField(
                hint: t('email_address'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                textDirection: TextDirection.ltr,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(AppConstants.emailMaxLength),
                ],
                validator: validators.email,
              ),
              SizedBox(height: 19.h),
              PasswordField(
                hint: t('password'),
                controller: _password,
                textInputAction: TextInputAction.done,
                validator: validators.required,
                onFieldSubmitted: (_) => _submit(),
              ),
              SizedBox(height: 24.h),
              RememberMeRow(
                remember: _remember,
                onRememberChanged: (value) => setState(() => _remember = value),
                // Takes the email already typed here.
                onForgotPassword: () => Navigator.pushNamed(
                  context,
                  Routes.forgotPassword,
                  arguments: _email.text.trim(),
                ),
              ),
              SizedBox(height: 24.h),
              GradientButton(
                text: t('sign_in'),
                isLoading: isLoading,
                onPressed: _submit,
              ),
              SizedBox(height: 20.h),
              const BecomePartnerLink(),
              SizedBox(height: 20.h),
              const EncryptedNote(),
            ],
          ),
        ),
      ),
    );
  }
}
