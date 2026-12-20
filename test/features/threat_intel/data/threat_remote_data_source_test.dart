import 'package:flutter_test/flutter_test.dart';
import 'package:kashf_osint/core/errors/failures.dart';
import 'package:kashf_osint/core/security/api_key_store.dart';
import 'package:kashf_osint/features/threat_intel/data/data_sources/threat_remote_data_source.dart';

import '../../../helpers/fakes.dart';

void main() {
  final keys = FakeApiKeyStore({
    ApiService.virusTotal: 'vt-key',
    ApiService.haveIBeenPwned: 'hibp-key',
  });

  group('HIBP', () {
    test('missing key fails before any request', () async {
      final adapter = FakeAdapter((_) => (200, []));
      final ds = ThreatRemoteDataSource(fakeDio(adapter), FakeApiKeyStore());
      await expectLater(ds.checkPwned('a@b.co'), throwsA(isA<Failure>()));
      expect(adapter.requests, isEmpty);
    });

    test('sends key header and encodes the email', () async {
      final adapter = FakeAdapter((_) => (
            200,
            [
              {'Name': 'Adobe'},
            ]
          ));
      final ds = ThreatRemoteDataSource(fakeDio(adapter), keys);
      final result = await ds.checkPwned('a+b@c.co');

      expect(result.single.name, 'Adobe');
      final req = adapter.requests.single;
      expect(req.headers['hibp-api-key'], 'hibp-key');
      expect(req.uri.toString(), contains('breachedaccount/a%2Bb%40c.co'));
    });

    test('404 means no breaches', () async {
      final adapter = FakeAdapter((_) => (404, null));
      final ds = ThreatRemoteDataSource(fakeDio(adapter), keys);
      expect(await ds.checkPwned('a@b.co'), isEmpty);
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
