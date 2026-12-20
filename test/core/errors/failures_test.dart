import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kashf_osint/core/errors/exceptions.dart';
import 'package:kashf_osint/core/errors/failures.dart';

DioException _bad(int code) {
  final req = RequestOptions(path: '/x');
  return DioException(
    requestOptions: req,
    response: Response(requestOptions: req, statusCode: code),
    type: DioExceptionType.badResponse,
  );
}

void main() {
  test('Failure passes through unchanged', () {
    const f = Failure('aynen');
    expect(Failure.from(f), same(f));
  });

  test('401 and 403 mean a bad API key', () {
    expect(Failure.from(_bad(401)).message, contains('API anahtarı'));
    expect(Failure.from(_bad(403)).message, contains('API anahtarı'));
  });

  test('rate limit wrapped by the interceptor keeps its message', () {
    final req = RequestOptions(path: '/x');
    final e = DioException(
      requestOptions: req,
      error: RateLimitException('yavaş'),
      type: DioExceptionType.badResponse,
    );
    expect(Failure.from(e).message, 'yavaş');
  });

  test('timeouts and connection errors are readable', () {
    final req = RequestOptions(path: '/x');
    expect(
      Failure.from(DioException.connectionTimeout(
        requestOptions: req,
        timeout: const Duration(seconds: 1),
      )).message,
      contains('zamanında'),
    );
    expect(
      Failure.from(DioException.connectionError(
        requestOptions: req,
        reason: 'x',
      )).message,
      contains('bağlantı'),
    );
  });

  test('messages are not nested "Exception: Exception:" chains', () {
    expect(Failure.from(Exception('iç')).toString(), isNot(contains('Exception')));
  });
}
