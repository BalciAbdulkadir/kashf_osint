import '../../domain/entities/pwned_entity.dart';
import '../../domain/entities/malware_entity.dart';
import '../../domain/repositories/ithreat_repository.dart';
import '../data_sources/threat_remote_data_source.dart';

class ThreatRepositoryImpl implements IThreatRepository {
  final ThreatRemoteDataSource _remoteDataSource;

  ThreatRepositoryImpl(this._remoteDataSource);

  @override
  Future<PwnedEntity> checkPwned(String email) async {
    try {
      final dtos = await _remoteDataSource.checkPwned(email);
      return PwnedEntity(
        email: email,
        isPwned: dtos.isNotEmpty,
        breaches: dtos.map((e) => e.name).toList(),
      );
    } catch (e) {
      throw Exception('Sızıntı kontrolü sırasında hata: ${e.toString()}');
    }
  }

  @override
  Future<MalwareEntity> scanUrl(String url) async {
    try {
      final dto = await _remoteDataSource.scanUrl(url);
      return dto.toEntity(url);
    } catch (e) {
      throw Exception('Zararlı yazılım taraması sırasında hata: ${e.toString()}');
    }
  }
}
