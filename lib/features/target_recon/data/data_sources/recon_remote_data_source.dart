import 'package:dio/dio.dart';
import '../models/recon_dto.dart';

class ReconRemoteDataSource {
  final Dio _dio;

  ReconRemoteDataSource(this._dio);

  Future<ReconDto> getReconData(String query) async {
    final response = await _dio.get('http://ip-api.com/json/$query');
    if (response.statusCode == 200 && response.data != null) {
      final dto = ReconDto.fromJson(response.data as Map<String, dynamic>);
      if (dto.status == 'fail') {
        throw Exception('Hedef bulunamadı veya geçersiz sorgu.');
      }
      return dto;
    } else {
      throw Exception('API sunucusuna bağlanılamadı.');
    }
  }
}
