import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

import '../../../core/constant/constant.dart';
import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/price.dart';
import '../../../shared/utils/errors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/choice_field.dart';
import '../../../shared/widgets/choice_sheet.dart';
import '../../../shared/widgets/fade_slide_in.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/field_label.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/info_notice.dart';
import '../../../shared/widgets/labeled_text_field.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/product_photo.dart';
import '../../products/model/product_model.dart';
import '../../profile/logic/profile_cubit.dart';
import '../../profile/model/branch_model.dart';
import '../logic/discounts_cubit.dart';
import '../model/discount_model.dart';
import '../widget/discount_branches_section.dart';
import '../widget/discount_dates.dart';
import '../widget/discount_options.dart';
import '../widget/discount_type_selector.dart';
import '../widget/discount_value_fields.dart';

/// Form for a new discount, or to change [discount]. Saves it through the
/// app-wide [DiscountsCubit] (POST or PUT store/shops/{shop}/offers) and
/// pops with the saved discount. The branches come from [ProfileCubit].
class AddDiscountScreen extends StatefulWidget {
  const AddDiscountScreen({
    super.key,
    required this.loadProducts,
    this.discount,
    this.product,
  });

  /// The store's approved products: the ones a discount can be about.
  final Future<List<ProductModel>> Function() loadProducts;

  /// The discount to change; null for a new one.
  final DiscountModel? discount;

  /// The product a new discount is about (opened from a product).
  final ProductModel? product;

  @override
  State<AddDiscountScreen> createState() => _AddDiscountScreenState();
}

class _AddDiscountScreenState extends State<AddDiscountScreen> {
  final _formKey = GlobalKey<FormState>();
  DiscountModel? get _edited => widget.discount;

  late DiscountType _type =
      _edited?.type ??
      (widget.product != null
          ? DiscountType.productPercentage
          : DiscountType.percentage);
  late final _title = TextEditingController(text: _edited?.title);
  late final _conditions = TextEditingController(text: _edited?.conditions);
  late final _value = TextEditingController(text: _initialValue());
  late final _buy = TextEditingController(
    text: _edited?.buyQuantity?.toString(),
  );
  late final _free = TextEditingController(
    text: _edited?.freeQuantity?.toString(),
  );
  late final _minimum = TextEditingController(
    text: _amountText(_edited?.minimumMinor),
  );
  late final _cap = TextEditingController(text: _amountText(_edited?.capMinor));
  late final _totalLimit = TextEditingController(
    text: _edited?.totalLimit?.toString(),
  );
  late final _memberLimit = TextEditingController(
    text: _edited?.memberLimit?.toString(),
  );
  late final _controllers = [
    _title,
    _conditions,
    _value,
    _buy,
    _free,
    _minimum,
    _cap,
    _totalLimit,
    _memberLimit,
  ];

  late ProductModel? _product = widget.product;
  late int? _productId = widget.product?.id ?? _edited?.productId;
  late DateTime _startsAt = _edited?.startsAt ?? DateTime.now();
  late DateTime _endsAt =
      _edited?.endsAt ??
      _endOfDay(DateTime.now().add(const Duration(days: 30)));

  /// Null until the partner changes them: then every active branch.
  late Set<int>? _branchIds = _edited?.branchIds.toSet();
  late bool _couponRequired = _edited?.couponRequired ?? false;
  late bool _optionsExpanded =
      _minimum.text.isNotEmpty ||
      _cap.text.isNotEmpty ||
      _totalLimit.text.isNotEmpty ||
      _memberLimit.text.isNotEmpty ||
      _couponRequired;

  /// The server's error for each field, shown until it's edited.
  Map<String, String> _serverErrors = const {};
  String? _productError;
  String? _branchesError;
  String? _datesError;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  bool _saving = false;

  /// Loaded once, for the product list and the edited discount's product.
  List<ProductModel>? _products;

