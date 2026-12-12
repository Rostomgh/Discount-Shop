import 'business_category_model.dart';

/// The partner's store (GET store/shops/{shop}).
class ShopModel {
  const ShopModel({
    required this.id,
    required this.name,
    required this.status,
    required this.setup,
    this.description,
    this.businessCategory,
    this.publicPhone,
    this.publicEmail,
    this.website,
    this.logo,
    this.images = const [],
    this.declaredBranchCount = 0,
  });

  /// [json] is the "data" object of the response.
  factory ShopModel.fromJson(Map<String, dynamic> json) {
    final category = json['business_category'];
    final logo = json['logo'];
    final images = json['images'];
    final setup = json['setup'];
    return ShopModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      status: json['status'] as String? ?? '',
      description: _text(json['description']),
      businessCategory: category is Map<String, dynamic>
          ? BusinessCategoryModel.fromJson(category)
          : null,
      publicPhone: _text(json['public_phone']),
      publicEmail: _text(json['public_email']),
      website: _text(json['website']),
      logo: logo is Map<String, dynamic> ? ShopImage.fromJson(logo) : null,
      images: images is List
          ? images
                .whereType<Map<String, dynamic>>()
                .map(ShopImage.fromJson)
                .toList()
          : const [],
      declaredBranchCount:
          (json['declared_branch_count'] as num?)?.toInt() ?? 0,
      setup: setup is Map<String, dynamic>
          ? ShopSetup.fromJson(setup)
          : const ShopSetup(),
    );
  }

  final int id;
  final String name;

  /// pending, active or suspended.
  final String status;
  final String? description;
  final BusinessCategoryModel? businessCategory;

  /// As the API saved it: +213XXXXXXXXX.
  final String? publicPhone;
  final String? publicEmail;
  final String? website;
  final ShopImage? logo;
  final List<ShopImage> images;

  /// Branches announced in the store's application.
  final int declaredBranchCount;
  final ShopSetup setup;

  bool get isActive => status == 'active';

  /// "PC Store - SBA" → "PS".
  String get initials => name
      .split(' ')
      .where((part) => part.isNotEmpty && part != '-')
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();

  ShopModel withLogo(ShopImage logo) => ShopModel(
    id: id,
    name: name,
    status: status,
    setup: setup,
    description: description,
    businessCategory: businessCategory,
    publicPhone: publicPhone,
    publicEmail: publicEmail,
    website: website,
    logo: logo,
    images: images,
    declaredBranchCount: declaredBranchCount,
  );

  /// Empty texts count as missing.
  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;
}

/// A picture of the store; the API also makes a small [thumbnailUrl].
class ShopImage {
  const ShopImage({required this.id, required this.url, this.thumbnailUrl});

  factory ShopImage.fromJson(Map<String, dynamic> json) => ShopImage(
    id: (json['id'] as num).toInt(),
    url: json['url'] as String,
    thumbnailUrl: json['thumbnail_url'] as String?,
  );

  final int id;
  final String url;
  final String? thumbnailUrl;
}

/// What the store still needs before members can find it.
class ShopSetup {
  const ShopSetup({
    this.profileComplete = false,
    this.hasActiveBranch = false,
    this.isPublic = false,
    this.missing = const [],
    this.firstBranch,
  });

  factory ShopSetup.fromJson(Map<String, dynamic> json) {
    final prefill = json['first_branch_prefill'];
    return ShopSetup(
      profileComplete: json['profile_complete'] == true,
      hasActiveBranch: json['has_active_branch'] == true,
      isPublic: json['is_public'] == true,
      missing:
          (json['missing'] as List?)?.whereType<String>().toList() ?? const [],
      firstBranch: prefill is Map<String, dynamic>
          ? BranchPrefill.fromJson(prefill)
          : null,
    );
  }

  final bool profileComplete;
  final bool hasActiveBranch;

  /// Members can see the store.
  final bool isPublic;

  /// Among name, business_category_id, public_phone and active_branch.
  final List<String> missing;

  /// What the store's application said about its first branch; null once
  /// the store has a branch.
  final BranchPrefill? firstBranch;

  /// Everything the API checks before showing a store to members.
  static const steps = [
    'name',
    'business_category_id',
    'public_phone',
    'active_branch',
  ];
}

/// The first branch as the store's application described it, to start the
/// "Add a branch" form with.
class BranchPrefill {
  const BranchPrefill({
    this.name,
    this.address,
    this.wilaya,
    this.latitude,
    this.longitude,
  });

  factory BranchPrefill.fromJson(Map<String, dynamic> json) => BranchPrefill(
    name: json['name'] as String?,
    address: json['address'] as String?,
    wilaya: json['wilaya'] as String?,
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
  );

  final String? name;
  final String? address;
  final String? wilaya;
  final double? latitude;
  final double? longitude;
}
