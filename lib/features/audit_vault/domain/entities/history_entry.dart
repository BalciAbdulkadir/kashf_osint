/// Geçmiş kaydının depolama teknolojisinden bağımsız hali.
class HistoryEntry {
  final String target;
  final String type;
  final DateTime timestamp;
  final bool isThreatFound;
  final String resultSummary;

  const HistoryEntry({
    required this.target,
    required this.type,
    required this.timestamp,
    required this.isThreatFound,
    required this.resultSummary,
  });
}
