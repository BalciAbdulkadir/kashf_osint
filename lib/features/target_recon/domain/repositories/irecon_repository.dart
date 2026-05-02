import '../entities/recon_entity.dart';

abstract class IReconRepository {
  Future<ReconEntity> getReconData(String query);
}
