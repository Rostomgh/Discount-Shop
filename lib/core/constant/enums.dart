/// The tabs of the bottom navigation bar, in display order.
enum NavTab { home, history, scanner, profile }

/// What a discount (an "offer" in the API) gives the member.
enum DiscountType {
  /// A percentage of the whole purchase.
  percentage('percentage'),

  /// An amount off the whole purchase.
  fixed('fixed'),

  /// A percentage off one product.
  productPercentage('product_percentage'),

  /// An amount off each unit of one product.
  productFixed('product_fixed'),

  /// A lower price for one product.
  specialPrice('special_price'),

  /// Buy some units of a product, get more for free.
  buyGet('buy_get'),

  /// A price for a set of products (made outside the app).
  bundle('bundle'),

  /// A benefit the API doesn't compute, e.g. "a free coffee".
  descriptive('descriptive');

  const DiscountType(this.apiName);

  /// The name the API uses, e.g. "product_percentage".
  final String apiName;

  /// [name] as the API sends it; null for a type the app doesn't know.
  static DiscountType? fromApi(String? name) {
    for (final type in values) {
      if (type.apiName == name) return type;
    }
    return null;
  }

  /// About one product of the catalogue (an approved one).
  bool get needsProduct =>
      this == productPercentage ||
      this == productFixed ||
      this == specialPrice ||
      this == buyGet;

  /// Its value is a percentage (in hundredths of a percent for the API).
  bool get isPercent => this == percentage || this == productPercentage;

  /// Its value is an amount of money (in centimes for the API).
  bool get isAmount =>
      this == fixed || this == productFixed || this == specialPrice;
}

/// What a discount's card says about it, the most important first.
enum DiscountStatus {
  /// An administrator refused it; its review reason says why.
  rejected,

  /// An administrator stopped it.
  suspended,

  /// Its end date has passed.
  expired,

  /// Waiting for an administrator's approval.
  pending,

  /// Approved, but turned off by the partner.
  paused,

  /// Approved; it starts later.
  scheduled,

  /// Members can use it.
  live,
}

/// What the partner can do from a product's details.
enum ProductAction { addDiscount, edit, archive }
