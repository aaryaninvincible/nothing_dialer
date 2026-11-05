import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/platform/telecom_bridge.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/t9_search.dart';
import '../../../data/models/call_log_model.dart';
import '../../../data/models/contact_model.dart';
import '../../../data/repositories/call_log_repository.dart';
import '../../contacts/viewmodel/contacts_viewmodel.dart';

class DialerState {
  final String enteredNumber;
  final List<ContactModel> suggestions;
  final int selectedSimSlot;
  final List<Map<String, dynamic>> simCards;

  const DialerState({
    this.enteredNumber = '',
    this.suggestions = const [],
    this.selectedSimSlot = 0,
    this.simCards = const [],
  });

  DialerState copyWith({
    String? enteredNumber,
    List<ContactModel>? suggestions,
    int? selectedSimSlot,
    List<Map<String, dynamic>>? simCards,
  }) {
    return DialerState(
      enteredNumber: enteredNumber ?? this.enteredNumber,
      suggestions: suggestions ?? this.suggestions,
      selectedSimSlot: selectedSimSlot ?? this.selectedSimSlot,
      simCards: simCards ?? this.simCards,
    );
  }
}

class DialerViewModel extends StateNotifier<DialerState> {
  final Ref _ref;
  final CallLogRepository _callLogRepo;

  DialerViewModel(this._ref, this._callLogRepo) : super(const DialerState()) {
    _loadSimCards();
  }

  Future<void> _loadSimCards() async {
    final cards = await TelecomBridge.getSimCards();
    state = state.copyWith(simCards: cards);
  }

  void appendDigit(String digit) {
    final updated = state.enteredNumber + digit;
    _updateWithNumber(updated);
  }

  void backspace() {
    if (state.enteredNumber.isNotEmpty) {
      final updated = state.enteredNumber.substring(0, state.enteredNumber.length - 1);
      _updateWithNumber(updated);
    }
  }

  void clearAll() {
    _updateWithNumber('');
  }

  void setNumber(String number) {
    _updateWithNumber(number);
  }

  void setSimSlot(int slot) {
    state = state.copyWith(selectedSimSlot: slot);
  }

  void _updateWithNumber(String number) {
    final allContacts = _ref.read(contactsViewModelProvider).allContacts;
    List<ContactModel> matched = [];

    if (number.isNotEmpty) {
      matched = allContacts.where((c) {
        return T9Search.matches(number, c.displayName, c.primaryPhone);
      }).take(6).toList();
    }

    state = state.copyWith(
      enteredNumber: number,
      suggestions: matched,
    );
  }

  Future<bool> makeCall(String number) async {
    if (number.trim().isEmpty) return false;

    // Check if matching contact exists
    final contacts = _ref.read(contactsViewModelProvider).allContacts;
    final match = contacts.where((c) => c.primaryPhone.replaceAll(RegExp(r'\D'), '') == number.replaceAll(RegExp(r'\D'), '')).toList();
    final callerName = match.isNotEmpty ? match.first.displayName : '';

    // Add to SQLite call logs
    await _callLogRepo.addCallLog(CallLogModel(
      phoneNumber: number,
      contactName: callerName,
      type: CallLogType.outgoing,
      timestamp: DateTime.now(),
      simSlot: state.selectedSimSlot,
    ));

    // Dial via TelecomBridge
    final success = await TelecomBridge.makeCall(number, simSlot: state.selectedSimSlot);
    return success;
  }
}

final dialerViewModelProvider = StateNotifierProvider<DialerViewModel, DialerState>((ref) {
  final callLogRepo = ref.watch(callLogRepositoryProvider);
  return DialerViewModel(ref, callLogRepo);
});
