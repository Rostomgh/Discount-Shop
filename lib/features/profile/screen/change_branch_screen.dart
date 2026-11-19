import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/fade_slide_in.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/status_message.dart';
import '../logic/profile_cubit.dart';
import '../model/branch_model.dart';
import '../widget/branch_card.dart';

/// The store's branches; tapping an active one makes it the branch the
/// partner works in (cards are checked there). Partners who manage
/// branches can add and edit them here. Opened from the profile once the
/// store is loaded.
class ChangeBranchScreen extends StatelessWidget {
  const ChangeBranchScreen({super.key});

  Future<void> _select(BuildContext context, int branchId) async {
    final cubit = context.read<ProfileCubit>();
    if (cubit.state case ProfileLoaded(
      branchId: final current,
    ) when current == branchId) {
      Navigator.pop(context);
      return;
    }

    await cubit.selectBranch(branchId);
    if (!context.mounted) return;
    showToast(context, AppLocalization.translateKey(context, 'branch_changed'));
    // Let the check mark move before going back.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final state = context.watch<ProfileCubit>().state;
    final (branches, branchId, canManage) = switch (state) {
      ProfileLoaded(:final branches, :final branchId, :final access) => (
        branches,
        branchId,
        access.canManageBranches,
      ),
      _ => (const <BranchModel>[], null, false),
    };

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
                title: t('change_branch'),
                subtitle: t('change_branch_subtitle'),
              ),
              Expanded(
                child: branches.isEmpty
                    ? Center(
                        child: SingleChildScrollView(
                          child: StatusMessage(
                            icon: Icons.storefront_outlined,
                            title: t('no_branches'),
                            subtitle: t(
                              canManage
                                  ? 'no_branches_hint'
                                  : 'no_branches_ask_owner',
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(20.w, 30.h, 20.w, 16.h),
                        itemCount: branches.length,
                        separatorBuilder: (_, _) => SizedBox(height: 12.h),
                        itemBuilder: (context, i) => FadeSlideIn(
                          delay: Duration(milliseconds: 80 * i.clamp(0, 6)),
                          child: BranchCard(
                            branch: branches[i],
                            selected: branches[i].id == branchId,
                            onTap: () => _select(context, branches[i].id),
                            onEdit: canManage
                                ? () => Navigator.pushNamed(
                                    context,
                                    Routes.addBranch,
                                    arguments: branches[i],
                                  )
                                : null,
                          ),
                        ),
                      ),
              ),
              if (canManage)
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
                  child: GradientButton(
                    text: t('add_a_branch'),
                    onPressed: () =>
                        Navigator.pushNamed(context, Routes.addBranch),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
