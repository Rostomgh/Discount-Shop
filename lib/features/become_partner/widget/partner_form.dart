import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

import '../../../core/constant/constant.dart';
import '../../../core/extensions/bidi.dart';
import '../../../shared/utils/errors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/utils/validators.dart';
import '../../../shared/widgets/choice_field.dart';
import '../../../shared/widgets/choice_sheet.dart';
import '../../../shared/widgets/coordinates_field.dart';
import '../../../shared/widgets/fade_slide_in.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/info_notice.dart';
import '../../../shared/widgets/labeled_text_field.dart';
import '../../profile/model/business_category_model.dart';
import '../logic/become_partner_cubit.dart';
import '../model/store_application_model.dart';

/// The business application's fields and the "Send my request" button.
/// Mistakes are shown under the fields; the ones only the server can find
/// appear there too once it answers. The contact details are the
/// account's own, so they aren't asked.
class PartnerForm extends StatefulWidget {
  const PartnerForm({super.key});

  /// The most branches an application can declare.
  static const maxBranches = 1000;

  @override
  State<PartnerForm> createState() => _PartnerFormState();
}

class _PartnerFormState extends State<PartnerForm> {
  final _formKey = GlobalKey<FormState>();
  final _companyName = TextEditingController();
  final _branchCount = TextEditingController(text: '1');
  final _address = TextEditingController();
  final _coordinates = TextEditingController();
  BusinessCategoryModel? _category;

  /// Shown under the category once the partner tried to send without one.
  String? _categoryError;

  /// The server's error for each field (by API field name), shown until
  /// the partner edits that field.
  Map<String, String> _serverErrors = const {};

  /// Fields are checked while typing once the partner tried to send.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  String t(String key) => AppLocalization.translateKey(context, key);

  @override
  void dispose() {
    _companyName.dispose();
    _branchCount.dispose();
    _address.dispose();
    _coordinates.dispose();
    super.dispose();
  }

  /// Hides the server's error on [fields] once the partner changes them.
  ValueChanged<String> _clearServerError(List<String> fields) {
    return (_) {
      if (!fields.any(_serverErrors.containsKey)) return;
      setState(() {
        _serverErrors = Map.of(_serverErrors)
          ..removeWhere((field, _) => fields.contains(field));
      });
    };
  }

  Future<void> _pickCategory() async {
    FocusScope.of(context).unfocus();
    final picked = await ChoiceSheet.show<BusinessCategoryModel>(
      context,
      title: t('business_category'),
      load: context.read<BecomePartnerCubit>().categories,
      label: (category) => category.name,
      isSelected: (category) => category.id == _category?.id,
      errorTitle: t('categories_load_error'),
      emptyTitle: t('no_categories'),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _category = picked;
      _categoryError = null;
      _serverErrors = Map.of(_serverErrors)..remove('business_category_id');
    });
  }

  String? _validateBranchCount(String? value) {
    final count = int.tryParse((value ?? '').trim());
    if (count == null) return t('field_required');
    if (count < 1 || count > PartnerForm.maxBranches) {
      return t('invalid_number_range')
          .replaceAll('{min}', '1'.ltrIsolated)
          .replaceAll('{max}', '${PartnerForm.maxBranches}'.ltrIsolated);
    }
    return null;
  }

  void _submit() {
    final cubit = context.read<BecomePartnerCubit>();
    if (cubit.state is BecomePartnerSending) return;
    FocusScope.of(context).unfocus();

    final category = _category;
    final valid = _formKey.currentState!.validate();
    if (!valid || category == null) {
      setState(() {
        _autovalidateMode = AutovalidateMode.onUserInteraction;
        if (category == null) _categoryError = t('field_required');
      });
      showToast(context, t('check_fields'), type: ToastificationType.error);
      return;
    }

    final position = parseCoordinates(_coordinates.text);
    cubit.send(
      ApplicationInputModel(
        companyName: _companyName.text.trim(),
        businessCategoryId: category.id,
        branchCount: int.parse(_branchCount.text.trim()),
        address: _address.text.trim(),
        latitude: position?.latitude,
        longitude: position?.longitude,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final validators = Validators(t);
    final sending = context.select(
      (BecomePartnerCubit cubit) => cubit.state is BecomePartnerSending,
    );

    final fields = <Widget>[
      LabeledTextField(
        label: t('company_name'),
        isRequired: true,
        hint: t('company_name_hint'),
        controller: _companyName,
        textCapitalization: TextCapitalization.words,
        autofillHints: const [AutofillHints.organizationName],
        inputFormatters: [
          LengthLimitingTextInputFormatter(AppConstants.storeNameMaxLength),
        ],
        validator: validators.required,
        errorText: _serverErrors['company_name'],
        onChanged: _clearServerError(['company_name']),
      ),
      ChoiceField(
        label: t('business_category'),
        isRequired: true,
        hint: t('choose_category'),
        value: _category?.name,
        onTap: _pickCategory,
        errorText: _serverErrors['business_category_id'] ?? _categoryError,
      ),
      LabeledTextField(
        label: t('branch_count'),
        isRequired: true,
        controller: _branchCount,
        keyboardType: TextInputType.number,
        textDirection: TextDirection.ltr,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(4),
        ],
        validator: _validateBranchCount,
        errorText: _serverErrors['branch_count'],
        onChanged: _clearServerError(['branch_count']),
      ),
      LabeledTextField(
        label: t('company_address'),
        isRequired: true,
        hint: t('branch_address_hint'),
        controller: _address,
        textCapitalization: TextCapitalization.sentences,
        autofillHints: const [AutofillHints.fullStreetAddress],
        inputFormatters: [
          LengthLimitingTextInputFormatter(AppConstants.branchAddressMaxLength),
        ],
        validator: validators.required,
        errorText: _serverErrors['address'],
        onChanged: _clearServerError(['address']),
      ),
      CoordinatesField(
        controller: _coordinates,
        errorText: _serverErrors['latitude'] ?? _serverErrors['longitude'],
        onChanged: _clearServerError(['latitude', 'longitude']),
      ),
      InfoNotice(text: t('application_contact_notice')),
    ];

    return BlocListener<BecomePartnerCubit, BecomePartnerState>(
      listener: (context, state) {
        // The toast is shown by the screen; this puts each error under its
        // field.
        if (state case BecomePartnerFailure(
          error: ApiException(:final fieldErrors),
        ) when fieldErrors.isNotEmpty) {
          setState(() {
            _serverErrors = fieldErrors;
            _autovalidateMode = AutovalidateMode.onUserInteraction;
          });
        }
      },
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: AutofillGroup(
          child: AbsorbPointer(
            absorbing: sending,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, field) in fields.indexed)
                  Padding(
                    padding: EdgeInsets.only(bottom: 20.h),
                    child: FadeSlideIn(
                      delay: Duration(milliseconds: 100 + 60 * i),
                      child: field,
                    ),
                  ),
                SizedBox(height: 8.h),
                GradientButton(
                  text: t('send_request'),
                  isLoading: sending,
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
