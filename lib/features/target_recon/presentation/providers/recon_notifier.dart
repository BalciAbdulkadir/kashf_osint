import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/isar_manager.dart';
import '../../../audit_vault/data/repositories/audit_repository_impl.dart';
import '../../domain/entities/recon_entity.dart';
import '../../data/data_sources/recon_remote_data_source.dart';
import '../../data/repositories/recon_repository_impl.dart';

part 'recon_notifier.g.dart';

@riverpod
class ReconNotifier extends _$ReconNotifier {
  @override
  AsyncValue<ReconEntity?> build() {
    return const AsyncData(null); // Başlangıçta boş
  }

  Future<void> fetchReconData(String query) async {
    state = const AsyncLoading();
    
    try {
      final dio = ref.read(dioProvider);
      final remoteDataSource = ReconRemoteDataSource(dio);
      final repository = ReconRepositoryImpl(remoteDataSource);
      
      final result = await repository.getReconData(query);
      state = AsyncData(result);

      final isar = ref.read(isarProvider);
      final auditRepo = AuditRepositoryImpl(isar);
      await auditRepo.saveSearch(
        target: query,
        type: 'Recon',
        isThreatFound: false,
        resultSummary: '${result.country}, ${result.isp}',
      );
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
