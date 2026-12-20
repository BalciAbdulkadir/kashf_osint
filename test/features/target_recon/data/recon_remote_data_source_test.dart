import 'package:flutter_test/flutter_test.dart';
import 'package:kashf_osint/core/errors/failures.dart';
import 'package:kashf_osint/features/target_recon/data/data_sources/recon_remote_data_source.dart';

import '../../../helpers/fakes.dart';

void main() {
  test('parses a successful ip-api response and asks only needed fields',
      () async {
    final adapter = FakeAdapter((_) => (
          200,
          {
            'status': 'success',
            'query': '8.8.8.8',
            'country': 'United States',
            'city': 'Ashburn',
            'isp': 'Google LLC',
          }
        ));
    final dto =
        await ReconRemoteDataSource(fakeDio(adapter)).getReconData('8.8.8.8');

    expect(dto.isp, 'Google LLC');
    final uri = adapter.requests.single.uri;
    expect(uri.host, 'ip-api.com');
    expect(uri.path, '/json/8.8.8.8');
    expect(uri.queryParameters['fields'], ReconRemoteDataSource.fields);
  });

  test('encodes the query so it cannot inject extra parameters', () async {
    final adapter = FakeAdapter((_) => (200, {'status': 'success'}));
    await ReconRemoteDataSource(fakeDio(adapter)).getReconData('a b?x=1');
    final uri = adapter.requests.single.uri;
    expect(uri.queryParameters.containsKey('x'), isFalse);
    expect(uri.toString(), contains('a%20b%3Fx%3D1'));
  });

  test('status fail becomes a Failure with the API message', () async {
    final adapter = FakeAdapter(
        (_) => (200, {'status': 'fail', 'message': 'invalid query'}));
    expect(
      () => ReconRemoteDataSource(fakeDio(adapter)).getReconData('x'),
      throwsA(isA<Failure>().having(
          (f) => f.message, 'message', contains('invalid query'))),
    );
  });
}
