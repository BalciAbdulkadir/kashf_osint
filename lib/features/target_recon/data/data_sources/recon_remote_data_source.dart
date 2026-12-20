import 'package:dio/dio.dart';
import '../../../../core/errors/failures.dart';
import '../models/recon_dto.dart';

class ReconRemoteDataSource {
  /// ip-api.com ücretsiz katmanı yalnızca HTTP sunar ve ticari kullanıma
  /// kapalıdır. Android/iOS'ta cleartext izni sadece bu alan adı için açıktır.
  static const String baseUrl = 'http://ip-api.com/json/';
  static const String fields = 'status,message,query,country,city,isp';

  final Dio _dio;

  ReconRemoteDataSource(this._dio);

  Future<ReconDto> getReconData(String query) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '$baseUrl${Uri.encodeComponent(query)}',
      queryParameters: {'fields': fields},
    );
    final data = response.data;
    if (data == null) {
      throw const Failure('API boş yanıt döndü.');
    }
    final dto = ReconDto.fromJson(data);
    if (dto.status != 'success') {
      throw Failure(
        'Hedef bulunamadı veya geçersiz sorgu'
        '${dto.message != null ? ' (${dto.message})' : ''}.',
      );
    }
    return dto;
  }
}
