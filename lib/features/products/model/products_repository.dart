import '../../../shared/utils/errors.dart';
import '../../../shared/utils/paginated.dart';
import '../../profile/model/profile_repository.dart';
import 'product_model.dart';
import 'products_api.dart';

/// The store's catalogue, from the API. The store comes from
/// [ProfileRepository]. Every method throws an ApiException when the API
/// refuses or can't be reached.
class ProductsRepository {
  ProductsRepository(this._api, this._store);

  final ProductsApi _api;
  final ProfileRepository _store;

  /// Loaded once: they rarely change.
  List<ProductCategoryModel>? _categories;

  /// One page of the catalogue (20 products), newest first; archived
  /// products are left out.
  Future<Paginated<ProductModel>> getProducts({
    int page = 1,
    int? categoryId,
  }) async {
    final shop = await _store.shopId();
    final body = await sendRequest(
      () => _api.products(shop, page: page, categoryId: categoryId),
    );
    return Paginated.fromJson(body, ProductModel.fromJson);
  }

  /// Every approved product: the ones a discount can be about.
  Future<List<ProductModel>> getApprovedProducts() async {
    final shop = await _store.shopId();
    return Paginated.all(
      (page) async => Paginated.fromJson(
        await sendRequest(
          () => _api.products(shop, page: page, status: 'approved'),
        ),
        ProductModel.fromJson,
      ),
    );
  }

  /// Every product category.
  Future<List<ProductCategoryModel>> getCategories() async {
    if (_categories case final categories?) return categories;
    return _categories = await Paginated.all(
      (page) async => Paginated.fromJson(
        await sendRequest(() => _api.categories(page)),
        ProductCategoryModel.fromJson,
      ),
    );
  }

  /// The product [id] as it is now, e.g. after its pictures changed (which
  /// changes its version).
  Future<ProductModel> getProduct(int id) async {
    final shop = await _store.shopId();
    final body = await sendRequest(() => _api.product(shop, id));
    return ProductModel.fromJson(dataObject(body));
  }

  /// Creates a product; it waits for review.
  Future<ProductModel> create(ProductInputModel input) async {
    final shop = await _store.shopId();
    final body = await sendRequest(
      () => _api.createProduct(shop, input.toJson()),
    );
    return ProductModel.fromJson(dataObject(body));
  }

  /// Saves [product]'s new details. An approved product stays approved; a
  /// rejected one goes back to review. Throws a conflict when it changed
  /// elsewhere since it was loaded.
  Future<ProductModel> update(
    ProductModel product,
    ProductInputModel input,
  ) async {
    final shop = await _store.shopId();
    final body = await sendRequest(
      () => _api.updateProduct(shop, product.id, {
        ...input.toJson(),
        'version': product.version,
      }),
    );
    return ProductModel.fromJson(dataObject(body));
  }

  /// Archives [product]: it leaves the catalogue, its history stays.
  Future<void> archive(ProductModel product) async {
    final shop = await _store.shopId();
    await sendRequest(() => _api.archiveProduct(shop, product.id));
  }

  /// Adds the picture at [path] (jpg, png or webp, 2048 px at most) to the
  /// product [productId], after its other pictures. Changes its version.
  Future<ProductImageModel> uploadImage(int productId, String path) async {
    final body = await sendRequest(() => _api.uploadImage(productId, path));
    return ProductImageModel.fromJson(dataObject(body));
  }

  /// Removes a picture of the product [productId]. Changes its version.
  Future<void> deleteImage(int productId, int imageId) =>
      sendRequest(() => _api.deleteImage(productId, imageId));
}
