import 'package:isar/isar.dart';

part 'search_history.g.dart';

@collection
class SearchHistory {
  Id id = Isar.autoIncrement;
  late String target;
  late String type;
  late DateTime timestamp;
  late bool isThreatFound;
  late String resultSummary;
}
