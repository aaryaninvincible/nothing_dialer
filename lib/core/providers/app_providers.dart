import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/contacts_repository.dart';
import '../../data/repositories/call_log_repository.dart';
import '../../data/repositories/recordings_repository.dart';
import '../../data/repositories/customization_repository.dart';
import '../../data/models/customization_model.dart';
import '../platform/telecom_bridge.dart';
import '../platform/call_state_model.dart';

// Repositories
final contactsRepositoryProvider = Provider<ContactsRepository>((ref) {
  return ContactsRepository();
});

final callLogRepositoryProvider = Provider<CallLogRepository>((ref) {
  return CallLogRepository();
});

final recordingsRepositoryProvider = Provider<RecordingsRepository>((ref) {
  final repo = RecordingsRepository();
  ref.onDispose(() => repo.dispose());
  return repo;
});

final customizationRepositoryProvider = Provider<CustomizationRepository>((ref) {
  return CustomizationRepository();
});

// Customization State Notifier
class CustomizationNotifier extends StateNotifier<CustomizationModel> {
  final CustomizationRepository _repo;

  CustomizationNotifier(this._repo) : super(const CustomizationModel()) {
    _load();
  }

  Future<void> _load() async {
    final settings = await _repo.loadSettings();
    state = settings;
  }

  Future<void> updateSettings(CustomizationModel updated) async {
    state = updated;
    await _repo.saveSettings(updated);
  }

  Future<void> reset() async {
    await _repo.resetToDefaults();
    state = const CustomizationModel();
  }
}

final customizationProvider = StateNotifierProvider<CustomizationNotifier, CustomizationModel>((ref) {
  final repo = ref.watch(customizationRepositoryProvider);
  return CustomizationNotifier(repo);
});

// Telecom Call State Stream
final telecomCallStreamProvider = StreamProvider<CallInfo>((ref) {
  return TelecomBridge.callStateStream;
});
