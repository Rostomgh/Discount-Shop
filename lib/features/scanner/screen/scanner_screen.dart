import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/fade_slide_in.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/status_message.dart';
import '../../history/logic/history_cubit.dart';
import '../../history/model/redemption_model.dart';
import '../../profile/logic/profile_cubit.dart';
import '../logic/scanner_cubit.dart';
import '../widget/manual_entry_sheet.dart';
import '../widget/scanner_branch_chip.dart';
import '../widget/scanner_title.dart';
import '../widget/scanner_view.dart';

/// Third tab of the navigation bar: scan a member's QR code (or type its 20
/// digits), in the branch the partner works in. The camera only runs while
/// [active] (the tab is shown) and the store lets this partner check cards.
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key, required this.active});

  final bool active;

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  /// The last code that wasn't a member card, and when: the camera sees it
  /// many times a second, the toast says so once.
  String? _rejected;
  DateTime? _rejectedAt;

  String t(String key) => AppLocalization.translateKey(context, key);

  void _onDetect(String raw) {
    if (context.read<ScannerCubit>().cardFound(raw)) return;
    final now = DateTime.now();
    final at = _rejectedAt;
    if (raw == _rejected && at != null && now.difference(at).inSeconds < 4) {
      return;
    }
    _rejected = raw;
    _rejectedAt = now;
    showToast(
      context,
      t('not_a_member_card'),
      type: ToastificationType.warning,
    );
  }

  /// Opens the member, then scans again when the partner comes back.
  Future<void> _showMember(String code, {required bool scanned}) async {
    HapticFeedback.mediumImpact();
    final cubit = context.read<ScannerCubit>();
    final history = context.read<HistoryCubit>();
    // Lets the frame turn green before the page covers it.
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    final redemption = await Navigator.pushNamed<RedemptionModel>(
      context,
      Routes.memberValidation,
      arguments: (code: code, scanned: scanned),
    );
    if (redemption != null) history.addRedemption(redemption);
    cubit.scanAgain();
  }

  Future<void> _manualEntry() async {
    final cubit = context.read<ScannerCubit>();
    final code = await ManualEntrySheet.show(context);
    if (code != null) cubit.cardFound(code, scanned: false);
  }

  /// Why cards can't be checked here, if they can't.
  Widget? _blocker(ProfileState profile) => switch (profile) {
    ProfileNoStore() => StatusMessage(
      icon: Icons.storefront_outlined,
      title: t('error_no_store'),
    ),
    ProfileError(:final error) => StatusMessage(
      icon: Icons.cloud_off_outlined,
      title: t('profile_load_error'),
      subtitle: errorMessage(context, error),
      action: TextButton(
        onPressed: context.read<ProfileCubit>().load,
        child: Text(t('retry')),
      ),
    ),
    ProfileLoaded(:final access) when !access.canRedeem => StatusMessage(
      icon: Icons.lock_outline_rounded,
      title: t('cannot_check_cards'),
    ),
    ProfileLoaded(:final branchId, :final access) when branchId == null =>
      StatusMessage(
        icon: Icons.add_business_outlined,
        title: t('scanner_needs_branch'),
        subtitle: access.canManageBranches ? null : t('ask_owner_branch'),
        action: access.canManageBranches
            ? TextButton(
                onPressed: () => Navigator.pushNamed(context, Routes.addBranch),
                child: Text(t('add_a_branch')),
              )
            : null,
      ),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final found = context.select(
      (ScannerCubit cubit) => cubit.state is ScannerFound,
    );
    final profile = context.watch<ProfileCubit>().state;
    final blocker = _blocker(profile);
    final branchName = switch (profile) {
      ProfileLoaded(:final branches, :final branchId) =>
        branches.where((b) => b.id == branchId).firstOrNull?.name,
      _ => null,
    };

    return BlocListener<ScannerCubit, ScannerState>(
      listener: (context, state) {
        if (state case ScannerFound(:final code, :final scanned)) {
          _showMember(code, scanned: scanned);
        }
      },
      child: ColoredBox(
        color: AppColors.background,
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 24.h),
              const ScannerTitle(),
              SizedBox(height: 14.h),
              if (branchName != null && blocker == null)
                FadeSlideIn(
                  delay: const Duration(milliseconds: 60),
                  child: ScannerBranchChip(
                    name: branchName,
                    onTap: () =>
                        Navigator.pushNamed(context, Routes.changeBranch),
                  ),
                ),
              SizedBox(height: 14.h),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: FadeSlideIn(
                    delay: const Duration(milliseconds: 80),
                    child: blocker == null
                        ? ScannerView(
                            active: widget.active,
                            found: found,
                            onDetect: _onDetect,
                          )
                        : Center(child: SingleChildScrollView(child: blocker)),
                  ),
                ),
              ),
              SizedBox(height: 22.h),
              if (blocker == null)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: FadeSlideIn(
                    delay: const Duration(milliseconds: 160),
                    child: GradientButton(
                      text: t('manual_entry'),
                      onPressed: _manualEntry,
                    ),
                  ),
                ),
              SizedBox(height: 16.h),
            ],
          ),
        ),
      ),
    );
  }
}
