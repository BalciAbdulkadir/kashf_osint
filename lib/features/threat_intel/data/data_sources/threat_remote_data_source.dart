import 'dart:convert';

import 'package:dio/dio.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/security/api_key_store.dart';
import '../models/malware_dto.dart';
import '../models/pwned_dto.dart';

class ThreatRemoteDataSource {
  static const String xonBase = 'https://api.xposedornot.com/v1';
  static const String vtBase = 'https://www.virustotal.com/api/v3';

  final Dio _dio;
  final ApiKeyStore _keys;

  ThreatRemoteDataSource(this._dio, this._keys);

  Future<String> _requireKey(ApiService service) async {
    final key = await _keys.read(service);
    if (key == null) {
      throw Failure(
        '${service.label} API anahtarı yok. Ayarlar sekmesinden ekleyin.',
      );
    }
    return key;
  }

  /// E-postayı XposedOrNot'ta arar. Servis anahtarsız ve ücretsizdir
  /// (IP başına saatte 25, günde 100 sorgu).
  Future<List<PwnedDto>> checkPwned(String email) async {
    try {
      final response = await _dio.get<dynamic>(
        '$xonBase/check-email/${Uri.encodeComponent(email)}',
        options: Options(
          // "Kayıt yok" yanıtı 404 ile de gelebilir; gövdesi okunmalı.
          validateStatus: (code) => code == 200 || code == 404,
        ),
      );
      return PwnedDto.listFromResponse(response.data);
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 401 || code == 403) {
        throw Failure('XposedOrNot isteği reddetti (HTTP $code).');
      }
      rethrow;
    }
  }

  /// VirusTotal URL kimliği: URL'in padding'siz base64url hali.
  static String urlId(String url) =>
      base64Url.encode(utf8.encode(url)).replaceAll('=', '');

  /// Kayıtlı URL analizini okur; VirusTotal bu URL'i hiç görmediyse analize
  /// gönderir ve [MalwareDto.queued] döner.
  Future<MalwareDto> scanUrl(String url) async {
    final key = await _requireKey(ApiService.virusTotal);
    final headers = Options(headers: {'x-apikey': key});
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '$vtBase/urls/${urlId(url)}',
        options: headers,
      );
      return MalwareDto.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      if (e.response?.statusCode != 404) rethrow;
      await _dio.post<dynamic>(
        '$vtBase/urls',
        data: {'url': url},
        options: Options(
          headers: {'x-apikey': key},
          contentType: Headers.formUrlEncodedContentType,
        ),
      );
      return const MalwareDto.queued();
    }
  }

  /// Alan adı itibarını okur. Kayıt yoksa sıfır istatistik döner (bilinmiyor).
  Future<MalwareDto> scanDomain(String domain) async {
    final key = await _requireKey(ApiService.virusTotal);
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '$vtBase/domains/${Uri.encodeComponent(domain)}',
        options: Options(headers: {'x-apikey': key}),
      );
      return MalwareDto.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return const MalwareDto(
          malicious: 0,
          suspicious: 0,
          harmless: 0,
          undetected: 0,
        );
      }
      rethrow;
    }
  }
}
