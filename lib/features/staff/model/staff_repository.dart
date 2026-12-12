import '../../../shared/utils/errors.dart';
import '../../../shared/utils/paginated.dart';
import '../../profile/model/profile_repository.dart';
import 'staff_api.dart';
import 'staff_model.dart';

/// The people who work in the store, from the API. Every method throws an
/// ApiException when the API refuses or can't be reached (of type noStore
/// when the account has no store).
class StaffRepository {
  StaffRepository(this._api, this._profile);

  final StaffApi _api;

  /// The store being used.
  final ProfileRepository _profile;

  Future<Paginated<StaffModel>> getStaff({int page = 1}) async {
    final shop = await _profile.shopId();
    final body = await sendRequest(() => _api.staff(shop, page));
    return Paginated.fromJson(body, StaffModel.fromJson);
  }

  /// Adds the person of [data] (name and email) to the staff.
  Future<StaffModel> add(StaffInputModel data) async {
    final shop = await _profile.shopId();
    final body = await sendRequest(() => _api.add(shop, data.toJson()));
    return StaffModel.fromJson(dataObject(body));
  }

  /// Saves what [member] may do and where; a revoked member gets their
  /// access back.
  Future<StaffModel> update(StaffModel member, StaffInputModel data) async {
    final shop = await _profile.shopId();
    final body = await sendRequest(
      () => _api.update(shop, member.userId, data.toJson()),
    );
    return StaffModel.fromJson(dataObject(body));
  }

  /// Takes [member]'s store access away.
  Future<void> revoke(StaffModel member) async {
    final shop = await _profile.shopId();
    await sendRequest(() => _api.revoke(shop, member.userId));
  }
}
