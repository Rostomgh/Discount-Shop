/// The store details the partner can change (PUT store/shops/{shop}).
/// A null optional field clears it on the server.
class ShopUpdateModel {
  const ShopUpdateModel({
    required this.name,
    this.description,
    this.businessCategoryId,
    this.publicPhone,
    this.publicEmail,
    this.website,
  });

  final String name;
  final String? description;

  /// Left out of the request when null, so the category stays as it is.
  final int? businessCategoryId;

  /// 0XXXXXXXXX or +213XXXXXXXXX (see normalizePhone).
  final String? publicPhone;
  final String? publicEmail;

  /// With http:// or https://.
  final String? website;

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    if (businessCategoryId != null) 'business_category_id': businessCategoryId,
    'public_phone': publicPhone,
    'public_email': publicEmail,
    'website': website,
  };
}
