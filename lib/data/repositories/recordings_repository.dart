import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:share_plus/share_plus.dart';
import '../local/app_database.dart';
import '../models/call_record_model.dart';

class RecordingsRepository {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioRecorder _audioRecorder = AudioRecorder();

  AudioPlayer get player => _audioPlayer;

  Future<List<CallRecordModel>> getRecordings({String searchQuery = '', String sortBy = 'newest'}) async {
    final db = await AppDatabase.instance;
    String orderBy = 'timestamp DESC';
    if (sortBy == 'oldest') {
      orderBy = 'timestamp ASC';
    } else if (sortBy == 'duration') {
      orderBy = 'durationSeconds DESC';
    } else if (sortBy == 'contact') {
      orderBy = 'contactName ASC, phoneNumber ASC';
    }

    final List<Map<String, dynamic>> maps = await db.query(
      'call_recordings',
      orderBy: orderBy,
    );

    var list = maps.map((m) => CallRecordModel.fromMap(m)).toList();
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      list = list.where((r) =>
        r.title.toLowerCase().contains(q) ||
        r.contactName.toLowerCase().contains(q) ||
        r.phoneNumber.contains(q)
      ).toList();
    }
    return list;
  }

  Future<bool> startRecordingCallNote(String contactName, String phoneNumber) async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final dir = await getApplicationDocumentsDirectory();
        final fileName = 'note_${DateTime.now().millisecondsSinceEpoch}.m4a';
        final path = p.join(dir.path, fileName);

        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: path,
        );
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<CallRecordModel?> stopRecordingCallNote(String contactName, String phoneNumber, int durationSeconds) async {
    try {
      final path = await _audioRecorder.stop();
      if (path != null) {
        final file = File(path);
        final size = await file.length();
        final model = CallRecordModel(
          title: 'Note with ${contactName.isNotEmpty ? contactName : phoneNumber}',
          contactName: contactName,
          phoneNumber: phoneNumber,
          filePath: path,
          durationSeconds: durationSeconds,
          timestamp: DateTime.now(),
          fileSize: size,
          isSystemRecording: false,
        );

        final db = await AppDatabase.instance;
        final id = await db.insert('call_recordings', model.toMap());
        return CallRecordModel(
          id: id,
          title: model.title,
          contactName: model.contactName,
          phoneNumber: model.phoneNumber,
          filePath: model.filePath,
          durationSeconds: model.durationSeconds,
          timestamp: model.timestamp,
          fileSize: model.fileSize,
          isSystemRecording: false,
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> importAudioRecording({
    required String filePath,
    required String fileName,
    String contactName = '',
    String phoneNumber = '',
  }) async {
    final file = File(filePath);
    final size = await file.length();
    final model = CallRecordModel(
      title: fileName,
      contactName: contactName,
      phoneNumber: phoneNumber,
      filePath: filePath,
      durationSeconds: 120, // default estimation until scanned
      timestamp: DateTime.now(),
      fileSize: size,
      isSystemRecording: false,
    );

    final db = await AppDatabase.instance;
    await db.insert('call_recordings', model.toMap());
  }

  Future<void> renameRecording(int id, String newTitle) async {
    final db = await AppDatabase.instance;
    await db.update('call_recordings', {'title': newTitle}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteRecording(int id, String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}

    final db = await AppDatabase.instance;
    await db.delete('call_recordings', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> shareRecording(String filePath) async {
    try {
      await Share.shareXFiles([XFile(filePath)], text: 'Call recording from Nothing Dialer');
    } catch (_) {}
  }

  void dispose() {
    _audioPlayer.dispose();
    _audioRecorder.dispose();
  }
}
