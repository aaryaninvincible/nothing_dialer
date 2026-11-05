enum CallLogType {
  incoming,
  outgoing,
  missed,
  rejected;

  static CallLogType fromString(String type) {
    switch (type.toLowerCase()) {
      case 'incoming':
        return CallLogType.incoming;
      case 'outgoing':
        return CallLogType.outgoing;
      case 'missed':
        return CallLogType.missed;
      case 'rejected':
        return CallLogType.rejected;
      default:
        return CallLogType.outgoing;
    }
  }

  String get label {
    switch (this) {
      case CallLogType.incoming:
        return 'Incoming';
      case CallLogType.outgoing:
        return 'Outgoing';
      case CallLogType.missed:
        return 'Missed';
      case CallLogType.rejected:
        return 'Rejected';
    }
  }
}

class CallLogModel {
  final int? id;
  final String phoneNumber;
  final String contactName;
  final CallLogType type;
  final DateTime timestamp;
  final int durationSeconds;
  final int simSlot;

  const CallLogModel({
    this.id,
    required this.phoneNumber,
    this.contactName = '',
    required this.type,
    required this.timestamp,
    this.durationSeconds = 0,
    this.simSlot = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'phoneNumber': phoneNumber,
      'contactName': contactName,
      'type': type.name,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'durationSeconds': durationSeconds,
      'simSlot': simSlot,
    };
  }

  factory CallLogModel.fromMap(Map<String, dynamic> map) {
    return CallLogModel(
      id: map['id'] as int?,
      phoneNumber: map['phoneNumber'] as String? ?? '',
      contactName: map['contactName'] as String? ?? '',
      type: CallLogType.fromString(map['type'] as String? ?? 'outgoing'),
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch),
      durationSeconds: map['durationSeconds'] as int? ?? 0,
      simSlot: map['simSlot'] as int? ?? 0,
    );
  }
}
