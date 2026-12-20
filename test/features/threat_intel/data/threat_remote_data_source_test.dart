import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kashf_osint/core/errors/failures.dart';
import 'package:kashf_osint/core/security/api_key_store.dart';
import 'package:kashf_osint/features/threat_intel/data/data_sources/threat_remote_data_source.dart';

import '../../../helpers/fakes.dart';

void main() {
  final keys = FakeApiKeyStore({
    ApiService.virusTotal: 'vt-key',
  });

  group('XposedOrNot', () {
    ThreatRemoteDataSource source(FakeAdapter adapter) =>
        ThreatRemoteDataSource(fakeDio(adapter), FakeApiKeyStore());

    test('needs no key, encodes the email and flattens breach names', () async {
      final adapter = FakeAdapter((_) => (
            200,
            {
              'breaches': [
                ['Adobe', 'LinkedIn'],
              ],
              'email': 'a+b@c.co',
              'status': 'success',
            }
          ));
      final result = await source(adapter).checkPwned('a+b@c.co');

      expect(result.map((e) => e.name), ['Adobe', 'LinkedIn']);
      expect(adapter.requests.single.uri.toString(),
          'https://api.xposedornot.com/v1/check-email/a%2Bb%40c.co');
    });

    for (final status in [200, 404]) {
      test('"Not found" body with HTTP $status means no breaches', () async {
        final adapter =
            FakeAdapter((_) => (status, {'Error': 'Not found', 'email': null}));
        expect(await source(adapter).checkPwned('a@b.co'), isEmpty);
      });
    }

    test('an unrecognised response is an error, never "clean"', () async {
      final bodies = <Object?>[
        null,
        <String, Object?>{},
        <Object?>[],
        {'Error': 'Invalid email'},
        {'breaches': <Object?>[]},
      ];
      for (final body in bodies) {
        for (final status in [200, 404]) {
          await expectLater(
            source(FakeAdapter((_) => (status, body))).checkPwned('a@b.co'),
            throwsA(isA<Failure>()),
            reason: 'HTTP $status $body',
          );
        }
      }
    });

    test('403 does not blame an API key', () async {
      await expectLater(
        source(FakeAdapter((_) => (403, null))).checkPwned('a@b.co'),
        throwsA(isA<Failure>()
            .having((f) => f.message, 'message', isNot(contains('anahtar')))),
      );
    });

    test('429 is not swallowed', () async {
      await expectLater(
        source(FakeAdapter((_) => (429, {'detail': 'limit'})))
            .checkPwned('a@b.co'),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('VirusTotal', () {
    test('url id is unpadded base64url', () {
      expect(ThreatRemoteDataSource.urlId('http://a.co/?x=1&y'),
          isNot(contains('=')));
      expect(ThreatRemoteDataSource.urlId('http://a.co/?x=1&y'),
          isNot(contains('/')));
    });

    test('reads an existing URL report via /urls/{id}', () async {
      const url = 'https://evil.example/a?b=c&d=e';
      final adapter = FakeAdapter((_) => (
            200,
            {
              'data': {
                'attributes': {
                  'last_analysis_stats': {'malicious': 3, 'harmless': 50},
                },
              },
            }
          ));
      final ds = ThreatRemoteDataSource(fakeDio(adapter), keys);
      final dto = await ds.scanUrl(url);

      expect(dto.malicious, 3);
      final req = adapter.requests.single;
      expect(req.method, 'GET');
      expect(req.uri.path,
          '/api/v3/urls/${ThreatRemoteDataSource.urlId(url)}');
      expect(req.headers['x-apikey'], 'vt-key');
    });

    test('unknown URL is submitted and reported as queued', () async {
      final adapter = FakeAdapter((o) => o.method == 'GET'
          ? (404, {'error': {'code': 'NotFoundError'}})
          : (200, {'data': {'id': 'u-1'}}));
      final ds = ThreatRemoteDataSource(fakeDio(adapter), keys);
      final dto = await ds.scanUrl('https://new.example');

      expect(dto.queued, isTrue);
      expect(adapter.requests.map((r) => r.method), ['GET', 'POST']);
      expect(adapter.requests.last.uri.path, '/api/v3/urls');
    });

    test('unknown domain is reported as zero stats', () async {
      final adapter = FakeAdapter((_) => (404, null));
      final ds = ThreatRemoteDataSource(fakeDio(adapter), keys);
      final dto = await ds.scanDomain('nothing.example');
      expect(dto.total, 0);
      expect(adapter.requests.single.uri.path,
          '/api/v3/domains/nothing.example');
    });
  });
}
