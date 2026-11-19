import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

import '../../../core/constant/constant.dart';
import '../../../shared/utils/errors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/utils/validators.dart';
import '../../../shared/widgets/field_label.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/labeled_text_field.dart';
import '../../../shared/widgets/otp_input.dart';
import '../../../shared/widgets/resend_code_row.dart';
import '../logic/reset_password_cubit.dart';

/// The emailed code (with "Resend"), the new password typed twice and the
/// "Change my password" button.
class ResetPasswordForm extends StatefulWidget {
  const ResetPasswordForm({super.key});

  @override
  State<ResetPasswordForm> createState() => _ResetPasswordFormState();
}

class _ResetPasswordFormState extends State<ResetPasswordForm> {
  static const _codeLength = AppConstants.emailCodeLength;

  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _passwordConfirmation = TextEditingController();

  /// The server's error for each password field, shown until it's edited.
  Map<String, String> _serverErrors = const {};

  /// Fields are checked while typing once the partner tried to submit.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  /// Codes sent from this screen; a new value restarts the resend countdown.
  int _codesSent = 0;

  String t(String key) => AppLocalization.translateKey(context, key);

  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    _passwordConfirmation.dispose();
    super.dispose();
  }

  void _submit() {
    final cubit = context.read<ResetPasswordCubit>();
    if (cubit.state is ResetPasswordSaving) return;
    FocusScope.of(context).unfocus();

    final codeTyped = _code.text.length == _codeLength;
    final fieldsValid = _formKey.currentState!.validate();
    if (!codeTyped || !fieldsValid) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      showToast(
        context,
        t(codeTyped ? 'check_fields' : 'code_required'),
        type: ToastificationType.error,
      );
      return;
    }

    cubit.reset(
      code: _code.text,
      password: _password.text,
      passwordConfirmation: _passwordConfirmation.text,
    );
  }

  void _onStateChanged(BuildContext context, ResetPasswordState state) {
    if (state is ResetPasswordCodeSent) {
      _code.clear();
      setState(() => _codesSent++);
    } else if (state case ResetPasswordFailure(
      error: ApiException(:final fieldErrors),
    )) {
      // The toast is shown by the screen. A wrong or expired code is
      // cleared so the next one can be typed; password errors go under
      // their field.
      if (fieldErrors.containsKey('code')) _code.clear();
      final passwordErrors = {
        for (final field in const ['password', 'password_confirmation'])
          if (fieldErrors[field] case final error?) field: error,
      };
      if (passwordErrors.isNotEmpty) {
        setState(() {
          _serverErrors = passwordErrors;
          _autovalidateMode = AutovalidateMode.onUserInteraction;
        });
      }
    }
  }

  /// Hides the server's error on [field] once the partner changes it.
  ValueChanged<String> _clearServerError(String field) {
    return (_) {
      if (!_serverErrors.containsKey(field)) return;
      setState(() => _serverErrors = Map.of(_serverErrors)..remove(field));
    };
  }

  @override
  Widget build(BuildContext context) {
    final validators = Validators(t);
    final cubit = context.read<ResetPasswordCubit>();
    final state = context.watch<ResetPasswordCubit>().state;

    return BlocListener<ResetPasswordCubit, ResetPasswordState>(
      listener: _onStateChanged,
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FieldLabel(t('email_code'), isRequired: true),
            SizedBox(height: 10.h),
            OtpInput(
              length: _codeLength,
              controller: _code,
              // On to the new password once the code is typed.
              onCompleted: (_) => FocusScope.of(context).nextFocus(),
            ),
            SizedBox(height: 14.h),
            ResendCodeRow(
              key: ValueKey(_codesSent),
              isSending: state is ResetPasswordResending,
              onResend: cubit.resend,
            ),
            SizedBox(height: 26.h),
            LabeledTextField(
              label: t('new_password'),
              isRequired: true,
              isPassword: true,
              hint: t('password_hint'),
              controller: _password,
              autofillHints: const [AutofillHints.newPassword],
              validator: validators.newPassword,
              errorText: _serverErrors['password'],
              onChanged: _clearServerError('password'),
            ),
            SizedBox(height: 20.h),
            LabeledTextField(
              label: t('confirm_new_password'),
              isRequired: true,
              isPassword: true,
              controller: _passwordConfirmation,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: validators.samePassword(() => _password.text),
              errorText: _serverErrors['password_confirmation'],
              onChanged: _clearServerError('password_confirmation'),
            ),
            SizedBox(height: 28.h),
            GradientButton(
              text: t('change_password'),
              isLoading: state is ResetPasswordSaving,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
