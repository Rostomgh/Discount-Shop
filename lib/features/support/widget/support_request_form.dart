import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/constant.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/utils/validators.dart';
import '../../../shared/widgets/labeled_text_field.dart';

/// The subject and the message of a message to the support team. The
/// server's errors ([serverErrors], by field) show under their field;
/// [onChanged] gets the field being edited.
class SupportRequestForm extends StatelessWidget {
  const SupportRequestForm({
    super.key,
    required this.topicController,
    required this.messageController,
    this.serverErrors = const {},
    required this.onChanged,
  });

  final TextEditingController topicController;
  final TextEditingController messageController;
  final Map<String, String> serverErrors;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final validators = Validators(t);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabeledTextField(
          label: t('support_topic'),
          isRequired: true,
          hint: t('support_topic_hint'),
          controller: topicController,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: [
            LengthLimitingTextInputFormatter(
              AppConstants.supportTopicMaxLength,
            ),
          ],
          validator: validators.required,
          errorText: serverErrors['topic'],
          onChanged: (_) => onChanged('topic'),
        ),
        SizedBox(height: 20.h),
        LabeledTextField(
          label: t('support_message'),
          isRequired: true,
          hint: t('support_message_hint'),
          controller: messageController,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.newline,
          minLines: 6,
          maxLines: 12,
          inputFormatters: [
            LengthLimitingTextInputFormatter(
              AppConstants.supportMessageMaxLength,
            ),
          ],
          validator: validators.required,
          errorText: serverErrors['message'],
          onChanged: (_) => onChanged('message'),
        ),
      ],
    );
  }
}
