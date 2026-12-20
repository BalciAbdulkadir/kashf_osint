import '../../../../core/errors/failures.dart';
import '../../../../shared/utils/input_validators.dart';
import '../../domain/entities/pwned_entity.dart';
import '../../domain/entities/malware_entity.dart';
import '../../domain/repositories/ithreat_repository.dart';
import '../data_sources/threat_remote_data_source.dart';

class ThreatRepositoryImpl implements IThreatRepository {
  final ThreatRemoteDataSource _remoteDataSource;

  ThreatRepositoryImpl(this._remoteDataSource);

  @override
  Future<PwnedEntity> checkPwned(String email) async {
    final address = email.trim();
    if (!InputValidators.isEmail(address)) {
      throw const Failure('Geçerli bir e-posta adresi girin.');
    }
    try {
      final dtos = await _remoteDataSource.checkPwned(address);
      return PwnedEntity(
        email: address,
        isPwned: dtos.isNotEmpty,
        breaches: dtos.map((e) => e.name).toList(),
      );
    } catch (e) {
      throw Failure.from(e);
    }
  }

  @override
  Future<MalwareEntity> scanTarget(String target) async {
    final input = target.trim();
    try {
      if (InputValidators.isHttpUrl(input)) {
        return (await _remoteDataSource.scanUrl(input)).toEntity(input);
      }
      if (InputValidators.isDomain(input)) {
        return (await _remoteDataSource.scanDomain(input)).toEntity(input);
      }
      // "ornek.com/yol" gibi şemasız URL'ler.
      final withScheme = 'http://$input';
      if (InputValidators.isHttpUrl(withScheme) &&
          InputValidators.isDomain(Uri.parse(withScheme).host)) {
        return (await _remoteDataSource.scanUrl(withScheme))
            .toEntity(withScheme);
      }
    } catch (e) {
      throw Failure.from(e);
    }
    throw const Failure('Geçerli bir URL veya alan adı girin.');
  }
}
