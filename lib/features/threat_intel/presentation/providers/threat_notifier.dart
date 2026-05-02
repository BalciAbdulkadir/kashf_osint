import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/isar_manager.dart';
import '../../../audit_vault/data/repositories/audit_repository_impl.dart';
import '../../domain/entities/pwned_entity.dart';
import '../../domain/entities/malware_entity.dart';
import '../../data/data_sources/threat_remote_data_source.dart';
import '../../data/repositories/threat_repository_impl.dart';

part 'threat_notifier.g.dart';

@riverpod
class PwnedNotifier extends _$PwnedNotifier {
  @override
  AsyncValue<PwnedEntity?> build() => const AsyncData(null);

  Future<void> checkPwned(String email) async {
    state = const AsyncLoading();
    try {
      final dio = ref.read(dioProvider);
      final dataSource = ThreatRemoteDataSource(dio);
      final repo = ThreatRepositoryImpl(dataSource);
      final result = await repo.checkPwned(email);
      state = AsyncData(result);

      final isar = ref.read(isarProvider);
      final auditRepo = AuditRepositoryImpl(isar);
      await auditRepo.saveSearch(
        target: email,
        type: 'Pwned',
        isThreatFound: result.isPwned,
        resultSummary: result.isPwned ? '${result.breaches.length} sızıntı' : 'Temiz',
      );
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

@riverpod
class MalwareNotifier extends _$MalwareNotifier {
  @override
  AsyncValue<MalwareEntity?> build() => const AsyncData(null);

  Future<void> scanUrl(String url) async {
    state = const AsyncLoading();
    try {
      final dio = ref.read(dioProvider);
      final dataSource = ThreatRemoteDataSource(dio);
      final repo = ThreatRepositoryImpl(dataSource);
      final result = await repo.scanUrl(url);
      state = AsyncData(result);

      final isar = ref.read(isarProvider);
      final auditRepo = AuditRepositoryImpl(isar);
      await auditRepo.saveSearch(
        target: url,
        type: 'Malware',
        isThreatFound: result.isMalicious,
        resultSummary: '${result.maliciousCount}/${result.totalScanners}',
      );
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
