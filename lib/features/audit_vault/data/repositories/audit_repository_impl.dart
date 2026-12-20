import 'package:isar/isar.dart';
import '../../domain/entities/history_entry.dart';
import '../../domain/repositories/iaudit_repository.dart';
import '../collections/search_history.dart';

class AuditRepositoryImpl implements IAuditRepository {
  final Isar _isar;

  AuditRepositoryImpl(this._isar);

  @override
  Future<void> saveSearch({
    required String target,
    required String type,
    required bool isThreatFound,
    required String resultSummary,
  }) async {
    final history = SearchHistory()
      ..target = target
      ..type = type
      ..timestamp = DateTime.now()
      ..isThreatFound = isThreatFound
      ..resultSummary = resultSummary;

    await _isar.writeTxn(() async {
      await _isar.searchHistorys.put(history);
    });
  }

  @override
  Future<List<HistoryEntry>> getHistory() async {
    final rows =
        await _isar.searchHistorys.where().sortByTimestampDesc().findAll();
    return rows
        .map((r) => HistoryEntry(
              target: r.target,
              type: r.type,
              timestamp: r.timestamp,
              isThreatFound: r.isThreatFound,
              resultSummary: r.resultSummary,
            ))
        .toList();
  }

  @override
  Future<void> clearHistory() async {
    await _isar.writeTxn(() => _isar.searchHistorys.clear());
  }
}
