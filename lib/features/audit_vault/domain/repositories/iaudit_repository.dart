import '../../data/collections/search_history.dart';

abstract class IAuditRepository {
  Future<void> saveSearch({
    required String target,
    required String type,
    required bool isThreatFound,
    required String resultSummary,
  });
  
  Future<List<SearchHistory>> getHistory();
}
