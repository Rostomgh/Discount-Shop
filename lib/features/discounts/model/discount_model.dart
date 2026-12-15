import '../../../core/constant/enums.dart';
import '../../../core/extensions/bidi.dart';
import '../../../core/extensions/price.dart';

/// A discount the store gives to members: an "offer" for the API (GET
/// store/shops/{shop}/offers). New and edited discounts wait for an
/// administrator's approval before members can use them.
class DiscountModel {
  const DiscountModel({
    required this.id,
    required this.title,
    required this.type,
    required this.startsAt,
    required this.endsAt,
    this.typeName = '',
    this.conditions = '',
    this.value,
    this.productId,
    this.buyQuantity,
    this.freeQuantity,
    this.bundleItems = const [],
    this.couponRequired = false,
    this.minimumMinor = 0,
    this.capMinor,
    this.totalLimit,
    this.memberLimit,
    this.branchIds = const [],
    this.status = 'pending',
    this.reviewReason,
    this.coinCost,
    this.version = 1,
    this.pausedAt,
    this.withinSchedule = true,
    this.inputMode = 'purchase_total',
    this.rules = const {},
  });

  factory DiscountModel.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? '';
    final pausedAt = json['paused_at'];
    final items = json['bundle_items'] ?? json['items'];
    int? number(String key) => (json[key] as num?)?.toInt();
    return DiscountModel(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? '',
      conditions: json['conditions'] as String? ?? '',
      type: DiscountType.fromApi(typeName) ?? DiscountType.descriptive,
      typeName: typeName,
      value: number('value'),
      productId: number('product_id'),
      buyQuantity: number('buy_quantity'),
      freeQuantity: number('free_quantity'),
      bundleItems: items is List
          ? [
              for (final item in items.whereType<Map<String, dynamic>>())
                (
                  productId: (item['product_id'] as num).toInt(),
                  quantity: (item['quantity'] as num?)?.toInt() ?? 1,
                ),
            ]
          : const [],
      couponRequired: json['coupon_required'] == true,
      minimumMinor: number('minimum_minor') ?? 0,
      capMinor: number('cap_minor'),
      totalLimit: number('total_limit'),
      memberLimit: number('member_limit'),
      startsAt: _date(json['starts_at']) ?? DateTime.now(),
      endsAt: _date(json['ends_at']) ?? DateTime.now(),
      branchIds: _branchIds(json),
      status: json['status'] as String? ?? 'pending',
      reviewReason: json['review_reason'] as String?,
      coinCost: number('coin_cost'),
      version: number('version') ?? 1,
      pausedAt: pausedAt is String ? DateTime.tryParse(pausedAt) : null,
      withinSchedule: json['within_schedule'] != false,
      inputMode: json['input_mode'] as String? ?? 'purchase_total',
      rules: {
        for (final key in keptRules)
          if (json[key] != null) key: json[key],
      },
    );
  }

  /// Rules the app doesn't edit (schedules, quotas...). A change replaces
  /// the whole discount, so they are sent back as they were.
  static const keptRules = [
    'timezone',
    'weekly_windows',
    'blackout_dates',
    'branch_daily_limit',
    'member_period_limit',
    'member_period_hours',
    'cooldown_minutes',
  ];

  final int id;
  final String title;

  /// What the member must know, e.g. "On the whole bill".
  final String conditions;
  final DiscountType type;

  /// The type as the API sent it, e.g. "bundle".
  final String typeName;

  /// Hundredths of a percent for percentages (1500 is 15 %), centimes for
  /// amounts and special prices; null for descriptive discounts.
  final int? value;
  final int? productId;
  final int? buyQuantity;
  final int? freeQuantity;
  final List<({int productId, int quantity})> bundleItems;

  /// Members must give one of its coupon codes.
  final bool couponRequired;

  /// Smallest purchase it applies to, in centimes (0: none).
  final int minimumMinor;

  /// Largest discount it gives, in centimes.
  final int? capMinor;

  /// How many times it can be used, by everyone or by each member.
  final int? totalLimit;
  final int? memberLimit;
  final DateTime startsAt;
  final DateTime endsAt;

  /// The branches where it can be used.
  final List<int> branchIds;

  /// pending, approved, rejected or suspended.
  final String status;

  /// Why an administrator rejected or suspended it.
  final String? reviewReason;

  /// The coins taken from the member each time it is applied, set by an
  /// administrator when approving it; null until then. A change to what it
  /// gives clears it and sends it back for review.
  final int? coinCost;

  /// Sent back with a change, so changes made elsewhere aren't overwritten.
  final int version;

  /// Set while the partner has turned it off.
  final DateTime? pausedAt;

  /// Its weekly hours allow it right now.
  final bool withinSchedule;

  /// What redeeming it needs: "purchase_total" (the amount paid),
  /// "items" (the products bought) or "manual" (nothing computed).
  final String inputMode;

  /// See [keptRules].
  final Map<String, dynamic> rules;

  bool get isPaused => pausedAt != null;
  bool get isApproved => status == 'approved';
  bool get isExpired => !endsAt.isAfter(DateTime.now());
  bool get hasStarted => !startsAt.isAfter(DateTime.now());

  /// Members can use it now.
  bool get isLive => isApproved && !isPaused && hasStarted && !isExpired;

  /// The app can change it: every type but bundles, made elsewhere.
  bool get isEditable => type != DiscountType.bundle;

  /// 15.0 for 15 %; null when it isn't a percentage.
  double? get percent => type.isPercent && value != null ? value! / 100 : null;

  /// In dinars; null when it isn't an amount.
  double? get amount => type.isAmount && value != null
      ? value!.fromMinor
      : (type == DiscountType.bundle && value != null
            ? value!.fromMinor
            : null);

  /// Members may use it in the branch [branchId] right now.
  /// The API refuses it without a coin cost.
  bool usableAt(int branchId) =>
      isLive &&
      withinSchedule &&
      coinCost != null &&
      branchIds.contains(branchId);

  /// It is about the product [productId] (alone, or in a bundle).
  bool concerns(int productId) =>
      productId == this.productId ||
      bundleItems.any((item) => item.productId == productId);

  /// The price of one unit of a product costing [priceMinor] with this
  /// discount, in centimes; null when it doesn't lower a unit's price
  /// (e.g. a discount on the whole bill, or "buy 2, get 1").
  int? unitPriceMinor(int priceMinor) {
    final value = this.value;
    if (value == null) return null;
    final saving = switch (type) {
      DiscountType.productPercentage => (priceMinor * value / 10000).round(),
      DiscountType.productFixed => value,
      DiscountType.specialPrice => priceMinor - value,
      _ => null,
    };
    if (saving == null) return null;
    final capped = capMinor == null || saving <= capMinor! ? saving : capMinor!;
    return (priceMinor - capped).clamp(0, priceMinor);
  }

  /// What its card shows about it.
  DiscountStatus get displayStatus {
    if (status == 'rejected') return DiscountStatus.rejected;
    if (status == 'suspended') return DiscountStatus.suspended;
    if (isExpired) return DiscountStatus.expired;
    if (!isApproved) return DiscountStatus.pending;
    if (isPaused) return DiscountStatus.paused;
    if (!hasStarted) return DiscountStatus.scheduled;
    return DiscountStatus.live;
  }

  /// What the member gets, in short: "-15%", "-500 DA", "1 200 DA" (a
  /// special or bundle price), "2+1"; empty for descriptive discounts.
  /// [currency] is the app's currency text.
  String valueLabel(String currency) {
    final value = this.value;
    return switch (type) {
      DiscountType.percentage || DiscountType.productPercentage =>
        value == null ? '' : '-${percentText(value)}%'.ltrIsolated,
      DiscountType.fixed || DiscountType.productFixed =>
        value == null ? '' : '${(-value.fromMinor).asPrice} $currency',
      DiscountType.specialPrice || DiscountType.bundle =>
        value == null ? '' : '${value.fromMinor.asPrice} $currency',
      DiscountType.buyGet =>
        '${buyQuantity ?? 1}+${freeQuantity ?? 1}'.ltrIsolated,
      DiscountType.descriptive => '',
    };
  }

  /// 1500 (hundredths of a percent) -> "15"; 1250 -> "12.5".
  static String percentText(int value) {
    if (value % 100 == 0) return '${value ~/ 100}';
    return (value / 100)
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  DiscountModel copyWith({DateTime? Function()? pausedAt, int? version}) =>
      DiscountModel(
        id: id,
        title: title,
        conditions: conditions,
        type: type,
        typeName: typeName,
        value: value,
        productId: productId,
        buyQuantity: buyQuantity,
        freeQuantity: freeQuantity,
        bundleItems: bundleItems,
        couponRequired: couponRequired,
        minimumMinor: minimumMinor,
        capMinor: capMinor,
        totalLimit: totalLimit,
        memberLimit: memberLimit,
        startsAt: startsAt,
        endsAt: endsAt,
        branchIds: branchIds,
        status: status,
        reviewReason: reviewReason,
        coinCost: coinCost,
        version: version ?? this.version,
        pausedAt: pausedAt == null ? this.pausedAt : pausedAt(),
        withinSchedule: withinSchedule,
        inputMode: inputMode,
        rules: rules,
      );

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;

  /// "branch_ids" for the store's view, else the "branches" objects.
  static List<int> _branchIds(Map<String, dynamic> json) {
    final ids = json['branch_ids'];
    if (ids is List) return ids.whereType<num>().map((n) => n.toInt()).toList();
    final branches = json['branches'];
    if (branches is List) {
      return [
        for (final branch in branches.whereType<Map<String, dynamic>>())
          if (branch['id'] case final num id) id.toInt(),
      ];
    }
    return const [];
  }
}

