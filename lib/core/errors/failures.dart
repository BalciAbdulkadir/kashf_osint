import 'package:dio/dio.dart';

import 'exceptions.dart';

/// Kullanıcıya gösterilebilir, tek katmanlı hata tipi.
///
/// Repository katmanı her hatayı buna çevirir; UI yalnızca [message] gösterir.
class Failure implements Exception {
  final String message;

  const Failure(this.message);

  /// Herhangi bir hatayı okunabilir bir [Failure]'a çevirir.
  factory Failure.from(Object error) {
    if (error is Failure) return error;
    if (error is RateLimitException) return Failure(error.message);
    if (error is DioException) return Failure._fromDio(error);
    return const Failure('Beklenmeyen bir hata oluştu.');
  }

  factory Failure._fromDio(DioException e) {
    if (e.error is RateLimitException) {
      return Failure((e.error as RateLimitException).message);
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const Failure('Sunucu zamanında yanıt vermedi.');
      case DioExceptionType.connectionError:
        return const Failure('İnternet bağlantısı kurulamadı.');
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        if (code == 401 || code == 403) {
          return const Failure('API anahtarı geçersiz veya yetkisiz.');
        }
        if (code == 404) return const Failure('Kayıt bulunamadı.');
        if (code != null && code >= 500) {
          return Failure('Servis şu an yanıt vermiyor (HTTP $code).');
        }
        return Failure('İstek reddedildi (HTTP $code).');
      default:
        return const Failure('Ağ isteği başarısız oldu.');
    }
  }

  @override
  String toString() => message;
}
