import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/constant.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/errors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/labeled_text_field.dart';
import '../model/discount_model.dart';

/// Makes coupon codes in a bottom sheet: several random ones, or one code
/// the partner chooses (e.g. SUMMER-2026), each usable a number of times.
/// Pops with the new codes.
class CreateCouponsSheet extends StatefulWidget {
  const CreateCouponsSheet({super.key, required this.create});

  /// Sends the request; throws (usually an ApiException) if refused.
  final Future<List<CouponModel>> Function({
    required int quantity,
    required int maxUses,
    String? code,
  })
  create;

  static Future<List<CouponModel>?> show(
    BuildContext context, {
    required Future<List<CouponModel>> Function({
      required int quantity,
      required int maxUses,
      String? code,
    })
    create,
  }) {
    return showModalBottomSheet<List<CouponModel>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => CreateCouponsSheet(create: create),
    );
  }

  @override
  State<CreateCouponsSheet> createState() => _CreateCouponsSheetState();
}

class _CreateCouponsSheetState extends State<CreateCouponsSheet> {
  final _formKey = GlobalKey<FormState>();
  final _quantity = TextEditingController(text: '10');
  final _code = TextEditingController();
  final _maxUses = TextEditingController(text: '1');

  /// One code the partner chooses, instead of random ones.
  bool _ownCode = false;
  bool _sending = false;
  Map<String, String> _serverErrors = const {};

  String t(String key) => AppLocalization.translateKey(context, key);

  @override
  void dispose() {
    _quantity.dispose();
    _code.dispose();
    _maxUses.dispose();
    super.dispose();
  }

  void _clearServerError(String field) {
    if (!_serverErrors.containsKey(field)) return;
    setState(() => _serverErrors = Map.of(_serverErrors)..remove(field));
  }

  Future<void> _submit() async {
    if (_sending || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _sending = true);
    try {
      final coupons = await widget.create(
        quantity: _ownCode ? 1 : int.parse(_quantity.text.trim()),
        maxUses: int.parse(_maxUses.text.trim()),
        code: _ownCode ? _code.text.trim().toUpperCase() : null,
      );
      if (mounted) Navigator.pop(context, coupons);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        if (e is ApiException) _serverErrors = e.fieldErrors;
      });
      showErrorToast(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    String? range(String? text, int max) {
      if ((text ?? '').trim().isEmpty) return t('field_required');
      final number = int.tryParse(text!.trim());
      return number == null || number < 1 || number > max
          ? t(
              'invalid_number_range',
            ).replaceAll('{min}', '1').replaceAll('{max}', '$max')
          : null;
    }

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24.w,
          12.h,
          24.w,
          16.h + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColors.boxBorder,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  t('create_codes_title'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 16.h),
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                      value: false,
                      icon: const Icon(Icons.auto_awesome_outlined),
                      label: Text(t('random_codes')),
                    ),
                    ButtonSegment(
                      value: true,
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(t('own_code')),
                    ),
                  ],
                  selected: {_ownCode},
                  showSelectedIcon: false,
                  onSelectionChanged: (selected) => setState(() {
                    _ownCode = selected.first;
                    _serverErrors = const {};
                  }),
                ),
                SizedBox(height: 20.h),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _ownCode
                      ? LabeledTextField(
                          key: const ValueKey('code'),
                          label: t('coupon_code'),
                          hint: 'SUMMER-2026',
                          isRequired: true,
                          controller: _code,
                          autocorrect: false,
                          textCapitalization: TextCapitalization.characters,
                          textDirection: TextDirection.ltr,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp('[A-Za-z0-9-]'),
                            ),
                            LengthLimitingTextInputFormatter(64),
                          ],
                          validator: (text) {
                            final code = (text ?? '').trim().toUpperCase();
                            if (code.isEmpty) return t('field_required');
                            return AppConstants.couponCodePattern.hasMatch(code)
                                ? null
                                : t('invalid_coupon_code');
                          },
                          errorText: _serverErrors['code'],
                          onChanged: (_) => _clearServerError('code'),
                        )
                      : LabeledTextField(
                          key: const ValueKey('quantity'),
                          label: t('codes_quantity'),
                          hint: '10',
                          isRequired: true,
                          controller: _quantity,
                          keyboardType: TextInputType.number,
                          textDirection: TextDirection.ltr,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          validator: (text) =>
                              range(text, AppConstants.maxCouponsAtOnce),
                          errorText: _serverErrors['quantity'],
                          onChanged: (_) => _clearServerError('quantity'),
                        ),
                ),
                SizedBox(height: 18.h),
                LabeledTextField(
                  label: t('uses_per_code'),
                  hint: '1',
                  isRequired: true,
                  controller: _maxUses,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(7),
                  ],
                  validator: (text) => range(text, 1000000),
                  errorText: _serverErrors['max_uses'],
                  onChanged: (_) => _clearServerError('max_uses'),
                  onFieldSubmitted: (_) => _submit(),
                ),
                SizedBox(height: 24.h),
                GradientButton(
                  text: t('create_codes'),
                  isLoading: _sending,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
