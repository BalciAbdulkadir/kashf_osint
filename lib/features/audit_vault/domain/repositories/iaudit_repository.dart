import '../entities/history_entry.dart';

abstract class IAuditRepository {
  Future<void> saveSearch({
    required String target,
    required String type,
    required bool isThreatFound,
    required String resultSummary,
  });

  Future<List<HistoryEntry>> getHistory();

  Future<void> clearHistory();
}
