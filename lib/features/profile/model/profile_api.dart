import '../../../core/constant/endpointes.dart';
import '../../../shared/utils/dio_helper.dart';

/// The store calls of the API, with the saved token. Every status comes
/// back as a response; [ProfileRepository] turns errors into ApiExceptions.
class ProfileApi {
  /// 200: {"data": [{"id": 1, "name": "...", "status": "active",
  /// "owner": true, "permissions": [...], ...}], "pagination": {...}}.
  Future<Response<dynamic>> storeContext() =>
      DioHelper.getData(url: Endpoints.storeContext);

  /// 200: {"data": {"id": 1, "name": "...", "setup": {...}, ...}}.
  Future<Response<dynamic>> shop(int id) =>
      DioHelper.getData(url: Endpoints.shop(id));

  /// Same answer as [shop], with the saved details.
  Future<Response<dynamic>> updateShop(int id, Map<String, dynamic> data) =>
      DioHelper.putData(url: Endpoints.shop(id), data: data);

  /// [path] is a jpg, png or webp picture (5 MB and 2048 px at most).
  /// 201: {"data": {"id": 3, "url": "...", "thumbnail_url": "..."}}.
  Future<Response<dynamic>> uploadLogo(int id, String path) async =>
      DioHelper.postFormData(
        url: Endpoints.shopLogo(id),
        data: FormData.fromMap({'image': await MultipartFile.fromFile(path)}),
      );

  /// 200: {"data": [{"id": 1, "name": "..."}], "pagination":
  /// {"current_page": 1, "total_pages": 1, ...}}, 20 per page.
  Future<Response<dynamic>> businessCategories(int page) => DioHelper.getData(
    url: Endpoints.businessCategories,
    query: {'page': page},
  );

  /// The branches the partner may use: all of them for the owner.
  /// 200: {"data": [{"id": 1, "name": "...", "address": "...", "wilaya":
  /// "...", "latitude": "35.1899000", "longitude": "-0.6309000",
  /// "active": true, ...}], "pagination": {...}}, 20 per page.
  Future<Response<dynamic>> branches(int shop, int page) =>
      DioHelper.getData(url: Endpoints.branches(shop), query: {'page': page});

  /// 201: {"data": {the branch}}.
  Future<Response<dynamic>> addBranch(int shop, Map<String, dynamic> data) =>
      DioHelper.postData(url: Endpoints.branches(shop), data: data);

  /// 200: {"data": {the branch}}.
  Future<Response<dynamic>> updateBranch(
    int shop,
    int branch,
    Map<String, dynamic> data,
  ) => DioHelper.putData(url: Endpoints.branch(shop, branch), data: data);
}
