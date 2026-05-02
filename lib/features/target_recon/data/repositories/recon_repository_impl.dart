import '../../domain/entities/recon_entity.dart';
import '../../domain/repositories/irecon_repository.dart';
import '../data_sources/recon_remote_data_source.dart';

class ReconRepositoryImpl implements IReconRepository {
  final ReconRemoteDataSource _remoteDataSource;

  ReconRepositoryImpl(this._remoteDataSource);

  @override
  Future<ReconEntity> getReconData(String query) async {
    try {
      final dto = await _remoteDataSource.getReconData(query);
      return dto.toEntity();
    } catch (e) {
      // Dio errors and custom exceptions are caught here
      throw Exception('Veri çekme hatası: ${e.toString()}');
    }
  }
}
