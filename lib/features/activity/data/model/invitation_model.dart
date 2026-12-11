import 'package:flutter_ios_youbanliao2/core/storage/json_map.dart';
import 'package:flutter_ios_youbanliao2/features/activity/data/enum/invitation_status.dart';

/// 记录活动邀请及回应状态。
class Invitation {
  const Invitation({
    required this.id,
    required this.entry,
    required this.sender,
    required this.recipient,
    this.status = InvitationStatus.pending,
    this.createdAt,
  });

  factory Invitation.fromJson(Json json) => Invitation(
    id: json['id'] as String,
    entry: json['entry'] as String,
    sender: json['sender'] as String,
    recipient: json['recipient'] as String,
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    status:
        (InvitationStatus.fromValue(json['status'] as String?) ??
        (throw const FormatException('未知status编码'))),
  );

  final String id;
  final String entry;
  final String sender;
  final String recipient;
  final InvitationStatus status;
  final DateTime? createdAt;

  /// 更新邀请状态，保留稳定的邀请 ID 和主体。
  Invitation copyWith({InvitationStatus? status}) => Invitation(
    id: id,
    entry: entry,
    sender: sender,
    recipient: recipient,
    status: status ?? this.status,
    createdAt: createdAt,
  );

  Json toJson() => {
    'id': id,
    'entry': entry,
    'sender': sender,
    'recipient': recipient,
    'status': status.value,
    if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
  };
}
