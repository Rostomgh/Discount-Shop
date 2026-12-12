import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/errors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/page_header.dart';
import '../../profile/logic/profile_cubit.dart';
import '../../profile/model/store_access_model.dart';
import '../logic/staff_member_cubit.dart';
import '../model/staff_model.dart';
import '../widget/staff_member_form.dart';

/// Adds a person to the staff, or changes what a member may do and in
/// which branches (or takes their access away, or gives it back). Uses the
/// StaffMemberCubit of the route and the store of the app-wide
/// ProfileCubit; pops with the saved StaffModel.
class StaffMemberScreen extends StatefulWidget {
  const StaffMemberScreen({super.key});

  @override
  State<StaffMemberScreen> createState() => _StaffMemberScreenState();
}

class _StaffMemberScreenState extends State<StaffMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  late final StaffModel? _member = context.read<StaffMemberCubit>().member;
  late final _name = _member == null ? TextEditingController() : null;
  late final _email = _member == null ? TextEditingController() : null;

  /// The store's active branches, and the permissions the partner can give
  /// (their own).
  late final _profile = context.read<ProfileCubit>().state;
  late final _branches = switch (_profile) {
    ProfileLoaded(:final branches) => branches.where((b) => b.active).toList(),
    _ => const <Never>[],
  };
  late final _available = switch (_profile) {
    ProfileLoaded(:final access) =>
      StoreAccessModel.allPermissions
          .where((p) => access.owner || access.permissions.contains(p))
          .toList(),
    _ => const <String>[],
  };

  /// A new member starts as a cashier in the partner's branch.
  late Set<String> _permissions =
      (_member?.permissions ?? const ['redeem', 'view_history'])
          .where(_available.contains)
          .toSet();
  late Set<int> _branchIds = {
    for (final branch in _branches)
      if (_member?.branchIds.contains(branch.id) ??
          switch (_profile) {
            ProfileLoaded(:final branchId) => branch.id == branchId,
            _ => false,
          })
        branch.id,
  };

  String? _permissionsError;
  String? _branchesError;
  Map<String, String> _serverErrors = const {};
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  String t(String key) => AppLocalization.translateKey(context, key);

  @override
  void dispose() {
    _name?.dispose();
    _email?.dispose();
    super.dispose();
  }

  void _clearError(String field) {
    if (!_serverErrors.keys.any((key) => key.startsWith(field))) return;
    setState(() {
      _serverErrors = Map.of(_serverErrors)
        ..removeWhere((key, _) => key.startsWith(field));
    });
  }

  /// The server's error about [field] or one of its items ("branch_ids.0").
  String? _serverError(String field) => _serverErrors.entries
      .where((e) => e.key == field || e.key.startsWith('$field.'))
      .firstOrNull
      ?.value;

  void _save() {
    final cubit = context.read<StaffMemberCubit>();
    if (cubit.state is StaffMemberSaving) return;
    FocusScope.of(context).unfocus();

    final valid = _formKey.currentState!.validate();
    final permissionsError = _permissions.isEmpty
        ? t('choose_one_permission')
        : null;
    final branchesError = _branchIds.isEmpty ? t('choose_one_branch') : null;
    if (!valid || permissionsError != null || branchesError != null) {
      setState(() {
        _autovalidateMode = AutovalidateMode.onUserInteraction;
        _permissionsError = permissionsError;
        _branchesError = branchesError;
      });
      showToast(context, t('check_fields'), type: ToastificationType.error);
      return;
    }

    cubit.save(
      StaffInputModel(
        name: _name?.text.trim(),
        email: _email?.text.trim(),
        // In the form's order, so a retry sends the same thing.
        permissions: _available.where(_permissions.contains).toList(),
        branchIds: _branchIds.toList()..sort(),
      ),
    );
  }

  Future<void> _revoke() async {
    final member = _member;
    if (member == null) return;
    final confirmed = await ConfirmDialog.show(
      context,
      icon: Icons.person_remove_outlined,
      title: t('remove_access_title'),
      message: t('remove_access_message').replaceAll('{name}', member.name),
      confirmText: t('remove_access'),
    );
    if (!confirmed || !mounted) return;
    await context.read<StaffMemberCubit>().revoke();
  }

  void _onStateChanged(BuildContext context, StaffMemberState state) {
    switch (state) {
      case StaffMemberSaved(:final member):
        showToast(
          context,
          t(switch (member.status) {
            StaffStatus.revoked => 'staff_access_removed',
            _ when _member == null => 'staff_added',
            _ when _member.status == StaffStatus.revoked =>
              'staff_access_restored',
            _ => 'staff_saved',
          }),
        );
        Navigator.pop(context, member);
      case StaffMemberFailure(:final error):
        showErrorToast(context, error);
        if (error case ApiException(
          :final fieldErrors,
        ) when fieldErrors.isNotEmpty) {
          setState(() {
            _serverErrors = fieldErrors;
            _autovalidateMode = AutovalidateMode.onUserInteraction;
          });
        }
      default:
    }
  }

  @override
  Widget build(BuildContext context) {
    final member = _member;
    final saving = context.select(
      (StaffMemberCubit cubit) => cubit.state is StaffMemberSaving,
    );
    final revoked = member?.status == StaffStatus.revoked;

    return BlocListener<StaffMemberCubit, StaffMemberState>(
      listener: _onStateChanged,
      child: PopScope(
        canPop: !saving,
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
                      title: member?.name ?? t('add_staff_member'),
                      subtitle: member?.email ?? t('add_staff_subtitle'),
                    ),
                    Expanded(
                      child: AbsorbPointer(
                        absorbing: saving,
                        child: SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: EdgeInsets.fromLTRB(20.w, 26.h, 20.w, 16.h),
                          child: StaffMemberForm(
                            nameController: _name,
                            emailController: _email,
                            status: member?.status,
                            permissions: _available,
                            selectedPermissions: _permissions,
                            onPermissionsChanged: (selected) => setState(() {
                              _permissions = selected;
                              _permissionsError = null;
                              _clearError('permissions');
                            }),
                            permissionsError:
                                _serverError('permissions') ??
                                _permissionsError,
                            branches: _branches,
                            selectedBranches: _branchIds,
                            onBranchesChanged: (selected) => setState(() {
                              _branchIds = selected;
                              _branchesError = null;
                              _clearError('branch_ids');
                            }),
                            branchesError:
                                _serverError('branch_ids') ?? _branchesError,
                            onChanged: _clearError,
                            serverErrors: _serverErrors,
                            onRevoke: member == null || revoked
                                ? null
                                : _revoke,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
                      child: GradientButton(
                        text: t(switch (member) {
                          null => 'add_to_staff',
                          _ when revoked => 'restore_access',
                          _ => 'save_access',
                        }),
                        isLoading: saving,
                        onPressed: _branches.isEmpty ? null : _save,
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
