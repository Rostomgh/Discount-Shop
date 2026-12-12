import '../../../core/constant/endpointes.dart';
import '../../../shared/utils/dio_helper.dart';

/// The store onboarding calls of the API, with the saved token. Every
/// status comes back as a response; [BecomePartnerRepository] turns errors
/// into ApiExceptions.
class BecomePartnerApi {
  /// 200: {"data": {"email_verified": true, "profile_complete": true,
  /// "choices": ["open_store", "work_at_store"], "has_store_access": false,
  /// "staff_status": "no_store_assigned", "latest_application": null or
  /// {"id": "uuid", "status": "pending", "reason": null, "shop_id": null}}}.
  Future<Response<dynamic>> onboarding() =>
      DioHelper.getData(url: Endpoints.storeOnboarding);

  /// [data]: idempotency_key, company_name, business_category_id,
  /// branch_count, address, latitude, longitude, terms_accepted.
  /// 201: {"data": {"id": "uuid", "status": "pending"}}. 409 when the
  /// account already owns a store; 422 when its profile lacks a name or
  /// phone.
  Future<Response<dynamic>> apply(Map<String, dynamic> data) =>
      DioHelper.postData(url: Endpoints.storeApplications, data: data);
}
