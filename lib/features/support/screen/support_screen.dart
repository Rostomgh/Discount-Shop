import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/status_message.dart';
import '../logic/support_cubit.dart';
import '../model/support_request_model.dart';
import '../widget/support_list_skeleton.dart';
import '../widget/support_request_list.dart';

/// The account's messages to the support team and their replies, and a
/// button to write a new one. Uses the SupportCubit of the route.
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _scroll = ScrollController();

  String t(String key) => AppLocalization.translateKey(context, key);

  @override
  void initState() {
    super.initState();
    context.read<SupportCubit>().load();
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
      context.read<SupportCubit>().loadMore();
    }
  }

  Future<void> _write() async {
    final sent = await Navigator.pushNamed<SupportRequestModel>(
      context,
      Routes.newSupportRequest,
    );
    if (sent != null && mounted) context.read<SupportCubit>().sent(sent);
  }

  Future<void> _refresh() async {
    try {
      await context.read<SupportCubit>().refresh();
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SupportCubit>();
    final state = context.watch<SupportCubit>().state;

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
              PageHeader(title: t('support'), subtitle: t('support_subtitle')),
              SizedBox(height: 20.h),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: switch (state) {
                    SupportLoaded(:final requests) when requests.isEmpty =>
                      RefreshIndicator(
                        onRefresh: _refresh,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            StatusMessage(
                              icon: Icons.support_agent_outlined,
                              title: t('no_support_requests'),
                              subtitle: t('no_support_requests_hint'),
                            ),
                          ],
                        ),
                      ),
                    SupportLoaded loaded => RefreshIndicator(
                      onRefresh: _refresh,
                      child: SupportRequestList(
                        state: loaded,
                        controller: _scroll,
                        onRetry: cubit.loadMore,
                      ),
                    ),
                    SupportError(:final error) => SingleChildScrollView(
                      child: StatusMessage(
                        icon: Icons.cloud_off_outlined,
                        title: t('support_load_error'),
                        subtitle: errorMessage(context, error),
                        action: TextButton(
                          onPressed: cubit.load,
                          child: Text(t('retry')),
                        ),
                      ),
                    ),
                    _ => const SupportListSkeleton(),
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 12.h),
                child: GradientButton(
                  text: t('new_message_button'),
                  onPressed: _write,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
