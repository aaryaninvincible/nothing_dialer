enum CallStatus {
  idle,
  ringing,
  dialing,
  connecting,
  active,
  holding,
  disconnected;

  static CallStatus fromString(String state) {
    switch (state.toUpperCase()) {
      case 'RINGING':
        return CallStatus.ringing;
      case 'DIALING':
        return CallStatus.dialing;
      case 'CONNECTING':
        return CallStatus.connecting;
      case 'ACTIVE':
        return CallStatus.active;
      case 'HOLDING':
        return CallStatus.holding;
      case 'DISCONNECTED':
        return CallStatus.disconnected;
      default:
        return CallStatus.idle;
    }
  }

  bool get isInCall => this == CallStatus.active || this == CallStatus.holding;
  bool get isIncoming => this == CallStatus.ringing;
  bool get isOutgoing => this == CallStatus.dialing || this == CallStatus.connecting;
}

class CallInfo {
  final String number;
  final String callerName;
  final CallStatus status;
  final bool isMuted;
  final bool isSpeaker;
  final bool isHolding;
  final int connectTimeMillis;
  final int simSlot;

  const CallInfo({
    this.number = '',
    this.callerName = '',
    this.status = CallStatus.idle,
    this.isMuted = false,
    this.isSpeaker = false,
    this.isHolding = false,
    this.connectTimeMillis = 0,
    this.simSlot = 0,
  });

  CallInfo copyWith({
    String? number,
    String? callerName,
    CallStatus? status,
    bool? isMuted,
    bool? isSpeaker,
    bool? isHolding,
    int? connectTimeMillis,
    int? simSlot,
  }) {
    return CallInfo(
      number: number ?? this.number,
      callerName: callerName ?? this.callerName,
      status: status ?? this.status,
      isMuted: isMuted ?? this.isMuted,
      isSpeaker: isSpeaker ?? this.isSpeaker,
      isHolding: isHolding ?? this.isHolding,
      connectTimeMillis: connectTimeMillis ?? this.connectTimeMillis,
      simSlot: simSlot ?? this.simSlot,
    );
  }

  factory CallInfo.fromMap(Map<dynamic, dynamic> map) {
    return CallInfo(
      number: map['number'] as String? ?? '',
      callerName: map['callerName'] as String? ?? '',
      status: CallStatus.fromString(map['state'] as String? ?? ''),
      isMuted: map['isMuted'] as bool? ?? false,
      isSpeaker: map['isSpeaker'] as bool? ?? false,
      isHolding: map['isHolding'] as bool? ?? false,
      connectTimeMillis: (map['connectTimeMillis'] as num?)?.toInt() ?? 0,
      simSlot: (map['simSlot'] as num?)?.toInt() ?? 0,
    );
  }
}
