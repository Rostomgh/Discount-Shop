import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/errors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/page_header.dart';
import '../logic/new_support_request_cubit.dart';
import '../model/support_request_model.dart';
import '../widget/support_request_form.dart';

/// Writes a message to the support team. Pops with the sent
/// SupportRequestModel. Uses the NewSupportRequestCubit of the route.
class NewSupportRequestScreen extends StatefulWidget {
  const NewSupportRequestScreen({super.key});

  @override
  State<NewSupportRequestScreen> createState() =>
      _NewSupportRequestScreenState();
}

class _NewSupportRequestScreenState extends State<NewSupportRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _topic = TextEditingController();
  final _message = TextEditingController();
  Map<String, String> _serverErrors = const {};
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  String t(String key) => AppLocalization.translateKey(context, key);

  @override
  void dispose() {
    _topic.dispose();
    _message.dispose();
    super.dispose();
  }

  void _clearError(String field) {
    if (!_serverErrors.containsKey(field)) return;
    setState(() => _serverErrors = Map.of(_serverErrors)..remove(field));
  }

  void _send() {
    final cubit = context.read<NewSupportRequestCubit>();
    if (cubit.state is NewSupportRequestSending) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      showToast(context, t('check_fields'), type: ToastificationType.error);
      return;
    }
    cubit.send(
      SupportRequestInputModel(
        topic: _topic.text.trim(),
        message: _message.text.trim(),
      ),
    );
  }

  void _onStateChanged(BuildContext context, NewSupportRequestState state) {
    switch (state) {
      case NewSupportRequestSent(:final request):
        showToast(context, t('support_request_sent'));
        Navigator.pop(context, request);
      case NewSupportRequestFailure(:final error):
        showErrorToast(context, error);
        if (error case ApiException(
          :final fieldErrors,
        ) when fieldErrors.isNotEmpty) {
          setState(() {
            _serverErrors = fieldErrors;
            _autovalidateMode = AutovalidateMode.onUserInteraction;
          });
        }
      default:
    }
  }

  @override
  Widget build(BuildContext context) {
    final sending = context.select(
      (NewSupportRequestCubit cubit) => cubit.state is NewSupportRequestSending,
    );

    return BlocListener<NewSupportRequestCubit, NewSupportRequestState>(
      listener: _onStateChanged,
      child: PopScope(
        canPop: !sending,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: AppColors.background,
            systemNavigationBarIconBrightness: Brightness.dark,
          ),
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(
              child: Form(
                key: _formKey,
                autovalidateMode: _autovalidateMode,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: 10.h),
                    PageHeader(
                      title: t('new_support_request'),
                      subtitle: t('new_support_request_subtitle'),
                    ),
                    Expanded(
                      child: AbsorbPointer(
                        absorbing: sending,
                        child: SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: EdgeInsets.fromLTRB(20.w, 26.h, 20.w, 16.h),
                          child: SupportRequestForm(
                            topicController: _topic,
                            messageController: _message,
                            serverErrors: _serverErrors,
                            onChanged: _clearError,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
                      child: GradientButton(
                        text: t('send_message'),
                        isLoading: sending,
                        onPressed: _send,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
