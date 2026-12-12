import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

import '../../../core/constant/constant.dart';
import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/errors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/utils/validators.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/password_field.dart';
import '../logic/login_cubit.dart';
import 'become_partner_link.dart';
import 'confirm_email_link.dart';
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

  /// The API refused the email and password: offer a new confirmation code,
  /// in case the account's email was never confirmed.
  bool _offerNewCode = false;
  bool _sendingCode = false;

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

  /// Emails a new confirmation code to the typed email, then opens the
  /// page where it is typed.
  Future<void> _newConfirmationCode() async {
    if (_sendingCode) return;
    FocusScope.of(context).unfocus();
    final email = _email.text.trim();
    final error = Validators(t).email(email);
    if (error != null) {
      showToast(context, error, type: ToastificationType.error);
      return;
    }

    setState(() => _sendingCode = true);
    try {
      final challengeId = await context.read<LoginCubit>().newConfirmationCode(
        email,
      );
      if (!mounted) return;
      showToast(context, t('confirmation_code_sent'));
      await Navigator.pushNamed(
        context,
        Routes.confirmEmail,
        arguments: (email: email, challengeId: challengeId),
      );
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    } finally {
      if (mounted) setState(() => _sendingCode = false);
    }
  }

  void _comingSoon() =>
      showToast(context, t('coming_soon'), type: ToastificationType.info);

  @override
  Widget build(BuildContext context) {
    final validators = Validators(t);
    final isLoading = context.select(
      (LoginCubit cubit) => cubit.state is LoginLoading,
    );

    final card = Container(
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
              if (_offerNewCode) ...[
                SizedBox(height: 16.h),
                ConfirmEmailLink(
                  isLoading: _sendingCode,
                  onTap: _newConfirmationCode,
                ),
              ],
              SizedBox(height: 20.h),
              const BecomePartnerLink(),
              SizedBox(height: 20.h),
              const EncryptedNote(),
            ],
          ),
        ),
      ),
    );

    return BlocListener<LoginCubit, LoginState>(
      // "Invalid credentials" is a refused field (422), like a wrong
      // password.
      listenWhen: (_, state) =>
          !_offerNewCode &&
          state is LoginFailure &&
          state.error is ApiException &&
          (state.error as ApiException).type == ApiErrorType.validation,
      listener: (_, _) => setState(() => _offerNewCode = true),
      child: card,
    );
  }
}
