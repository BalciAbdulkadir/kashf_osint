import '../entities/pwned_entity.dart';
import '../entities/malware_entity.dart';

abstract class IThreatRepository {
  Future<PwnedEntity> checkPwned(String email);

  /// [target] bir http(s) URL'i ya da çıplak alan adı olabilir.
  Future<MalwareEntity> scanTarget(String target);
}
