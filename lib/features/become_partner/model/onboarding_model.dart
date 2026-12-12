import 'store_application_model.dart';

/// Where an account without a store stands (GET store/onboarding): it can
/// open its own store (a business application) or work at a store that
/// adds its email to the staff.
class OnboardingModel {
  const OnboardingModel({
    required this.hasStoreAccess,
    this.staffAssigned = false,
    this.profileComplete = true,
    this.application,
  });

  factory OnboardingModel.fromJson(Map<String, dynamic> json) {
    final application = json['latest_application'];
    return OnboardingModel(
      hasStoreAccess: json['has_store_access'] == true,
      staffAssigned: json['staff_status'] == 'assigned',
      profileComplete: json['profile_complete'] != false,
      application: application is Map<String, dynamic>
          ? StoreApplicationModel.fromJson(application)
          : null,
    );
  }

  /// The account owns, or works at, an active store: the app can open it.
  final bool hasStoreAccess;

  /// A store added the account to its staff.
  final bool staffAssigned;

  /// The account has the first name, last name and phone an application
  /// needs.
  final bool profileComplete;

  /// The latest business application, if any.
  final StoreApplicationModel? application;

  OnboardingModel withApplication(StoreApplicationModel application) =>
      OnboardingModel(
        hasStoreAccess: hasStoreAccess,
        staffAssigned: staffAssigned,
        profileComplete: profileComplete,
        application: application,
      );
}
