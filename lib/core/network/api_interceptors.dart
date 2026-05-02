import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../errors/exceptions.dart';

class ApiInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 429) {
      if (kDebugMode) {
        print('HTTP 429 Rate Limit aşıldı: ${err.requestOptions.path}');
      }
      return handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: RateLimitException('Çok fazla istek gönderildi. Lütfen bekleyin.'),
          type: DioExceptionType.badResponse,
          response: err.response,
        ),
      );
    }
    
    return handler.next(err);
  }
}
