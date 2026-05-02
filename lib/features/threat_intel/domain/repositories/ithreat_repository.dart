import '../entities/pwned_entity.dart';
import '../entities/malware_entity.dart';

abstract class IThreatRepository {
  Future<PwnedEntity> checkPwned(String email);
  Future<MalwareEntity> scanUrl(String url);
}
