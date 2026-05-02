import 'package:isar/isar.dart';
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
  Future<List<SearchHistory>> getHistory() async {
    return await _isar.searchHistorys.where().sortByTimestampDesc().findAll();
  }
}
