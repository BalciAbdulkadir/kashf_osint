import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/history_entry.dart';
import 'audit_providers.dart';

part 'history_notifier.g.dart';

@Riverpod(keepAlive: true)
class HistoryNotifier extends _$HistoryNotifier {
  @override
  Future<List<HistoryEntry>> build() {
    return ref.watch(auditRepositoryProvider).getHistory();
  }

  Future<void> clearHistory() async {
    await ref.read(auditRepositoryProvider).clearHistory();
    ref.invalidateSelf();
  }
}
