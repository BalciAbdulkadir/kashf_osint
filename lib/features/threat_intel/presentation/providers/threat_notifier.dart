import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../audit_vault/presentation/providers/audit_providers.dart';
import '../../domain/entities/malware_entity.dart';
import '../../domain/entities/pwned_entity.dart';
import 'threat_providers.dart';

part 'threat_notifier.g.dart';

@riverpod
class PwnedNotifier extends _$PwnedNotifier {
  int _requestId = 0;

  @override
  AsyncValue<PwnedEntity?> build() => const AsyncData(null);

  Future<void> checkPwned(String email) async {
    final requestId = ++_requestId;
    state = const AsyncLoading();
    final next = await AsyncValue.guard(
      () => ref.read(threatRepositoryProvider).checkPwned(email),
    );
    if (requestId != _requestId) return;
    state = next;

    final result = next.valueOrNull;
    if (result != null) {
      await recordSearch(
        ref,
        target: result.email,
        type: 'Pwned',
        isThreatFound: result.isPwned,
        resultSummary:
            result.isPwned ? '${result.breaches.length} sızıntı' : 'Temiz',
      );
    }
  }
}

@riverpod
class MalwareNotifier extends _$MalwareNotifier {
  int _requestId = 0;

  @override
  AsyncValue<MalwareEntity?> build() => const AsyncData(null);

  Future<void> scanUrl(String target) async {
    final requestId = ++_requestId;
    state = const AsyncLoading();
    final next = await AsyncValue.guard(
      () => ref.read(threatRepositoryProvider).scanTarget(target),
    );
    if (requestId != _requestId) return;
    state = next;

    final result = next.valueOrNull;
    if (result != null) {
      await recordSearch(
        ref,
        target: result.target,
        type: 'Malware',
        isThreatFound: result.isThreat,
        resultSummary: malwareSummary(result),
      );
    }
  }
}

String malwareSummary(MalwareEntity e) => switch (e.verdict) {
      MalwareVerdict.queued => 'Analiz kuyruğa alındı',
      MalwareVerdict.unknown => 'Kayıt yok',
      _ => '${e.maliciousCount} zararlı, ${e.suspiciousCount} şüpheli / '
          '${e.totalScanners}',
    };
