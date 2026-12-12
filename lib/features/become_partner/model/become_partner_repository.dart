import '../../../shared/utils/errors.dart';
import '../../../shared/utils/paginated.dart';
import '../../profile/model/business_category_model.dart';
import '../../profile/model/profile_repository.dart';
import 'become_partner_api.dart';
import 'onboarding_model.dart';
import 'store_application_model.dart';

/// The store onboarding of an account without a store: where it stands,
/// and its business application. Every method throws an ApiException when
/// the API refuses or can't be reached.
class BecomePartnerRepository {
  BecomePartnerRepository(this._api, this._profile);

  final BecomePartnerApi _api;

  /// Keeps the business categories, which the store pages use too.
  final ProfileRepository _profile;

  Future<OnboardingModel> onboarding() async =>
      OnboardingModel.fromJson(dataObject(await sendRequest(_api.onboarding)));

  /// Sends [application]. The same [idempotencyKey] must be sent again
  /// with the same details when there was no answer: the API then returns
  /// the first application instead of making a second one.
  Future<StoreApplicationModel> apply(
    ApplicationInputModel application, {
    required String idempotencyKey,
  }) async {
    final body = await sendRequest(
      () => _api.apply({
        'idempotency_key': idempotencyKey,
        ...application.toJson(),
      }),
    );
    return StoreApplicationModel.fromJson(dataObject(body));
  }

  /// Every active business category (loaded once).
  Future<List<BusinessCategoryModel>> businessCategories() =>
      _profile.getBusinessCategories();
}