/// A new discount, or a discount's new definition (POST and PUT
/// store/shops/{shop}/offers). Money is in centimes, percentages in
/// hundredths of a percent.
class DiscountInputModel {
  const DiscountInputModel({
    required this.title,
    required this.conditions,
    required this.type,
    required this.startsAt,
    required this.endsAt,
    required this.branchIds,
    this.value,
    this.productId,
    this.buyQuantity,
    this.freeQuantity,
    this.couponRequired = false,
    this.minimumMinor = 0,
    this.capMinor,
    this.totalLimit,
    this.memberLimit,
    this.rules = const {},
  });

  final String title;
  final String conditions;
  final DiscountType type;
  final DateTime startsAt;
  final DateTime endsAt;
  final List<int> branchIds;
  final int? value;
  final int? productId;
  final int? buyQuantity;
  final int? freeQuantity;
  final bool couponRequired;
  final int minimumMinor;
  final int? capMinor;
  final int? totalLimit;
  final int? memberLimit;

  /// See [DiscountModel.keptRules].
  final Map<String, dynamic> rules;

  /// Saving this over the approved discount [old] sends it back for review
  /// and clears its coin cost, as the API does when what members get
  /// changes: its type, value, minimum, cap, product, quantities or coupon
  /// requirement (or, for a descriptive one, its text). Other changes go
  /// live at once.
  bool changesBenefitOf(DiscountModel old) {
    if (type != old.type ||
        couponRequired != old.couponRequired ||
        minimumMinor != old.minimumMinor) {
      return true;
    }
    if (type == DiscountType.descriptive) {
      return title != old.title || conditions != old.conditions;
    }
    if (capMinor != old.capMinor) return true;
    if (type != DiscountType.buyGet && value != old.value) return true;
    if (type.needsProduct && productId != old.productId) return true;
    return type == DiscountType.buyGet &&
        (buyQuantity != old.buyQuantity || freeQuantity != old.freeQuantity);
  }

