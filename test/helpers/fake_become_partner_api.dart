import 'package:discount_shop/features/become_partner/model/become_partner_api.dart';
import 'package:dio/dio.dart';

import 'fake_api.dart';
import 'fake_auth_api.dart';

/// A [BecomePartnerApi] that answers from [answers] (see [FakeApi]). Starts
/// with an account that has no store and no application, and accepts the
/// application it is sent.
class FakeBecomePartnerApi with FakeApi implements BecomePartnerApi {
  FakeBecomePartnerApi() {
    answers
      ..['onboarding'] = onboardingResponse()
      ..['apply'] = dataResponse({
        'id': applicationId,
        'status': 'pending',
      }, status: 201);
  }

  @override
  Future<Response<dynamic>> onboarding() => answer('onboarding');

  @override
  Future<Response<dynamic>> apply(Map<String, dynamic> data) =>
      answer('apply', data);
}

/// The id of the fake application.
const applicationId = '0e8f6c1a-0001-4000-8000-000000000001';

/// GET store/onboarding for an account without a store, whose latest
/// application has [applicationStatus] (pending, approved or rejected; null
/// for none).
Response<dynamic> onboardingResponse({
  bool hasStoreAccess = false,
  String? applicationStatus,
  String? reason,
}) => apiResponse(200, {
  'data': {
    'email_verified': true,
    'profile_complete': true,
    'choices': ['open_store', 'work_at_store'],
    'has_store_access': hasStoreAccess,
    'staff_status': 'no_store_assigned',
    'latest_application': applicationStatus == null
        ? null
        : {
            'id': applicationId,
            'status': applicationStatus,
            'reason': reason,
            'shop_id': applicationStatus == 'approved' ? 1 : null,
          },
  },
});
