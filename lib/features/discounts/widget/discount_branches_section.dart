import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/branch_selector.dart';
import '../../../shared/widgets/field_label.dart';
import '../../../shared/widgets/info_notice.dart';
import '../../../shared/widgets/pulsing.dart';
import '../../profile/logic/profile_cubit.dart';
import '../../profile/model/branch_model.dart';

/// Where the discount can be used: the store's branches to tick, or why
/// there are none to choose (still loading, an error, no branch yet).
class DiscountBranchesSection extends StatelessWidget {
  const DiscountBranchesSection({
    super.key,
    required this.state,
    required this.branches,
    required this.selected,
    required this.onChanged,
    this.errorText,
  });

  /// The store, from [ProfileCubit].
  final ProfileState state;

  /// The branches that can be chosen; null while the store isn't loaded.
  final List<BranchModel>? branches;
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final branches = this.branches;
    if (branches != null && branches.isNotEmpty) {
      return BranchSelector(
        label: AppLocalization.translateKey(context, 'discount_branches'),
        branches: branches,
        selected: selected,
        onChanged: onChanged,
        errorText: errorText,
      );
    }

    final Widget content = switch (state) {
      ProfileLoaded(:final access) => InfoNotice(
        icon: Icons.storefront_outlined,
        text: t('discount_needs_branch'),
        action: access.canManageBranches
            ? TextButton(
                onPressed: () => Navigator.pushNamed(context, Routes.addBranch),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(t('add_a_branch')),
              )
            : null,
      ),
      ProfileError(:final error) => InfoNotice(
        icon: Icons.cloud_off_outlined,
        text: errorMessage(context, error),
        action: TextButton(
          onPressed: context.read<ProfileCubit>().load,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
          ),
          child: Text(t('retry')),
        ),
      ),
      ProfileNoStore() => InfoNotice(
        icon: Icons.storefront_outlined,
        text: t('error_no_store'),
      ),
      _ => Pulsing(
        child: Container(
          height: 42.h,
          decoration: BoxDecoration(
            color: AppColors.divider,
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(t('discount_branches'), isRequired: true),
        SizedBox(height: 10.h),
        content,
      ],
    );
  }
}
