import 'package:discount_shop/features/products/model/products_api.dart';
import 'package:dio/dio.dart';

import 'fake_api.dart';

/// A [ProductsApi] that answers from [answers] (see [FakeApi]). Starts with
/// three products of store 1 and their categories.
class FakeProductsApi with FakeApi implements ProductsApi {
  FakeProductsApi() {
    answers
      ..['products'] = productsResponse()
      ..['categories'] = productCategoriesResponse();
  }

  @override
  Future<Response<dynamic>> products(
    int shop, {
    int page = 1,
    int? categoryId,
    String? status,
  }) => answer('products', (
    shop: shop,
    page: page,
    categoryId: categoryId,
    status: status,
  ));

  @override
  Future<Response<dynamic>> product(int shop, int product) =>
      answer('product', product);

  @override
  Future<Response<dynamic>> createProduct(
    int shop,
    Map<String, dynamic> data,
  ) => answer('createProduct', data);

  @override
  Future<Response<dynamic>> updateProduct(
    int shop,
    int product,
    Map<String, dynamic> data,
  ) => answer('updateProduct', (id: product, data: data));

  @override
  Future<Response<dynamic>> archiveProduct(int shop, int product) =>
      answer('archiveProduct', product);

  @override
  Future<Response<dynamic>> uploadImage(int product, String path) =>
      answer('uploadImage', (id: product, path: path));

  @override
  Future<Response<dynamic>> deleteImage(int product, int media) =>
      answer('deleteImage', (id: product, media: media));

  @override
  Future<Response<dynamic>> categories(int page) => answer('categories', page);
}

/// A product of store 1 as the API answers it (approved unless told
/// otherwise).
Map<String, dynamic> productJson({
  int id = 1,
  String name = 'Clavier mécanique RGB',
  int priceMinor = 1250000,
  int? categoryId = 1,
  String? description,
  List<String> tags = const [],
  String status = 'approved',
  String? reviewReason,
  int version = 1,
  List<Map<String, dynamic>> images = const [],
}) => {
  'id': id,
  'shop_id': 1,
  'category_id': categoryId,
  'name': name,
  'description': description,
  'price_minor': priceMinor,
  'tags': tags,
  'images': images,
  'status': status,
  'review_reason': reviewReason,
  'version': version,
  'archived_at': null,
  'created_at': '2026-11-20T10:00:00.000000Z',
  'updated_at': '2026-11-20T10:00:00.000000Z',
};

/// The keyboard, the mouse (Informatique, approved) and the backpack
/// (Accessoires, waiting for review).
List<Map<String, dynamic>> defaultProducts() => [
  productJson(tags: ['Nouveauté']),
  productJson(id: 2, name: 'Souris sans fil', priceMinor: 350000),
  productJson(
    id: 3,
    name: 'Sac à dos 25 L',
    priceMinor: 480000,
    categoryId: 2,
    status: 'pending',
  ),
];

/// GET store/shops/1/products: [products] (the default three if null).
Response<dynamic> productsResponse([
  List<Map<String, dynamic>>? products,
  int page = 1,
  int totalPages = 1,
]) => pageResponse(
  products ?? defaultProducts(),
  page: page,
  totalPages: totalPages,
);

/// GET product-categories.
Response<dynamic> productCategoriesResponse() => pageResponse([
  {'id': 1, 'name': 'Informatique'},
  {'id': 2, 'name': 'Accessoires'},
  {'id': 3, 'name': 'Mode'},
]);
