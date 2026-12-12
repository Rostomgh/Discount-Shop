import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/fade_slide_in.dart';
import '../../../shared/widgets/status_message.dart';
import '../../discounts/model/discount_model.dart';
import '../model/member_model.dart';
import 'member_profile.dart';
import 'offer_card.dart';

/// The checked member, then the discounts they can use here; [form] (the
/// purchase) shows under the picked one.
class MemberDetails extends StatelessWidget {
  const MemberDetails({
    super.key,
    required this.member,
    required this.scanned,
    required this.offers,
    required this.selectedId,
    required this.onSelectOffer,
    required this.form,
  });

  final MemberModel member;
  final bool scanned;
  final List<DiscountModel> offers;
  final int? selectedId;
  final ValueChanged<DiscountModel> onSelectOffer;
  final Widget form;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MemberProfile(member: member, scanned: scanned),
        SizedBox(height: 26.h),
        if (offers.isEmpty)
          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: StatusMessage(
              icon: Icons.local_offer_outlined,
              title: t('no_usable_discounts'),
              subtitle: t('no_usable_discounts_hint'),
            ),
          )
        else ...[
          FadeSlideIn(
            delay: const Duration(milliseconds: 160),
            child: Text(
              t('choose_discount'),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(height: 12.h),
          for (final (index, offer) in offers.indexed)
            Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: FadeSlideIn(
                delay: Duration(milliseconds: 200 + 70 * index.clamp(0, 6)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OfferCard(
                      offer: offer,
                      selected: offer.id == selectedId,
                      onTap: () => onSelectOffer(offer),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      alignment: Alignment.topCenter,
                      child: offer.id == selectedId
                          ? Padding(
                              padding: EdgeInsets.fromLTRB(4.w, 16.h, 4.w, 8.h),
                              child: form,
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}
