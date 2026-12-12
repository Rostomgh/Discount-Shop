import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/constant.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/utils/validators.dart';
import '../../../shared/widgets/choice_field.dart';
import '../../../shared/widgets/fade_slide_in.dart';
import '../../../shared/widgets/labeled_text_field.dart';
import '../model/business_category_model.dart';
import 'settings_section.dart';

/// The store's editable details, in two groups: general and contact. Put
/// it inside a [Form]. The second group appears a little after the first.
class StoreForm extends StatelessWidget {
  const StoreForm({
    super.key,
    required this.nameController,
    required this.descriptionController,
    required this.phoneController,
    required this.emailController,
    required this.websiteController,
    required this.category,
    required this.onPickCategory,
    required this.onChanged,
    this.nameFocus,
    this.phoneFocus,
    this.serverErrors = const {},
    this.categoryError,
    this.enabled = true,
  });

  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController websiteController;
  final BusinessCategoryModel? category;
  final VoidCallback onPickCategory;

  /// Called with the API's name of the field that changed, e.g.
  /// "public_phone", so its server error can be hidden.
  final ValueChanged<String> onChanged;
  final FocusNode? nameFocus;
  final FocusNode? phoneFocus;

  /// The server's error for each field, by the API's field name.
  final Map<String, String> serverErrors;

  /// Shown when no category is chosen.
  final String? categoryError;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final validators = Validators(t);
    final gap = SizedBox(height: 18.h);

    // Entrance animation of the fields, one after another.
    var index = 0;
    Widget item(Widget child) => FadeSlideIn(
      delay: Duration(milliseconds: 200 + 60 * index++),
      child: child,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        item(
          SettingsSection(
            title: t('section_general'),
            children: [
              SizedBox(height: 4.h),
              LabeledTextField(
                label: t('store_name'),
                isRequired: true,
                controller: nameController,
                focusNode: nameFocus,
                enabled: enabled,
                textCapitalization: TextCapitalization.words,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    AppConstants.storeNameMaxLength,
                  ),
                ],
                validator: validators.required,
                errorText: serverErrors['name'],
                onChanged: (_) => onChanged('name'),
              ),
              gap,
              ChoiceField(
                label: t('business_category'),
                isRequired: true,
                hint: t('choose_category'),
                value: category?.name,
                enabled: enabled,
                onTap: onPickCategory,
                errorText:
                    serverErrors['business_category_id'] ?? categoryError,
              ),
              gap,
              LabeledTextField(
                label: t('store_description'),
                hint: t('store_description_hint'),
                controller: descriptionController,
                enabled: enabled,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 6,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    AppConstants.storeDescriptionMaxLength,
                  ),
                ],
                errorText: serverErrors['description'],
                onChanged: (_) => onChanged('description'),
              ),
            ],
          ),
        ),
        SizedBox(height: 28.h),
        item(
          SettingsSection(
            title: t('section_contact'),
            children: [
              SizedBox(height: 4.h),
              LabeledTextField(
                label: t('public_phone'),
                hint: t('phone_hint'),
                controller: phoneController,
                focusNode: phoneFocus,
                enabled: enabled,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
                textDirection: TextDirection.ltr,
                inputFormatters: [LengthLimitingTextInputFormatter(20)],
                validator: validators.optionalPhone,
                errorText: serverErrors['public_phone'],
                onChanged: (_) => onChanged('public_phone'),
              ),
              gap,
              LabeledTextField(
                label: t('public_email'),
                controller: emailController,
                enabled: enabled,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                textDirection: TextDirection.ltr,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(AppConstants.emailMaxLength),
                ],
                validator: validators.optionalEmail,
                errorText: serverErrors['public_email'],
                onChanged: (_) => onChanged('public_email'),
              ),
              gap,
              LabeledTextField(
                label: t('website'),
                hint: t('website_hint'),
                controller: websiteController,
                enabled: enabled,
                keyboardType: TextInputType.url,
                autocorrect: false,
                autofillHints: const [AutofillHints.url],
                textDirection: TextDirection.ltr,
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    AppConstants.websiteMaxLength,
                  ),
                ],
                validator: validators.website,
                errorText: serverErrors['website'],
                onChanged: (_) => onChanged('website'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
