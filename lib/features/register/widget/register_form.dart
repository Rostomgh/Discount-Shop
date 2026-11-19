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
import '../../../shared/widgets/fade_slide_in.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/labeled_text_field.dart';
import '../../auth/model/register_model.dart';
import '../logic/register_cubit.dart';

/// The account fields and the "Create my account" button. Mistakes are
/// shown under the fields; the ones only the server can find (email or
/// phone already used...) appear there too once it answers.
class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _passwordConfirmation = TextEditingController();

  /// The server's error for each field (by API field name), shown until
  /// the partner edits that field.
  Map<String, String> _serverErrors = const {};

  /// Fields are checked while typing once the partner tried to submit.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  String t(String key) => AppLocalization.translateKey(context, key);

  @override
  void dispose() {
    for (final controller in [
      _firstName,
      _lastName,
      _email,
      _phone,
      _password,
      _passwordConfirmation,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    final cubit = context.read<RegisterCubit>();
    if (cubit.state is RegisterLoading) return;
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      showToast(context, t('check_fields'), type: ToastificationType.error);
      return;
    }

    cubit.register(
      RegisterModel(
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        email: _email.text.trim(),
        phone: normalizePhone(_phone.text),
        password: _password.text,
        passwordConfirmation: _passwordConfirmation.text,
        // The API emails the code in the app language.
        locale: Localizations.localeOf(context).languageCode,
      ),
    );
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
    final isLoading = context.select(
      (RegisterCubit cubit) => cubit.state is RegisterLoading,
    );
    final nameLimit = [
      LengthLimitingTextInputFormatter(AppConstants.nameMaxLength),
    ];

    final fields = <Widget>[
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: LabeledTextField(
              label: t('first_name'),
              isRequired: true,
              controller: _firstName,
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.givenName],
              inputFormatters: nameLimit,
              validator: validators.required,
              errorText: _serverErrors['first_name'],
              onChanged: _clearServerError('first_name'),
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: LabeledTextField(
              label: t('last_name'),
              isRequired: true,
              controller: _lastName,
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.familyName],
              inputFormatters: nameLimit,
              validator: validators.required,
              errorText: _serverErrors['last_name'],
              onChanged: _clearServerError('last_name'),
            ),
          ),
        ],
      ),
      LabeledTextField(
        label: t('email_address'),
        isRequired: true,
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        autocorrect: false,
        autofillHints: const [AutofillHints.email],
        textDirection: TextDirection.ltr,
        inputFormatters: [
          LengthLimitingTextInputFormatter(AppConstants.emailMaxLength),
        ],
        validator: validators.email,
        errorText: _serverErrors['email'],
        onChanged: _clearServerError('email'),
      ),
      LabeledTextField(
        label: t('phone_number'),
        isRequired: true,
        hint: t('phone_hint'),
        controller: _phone,
        keyboardType: TextInputType.phone,
        autofillHints: const [AutofillHints.telephoneNumber],
        textDirection: TextDirection.ltr,
        inputFormatters: [LengthLimitingTextInputFormatter(20)],
        validator: validators.phone,
        errorText: _serverErrors['phone'],
        onChanged: _clearServerError('phone'),
      ),
      LabeledTextField(
        label: t('password'),
        isRequired: true,
        isPassword: true,
        hint: t('password_hint'),
        controller: _password,
        autofillHints: const [AutofillHints.newPassword],
        validator: validators.newPassword,
        errorText: _serverErrors['password'],
        onChanged: _clearServerError('password'),
      ),
      LabeledTextField(
        label: t('confirm_password'),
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
    ];

    return BlocListener<RegisterCubit, RegisterState>(
      listener: (context, state) {
        // The toast is shown by the screen; this puts each error under its
        // field.
        if (state case RegisterFailure(
          error: ApiException(:final fieldErrors),
        ) when fieldErrors.isNotEmpty) {
          setState(() {
            _serverErrors = fieldErrors;
            _autovalidateMode = AutovalidateMode.onUserInteraction;
          });
        }
      },
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, field) in fields.indexed)
                Padding(
                  padding: EdgeInsets.only(bottom: 20.h),
                  child: FadeSlideIn(
                    delay: Duration(milliseconds: 100 + 60 * i),
                    child: field,
                  ),
                ),
              SizedBox(height: 8.h),
              GradientButton(
                text: t('create_account'),
                isLoading: isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
