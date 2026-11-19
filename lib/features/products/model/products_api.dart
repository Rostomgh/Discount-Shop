import '../../../core/constant/endpointes.dart';
import '../../../shared/utils/dio_helper.dart';

/// The product calls of the API, with the saved token. Every status comes
/// back as a response; ProductsRepository turns errors into ApiExceptions.
class ProductsApi {
  /// 200: {"data": [{"id": 4, "name": "...", "price_minor": 150000,
  /// "status": "pending", "images": [...], "version": 1, ...}],
  /// "pagination": {...}}, 20 per page, newest first.
  Future<Response<dynamic>> products(
    int shop, {
    int page = 1,
    int? categoryId,
    String? status,
  }) => DioHelper.getData(
    url: Endpoints.products(shop),
    query: {'page': page, 'category_id': ?categoryId, 'status': ?status},
  );

  /// 200: {"data": {the product}}.
  Future<Response<dynamic>> product(int shop, int product) =>
      DioHelper.getData(url: Endpoints.product(shop, product));

  /// 201: {"data": {the product}}; it waits for review ("pending").
  Future<Response<dynamic>> createProduct(
    int shop,
    Map<String, dynamic> data,
  ) => DioHelper.postData(url: Endpoints.products(shop), data: data);

  /// [data] also has the product's "version". 200: {"data": {...}}.
  Future<Response<dynamic>> updateProduct(
    int shop,
    int product,
    Map<String, dynamic> data,
  ) => DioHelper.putData(url: Endpoints.product(shop, product), data: data);

  /// Archives it (the API keeps it for the history). 200: {"data": {...}}.
  Future<Response<dynamic>> archiveProduct(int shop, int product) =>
      DioHelper.deleteData(url: Endpoints.product(shop, product));

  /// [path] is a jpg, png or webp picture (5 MB and 2048 px at most).
  /// 201: {"data": {"id": 3, "url": "...", "thumbnail_url": "..."}}.
  Future<Response<dynamic>> uploadImage(int product, String path) async =>
      DioHelper.postFormData(
        url: Endpoints.productImages(product),
        data: FormData.fromMap({'image': await MultipartFile.fromFile(path)}),
      );

  /// 200: {"message": "..."}.
  Future<Response<dynamic>> deleteImage(int product, int media) =>
      DioHelper.deleteData(url: Endpoints.productImage(product, media));

  /// 200: {"data": [{"id": 1, "name": "..."}], "pagination": {...}}.
  Future<Response<dynamic>> categories(int page) => DioHelper.getData(
    url: Endpoints.productCategories,
    query: {'page': page},
  );
}
