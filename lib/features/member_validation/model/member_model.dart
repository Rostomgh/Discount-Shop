/// A member whose card was checked (POST store/cards/verify): their
/// membership is paid. Checking doesn't use the card's code: applying a
/// discount does.
class MemberModel {
  const MemberModel({
    required this.number,
    required this.name,
    this.state = 'active',
    this.expiresAt,
  });

  factory MemberModel.fromJson(Map<String, dynamic> json) {
    final expiresAt = json['expires_at'];
    return MemberModel(
      number: json['number'] as String? ?? '',
      name: json['name'] as String? ?? '',
      state: json['state'] as String? ?? 'active',
      expiresAt: expiresAt is String
          ? DateTime.tryParse(expiresAt)?.toLocal()
          : null,
    );
  }

  /// The card's 12 digits.
  final String number;
  final String name;

  /// active, expiring_soon or grace (a few days after the end date).
  final String state;

  /// When the membership ends.
  final DateTime? expiresAt;

  /// "Soundous Bel" → "SB".
  String get initials => name
      .split(' ')
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();
}
