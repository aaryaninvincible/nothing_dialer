import 'dart:async';
import 'package:flutter/services.dart';
import 'call_state_model.dart';

class TelecomBridge {
  static const MethodChannel _methodChannel = MethodChannel('com.nothing.dialer/telecom');
  static const EventChannel _eventChannel = EventChannel('com.nothing.dialer/call_events');

  static final StreamController<CallInfo> _simulatedCallController = StreamController<CallInfo>.broadcast();
  static CallInfo _currentCall = const CallInfo();

  static CallInfo get currentCall => _currentCall;

  /// Stream of real Telecom call state events (or simulated events when testing)
  static Stream<CallInfo> get callStateStream {
    try {
      return _eventChannel.receiveBroadcastStream().map((event) {
        if (event is Map) {
          final info = CallInfo.fromMap(event);
          _currentCall = info;
          return info;
        }
        return const CallInfo();
      }).handleError((_) {
        return _simulatedCallController.stream;
      });
    } catch (_) {
      return _simulatedCallController.stream;
    }
  }

  /// Check if this app is currently the default phone dialer
  static Future<bool> isDefaultDialer() async {
    try {
      final bool? isDefault = await _methodChannel.invokeMethod<bool>('isDefaultDialer');
      return isDefault ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Request the system default dialer role dialog
  static Future<bool> requestDefaultDialerRole() async {
    try {
      final bool? result = await _methodChannel.invokeMethod<bool>('requestDefaultDialerRole');
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Place an outgoing phone call
  static Future<bool> makeCall(String phoneNumber, {int simSlot = 0}) async {
    try {
      final bool? result = await _methodChannel.invokeMethod<bool>('makeCall', {
        'phoneNumber': phoneNumber,
        'simSlot': simSlot,
      });
      return result ?? false;
    } catch (_) {
      // In simulator/test mode:
      _currentCall = CallInfo(
        number: phoneNumber,
        callerName: 'Calling...',
        status: CallStatus.dialing,
        simSlot: simSlot,
      );
      _simulatedCallController.add(_currentCall);
      return true;
    }
  }

  /// Answer incoming call
  static Future<void> answerCall() async {
    try {
      await _methodChannel.invokeMethod('answerCall');
    } catch (_) {
      _currentCall = _currentCall.copyWith(
        status: CallStatus.active,
        connectTimeMillis: DateTime.now().millisecondsSinceEpoch,
      );
      _simulatedCallController.add(_currentCall);
    }
  }

  /// Hang up / disconnect active or incoming call
  static Future<void> endCall() async {
    try {
      await _methodChannel.invokeMethod('endCall');
    } catch (_) {
      _currentCall = const CallInfo(status: CallStatus.disconnected);
      _simulatedCallController.add(_currentCall);
    }
  }

  /// Toggle mute status
  static Future<void> setMuted(bool muted) async {
    try {
      await _methodChannel.invokeMethod('setMuted', {'muted': muted});
    } catch (_) {
      _currentCall = _currentCall.copyWith(isMuted: muted);
      _simulatedCallController.add(_currentCall);
    }
  }

  /// Toggle speakerphone status
  static Future<void> setSpeaker(bool speaker) async {
    try {
      await _methodChannel.invokeMethod('setSpeaker', {'speaker': speaker});
    } catch (_) {
      _currentCall = _currentCall.copyWith(isSpeaker: speaker);
      _simulatedCallController.add(_currentCall);
    }
  }

  /// Toggle hold status
  static Future<void> setHold(bool hold) async {
    try {
      await _methodChannel.invokeMethod('setHold', {'hold': hold});
    } catch (_) {
      _currentCall = _currentCall.copyWith(
        isHolding: hold,
        status: hold ? CallStatus.holding : CallStatus.active,
      );
      _simulatedCallController.add(_currentCall);
    }
  }

  /// Play DTMF tone (keypad in call)
  static Future<void> sendDtmf(String digit) async {
    try {
      await _methodChannel.invokeMethod('sendDtmf', {'digit': digit});
    } catch (_) {}
  }

  /// Query active SIM cards on dual-SIM devices
  static Future<List<Map<String, dynamic>>> getSimCards() async {
    try {
      final List<dynamic>? list = await _methodChannel.invokeMethod<List<dynamic>>('getSimCards');
      if (list != null) {
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (_) {}
    return [
      {'id': 1, 'slotIndex': 0, 'displayName': 'SIM 1', 'carrierName': 'Cellular 1', 'countryIso': 'IN'},
      {'id': 2, 'slotIndex': 1, 'displayName': 'SIM 2', 'carrierName': 'Cellular 2', 'countryIso': 'IN'},
    ];
  }

  /// Query call recording limitations report
  static Future<Map<String, dynamic>> getCallRecordingSupport() async {
    try {
      final Map<dynamic, dynamic>? map = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>('getCallRecordingSupport');
      if (map != null) {
        return Map<String, dynamic>.from(map);
      }
    } catch (_) {}
    return {
      'isSystemRecordingSupported': false,
      'sdkVersion': 34,
      'manufacturer': 'Android',
      'explanation': 'Android policy strictly restricts third-party apps from recording raw 2-way cellular voice call streams for security and privacy. Third-party dialers without system/OEM root cannot guarantee hardware-level call recording. Local audio note recording and file import are supported.'
    };
  }

  /// Simulate incoming call for Studio preview and testing
  static void simulateIncomingCall(String number, String name) {
    _currentCall = CallInfo(
      number: number,
      callerName: name,
      status: CallStatus.ringing,
    );
    _simulatedCallController.add(_currentCall);
  }
}
