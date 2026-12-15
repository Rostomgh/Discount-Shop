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
import '../../../shared/widgets/status_message.dart';
import '../../discounts/model/discount_model.dart';
import '../logic/member_validation_cubit.dart';
import '../model/redemption_input_model.dart';
import '../widget/member_details.dart';
import '../widget/member_validation_header.dart';
import '../widget/member_validation_skeleton.dart';
import '../widget/redemption_form.dart';
import '../widget/redemption_result_dialog.dart';
import '../widget/validate_access_button.dart';

/// Opened after a member card is scanned or typed: the API checks the card,
/// then the partner picks one of the discounts the member can use here,
/// describes the purchase and applies it. Pops with the RedemptionModel
/// once a discount is applied.
class MemberValidationScreen extends StatefulWidget {
  const MemberValidationScreen({super.key, required this.scanned});

  /// The QR code was scanned; false when the digits were typed.
  final bool scanned;

  @override
  State<MemberValidationScreen> createState() => _MemberValidationScreenState();
}

class _MemberValidationScreenState extends State<MemberValidationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _coupon = TextEditingController();
  int _quantity = 1;
  Map<String, String> _serverErrors = const {};
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  String t(String key) => AppLocalization.translateKey(context, key);

  @override
  void initState() {
    super.initState();
    // The summary follows the amount.
    _amount.addListener(_onAmountChanged);
  }

  @override
  void dispose() {
    _amount.dispose();
    _coupon.dispose();
    super.dispose();
  }

  void _onAmountChanged() => setState(() {});

  static DiscountModel? _selected(MemberValidationState state) =>
      switch (state) {
        MemberValidationLoaded(:final offers, :final selectedId) =>
          offers.where((o) => o.id == selectedId).firstOrNull,
        _ => null,
      };

  /// A new discount is picked: its purchase starts empty.
  void _resetForm(DiscountModel? offer) {
    _amount.clear();
    _coupon.clear();
    setState(() {
      _quantity = offer == null ? 1 : RedemptionForm.startQuantity(offer);
      _serverErrors = const {};
      _autovalidateMode = AutovalidateMode.disabled;
    });
  }

  void _clearError(String field) {
    if (!_serverErrors.containsKey(field)) return;
    setState(() => _serverErrors = Map.of(_serverErrors)..remove(field));
  }

  RedemptionInputModel _input(DiscountModel offer) {
    final amount = parseAmount(_amount.text);
    final coupon = _coupon.text.trim().toUpperCase();
    return RedemptionInputModel(
      purchaseMinor: RedemptionForm.asksAmount(offer) && amount != null
          ? toMinor(amount)
          : null,
      items: RedemptionForm.asksItems(offer)
          ? RedemptionForm.itemsOf(offer, _quantity)
          : const {},
      couponCode: offer.couponRequired && coupon.isNotEmpty ? coupon : null,
    );
  }

  Future<void> _apply(DiscountModel offer) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }
    final cubit = context.read<MemberValidationCubit>();
    try {
      final redemption = await cubit.redeem(offer, _input(offer));
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      await RedemptionResultDialog.show(context, redemption);
      if (mounted) Navigator.pop(context, redemption);
    } catch (e) {
      if (!mounted) return;
      if (e is ApiException && e.fieldErrors.isNotEmpty) {
        setState(() {
          // "items.0.quantity" is shown under the quantity.
          _serverErrors = {
            for (final MapEntry(:key, :value) in e.fieldErrors.entries)
              key.split('.').first: value,
          };
          _autovalidateMode = AutovalidateMode.onUserInteraction;
        });
      }
      if (e is ApiException && e.type == ApiErrorType.conflict) {
        // The discounts were reloaded with the new coin cost.
        showToast(
          context,
          AppLocalization.translateKey(context, 'coin_cost_changed'),
          type: ToastificationType.warning,
          duration: const Duration(seconds: 5),
        );
        return;
      }
      showErrorToast(context, e);
    }
  }

  Widget _error(Object error) {
    final type = error is ApiException ? error.type : null;
    // A new try only helps when the API couldn't be reached.
    final retry =
        type == null ||
        const {
          ApiErrorType.noConnection,
          ApiErrorType.timeout,
          ApiErrorType.server,
        }.contains(type);
    return StatusMessage(
      icon: Icons.credit_card_off_outlined,
      title: t('card_check_failed'),
      subtitle: type == ApiErrorType.notFound
          ? t('card_not_found')
          : errorMessage(context, error),
      action: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8.w,
        children: [
          if (retry)
            TextButton(
              onPressed: context.read<MemberValidationCubit>().load,
              child: Text(t('retry')),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('scan_again')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MemberValidationCubit>();
    final state = context.watch<MemberValidationCubit>().state;
    final selected = _selected(state);
    final redeeming = state is MemberValidationLoaded && state.redeeming;

    return BlocListener<MemberValidationCubit, MemberValidationState>(
      listenWhen: (previous, current) =>
          _selected(previous)?.id != _selected(current)?.id,
      listener: (_, state) => _resetForm(_selected(state)),
      child: PopScope(
        canPop: !redeeming,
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
                    const MemberValidationHeader(),
                    Expanded(
                      child: AbsorbPointer(
                        absorbing: redeeming,
                        child: SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: EdgeInsets.fromLTRB(20.w, 30.h, 20.w, 16.h),
                          child: switch (state) {
                            MemberValidationLoading() =>
                              const MemberValidationSkeleton(),
                            MemberValidationError(:final error) => _error(
                              error,
                            ),
                            MemberValidationLoaded(
                              :final member,
                              :final offers,
                              :final selectedId,
                              :final products,
                            ) =>
                              MemberDetails(
                                member: member,
                                scanned: widget.scanned,
                                offers: offers,
                                selectedId: selectedId,
                                onSelectOffer: cubit.selectOffer,
                                form: selected == null
                                    ? const SizedBox.shrink()
                                    : RedemptionForm(
                                        key: ValueKey(selected.id),
                                        offer: selected,
                                        products: products,
                                        amountController: _amount,
                                        couponController: _coupon,
                                        quantity: _quantity,
                                        onQuantityChanged: (quantity) =>
                                            setState(() {
                                              _quantity = quantity;
                                              _serverErrors = Map.of(
                                                _serverErrors,
                                              )..remove('items');
                                            }),
                                        input: _input(selected),
                                        onChanged: _clearError,
                                        serverErrors: _serverErrors,
                                      ),
                              ),
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                      child: ValidateAccessButton(
                        visible: selected != null,
                        isLoading: redeeming,
                        onPressed: selected == null
                            ? null
                            : () => _apply(selected),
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
