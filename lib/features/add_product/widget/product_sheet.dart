import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/constant.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/price.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/choice_field.dart';
import '../../../shared/widgets/field_label.dart';
import '../../../shared/widgets/labeled_text_field.dart';
import '../logic/add_product_cubit.dart';
import 'quick_tags.dart';

/// White panel under the camera with the product fields. Put it inside a
/// [Form].
class ProductSheet extends StatelessWidget {
  const ProductSheet({
    super.key,
    required this.nameController,
    required this.priceController,
    required this.descriptionController,
    required this.onChooseCategory,
    required this.onAddTag,
    this.serverErrors = const {},
    this.onChanged,
  });

  final TextEditingController nameController;
  final TextEditingController priceController;
  final TextEditingController descriptionController;
  final VoidCallback onChooseCategory;
  final VoidCallback onAddTag;

  /// The server's errors, by field: name, price_minor, category_id,
  /// description, tags.
  final Map<String, String> serverErrors;

  /// The partner edited [field] (its server error can go).
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final categoryId = context.select(
      (AddProductCubit c) => c.state.categoryId,
    );
    final categoryName = context.select(
      (AddProductCubit c) => c.state.categoryName,
    );
    final tagsError = serverErrors['tags'];

    return Container(
      padding: EdgeInsets.fromLTRB(23.w, 12.h, 23.w, 16.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 52.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: AppColors.boxBorder,
                borderRadius: BorderRadius.circular(3.r),
              ),
            ),
          ),
          SizedBox(height: 24.h),
          LabeledTextField(
            label: t('product_name'),
            isRequired: true,
            hint: t('product_name_hint'),
            controller: nameController,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [
              LengthLimitingTextInputFormatter(
                AppConstants.productNameMaxLength,
              ),
            ],
            validator: (value) =>
                (value ?? '').trim().isEmpty ? t('field_required') : null,
            errorText: serverErrors['name'],
            onChanged: (_) => onChanged?.call('name'),
          ),
          SizedBox(height: 20.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: ChoiceField(
                  label: t('category'),
                  hint: t('choose_category'),
                  // Its name arrives a moment later when editing.
                  value: categoryName ?? (categoryId == null ? null : '…'),
                  onTap: onChooseCategory,
                  errorText: serverErrors['category_id'],
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                flex: 3,
                child: LabeledTextField(
                  label: t('price'),
                  isRequired: true,
                  hint: '1500',
                  controller: priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]')),
                    LengthLimitingTextInputFormatter(12),
                  ],
                  textDirection: TextDirection.ltr,
                  suffix: Text(
                    t('currency'),
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return t('field_required');
                    }
                    final price = parseAmount(value ?? '');
                    return price == null ||
                            price < 0.01 ||
                            price > AppConstants.maxAmount
                        ? t('invalid_price')
                        : null;
                  },
                  errorText: serverErrors['price_minor'],
                  onChanged: (_) => onChanged?.call('price_minor'),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          LabeledTextField(
            label: '${t('product_description')} (${t('optional')})',
            hint: t('product_description_hint'),
            controller: descriptionController,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            textCapitalization: TextCapitalization.sentences,
            minLines: 3,
            maxLines: 6,
            inputFormatters: [
              LengthLimitingTextInputFormatter(
                AppConstants.productDescriptionMaxLength,
              ),
            ],
            errorText: serverErrors['description'],
            onChanged: (_) => onChanged?.call('description'),
          ),
          SizedBox(height: 22.h),
          FieldLabel(t('quick_tags')),
          SizedBox(height: 12.h),
          QuickTags(onAddTag: onAddTag),
          if (tagsError != null) ...[
            SizedBox(height: 8.h),
            Text(
              tagsError,
              style: TextStyle(color: AppColors.error, fontSize: 12.sp),
            ),
          ],
        ],
      ),
    );
  }
}
