class RateLimitException implements Exception {
  final String message;
  RateLimitException([this.message = 'Too Many Requests']);

  @override
  String toString() => message;
}
