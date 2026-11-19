import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/constant.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/labeled_text_field.dart';

/// A branch's details: name, address, wilaya, position on the map and,
/// for a branch that exists, whether it's active. Put it inside a [Form].
class BranchForm extends StatelessWidget {
  const BranchForm({
    super.key,
    required this.nameController,
    required this.addressController,
    required this.wilayaController,
    required this.coordinatesController,
    required this.onChanged,
    this.active,
    this.onActiveChanged,
    this.serverErrors = const {},
  });

  final TextEditingController nameController;
  final TextEditingController addressController;
  final TextEditingController wilayaController;

  /// "latitude, longitude", as Google Maps copies them.
  final TextEditingController coordinatesController;

  /// Called with the API's name of the field that changed, so its server
  /// error can be hidden.
  final ValueChanged<String> onChanged;

  /// Null hides the switch (a new branch is active).
  final bool? active;
  final ValueChanged<bool>? onActiveChanged;

  /// The server's error for each field, by the API's field name.
  final Map<String, String> serverErrors;

  /// "35.1899, -0.6308" (or with spaces, or decimal commas) -> its
  /// latitude and longitude; null if it isn't a place on Earth.
  static ({double latitude, double longitude})? parseCoordinates(String text) {
    var parts = text
        .trim()
        .split(RegExp(r'[\s,;]+'))
        .where((part) => part.isNotEmpty)
        .toList();
    // "35,1899, -0,6308": decimal commas.
    if (parts.length == 4) {
      parts = ['${parts[0]}.${parts[1]}', '${parts[2]}.${parts[3]}'];
    }
    if (parts.length != 2) return null;
    final latitude = double.tryParse(parts[0]);
    final longitude = double.tryParse(parts[1]);
    if (latitude == null ||
        longitude == null ||
        latitude.abs() > 90 ||
        longitude.abs() > 180) {
      return null;
    }
    return (latitude: latitude, longitude: longitude);
  }

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    String? required(String? value) =>
        (value ?? '').trim().isEmpty ? t('field_required') : null;
    final gap = SizedBox(height: 18.h);
    final active = this.active;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabeledTextField(
          label: t('branch_name'),
          isRequired: true,
          hint: t('branch_name_hint'),
          controller: nameController,
          textCapitalization: TextCapitalization.words,
          inputFormatters: [
            LengthLimitingTextInputFormatter(AppConstants.branchNameMaxLength),
          ],
          validator: required,
          errorText: serverErrors['name'],
          onChanged: (_) => onChanged('name'),
        ),
        gap,
        LabeledTextField(
          label: t('branch_address'),
          isRequired: true,
          hint: t('branch_address_hint'),
          controller: addressController,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: [
            LengthLimitingTextInputFormatter(
              AppConstants.branchAddressMaxLength,
            ),
          ],
          validator: required,
          errorText: serverErrors['address'],
          onChanged: (_) => onChanged('address'),
        ),
        gap,
        LabeledTextField(
          label: t('wilaya'),
          isRequired: true,
          hint: t('wilaya_hint'),
          controller: wilayaController,
          textCapitalization: TextCapitalization.words,
          inputFormatters: [
            LengthLimitingTextInputFormatter(AppConstants.wilayaMaxLength),
          ],
          validator: required,
          errorText: serverErrors['wilaya'],
          onChanged: (_) => onChanged('wilaya'),
        ),
        gap,
        LabeledTextField(
          label: t('coordinates'),
          isRequired: true,
          hint: '35.1899, -0.6308',
          controller: coordinatesController,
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
            if ((value ?? '').trim().isEmpty) return t('field_required');
            return parseCoordinates(value!) == null
                ? t('invalid_coordinates')
                : null;
          },
          errorText: serverErrors['latitude'] ?? serverErrors['longitude'],
          onChanged: (_) {
            onChanged('latitude');
            onChanged('longitude');
          },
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
        if (active != null) ...[
          gap,
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: active,
            onChanged: onActiveChanged,
            title: Text(
              t('branch_active'),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              t('branch_active_hint'),
              style: TextStyle(color: AppColors.textMuted, fontSize: 13.sp),
            ),
          ),
        ],
      ],
    );
  }
}
