import '../../../core/extensions/price.dart';

/// A product of the store's catalogue (GET store/shops/{shop}/products).
/// New and edited products wait for an administrator's review: only
/// approved ones can be put on discount.
class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.priceMinor,
    this.description,
    this.categoryId,
    this.tags = const [],
    this.images = const [],
    this.status = 'pending',
    this.reviewReason,
    this.version = 1,
    this.archived = false,
  });

  /// [json] is one product of the answer's "data".
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final images = json['images'];
    final description = json['description'];
    return ProductModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      priceMinor: (json['price_minor'] as num?)?.toInt() ?? 0,
      description: description is String && description.trim().isNotEmpty
          ? description
          : null,
      categoryId: (json['category_id'] as num?)?.toInt(),
      tags: (json['tags'] as List?)?.whereType<String>().toList() ?? const [],
      images: images is List
          ? images
                .whereType<Map<String, dynamic>>()
                .map(ProductImageModel.fromJson)
                .toList()
          : const [],
      status: json['status'] as String? ?? 'pending',
      reviewReason: json['review_reason'] as String?,
      version: (json['version'] as num?)?.toInt() ?? 1,
      archived: json['archived_at'] != null,
    );
  }

  final int id;
  final String name;

  /// Price in centimes; see [price].
  final int priceMinor;
  final String? description;

  /// A product category (GET categories); null when none was chosen.
  final int? categoryId;

  /// Free texts, e.g. "New".
  final List<String> tags;
  final List<ProductImageModel> images;

  /// pending, approved or rejected.
  final String status;

  /// Why an administrator rejected it.
  final String? reviewReason;

  /// Sent back with an edit, so changes made elsewhere aren't overwritten.
  final int version;
  final bool archived;

  /// Price in dinars.
  double get price => priceMinor.fromMinor;
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  /// The first picture, shown in lists.
  ProductImageModel? get image => images.isEmpty ? null : images.first;

  ProductModel copyWith({List<ProductImageModel>? images}) => ProductModel(
    id: id,
    name: name,
    priceMinor: priceMinor,
    description: description,
    categoryId: categoryId,
    tags: tags,
    images: images ?? this.images,
    status: status,
    reviewReason: reviewReason,
    version: version,
    archived: archived,
  );
}

/// A picture of a product; the API also makes a 400 px [thumbnailUrl].
class ProductImageModel {
  const ProductImageModel({
    required this.id,
    required this.url,
    this.thumbnailUrl,
  });

  factory ProductImageModel.fromJson(Map<String, dynamic> json) =>
      ProductImageModel(
        id: (json['id'] as num).toInt(),
        url: json['url'] as String,
        thumbnailUrl: json['thumbnail_url'] as String?,
      );

  final int id;
  final String url;
  final String? thumbnailUrl;
}

/// What the partner typed for a new product, or a product's new details
/// (POST and PUT store/shops/{shop}/products).
class ProductInputModel {
  const ProductInputModel({
    required this.name,
    required this.priceMinor,
    this.description,
    this.categoryId,
    this.tags = const [],
  });

  final String name;
  final int priceMinor;
  final String? description;
  final int? categoryId;
  final List<String> tags;

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'price_minor': priceMinor,
    'category_id': categoryId,
    'tags': tags,
  };
}

/// A kind of product, e.g. "Laptops" (GET categories).
class ProductCategoryModel {
  const ProductCategoryModel({required this.id, required this.name});

  factory ProductCategoryModel.fromJson(Map<String, dynamic> json) =>
      ProductCategoryModel(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String? ?? '',
      );

  final int id;
  final String name;
}
