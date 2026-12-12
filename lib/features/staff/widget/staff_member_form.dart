import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/constant.dart';
import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/utils/validators.dart';
import '../../../shared/widgets/branch_selector.dart';
import '../../../shared/widgets/info_notice.dart';
import '../../../shared/widgets/labeled_text_field.dart';
import '../../profile/model/branch_model.dart';
import 'permission_selector.dart';

/// A staff member's access: who they are (only when adding them), what
/// they may do, and in which branches. Put it inside a [Form].
class StaffMemberForm extends StatelessWidget {
  const StaffMemberForm({
    super.key,
    required this.permissions,
    required this.selectedPermissions,
    required this.onPermissionsChanged,
    required this.branches,
    required this.selectedBranches,
    required this.onBranchesChanged,
    required this.onChanged,
    this.nameController,
    this.emailController,
    this.status,
    this.permissionsError,
    this.branchesError,
    this.serverErrors = const {},
    this.onRevoke,
  });

  /// Null when changing a member: their name and email stay.
  final TextEditingController? nameController;
  final TextEditingController? emailController;

  /// The member's status; null when adding one.
  final StaffStatus? status;

  /// The permissions the partner can give.
  final List<String> permissions;
  final Set<String> selectedPermissions;
  final ValueChanged<Set<String>> onPermissionsChanged;
  final String? permissionsError;

  /// The store's active branches.
  final List<BranchModel> branches;
  final Set<int> selectedBranches;
  final ValueChanged<Set<int>> onBranchesChanged;
  final String? branchesError;

  /// Called with the API's name of the field that changed, so its server
  /// error can be hidden.
  final ValueChanged<String> onChanged;

  /// The server's error for each field, by the API's field name.
  final Map<String, String> serverErrors;

  /// Takes the member's access away; null hides the button.
  final VoidCallback? onRevoke;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final validators = Validators(t);
    final gap = SizedBox(height: 20.h);
    final nameController = this.nameController;
    final emailController = this.emailController;
    final notice = switch (status) {
      null => t('staff_invite_notice'),
      StaffStatus.pending => t('staff_pending_notice'),
      StaffStatus.revoked => t('staff_revoked_notice'),
      StaffStatus.active => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (nameController != null) ...[
          LabeledTextField(
            label: t('staff_name'),
            isRequired: true,
            hint: t('staff_name_hint'),
            controller: nameController,
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
            inputFormatters: [
              LengthLimitingTextInputFormatter(AppConstants.staffNameMaxLength),
            ],
            validator: validators.required,
            errorText: serverErrors['name'],
            onChanged: (_) => onChanged('name'),
          ),
          gap,
        ],
        if (emailController != null) ...[
          LabeledTextField(
            label: t('email_address'),
            isRequired: true,
            hint: t('staff_email_hint'),
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.done,
            inputFormatters: [
              LengthLimitingTextInputFormatter(AppConstants.emailMaxLength),
            ],
            validator: validators.email,
            errorText: serverErrors['email'],
            onChanged: (_) => onChanged('email'),
          ),
          gap,
        ],
        if (notice != null) ...[InfoNotice(text: notice), gap],
        PermissionSelector(
          permissions: permissions,
          selected: selectedPermissions,
          onChanged: onPermissionsChanged,
          errorText: permissionsError,
        ),
        gap,
        if (branches.isEmpty)
          InfoNotice(
            icon: Icons.store_mall_directory_outlined,
            text: t('staff_no_branch'),
          )
        else
          BranchSelector(
            label: t('staff_branches'),
            branches: branches,
            selected: selectedBranches,
            onChanged: onBranchesChanged,
            errorText: branchesError,
          ),
        if (onRevoke != null) ...[
          SizedBox(height: 28.h),
          Center(
            child: TextButton.icon(
              onPressed: onRevoke,
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              icon: Icon(Icons.person_remove_outlined, size: 20.w),
              label: Text(
                t('remove_access'),
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