  /// Only the fields the type allows: the API refuses the others.
  Map<String, dynamic> toJson() => {
    ...rules,
    'title': title,
    'conditions': conditions,
    'type': type.apiName,
    if (type != DiscountType.buyGet && type != DiscountType.descriptive)
      'value': value,
    if (type.needsProduct) 'product_id': productId,
    if (type == DiscountType.buyGet) ...{
      'buy_quantity': buyQuantity,
      'free_quantity': freeQuantity,
    },
    'coupon_required': couponRequired,
    'minimum_minor': minimumMinor,
    if (type != DiscountType.descriptive) 'cap_minor': capMinor,
    'total_limit': totalLimit,
    'member_limit': memberLimit,
    'starts_at': startsAt.toUtc().toIso8601String(),
    'ends_at': endsAt.toUtc().toIso8601String(),
    'branch_ids': branchIds,
  };
}

/// A coupon code of a discount that needs one (GET
/// store/shops/{shop}/offers/{offer}/coupons).
class CouponModel {
  const CouponModel({
    required this.id,
    required this.code,
    this.maxUses = 1,
    this.usedCount = 0,
    this.active = true,
    this.version = 1,
  });

  factory CouponModel.fromJson(Map<String, dynamic> json) => CouponModel(
    id: (json['id'] as num).toInt(),
    code: json['code'] as String? ?? '',
    maxUses: (json['max_uses'] as num?)?.toInt() ?? 1,
    usedCount: (json['used_count'] as num?)?.toInt() ?? 0,
    active: json['active'] != false,
    version: (json['version'] as num?)?.toInt() ?? 1,
  );

  final int id;

  /// E.g. "CP-1A2B3C..." or a code the partner chose, like "SUMMER-2026".
  final String code;
  final int maxUses;
  final int usedCount;

  /// Turned-off codes are kept but can't be used.
  final bool active;
  final int version;

  int get remainingUses => (maxUses - usedCount).clamp(0, maxUses);
}
