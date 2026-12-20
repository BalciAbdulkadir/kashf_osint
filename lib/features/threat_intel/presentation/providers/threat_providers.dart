import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/security/api_key_store.dart';
import '../../data/data_sources/threat_remote_data_source.dart';
import '../../data/repositories/threat_repository_impl.dart';
import '../../domain/repositories/ithreat_repository.dart';

final threatRepositoryProvider = Provider<IThreatRepository>(
  (ref) => ThreatRepositoryImpl(
    ThreatRemoteDataSource(
      ref.watch(dioProvider),
      ref.watch(apiKeyStoreProvider),
    ),
  ),
);