  String t(String key) => AppLocalization.translateKey(context, key);

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileCubit>();
    if (profile.state is ProfileInitial || profile.state is ProfileError) {
      profile.load();
    }
    if (_product == null && _productId != null) _findEditedProduct();
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  String _initialValue() {
    final discount = _edited;
    final value = discount?.value;
    if (discount == null || value == null) return '';
    if (discount.type.isPercent) return DiscountModel.percentText(value);
    if (discount.type.isAmount) return _amountText(value);
    return '';
  }

  /// 150050 (centimes) -> "1500.50"; empty for none or 0.
  static String _amountText(int? minor) {
    if (minor == null || minor == 0) return '';
    final dinars = minor / 100;
    return minor % 100 == 0 ? '${minor ~/ 100}' : dinars.toStringAsFixed(2);
  }

  static DateTime _endOfDay(DateTime day) =>
      DateTime(day.year, day.month, day.day, 23, 59, 59);

  Future<List<ProductModel>> _loadProducts() async =>
      _products ??= await widget.loadProducts();

  /// Shows the name of the edited discount's product.
  Future<void> _findEditedProduct() async {
    try {
      final products = await _loadProducts();
      final product = products.where((p) => p.id == _productId).firstOrNull;
      if (mounted && product != null && _product == null) {
        setState(() => _product = product);
      }
    } catch (e) {
      debugPrint('Loading the products failed: $e');
    }
  }

  /// Hides the server's error on [field] once the partner changes it.
  void _clearServerError(String field) {
    if (!_serverErrors.containsKey(field)) return;
    setState(() => _serverErrors = Map.of(_serverErrors)..remove(field));
  }

  void _onTypeSelected(DiscountType type) {
    if (type == _type) return;
    setState(() {
      // A percentage isn't an amount: the value starts again.
      if (type.isPercent != _type.isPercent ||
          type.isAmount != _type.isAmount) {
        _value.clear();
      }
      _type = type;
      _productError = null;
      _serverErrors = Map.of(_serverErrors)
        ..remove('type')
        ..remove('value')
        ..remove('product_id');
    });
  }

