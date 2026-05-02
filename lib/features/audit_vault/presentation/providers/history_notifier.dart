import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/storage/isar_manager.dart';
import '../../data/collections/search_history.dart';
import '../../data/repositories/audit_repository_impl.dart';

part 'history_notifier.g.dart';

@riverpod
class HistoryNotifier extends _$HistoryNotifier {
  @override
  Future<List<SearchHistory>> build() async {
    return _fetchHistory();
  }

  Future<List<SearchHistory>> _fetchHistory() async {
    final isar = ref.read(isarProvider);
    final repo = AuditRepositoryImpl(isar);
    return await repo.getHistory();
  }

  Future<void> refreshHistory() async {
    state = const AsyncLoading();
    try {
      final data = await _fetchHistory();
      state = AsyncData(data);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
