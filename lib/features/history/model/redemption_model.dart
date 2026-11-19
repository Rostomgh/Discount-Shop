import '../../../core/constant/constant.dart';

/// A discount applied to a member's purchase (POST store/redemptions, GET
/// store/shops/{shop}/redemptions). The member stays anonymous: the API
/// sends no name.
class RedemptionModel {
  const RedemptionModel({
    required this.id,
    required this.branchId,
    required this.offerId,
    required this.offerTitle,
    required this.createdAt,
    this.offerType,
    this.purchaseMinor,
    this.discountMinor,
    this.status = 'completed',
    this.cancelledAt,
    this.cancellationReason,
    this.couponCode,
    this.lines = const [],
  });

  factory RedemptionModel.fromJson(Map<String, dynamic> json) {
    final snapshot = json['offer_snapshot'];
    final offer = snapshot is Map ? snapshot : const {};
    final lines = json['lines'];
    return RedemptionModel(
      id: json['id'].toString(),
      branchId: (json['branch_id'] as num?)?.toInt() ?? 0,
      offerId: (json['offer_id'] as num?)?.toInt() ?? 0,
      offerTitle: _text(offer['title']) ?? '',
      offerType: offer['type'] as String?,
      purchaseMinor: (json['purchase_minor'] as num?)?.toInt(),
      discountMinor: (json['discount_minor'] as num?)?.toInt(),
      status: json['status'] as String? ?? 'completed',
      createdAt: _date(json['created_at']) ?? DateTime.now(),
      cancelledAt: _date(json['cancelled_at']),
      cancellationReason: json['cancellation_reason'] as String?,
      couponCode: json['coupon_code'] as String?,
      lines: lines is List
          ? lines
                .whereType<Map<String, dynamic>>()
                .map(RedemptionLineModel.fromJson)
                .toList()
          : const [],
    );
  }

  /// A UUID.
  final String id;
  final int branchId;
  final int offerId;

  /// The discount's title when it was applied.
  final String offerTitle;

  /// E.g. "percentage" (see DiscountType.apiName).
  final String? offerType;

  /// What the purchase cost before the discount, in centimes; null when it
  /// wasn't given (a descriptive discount).
  final int? purchaseMinor;

  /// What the discount took off, in centimes; null for a descriptive
  /// discount (e.g. "a free coffee").
  final int? discountMinor;

  /// completed or cancelled.
  final String status;
  final DateTime createdAt;
  final DateTime? cancelledAt;
  final String? cancellationReason;
  final String? couponCode;

  /// The products bought, for a discount about products.
  final List<RedemptionLineModel> lines;

  bool get isCancelled => status == 'cancelled';

  /// What the member paid, in centimes, when known.
  int? get paidMinor => purchaseMinor == null
      ? null
      : (purchaseMinor! - (discountMinor ?? 0)).clamp(0, purchaseMinor!);

  /// It can still be cancelled (a short while after it was applied).
  bool get isCancellable =>
      !isCancelled &&
      DateTime.now().isBefore(createdAt.add(AppConstants.cancelWindow));

  RedemptionModel copyWith({
    String? status,
    DateTime? cancelledAt,
    String? cancellationReason,
  }) => RedemptionModel(
    id: id,
    branchId: branchId,
    offerId: offerId,
    offerTitle: offerTitle,
    offerType: offerType,
    purchaseMinor: purchaseMinor,
    discountMinor: discountMinor,
    status: status ?? this.status,
    createdAt: createdAt,
    cancelledAt: cancelledAt ?? this.cancelledAt,
    cancellationReason: cancellationReason ?? this.cancellationReason,
    couponCode: couponCode,
    lines: lines,
  );

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;

  /// A text, or a text in several languages ({"fr": "...", "en": "..."}):
  /// then the first one.
  static String? _text(Object? value) => switch (value) {
    final String text => text,
    final Map<dynamic, dynamic> texts =>
      texts.values.whereType<String>().firstOrNull,
    _ => null,
  };
}

/// One product of a purchase, with its price at the time.
class RedemptionLineModel {
  const RedemptionLineModel({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPriceMinor,
    required this.lineTotalMinor,
  });

  factory RedemptionLineModel.fromJson(Map<String, dynamic> json) =>
      RedemptionLineModel(
        productId: (json['product_id'] as num?)?.toInt() ?? 0,
        productName: RedemptionModel._text(json['product_name']) ?? '',
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        unitPriceMinor: (json['unit_price_minor'] as num?)?.toInt() ?? 0,
        lineTotalMinor: (json['line_total_minor'] as num?)?.toInt() ?? 0,
      );

  final int productId;
  final String productName;
  final int quantity;
  final int unitPriceMinor;
  final int lineTotalMinor;
}
