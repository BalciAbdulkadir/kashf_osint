import 'dart:convert';

import 'package:dio/dio.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/security/api_key_store.dart';
import '../models/malware_dto.dart';
import '../models/pwned_dto.dart';

class ThreatRemoteDataSource {
  static const String hibpBase = 'https://haveibeenpwned.com/api/v3';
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

  Future<List<PwnedDto>> checkPwned(String email) async {
    final key = await _requireKey(ApiService.haveIBeenPwned);
    try {
      final response = await _dio.get<dynamic>(
        '$hibpBase/breachedaccount/${Uri.encodeComponent(email)}',
        queryParameters: {'truncateResponse': 'true'},
        options: Options(headers: {
          'hibp-api-key': key,
          'user-agent': 'KashfOSINT-App',
        }),
      );
      final data = response.data;
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(PwnedDto.fromJson)
            .toList();
      }
      return [];
    } on DioException catch (e) {
      // HIBP'de 404 = bu adres için sızıntı yok.
      if (e.response?.statusCode == 404) return [];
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
