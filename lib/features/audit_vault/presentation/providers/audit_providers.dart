import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/storage/isar_manager.dart';
import '../../data/repositories/audit_repository_impl.dart';
import '../../domain/repositories/iaudit_repository.dart';
import 'history_notifier.dart';

final auditRepositoryProvider = Provider<IAuditRepository>(
  (ref) => AuditRepositoryImpl(ref.watch(isarProvider)),
);

/// Bir sorgu sonucunu geçmişe yazar ve geçmiş ekranını tazeler.
///
/// Kayıt hatası sorgunun kendisini başarısız saymaz: kullanıcı sonucu yine
/// görür, sadece geçmişe düşmez.
Future<void> recordSearch(
  Ref ref, {
  required String target,
  required String type,
  required bool isThreatFound,
  required String resultSummary,
}) async {
  try {
    await ref.read(auditRepositoryProvider).saveSearch(
          target: target,
          type: type,
          isThreatFound: isThreatFound,
          resultSummary: resultSummary,
        );
    ref.invalidate(historyNotifierProvider);
  } catch (e) {
    debugPrint('Geçmiş kaydı yazılamadı: $e');
  }
}
