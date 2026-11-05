class CallRecordModel {
  final int? id;
  final String title;
  final String contactName;
  final String phoneNumber;
  final String filePath;
  final int durationSeconds;
  final DateTime timestamp;
  final int fileSize;
  final bool isSystemRecording;

  const CallRecordModel({
    this.id,
    required this.title,
    this.contactName = '',
    required this.phoneNumber,
    required this.filePath,
    this.durationSeconds = 0,
    required this.timestamp,
    this.fileSize = 0,
    this.isSystemRecording = false,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'contactName': contactName,
      'phoneNumber': phoneNumber,
      'filePath': filePath,
      'durationSeconds': durationSeconds,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'fileSize': fileSize,
      'isSystemRecording': isSystemRecording ? 1 : 0,
    };
  }

  factory CallRecordModel.fromMap(Map<String, dynamic> map) {
    return CallRecordModel(
      id: map['id'] as int?,
      title: map['title'] as String? ?? 'Recording',
      contactName: map['contactName'] as String? ?? '',
      phoneNumber: map['phoneNumber'] as String? ?? '',
      filePath: map['filePath'] as String? ?? '',
      durationSeconds: map['durationSeconds'] as int? ?? 0,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch),
      fileSize: map['fileSize'] as int? ?? 0,
      isSystemRecording: (map['isSystemRecording'] as int? ?? 0) == 1,
    );
  }
}
