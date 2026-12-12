/// One of the store's branches (GET store/shops/{shop}/branches).
class BranchModel {
  const BranchModel({
    required this.id,
    required this.name,
    this.address = '',
    this.wilaya = '',
    this.latitude,
    this.longitude,
    this.active = true,
  });

  factory BranchModel.fromJson(Map<String, dynamic> json) {
    return BranchModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      wilaya: json['wilaya'] as String? ?? '',
      latitude: _coordinate(json['latitude']),
      longitude: _coordinate(json['longitude']),
      active: json['active'] != false,
    );
  }

  final int id;
  final String name;
  final String address;

  /// The province, e.g. "Sidi Bel Abbès".
  final String wilaya;
  final double? latitude;
  final double? longitude;

  /// Inactive branches can't check cards or redeem offers.
  final bool active;

  /// "Rue Larbi Ben M'hidi, Sidi Bel Abbès" (what is known of it).
  String get place =>
      [address, wilaya].where((part) => part.trim().isNotEmpty).join(', ');

  /// The API sends the coordinates as text ("35.1899000").
  static double? _coordinate(Object? value) => switch (value) {
    final num number => number.toDouble(),
    final String text => double.tryParse(text),
    _ => null,
  };
}

/// A new branch, or a branch's new details (POST and PUT
/// store/shops/{shop}/branches).
class BranchInputModel {
  const BranchInputModel({
    required this.name,
    required this.address,
    required this.wilaya,
    required this.latitude,
    required this.longitude,
    this.active = true,
  });

  final String name;
  final String address;
  final String wilaya;
  final double latitude;
  final double longitude;
  final bool active;

  Map<String, dynamic> toJson() => {
    'name': name,
    'address': address,
    'wilaya': wilaya,
    'latitude': latitude,
    'longitude': longitude,
    'active': active,
  };
}
