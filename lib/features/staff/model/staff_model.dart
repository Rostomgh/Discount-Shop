import '../../../core/constant/enums.dart';

/// A person who works in the store and what they may do there, in which
/// branches (one item of GET store/shops/{shop}/staff).
class StaffModel {
  const StaffModel({
    required this.userId,
    required this.name,
    required this.email,
    required this.status,
    this.permissions = const [],
    this.branchIds = const [],
  });

  factory StaffModel.fromJson(Map<String, dynamic> json) {
    final user = switch (json['user']) {
      final Map<String, dynamic> user => user,
      _ => const <String, dynamic>{},
    };
    return StaffModel(
      userId: ((json['user_id'] ?? user['id']) as num).toInt(),
      name: '${user['name'] ?? ''}'.trim(),
      email: '${user['email'] ?? ''}'.trim(),
      status:
          StaffStatus.values.asNameMap()[json['status']] ??
          (json['active'] == true ? StaffStatus.active : StaffStatus.pending),
      permissions:
          (json['permissions'] as List?)?.whereType<String>().toList() ??
          const [],
      branchIds:
          (json['branch_ids'] as List?)
              ?.map((id) => id is num ? id.toInt() : int.tryParse('$id'))
              .whereType<int>()
              .toList() ??
          const [],
    );
  }

  /// Their account's id: the staff calls use it.
  final int userId;

  /// As the owner typed it when adding them.
  final String name;
  final String email;
  final StaffStatus status;

  /// E.g. redeem, view_history (see StoreAccessModel.allPermissions).
  final List<String> permissions;

  /// The branches they work in.
  final List<int> branchIds;

  StaffModel withStatus(StaffStatus status) => StaffModel(
    userId: userId,
    name: name,
    email: email,
    status: status,
    permissions: permissions,
    branchIds: branchIds,
  );

  /// "Amina Benali" → "AB"; the email's first letter without a name.
  String get initials => (name.isEmpty ? email : name)
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(name.isEmpty ? 1 : 2)
      .map((part) => part[0].toUpperCase())
      .join();
}

/// What the staff form sends: who to add (only when adding: the API keeps
/// the name and email afterwards), what they may do, and where.
class StaffInputModel {
  const StaffInputModel({
    this.name,
    this.email,
    required this.permissions,
    required this.branchIds,
  });

  final String? name;
  final String? email;
  final List<String> permissions;
  final List<int> branchIds;

  Map<String, dynamic> toJson() => {
    'name': ?name,
    'email': ?email,
    'permissions': permissions,
    'branch_ids': branchIds,
  };
}
