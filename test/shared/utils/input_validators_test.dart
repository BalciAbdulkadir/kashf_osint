import 'package:flutter_test/flutter_test.dart';
import 'package:kashf_osint/shared/utils/input_validators.dart';

void main() {
  test('email', () {
    expect(InputValidators.isEmail('a@b.co'), isTrue);
    expect(InputValidators.isEmail('a+tag@sub.example.com'), isTrue);
    expect(InputValidators.isEmail('not-an-email'), isFalse);
    expect(InputValidators.isEmail('a@b'), isFalse);
  });

  test('ip or domain', () {
    expect(InputValidators.isIpOrDomain('8.8.8.8'), isTrue);
    expect(InputValidators.isIpOrDomain('2001:4860:4860::8888'), isTrue);
    expect(InputValidators.isIpOrDomain('example.com'), isTrue);
    expect(InputValidators.isIpOrDomain('256.1.1.1'), isFalse);
    expect(InputValidators.isIpOrDomain('8.8.8.8?fields=all'), isFalse);
    expect(InputValidators.isIpOrDomain('../etc'), isFalse);
  });

  test('http url', () {
    expect(InputValidators.isHttpUrl('https://example.com/a?b=c&d#e'), isTrue);
    expect(InputValidators.isHttpUrl('example.com'), isFalse);
    expect(InputValidators.isHttpUrl('ftp://example.com'), isFalse);
  });
}
