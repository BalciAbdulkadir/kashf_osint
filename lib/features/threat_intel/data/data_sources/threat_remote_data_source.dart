import 'package:dio/dio.dart';
import '../../../../core/network/api_constants.dart';
import '../models/pwned_dto.dart';
import '../models/malware_dto.dart';

class ThreatRemoteDataSource {
  final Dio _dio;

  ThreatRemoteDataSource(this._dio);

  Future<List<PwnedDto>> checkPwned(String email) async {
    try {
      final response = await _dio.get(
        'https://haveibeenpwned.com/api/v3/breachedaccount/$email',
        options: Options(headers: {
          'hibp-api-key': ApiConstants.haveIBeenPwnedApiKey,
          'user-agent': 'KashfOSINT-App',
        }),
      );
      
      if (response.data is List) {
        return (response.data as List).map((e) => PwnedDto.fromJson(e)).toList();
      }
      return [];
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        // 404 HIBP'de sızıntı bulunamadı anlamına gelir
        return [];
      }
      rethrow;
    }
  }

  Future<MalwareDto> scanUrl(String url) async {
    final response = await _dio.get(
      'https://www.virustotal.com/api/v3/search?query=$url',
      options: Options(headers: {
        'x-apikey': ApiConstants.virusTotalApiKey,
      }),
    );
    
    return MalwareDto.fromJson(response.data);
  }
}
