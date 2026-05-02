import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/network/dio_client.dart';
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
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
