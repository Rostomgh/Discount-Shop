import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../logic/user_cubit/user_cubit.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/status_message.dart';
import '../logic/staff_cubit.dart';
import '../model/staff_model.dart';
import '../widget/staff_list.dart';
import '../widget/staff_list_skeleton.dart';

/// The people who work in the store: add one, or open a member to change
/// what they may do. Uses the StaffCubit of the route.
class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  final _scroll = ScrollController();

  String t(String key) => AppLocalization.translateKey(context, key);

  @override
  void initState() {
    super.initState();
    context.read<StaffCubit>().load();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Loads the next page a little before the end of the list.
  void _onScroll() {
    if (_scroll.position.extentAfter < 300) {
      context.read<StaffCubit>().loadMore();
    }
  }

  /// Opens the form for [member], or for a new member.
  Future<void> _open([StaffModel? member]) async {
    final saved = await Navigator.pushNamed<StaffModel>(
      context,
      Routes.staffMember,
      arguments: member,
    );
    if (saved != null && mounted) context.read<StaffCubit>().saved(saved);
  }

  Future<void> _refresh() async {
    try {
      await context.read<StaffCubit>().refresh();
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StaffCubit>();
    final state = context.watch<StaffCubit>().state;
    final userId = context.select(
      (UserCubit cubit) => switch (cubit.state) {
        UserLoaded(:final user) => user.id,
        _ => null,
      },
    );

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
              PageHeader(title: t('staff'), subtitle: t('staff_subtitle')),
              SizedBox(height: 20.h),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: switch (state) {
                    StaffLoaded(:final members) when members.isEmpty =>
                      RefreshIndicator(
                        onRefresh: _refresh,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            StatusMessage(
                              icon: Icons.groups_outlined,
                              title: t('no_staff'),
                              subtitle: t('no_staff_hint'),
                            ),
                          ],
                        ),
                      ),
                    StaffLoaded loaded => RefreshIndicator(
                      onRefresh: _refresh,
                      child: StaffList(
                        state: loaded,
                        controller: _scroll,
                        userId: userId,
                        onOpen: _open,
                        onRetry: cubit.loadMore,
                      ),
                    ),
                    StaffError(:final error) => SingleChildScrollView(
                      child: StatusMessage(
                        icon: Icons.cloud_off_outlined,
                        title: t('staff_load_error'),
                        subtitle: errorMessage(context, error),
                        action: TextButton(
                          onPressed: cubit.load,
                          child: Text(t('retry')),
                        ),
                      ),
                    ),
                    _ => const StaffListSkeleton(),
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 12.h),
                child: GradientButton(
                  text: t('add_staff_button'),
                  onPressed: _open,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
