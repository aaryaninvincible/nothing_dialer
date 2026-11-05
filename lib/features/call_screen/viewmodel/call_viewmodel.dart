import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/platform/call_state_model.dart';
import '../../../core/platform/telecom_bridge.dart';
import '../../../core/providers/app_providers.dart';
import '../../../data/models/call_log_model.dart';
import '../../../data/models/contact_model.dart';
import '../../contacts/viewmodel/contacts_viewmodel.dart';

class ActiveCallState {
  final CallInfo info;
  final ContactModel? contact;
  final int durationSeconds;
  final bool isDialpadVisible;
  final bool isNotesOpen;
  final bool isRecordingVoiceNote;

  const ActiveCallState({
    this.info = const CallInfo(),
    this.contact,
    this.durationSeconds = 0,
    this.isDialpadVisible = false,
    this.isNotesOpen = false,
    this.isRecordingVoiceNote = false,
  });

  ActiveCallState copyWith({
    CallInfo? info,
    ContactModel? contact,
    bool clearContact = false,
    int? durationSeconds,
    bool? isDialpadVisible,
    bool? isNotesOpen,
    bool? isRecordingVoiceNote,
  }) {
    return ActiveCallState(
      info: info ?? this.info,
      contact: clearContact ? null : (contact ?? this.contact),
      durationSeconds: durationSeconds ?? this.durationSeconds,
      isDialpadVisible: isDialpadVisible ?? this.isDialpadVisible,
      isNotesOpen: isNotesOpen ?? this.isNotesOpen,
      isRecordingVoiceNote: isRecordingVoiceNote ?? this.isRecordingVoiceNote,
    );
  }
}

class CallViewModel extends StateNotifier<ActiveCallState> {
  final Ref _ref;
  Timer? _durationTimer;
  StreamSubscription? _callSub;

  CallViewModel(this._ref) : super(const ActiveCallState()) {
    _listenToCalls();
  }

  void _listenToCalls() {
    _callSub = TelecomBridge.callStateStream.listen((info) {
      final wasActive = state.info.status == CallStatus.active;
      final isNowActive = info.status == CallStatus.active;

      // Find matching contact
      ContactModel? contact;
      if (info.number.isNotEmpty) {
        final contacts = _ref.read(contactsViewModelProvider).allContacts;
        final clean = info.number.replaceAll(RegExp(r'\D'), '');
        final matches = contacts.where((c) => c.primaryPhone.replaceAll(RegExp(r'\D'), '') == clean).toList();
        if (matches.isNotEmpty) {
          contact = matches.first;
        }
      }

      state = state.copyWith(info: info, contact: contact);

      if (isNowActive && !wasActive) {
        _startTimer();
      } else if (!isNowActive && wasActive) {
        _stopTimer();
      }

      if (info.status == CallStatus.disconnected) {
        _stopTimer();
      }
    });
  }

  void _startTimer() {
    _durationTimer?.cancel();
    state = state.copyWith(durationSeconds: 0);
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      state = state.copyWith(durationSeconds: state.durationSeconds + 1);
    });
  }

  void _stopTimer() {
    _durationTimer?.cancel();
  }

  void toggleDialpad() {
    state = state.copyWith(isDialpadVisible: !state.isDialpadVisible);
  }

  Future<void> answer() async {
    await TelecomBridge.answerCall();
  }

  Future<void> endCall() async {
    // Record log into database if it was an active call
    if (state.info.number.isNotEmpty) {
      await _ref.read(callLogRepositoryProvider).addCallLog(CallLogModel(
        phoneNumber: state.info.number,
        contactName: state.contact?.displayName ?? state.info.callerName,
        type: state.info.status == CallStatus.ringing ? CallLogType.missed : CallLogType.incoming,
        timestamp: DateTime.now(),
        durationSeconds: state.durationSeconds,
        simSlot: state.info.simSlot,
      ));
    }
    await TelecomBridge.endCall();
    _stopTimer();
  }

  Future<void> toggleMute() async {
    await TelecomBridge.setMuted(!state.info.isMuted);
  }

  Future<void> toggleSpeaker() async {
    await TelecomBridge.setSpeaker(!state.info.isSpeaker);
  }

  Future<void> toggleHold() async {
    await TelecomBridge.setHold(!state.info.isHolding);
  }

  Future<void> sendDtmf(String digit) async {
    await TelecomBridge.sendDtmf(digit);
  }

  @override
  void dispose() {
    _durationTimer?.cancel();
    _callSub?.cancel();
    super.dispose();
  }
}

final callViewModelProvider = StateNotifierProvider<CallViewModel, ActiveCallState>((ref) {
  return CallViewModel(ref);
});
