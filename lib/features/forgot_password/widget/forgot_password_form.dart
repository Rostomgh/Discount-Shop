import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

import '../../../core/constant/constant.dart';
import '../../../shared/utils/errors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/utils/validators.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/labeled_text_field.dart';
import '../logic/forgot_password_cubit.dart';

/// The account's email and the "Send the code" button.
class ForgotPasswordForm extends StatefulWidget {
  const ForgotPasswordForm({super.key, this.initialEmail = ''});

  /// What was typed on the login, if anything.
  final String initialEmail;

  @override
  State<ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<ForgotPasswordForm> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);

  /// The server's error on the email, shown until it's edited.
  String? _serverError;

  /// The field is checked while typing once the partner tried to submit.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  String t(String key) => AppLocalization.translateKey(context, key);

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    final cubit = context.read<ForgotPasswordCubit>();
    if (cubit.state is ForgotPasswordLoading) return;
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      showToast(context, t('check_fields'), type: ToastificationType.error);
      return;
    }
    cubit.sendCode(_email.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select(
      (ForgotPasswordCubit cubit) => cubit.state is ForgotPasswordLoading,
    );

    return BlocListener<ForgotPasswordCubit, ForgotPasswordState>(
      listener: (context, state) {
        // The toast is shown by the screen; this puts the error under the
        // field.
        if (state case ForgotPasswordFailure(
          error: ApiException(:final fieldErrors),
        ) when fieldErrors.containsKey('email')) {
          setState(() {
            _serverError = fieldErrors['email'];
            _autovalidateMode = AutovalidateMode.onUserInteraction;
          });
        }
      },
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabeledTextField(
              label: t('email_address'),
              isRequired: true,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              autofillHints: const [AutofillHints.email],
              textDirection: TextDirection.ltr,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                LengthLimitingTextInputFormatter(AppConstants.emailMaxLength),
              ],
              validator: Validators(t).email,
              errorText: _serverError,
              onChanged: (_) {
                if (_serverError != null) setState(() => _serverError = null);
              },
              onFieldSubmitted: (_) => _submit(),
            ),
            SizedBox(height: 28.h),
            GradientButton(
              text: t('send_code'),
              isLoading: isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
