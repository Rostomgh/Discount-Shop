import '../../../core/constant/enums.dart';

/// A message the account sent to the support team, with the team's
/// [reply] once it's answered.
class SupportRequestModel {
  const SupportRequestModel({
    required this.id,
    required this.topic,
    required this.message,
    this.status = SupportStatus.open,
    this.reply,
    this.resolvedAt,
    required this.createdAt,
  });

  factory SupportRequestModel.fromJson(Map<String, dynamic> json) {
    DateTime? date(Object? value) =>
        value is String ? DateTime.tryParse(value)?.toLocal() : null;
    final reply = json['reply'];
    return SupportRequestModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      topic: json['topic'] as String? ?? '',
      message: json['message'] as String? ?? '',
      status: json['status'] == 'resolved'
          ? SupportStatus.resolved
          : SupportStatus.open,
      reply: reply is String && reply.trim().isNotEmpty ? reply.trim() : null,
      resolvedAt: date(json['resolved_at']),
      createdAt: date(json['created_at']) ?? DateTime.now(),
    );
  }

  final int id;

  /// The subject.
  final String topic;
  final String message;
  final SupportStatus status;
  final String? reply;
  final DateTime? resolvedAt;
  final DateTime createdAt;
}

/// A new message to the support team, as the form sends it.
class SupportRequestInputModel {
  const SupportRequestInputModel({required this.topic, required this.message});

  final String topic;
  final String message;

  Map<String, dynamic> toJson() => {'topic': topic, 'message': message};

  @override
  bool operator ==(Object other) =>
      other is SupportRequestInputModel &&
      other.topic == topic &&
      other.message == message;

  @override
  int get hashCode => Object.hash(topic, message);
}
