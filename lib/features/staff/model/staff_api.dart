import '../../../core/constant/endpointes.dart';
import '../../../shared/utils/dio_helper.dart';

/// The staff calls of the API, with the saved token. Every status comes
/// back as a response; [StaffRepository] turns errors into ApiExceptions.
class StaffApi {
  /// The owner gets the whole staff, a staff manager the people sharing
  /// their branches. 200: {"data": [{"id": 1, "user_id": 7, "permissions":
  /// ["redeem"], "branch_ids": [1], "active": true, "status": "active",
  /// "user": {"id": 7, "name": "...", "email": "...", "email_verified_at":
  /// "..."}}], "pagination": {...}}, 20 per page.
  Future<Response<dynamic>> staff(int shop, int page) =>
      DioHelper.getData(url: Endpoints.staff(shop), query: {'page': page});

  /// [data]: name, email, permissions, branch_ids. The person gets an
  /// email. 201: {"data": {the staff member}, "message": "..."}; 409 when
  /// the email is already in the staff.
  Future<Response<dynamic>> add(int shop, Map<String, dynamic> data) =>
      DioHelper.postData(url: Endpoints.staff(shop), data: data);

  /// [data]: permissions, branch_ids. Gives a revoked member their access
  /// back. 200: {"data": {the staff member}}.
  Future<Response<dynamic>> update(
    int shop,
    int user,
    Map<String, dynamic> data,
  ) => DioHelper.putData(url: Endpoints.staffMember(shop, user), data: data);

  /// Takes the store access away at once (their account stays).
  /// 200: {"message": "Store access revoked."}.
  Future<Response<dynamic>> revoke(int shop, int user) =>
      DioHelper.deleteData(url: Endpoints.staffMember(shop, user));
}
