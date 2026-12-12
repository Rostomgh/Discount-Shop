import '../../../core/constant/enums.dart';

/// A business application ("Open my own store") and its review, as
/// GET store/onboarding and POST store/applications send it.
class StoreApplicationModel {
  const StoreApplicationModel({
    required this.id,
    required this.status,
    this.reason,
    this.shopId,
  });

  factory StoreApplicationModel.fromJson(Map<String, dynamic> json) =>
      StoreApplicationModel(
        id: '${json['id']}',
        status:
            ApplicationStatus.values.asNameMap()[json['status']] ??
            ApplicationStatus.pending,
        reason: switch (json['reason'] ?? json['review_reason']) {
          final String reason when reason.trim().isNotEmpty => reason.trim(),
          _ => null,
        },
        shopId: (json['shop_id'] as num?)?.toInt(),
      );

  /// A UUID.
  final String id;
  final ApplicationStatus status;

  /// Why it was refused, as the reviewer wrote it.
  final String? reason;

  /// The store it created, once approved.
  final int? shopId;
}

/// What "Open my own store" sends (POST store/applications). The contact
/// details (name, email and phone) aren't part of it: the API takes the
/// account's own.
class ApplicationInputModel {
  const ApplicationInputModel({
    required this.companyName,
    required this.businessCategoryId,
    required this.branchCount,
    required this.address,
    this.latitude,
    this.longitude,
  });

  final String companyName;
  final int businessCategoryId;

  /// 1 to 1000.
  final int branchCount;

  /// Where the store is; it starts the form of its first branch.
  final String address;
  final double? latitude;
  final double? longitude;

  /// Sending the form accepts the terms: the form says so above its
  /// button.
  Map<String, dynamic> toJson() => {
    'company_name': companyName,
    'business_category_id': businessCategoryId,
    'branch_count': branchCount,
    'address': address,
    if (latitude != null && longitude != null) ...{
      'latitude': latitude,
      'longitude': longitude,
    },
    'terms_accepted': true,
  };
}
