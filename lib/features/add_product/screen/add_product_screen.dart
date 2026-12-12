import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/price.dart';
import '../../../shared/utils/errors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/choice_sheet.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/info_notice.dart';
import '../../products/model/product_model.dart';
import '../logic/add_product_cubit.dart';
import '../widget/add_tag_dialog.dart';
import '../widget/camera_area.dart';
import '../widget/product_sheet.dart';

/// Photo (camera or gallery) and details of a new product, or of the
/// product being edited ([AddProductCubit.product]). Pops with the saved
/// [ProductModel].
class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final ProductModel? _edited = context.read<AddProductCubit>().product;
  late final _name = TextEditingController(text: _edited?.name);
  late final _price = TextEditingController(
    text: switch (_edited?.priceMinor) {
      null => null,
      // 150000 -> "1500", 150050 -> "1500.5".
      final minor when minor % 100 == 0 => '${minor ~/ 100}',
      final minor => '${minor / 100}',
    },
  );
  late final _description = TextEditingController(text: _edited?.description);
  Map<String, String> _serverErrors = const {};
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  String t(String key) => AppLocalization.translateKey(context, key);

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _description.dispose();
    super.dispose();
  }

  void _clearError(String field) {
    if (!_serverErrors.containsKey(field)) return;
    setState(() => _serverErrors = Map.of(_serverErrors)..remove(field));
  }

  Future<void> _chooseCategory() async {
    final cubit = context.read<AddProductCubit>();
    final category = await ChoiceSheet.show<ProductCategoryModel>(
      context,
      title: t('choose_category'),
      load: cubit.categories,
      label: (category) => category.name,
      isSelected: (category) => category.id == cubit.state.categoryId,
      errorTitle: t('categories_load_error'),
      emptyTitle: t('no_categories'),
      searchable: true,
    );
    if (category == null || !mounted) return;
    cubit.selectCategory(category);
    _clearError('category_id');
  }

  Future<void> _addTag() async {
    final tag = await AddTagDialog.show(context);
    if (tag == null || !mounted) return;
    final cubit = context.read<AddProductCubit>();
    if (!cubit.hasTag(tag)) cubit.toggleTag(tag);
    _clearError('tags');
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final cubit = context.read<AddProductCubit>();
    if (cubit.state.saving) return;
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      showToast(context, t('check_fields'), type: ToastificationType.error);
      return;
    }

    final description = _description.text.trim();
    final input = ProductInputModel(
      name: _name.text.trim(),
      priceMinor: toMinor(parseAmount(_price.text)!),
      description: description.isEmpty ? null : description,
      categoryId: cubit.state.categoryId,
      tags: cubit.state.tags,
    );

    try {
      final (:product, :photoError) = await cubit.save(input);
      if (!mounted) return;
      if (photoError != null) {
        showToast(
          context,
          '${t('product_saved_without_photo')} '
          '${errorMessage(context, photoError)}',
          type: ToastificationType.warning,
          duration: const Duration(seconds: 6),
        );
      } else {
        showToast(
          context,
          t(product.isApproved ? 'product_saved' : 'product_sent_for_review'),
        );
      }
      Navigator.pop(context, product);
    } catch (e) {
      if (!mounted) return;
      if (e is ApiException && e.fieldErrors.isNotEmpty) {
        setState(() {
          // "tags.0" is shown under the tags.
          _serverErrors = {
            for (final MapEntry(:key, :value) in e.fieldErrors.entries)
              key.split('.').first: value,
          };
          _autovalidateMode = AutovalidateMode.onUserInteraction;
        });
      }
      showErrorToast(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.select((AddProductCubit c) => c.state.saving);
    final edited = _edited;

    return PopScope(
      canPop: !saving,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: AppColors.white,
          body: Form(
            key: _formKey,
            autovalidateMode: _autovalidateMode,
            child: Column(
              children: [
                Expanded(
                  child: AbsorbPointer(
                    absorbing: saving,
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Column(
                        children: [
                          SizedBox(height: 340.h, child: const CameraArea()),
                          ProductSheet(
                            nameController: _name,
                            priceController: _price,
                            descriptionController: _description,
                            onChooseCategory: _chooseCategory,
                            onAddTag: _addTag,
                            serverErrors: _serverErrors,
                            onChanged: _clearError,
                          ),
                          if (edited == null || !edited.isApproved)
                            Padding(
                              padding: EdgeInsets.fromLTRB(23.w, 0, 23.w, 12.h),
                              child: InfoNotice(
                                text: t('product_review_notice'),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Outside the scroll view so it's always visible.
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(23.w, 8.h, 23.w, 12.h),
                    child: GradientButton(
                      text: t(edited == null ? 'add_product' : 'save_changes'),
                      isLoading: saving,
                      onPressed: _submit,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
