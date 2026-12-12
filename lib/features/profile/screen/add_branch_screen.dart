import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/errors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/utils/validators.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/page_header.dart';
import '../logic/profile_cubit.dart';
import '../model/branch_model.dart';
import '../model/shop_model.dart';
import '../widget/branch_form.dart';

/// Adds a branch to the store, or changes [branch]. The first branch's form
/// starts with what the store's application said about it. Uses the
/// app-wide ProfileCubit, so the profile shows the change at once.
class AddBranchScreen extends StatefulWidget {
  const AddBranchScreen({super.key, this.branch});

  /// The branch to change; null for a new branch.
  final BranchModel? branch;

  @override
  State<AddBranchScreen> createState() => _AddBranchScreenState();
}

class _AddBranchScreenState extends State<AddBranchScreen> {
  final _formKey = GlobalKey<FormState>();
  late final BranchPrefill? _prefill = widget.branch == null
      ? switch (context.read<ProfileCubit>().state) {
          ProfileLoaded(:final shop) => shop.setup.firstBranch,
          _ => null,
        }
      : null;
  late final _name = TextEditingController(
    text: widget.branch?.name ?? _prefill?.name,
  );
  late final _address = TextEditingController(
    text: widget.branch?.address ?? _prefill?.address,
  );
  late final _wilaya = TextEditingController(
    text: widget.branch?.wilaya ?? _prefill?.wilaya,
  );
  late final _coordinates = TextEditingController(
    text: switch ((
      widget.branch?.latitude ?? _prefill?.latitude,
      widget.branch?.longitude ?? _prefill?.longitude,
    )) {
      (final double latitude, final double longitude) =>
        '$latitude, $longitude',
      _ => null,
    },
  );
  late bool _active = widget.branch?.active ?? true;
  bool _saving = false;
  Map<String, String> _serverErrors = const {};
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  String t(String key) => AppLocalization.translateKey(context, key);

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _wilaya.dispose();
    _coordinates.dispose();
    super.dispose();
  }

  void _clearError(String field) {
    if (!_serverErrors.containsKey(field)) return;
    setState(() => _serverErrors = Map.of(_serverErrors)..remove(field));
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (_saving) return;
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      showToast(context, t('check_fields'), type: ToastificationType.error);
      return;
    }

    final position = parseCoordinates(_coordinates.text)!;
    setState(() => _saving = true);
    try {
      await context.read<ProfileCubit>().saveBranch(
        BranchInputModel(
          name: _name.text.trim(),
          address: _address.text.trim(),
          wilaya: _wilaya.text.trim(),
          latitude: position.latitude,
          longitude: position.longitude,
          active: _active,
        ),
        branchId: widget.branch?.id,
      );
      if (!mounted) return;
      showToast(context, t('branch_saved'));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        if (e is ApiException && e.fieldErrors.isNotEmpty) {
          _serverErrors = e.fieldErrors;
          _autovalidateMode = AutovalidateMode.onUserInteraction;
        }
      });
      showErrorToast(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.branch != null;

    return PopScope(
      canPop: !_saving,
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
                  PageHeader(
                    title: t(editing ? 'edit_branch' : 'add_a_branch'),
                    subtitle: t('add_branch_subtitle'),
                  ),
                  Expanded(
                    child: AbsorbPointer(
                      absorbing: _saving,
                      child: SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.fromLTRB(20.w, 26.h, 20.w, 16.h),
                        child: BranchForm(
                          nameController: _name,
                          addressController: _address,
                          wilayaController: _wilaya,
                          coordinatesController: _coordinates,
                          onChanged: _clearError,
                          active: editing ? _active : null,
                          onActiveChanged: (value) => setState(() {
                            _active = value;
                            _serverErrors = Map.of(_serverErrors)
                              ..remove('active');
                          }),
                          serverErrors: _serverErrors,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
                    child: GradientButton(
                      text: t('save_branch'),
                      isLoading: _saving,
                      onPressed: _save,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
