import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/app_providers.dart';
import '../../../data/models/call_log_model.dart';
import '../../../data/repositories/call_log_repository.dart';

class RecentsState {
  final List<CallLogModel> allLogs;
  final List<CallLogModel> filteredLogs;
  final CallLogType? activeFilter;
  final bool isLoading;

  const RecentsState({
    this.allLogs = const [],
    this.filteredLogs = const [],
    this.activeFilter,
    this.isLoading = false,
  });

  RecentsState copyWith({
    List<CallLogModel>? allLogs,
    List<CallLogModel>? filteredLogs,
    CallLogType? activeFilter,
    bool clearFilter = false,
    bool? isLoading,
  }) {
    return RecentsState(
      allLogs: allLogs ?? this.allLogs,
      filteredLogs: filteredLogs ?? this.filteredLogs,
      activeFilter: clearFilter ? null : (activeFilter ?? this.activeFilter),
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class RecentsViewModel extends StateNotifier<RecentsState> {
  final CallLogRepository _repo;

  RecentsViewModel(this._repo) : super(const RecentsState(isLoading: true)) {
    loadCallLogs();
  }

  Future<void> loadCallLogs() async {
    state = state.copyWith(isLoading: true);
    final logs = await _repo.getCallLogs();
    state = state.copyWith(
      allLogs: logs,
      filteredLogs: _applyFilter(logs, state.activeFilter),
      isLoading: false,
    );
  }

  void setFilter(CallLogType? filter) {
    state = state.copyWith(
      activeFilter: filter,
      clearFilter: filter == null,
      filteredLogs: _applyFilter(state.allLogs, filter),
    );
  }

  List<CallLogModel> _applyFilter(List<CallLogModel> logs, CallLogType? filter) {
    if (filter == null) return logs;
    return logs.where((log) => log.type == filter).toList();
  }

  Future<void> deleteLog(int id) async {
    await _repo.deleteCallLog(id);
    await loadCallLogs();
  }

  Future<void> clearAll() async {
    await _repo.clearAllLogs();
    await loadCallLogs();
  }
}

final recentsViewModelProvider = StateNotifierProvider<RecentsViewModel, RecentsState>((ref) {
  final repo = ref.watch(callLogRepositoryProvider);
  return RecentsViewModel(repo);
});