  Future<void> _pickProduct() async {
    final currency = t('currency');
    final picked = await ChoiceSheet.show<ProductModel>(
      context,
      title: t('choose_product'),
      load: _loadProducts,
      label: (product) => product.name,
      subtitle: (product) => '${product.price.asPrice} $currency',
      leading: (product) => ProductPhoto(
        size: 40.w,
        url: product.image?.thumbnailUrl ?? product.image?.url,
      ),
      isSelected: (product) => product.id == _productId,
      errorTitle: t('load_error'),
      emptyTitle: t('no_approved_products'),
      emptySubtitle: t('no_approved_products_hint'),
      searchable: true,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _product = picked;
      _productId = picked.id;
      _productError = null;
      _serverErrors = Map.of(_serverErrors)
        ..remove('product_id')
        ..remove('value');
    });
  }

  void _onDatesChanged(DateTime startsAt, DateTime endsAt) {
    setState(() {
      _startsAt = startsAt;
      _endsAt = endsAt;
      _datesError = null;
      _serverErrors = Map.of(_serverErrors)
        ..remove('starts_at')
        ..remove('ends_at');
    });
  }

  /// The branches shown: the active ones, and the inactive ones the
  /// discount already has.
  List<BranchModel>? _branchesOf(ProfileState state) => switch (state) {
    ProfileLoaded(:final branches) => [
      for (final branch in branches)
        if (branch.active || (_branchIds?.contains(branch.id) ?? false)) branch,
    ],
    _ => null,
  };

  Set<int> _selectedBranches(List<BranchModel>? branches) =>
      _branchIds ??
      {
        for (final branch in branches ?? const <BranchModel>[])
          if (branch.active) branch.id,
      };

  String? _checkDates() {
    if (!_endsAt.isAfter(_startsAt)) return t('end_before_start');
    if (!_endsAt.isAfter(DateTime.now())) return t('end_in_past');
    return null;
  }

  DiscountInputModel _input(Set<int> branchIds) {
    int? number(TextEditingController controller) =>
        int.tryParse(controller.text.trim());
    int? minor(TextEditingController controller) {
      final amount = parseAmount(controller.text);
      return amount == null ? null : toMinor(amount);
    }

    final amount = parseAmount(_value.text);
    final cap = minor(_cap);
    return DiscountInputModel(
      title: _title.text.trim(),
      conditions: _conditions.text.trim(),
      type: _type,
      value: amount == null
          ? null
          : _type.isPercent
          ? (amount * 100).round()
          : _type.isAmount
          ? toMinor(amount)
          : null,
      productId: _type.needsProduct ? _productId : null,
      buyQuantity: number(_buy),
      freeQuantity: number(_free),
      couponRequired: _couponRequired,
      minimumMinor: minor(_minimum) ?? 0,
      capMinor: _type == DiscountType.descriptive || cap == 0 ? null : cap,
      totalLimit: number(_totalLimit),
      memberLimit: number(_memberLimit),
      startsAt: _startsAt,
      endsAt: _endsAt,
      branchIds: branchIds.toList()..sort(),
      rules: _edited?.rules ?? const {},
    );
  }

  Future<void> _save(List<BranchModel>? branches) async {
    if (_saving) return;
    FocusScope.of(context).unfocus();

    final branchIds = _selectedBranches(branches);
    setState(() {
      _productError = _type.needsProduct && _productId == null
          ? t('choose_product')
          : null;
      _branchesError = branches != null && branchIds.isEmpty
          ? t('choose_branch')
          : null;
      _datesError = _checkDates();
    });
    final fieldsValid = _formKey.currentState!.validate();
    if (!fieldsValid ||
        _productError != null ||
        _datesError != null ||
        branchIds.isEmpty) {
      setState(() {
        _autovalidateMode = AutovalidateMode.onUserInteraction;
        // A mistake may hide in the folded options.
        if (!fieldsValid &&
            [
              _minimum,
              _cap,
              _totalLimit,
              _memberLimit,
            ].any((c) => c.text.trim().isNotEmpty)) {
          _optionsExpanded = true;
        }
      });
      showToast(context, t('check_fields'), type: ToastificationType.error);
      return;
    }

    final input = _input(branchIds);
    final edited = _edited;
    if (edited != null && edited.isApproved && input.changesBenefitOf(edited)) {
      final confirmed = await ConfirmDialog.show(
        context,
        icon: Icons.hourglass_top_rounded,
        title: t('discount_back_to_review_title'),
        message: t('discount_back_to_review_message'),
        confirmText: t('save_changes'),
      );
      if (!confirmed || !mounted) return;
    }

    setState(() => _saving = true);
    try {
      final saved = await context.read<DiscountsCubit>().save(
        input,
        discount: _edited,
      );
      if (!mounted) return;
      showToast(
        context,
        t(saved.isApproved ? 'discount_saved' : 'discount_sent_for_review'),
      );
      Navigator.pop(context, saved);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        if (e is ApiException && e.fieldErrors.isNotEmpty) {
          // "branch_ids.0" is shown under the branches.
          _serverErrors = {
            for (final MapEntry(:key, :value) in e.fieldErrors.entries)
              key.split('.').first: value,
          };
          _autovalidateMode = AutovalidateMode.onUserInteraction;
          if (_serverErrors.keys.any(DiscountOptions.fields.contains)) {
            _optionsExpanded = true;
          }
        }
      });
      showErrorToast(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileCubit>().state;
    final branches = _branchesOf(profile);
    final product = _product;
    final productName =
        product?.name ??
        (_productId == null ? null : '${t('product')} #$_productId');

    final sections = <Widget>[
      InfoNotice(
        text: t(
          _edited?.isApproved ?? false
              ? 'discount_approved_notice'
              : 'discount_review_notice',
        ),
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FieldLabel(t('discount_type'), isRequired: true),
          SizedBox(height: 12.h),
          DiscountTypeSelector(selected: _type, onSelected: _onTypeSelected),
        ],
      ),
      if (_type.needsProduct)
        ChoiceField(
          label: t('product'),
          isRequired: true,
          hint: t('choose_product'),
          value: productName,
          onTap: _pickProduct,
          errorText: _serverErrors['product_id'] ?? _productError,
        ),
      if (_type != DiscountType.descriptive)
        DiscountValueFields(
          type: _type,
          valueController: _value,
          buyController: _buy,
          freeController: _free,
          productPrice: _type.needsProduct ? product?.price : null,
          serverErrors: _serverErrors,
          onChanged: _clearServerError,
        ),
      LabeledTextField(
        label: t('discount_title'),
        hint: t('discount_title_hint'),
        isRequired: true,
        controller: _title,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [
          LengthLimitingTextInputFormatter(AppConstants.discountTitleMaxLength),
        ],
        validator: (value) =>
            (value ?? '').trim().isEmpty ? t('field_required') : null,
        errorText: _serverErrors['title'],
        onChanged: (_) => _clearServerError('title'),
      ),
      LabeledTextField(
        label: t('discount_conditions'),
        hint: t('discount_conditions_hint'),
        isRequired: true,
        controller: _conditions,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
        textCapitalization: TextCapitalization.sentences,
        minLines: 2,
        maxLines: 5,
        inputFormatters: [
          LengthLimitingTextInputFormatter(
            AppConstants.discountConditionsMaxLength,
          ),
        ],
        validator: (value) =>
            (value ?? '').trim().isEmpty ? t('field_required') : null,
        errorText: _serverErrors['conditions'],
        onChanged: (_) => _clearServerError('conditions'),
      ),
      DiscountDates(
        startsAt: _startsAt,
        endsAt: _endsAt,
        originalStart: _edited?.startsAt,
        onChanged: _onDatesChanged,
        errorText:
            _serverErrors['starts_at'] ??
            _serverErrors['ends_at'] ??
            _datesError,
      ),
      DiscountBranchesSection(
        state: profile,
        branches: branches,
        selected: _selectedBranches(branches),
        onChanged: (ids) => setState(() {
          _branchIds = ids;
          _branchesError = null;
          _serverErrors = Map.of(_serverErrors)..remove('branch_ids');
        }),
        errorText: _serverErrors['branch_ids'] ?? _branchesError,
      ),
      DiscountOptions(
        minimumController: _minimum,
        capController: _cap,
        totalLimitController: _totalLimit,
        memberLimitController: _memberLimit,
        couponRequired: _couponRequired,
        onCouponRequiredChanged: (value) => setState(() {
          _couponRequired = value;
          _serverErrors = Map.of(_serverErrors)..remove('coupon_required');
        }),
        expanded: _optionsExpanded,
        onExpandedChanged: (value) => setState(() => _optionsExpanded = value),
        showCap: _type != DiscountType.descriptive,
        serverErrors: _serverErrors,
        onChanged: _clearServerError,
      ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 10.h),
              PageHeader(
                title: t(_edited == null ? 'add_discount' : 'edit_discount'),
                subtitle: t(
                  _edited == null
                      ? 'add_discount_subtitle'
                      : 'edit_discount_subtitle',
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 8.h),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: _autovalidateMode,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, section) in sections.indexed)
                          Padding(
                            padding: EdgeInsets.only(bottom: 24.h),
                            child: FadeSlideIn(
                              delay: Duration(milliseconds: 60 * i.clamp(0, 8)),
                              child: section,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 12.h),
                child: GradientButton(
                  text: t('save_discount'),
                  isLoading: _saving,
                  onPressed: () => _save(branches),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
