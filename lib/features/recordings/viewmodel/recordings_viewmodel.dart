import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/platform/telecom_bridge.dart';
import '../../../core/providers/app_providers.dart';
import '../../../data/models/call_record_model.dart';
import '../../../data/repositories/recordings_repository.dart';

class RecordingsState {
  final List<CallRecordModel> recordings;
  final bool isLoading;
  final String searchQuery;
  final String sortBy;
  final CallRecordModel? currentPlaying;
  final PlayerState playerState;
  final Duration position;
  final Duration duration;
  final double playbackSpeed;
  final bool isRecordingNote;
  final int recordingDurationSeconds;
  final Map<String, dynamic> limitationsReport;

  const RecordingsState({
    this.recordings = const [],
    this.isLoading = false,
    this.searchQuery = '',
    this.sortBy = 'newest',
    this.currentPlaying,
    this.playerState = PlayerState.stopped,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.playbackSpeed = 1.0,
    this.isRecordingNote = false,
    this.recordingDurationSeconds = 0,
    this.limitationsReport = const {},
  });

  bool get isPlaying => playerState == PlayerState.playing;

  RecordingsState copyWith({
    List<CallRecordModel>? recordings,
    bool? isLoading,
    String? searchQuery,
    String? sortBy,
    CallRecordModel? currentPlaying,
    bool clearCurrentPlaying = false,
    PlayerState? playerState,
    Duration? position,
    Duration? duration,
    double? playbackSpeed,
    bool? isRecordingNote,
    int? recordingDurationSeconds,
    Map<String, dynamic>? limitationsReport,
  }) {
    return RecordingsState(
      recordings: recordings ?? this.recordings,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      sortBy: sortBy ?? this.sortBy,
      currentPlaying: clearCurrentPlaying ? null : (currentPlaying ?? this.currentPlaying),
      playerState: playerState ?? this.playerState,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      isRecordingNote: isRecordingNote ?? this.isRecordingNote,
      recordingDurationSeconds: recordingDurationSeconds ?? this.recordingDurationSeconds,
      limitationsReport: limitationsReport ?? this.limitationsReport,
    );
  }
}

class RecordingsViewModel extends StateNotifier<RecordingsState> {
  final RecordingsRepository _repo;
  StreamSubscription? _posSub;
  StreamSubscription? _durSub;
  StreamSubscription? _stateSub;
  Timer? _noteTimer;

  RecordingsViewModel(this._repo) : super(const RecordingsState(isLoading: true)) {
    _init();
  }

  void _init() async {
    final report = await TelecomBridge.getCallRecordingSupport();
    state = state.copyWith(limitationsReport: report);

    _posSub = _repo.player.onPositionChanged.listen((pos) {
      state = state.copyWith(position: pos);
    });

    _durSub = _repo.player.onDurationChanged.listen((dur) {
      state = state.copyWith(duration: dur);
    });

    _stateSub = _repo.player.onPlayerStateChanged.listen((pState) {
      state = state.copyWith(playerState: pState);
      if (pState == PlayerState.completed) {
        state = state.copyWith(position: Duration.zero);
      }
    });

    await loadRecordings();
  }

  Future<void> loadRecordings() async {
    state = state.copyWith(isLoading: true);
    final list = await _repo.getRecordings(
      searchQuery: state.searchQuery,
      sortBy: state.sortBy,
    );
    state = state.copyWith(recordings: list, isLoading: false);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    loadRecordings();
  }

  void setSortBy(String sortBy) {
    state = state.copyWith(sortBy: sortBy);
    loadRecordings();
  }

  Future<void> playRecording(CallRecordModel recording) async {
    if (state.currentPlaying?.id == recording.id && state.isPlaying) {
      await _repo.player.pause();
    } else if (state.currentPlaying?.id == recording.id && !state.isPlaying) {
      await _repo.player.resume();
    } else {
      await _repo.player.stop();
      state = state.copyWith(
        currentPlaying: recording,
        position: Duration.zero,
        playbackSpeed: 1.0,
      );
      await _repo.player.setSourceDeviceFile(recording.filePath);
      await _repo.player.resume();
    }
  }

  Future<void> pausePlayback() async {
    await _repo.player.pause();
  }

  Future<void> seek(Duration pos) async {
    await _repo.player.seek(pos);
  }

  Future<void> skipForward() async {
    final target = state.position + const Duration(seconds: 10);
    final max = state.duration;
    await seek(target > max ? max : target);
  }

  Future<void> skipBackward() async {
    final target = state.position - const Duration(seconds: 10);
    await seek(target < Duration.zero ? Duration.zero : target);
  }

  Future<void> setPlaybackSpeed(double speed) async {
    await _repo.player.setPlaybackRate(speed);
    state = state.copyWith(playbackSpeed: speed);
  }

  Future<void> startRecordingNote(String name, String phone) async {
    final started = await _repo.startRecordingCallNote(name, phone);
    if (started) {
      state = state.copyWith(isRecordingNote: true, recordingDurationSeconds: 0);
      _noteTimer?.cancel();
      _noteTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        state = state.copyWith(recordingDurationSeconds: state.recordingDurationSeconds + 1);
      });
    }
  }

  Future<void> stopRecordingNote(String name, String phone) async {
    _noteTimer?.cancel();
    final duration = state.recordingDurationSeconds;
    state = state.copyWith(isRecordingNote: false, recordingDurationSeconds: 0);
    await _repo.stopRecordingCallNote(name, phone, duration);
    await loadRecordings();
  }

  Future<void> importAudioFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['m4a', 'mp3', 'wav', 'aac', 'ogg'],
    );
    if (result != null && result.files.single.path != null) {
      final file = result.files.single;
      await _repo.importAudioRecording(
        filePath: file.path!,
        fileName: file.name,
      );
      await loadRecordings();
    }
  }

  Future<void> rename(int id, String newTitle) async {
    await _repo.renameRecording(id, newTitle);
    await loadRecordings();
  }

  Future<void> delete(CallRecordModel rec) async {
    if (state.currentPlaying?.id == rec.id) {
      await _repo.player.stop();
      state = state.copyWith(clearCurrentPlaying: true);
    }
    if (rec.id != null) {
      await _repo.deleteRecording(rec.id!, rec.filePath);
      await loadRecordings();
    }
  }

  Future<void> share(CallRecordModel rec) async {
    await _repo.shareRecording(rec.filePath);
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _durSub?.cancel();
    _stateSub?.cancel();
    _noteTimer?.cancel();
    super.dispose();
  }
}

final recordingsViewModelProvider = StateNotifierProvider<RecordingsViewModel, RecordingsState>((ref) {
  final repo = ref.watch(recordingsRepositoryProvider);
  return RecordingsViewModel(repo);
});
