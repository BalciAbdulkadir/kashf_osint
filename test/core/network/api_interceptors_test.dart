import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kashf_osint/core/network/api_interceptors.dart';
import 'package:kashf_osint/core/errors/exceptions.dart';
import 'package:mocktail/mocktail.dart';

class MockErrorInterceptorHandler extends Mock
    implements ErrorInterceptorHandler {}

class FakeDioException extends Fake implements DioException {}

void main() {
  late ApiInterceptor apiInterceptor;
  late MockErrorInterceptorHandler mockHandler;

  setUpAll(() {
    registerFallbackValue(FakeDioException());
  });

  setUp(() {
    apiInterceptor = ApiInterceptor();
    mockHandler = MockErrorInterceptorHandler();
  });

  test('Should reject with RateLimitException when HTTP status is 429', () {
    // Arrange
    final requestOptions = RequestOptions(path: '/test-endpoint');
    final response = Response(requestOptions: requestOptions, statusCode: 429);
    final dioException = DioException(
      requestOptions: requestOptions,
      response: response,
      type: DioExceptionType.badResponse,
    );

    // Act
    apiInterceptor.onError(dioException, mockHandler);

    // Assert
    verify(
      () => mockHandler.reject(
        any(
          that: isA<DioException>().having(
            (e) => e.error,
            'error',
            isA<RateLimitException>(),
          ),
        ),
      ),
    ).called(1);

    verifyNever(() => mockHandler.next(any()));
  });

  test('Should pass to next handler if HTTP status is not 429', () {
    // Arrange
    final requestOptions = RequestOptions(path: '/test-endpoint');
    final response = Response(requestOptions: requestOptions, statusCode: 404);
    final dioException = DioException(
      requestOptions: requestOptions,
      response: response,
      type: DioExceptionType.badResponse,
    );

    // Act
    apiInterceptor.onError(dioException, mockHandler);

    // Assert
    verify(() => mockHandler.next(dioException)).called(1);
    verifyNever(() => mockHandler.reject(any()));
  });
}
