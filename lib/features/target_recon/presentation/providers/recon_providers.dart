import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/data_sources/recon_remote_data_source.dart';
import '../../data/repositories/recon_repository_impl.dart';
import '../../domain/repositories/irecon_repository.dart';

final reconRepositoryProvider = Provider<IReconRepository>(
  (ref) => ReconRepositoryImpl(ReconRemoteDataSource(ref.watch(dioProvider))),
);
