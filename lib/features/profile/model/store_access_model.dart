/// A store the partner owns or works at, and what they may do there
/// (one item of GET store/context).
class StoreAccessModel {
  const StoreAccessModel({
    required this.shopId,
    required this.owner,
    this.permissions = const [],
  });

  factory StoreAccessModel.fromJson(Map<String, dynamic> json) =>
      StoreAccessModel(
        shopId: (json['id'] as num).toInt(),
        owner: json['owner'] == true,
        permissions:
            (json['permissions'] as List?)?.whereType<String>().toList() ??
            const [],
      );

  final int shopId;
  final bool owner;

  /// E.g. manage_profile, manage_products, redeem... Empty while the store
  /// isn't active.
  final List<String> permissions;

  /// May change the store's details and logo.
  bool get canEditProfile => permissions.contains('manage_profile');

  bool get canManageProducts => permissions.contains('manage_products');

  /// May create, change and pause discounts and their coupons.
  bool get canManageOffers => permissions.contains('manage_offers');
  bool get canManageBranches => permissions.contains('manage_branches');

  /// May check member cards and apply offers.
  bool get canRedeem => permissions.contains('redeem');
  bool get canViewHistory => permissions.contains('view_history');
  bool get canCancelRedemptions => permissions.contains('cancel_redemptions');
}
