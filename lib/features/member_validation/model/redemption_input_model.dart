import 'dart:convert';
import 'dart:math';

import '../../../core/constant/enums.dart';
import '../../discounts/model/discount_model.dart';

/// What the partner says about the purchase a discount is applied to: its
/// amount, or the products bought, and the member's coupon code.
class RedemptionInputModel {
  const RedemptionInputModel({
    this.purchaseMinor,
    this.items = const {},
    this.couponCode,
  });

  /// The purchase amount in centimes, for a discount on the whole purchase.
  final int? purchaseMinor;

  /// Product id → quantity, for a discount about products.
  final Map<int, int> items;
  final String? couponCode;

  Map<String, dynamic> toJson() => {
    'purchase_minor': ?purchaseMinor,
    if (items.isNotEmpty)
      'items': [
        for (final MapEntry(:key, :value) in items.entries)
          {'product_id': key, 'quantity': value},
      ],
    'coupon_code': ?couponCode,
  };

  /// The same text for the same purchase.
  String get fingerprint => jsonEncode(toJson());

  /// The purchase amount: the one given, else the products' prices
  /// ([prices]: product id → price in centimes); null if a price is
  /// unknown.
  int? purchaseTotal(Map<int, int> prices) {
    if (purchaseMinor != null) return purchaseMinor;
    if (items.isEmpty) return null;
    var total = 0;
    for (final MapEntry(key: id, value: quantity) in items.entries) {
      final price = prices[id];
      if (price == null) return null;
      total += price * quantity;
    }
    return total;
  }

  /// What [offer] should take off, computed like the API does; null when it
  /// can't be known here (a descriptive discount, an unknown price).
  int? estimateDiscount(DiscountModel offer, Map<int, int> prices) {
    final total = purchaseTotal(prices);
    if (total == null || total <= 0) return null;
    final value = offer.value ?? 0;

    int? discount;
    switch (offer.type) {
      case DiscountType.percentage || DiscountType.fixed:
        discount = _amountDiscount(offer, total, 1);
      case DiscountType.productPercentage ||
          DiscountType.productFixed ||
          DiscountType.specialPrice:
        final price = prices[offer.productId];
        final quantity = items[offer.productId];
        if (price == null || quantity == null) return null;
        discount = _amountDiscount(offer, price, quantity);
      case DiscountType.buyGet:
        final price = prices[offer.productId];
        final quantity = items[offer.productId];
        final buy = offer.buyQuantity ?? 0;
        final free = offer.freeQuantity ?? 0;
        if (price == null || quantity == null || buy + free <= 0) return null;
        discount = quantity ~/ (buy + free) * free * price;
      case DiscountType.bundle:
        var bundles = 1 << 31;
        var base = 0;
        for (final item in offer.bundleItems) {
          final price = prices[item.productId];
          final quantity = items[item.productId];
          if (price == null || quantity == null || item.quantity <= 0) {
            return null;
          }
          bundles = min(bundles, quantity ~/ item.quantity);
          base += price * item.quantity;
        }
        if (offer.bundleItems.isEmpty) return null;
        discount = max(0, base - value) * bundles;
      case DiscountType.descriptive:
        return null;
    }
    if (discount == null) return null;
    return [total, discount, offer.capMinor ?? discount].reduce(min);
  }

  static int? _amountDiscount(
    DiscountModel offer,
    int unitPrice,
    int quantity,
  ) {
    final total = unitPrice * quantity;
    final value = offer.value ?? 0;
    final discount = switch (offer.type) {
      DiscountType.percentage ||
      DiscountType.productPercentage => total * value ~/ 10000,
      DiscountType.fixed => value,
      DiscountType.productFixed => min(unitPrice, value) * quantity,
      DiscountType.specialPrice => max(0, unitPrice - value) * quantity,
      _ => null,
    };
    if (discount == null) return null;
    return [total, discount, offer.capMinor ?? discount].reduce(min);
  }
}
