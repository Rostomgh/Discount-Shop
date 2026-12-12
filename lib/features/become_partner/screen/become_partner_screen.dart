import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/top_glow.dart';
import '../logic/become_partner_cubit.dart';
import '../widget/partner_form.dart';
import '../widget/terms_notice.dart';

/// The business application ("Open my own store"), opened from the store
/// onboarding. Pops with the StoreApplicationModel once the API has it.
class BecomePartnerScreen extends StatelessWidget {
  const BecomePartnerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final padding = MediaQuery.paddingOf(context);
    final sending = context.select(
      (BecomePartnerCubit cubit) => cubit.state is BecomePartnerSending,
    );

    return BlocListener<BecomePartnerCubit, BecomePartnerState>(
      listener: (context, state) {
        switch (state) {
          case BecomePartnerSent(:final application):
            showToast(context, t('application_sent'));
            Navigator.pop(context, application);
          case BecomePartnerFailure(:final error):
            showErrorToast(context, error);
          default:
        }
      },
      child: PopScope(
        canPop: !sending,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: AppColors.background,
            systemNavigationBarIconBrightness: Brightness.dark,
          ),
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: Stack(
              children: [
                const TopGlow(),
                SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.only(
                    top: padding.top + 10.h,
                    bottom: padding.bottom + 20.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PageHeader(
                        title: t('become_partner'),
                        subtitle: t('become_partner_subtitle'),
                      ),
                      SizedBox(height: 32.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 38.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const PartnerForm(),
                            SizedBox(height: 22.h),
                            const TermsNotice(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
