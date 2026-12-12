import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constant/theme/colors.dart';
import '../utils/localization/app_ localization.dart';
import '../utils/validators.dart';
import 'labeled_text_field.dart';

/// A place on the map, typed as "latitude, longitude" (as Google Maps
/// copies them), with a line under it saying how to get them. Read what
/// was typed with [parseCoordinates]. Put it inside a [Form].
class CoordinatesField extends StatelessWidget {
  const CoordinatesField({
    super.key,
    required this.controller,
    this.isRequired = false,
    this.errorText,
    this.onChanged,
  });

  final TextEditingController controller;

  /// When false, an empty field is fine.
  final bool isRequired;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabeledTextField(
          label: t('coordinates'),
          isRequired: isRequired,
          hint: '35.1899, -0.6308',
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(
            signed: true,
            decimal: true,
          ),
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,;\s+-]')),
            LengthLimitingTextInputFormatter(60),
          ],
          validator: (value) {
            final text = (value ?? '').trim();
            if (text.isEmpty) return isRequired ? t('field_required') : null;
            return parseCoordinates(text) == null
                ? t('invalid_coordinates')
                : null;
          },
          errorText: errorText,
          onChanged: onChanged,
        ),
        SizedBox(height: 8.h),
        Text(
          t('coordinates_hint'),
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 13.sp,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}
