import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../audit_vault/presentation/providers/audit_providers.dart';
import '../../domain/entities/recon_entity.dart';
import 'recon_providers.dart';

part 'recon_notifier.g.dart';

@riverpod
class ReconNotifier extends _$ReconNotifier {
  int _requestId = 0;

  @override
  AsyncValue<ReconEntity?> build() => const AsyncData(null);

  Future<void> fetchReconData(String query) async {
    final requestId = ++_requestId;
    state = const AsyncLoading();

    final next = await AsyncValue.guard(
      () => ref.read(reconRepositoryProvider).getReconData(query),
    );
    // Kullanıcı bu arada yeni bir sorgu başlattıysa eski yanıtı at.
    if (requestId != _requestId) return;
    state = next;

    final result = next.valueOrNull;
    if (result != null) {
      await recordSearch(
        ref,
        target: query.trim(),
        type: 'Recon',
        isThreatFound: false,
        resultSummary: '${result.country}, ${result.isp}',
      );
    }
  }
}
