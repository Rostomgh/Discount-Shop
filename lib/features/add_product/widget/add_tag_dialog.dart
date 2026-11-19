import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/constant.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/app_text_field.dart';

/// Asks for a tag of the partner's own, e.g. "Promo". Pops with the text.
class AddTagDialog extends StatefulWidget {
  const AddTagDialog({super.key});

  static Future<String?> show(BuildContext context) => showDialog<String>(
    context: context,
    builder: (_) => const AddTagDialog(),
  );

  @override
  State<AddTagDialog> createState() => _AddTagDialogState();
}

class _AddTagDialogState extends State<AddTagDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final tag = _text.text.trim();
    if (tag.isNotEmpty) Navigator.pop(context, tag);
  }

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);

    return AlertDialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22.r)),
      title: Text(
        t('add_tag'),
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 19.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: AppTextField(
        hint: t('add_tag_hint'),
        controller: _text,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        inputFormatters: [
          LengthLimitingTextInputFormatter(AppConstants.tagMaxLength),
        ],
        onFieldSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t('cancel')),
        ),
        ValueListenableBuilder(
          valueListenable: _text,
          builder: (_, value, _) => TextButton(
            onPressed: value.text.trim().isEmpty ? null : _submit,
            child: Text(t('add')),
          ),
        ),
      ],
    );
  }
}
