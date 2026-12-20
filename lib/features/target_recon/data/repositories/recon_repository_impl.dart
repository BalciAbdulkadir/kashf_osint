import '../../../../core/errors/failures.dart';
import '../../../../shared/utils/input_validators.dart';
import '../../domain/entities/recon_entity.dart';
import '../../domain/repositories/irecon_repository.dart';
import '../data_sources/recon_remote_data_source.dart';

class ReconRepositoryImpl implements IReconRepository {
  final ReconRemoteDataSource _remoteDataSource;

  ReconRepositoryImpl(this._remoteDataSource);

  @override
  Future<ReconEntity> getReconData(String query) async {
    final target = query.trim();
    if (!InputValidators.isIpOrDomain(target)) {
      throw const Failure('Geçerli bir IP adresi veya alan adı girin.');
    }
    try {
      final dto = await _remoteDataSource.getReconData(target);
      return dto.toEntity();
    } catch (e) {
      throw Failure.from(e);
    }
  }
}
