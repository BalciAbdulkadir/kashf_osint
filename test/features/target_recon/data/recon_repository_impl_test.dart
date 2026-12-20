import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:kashf_osint/core/errors/failures.dart';
import 'package:kashf_osint/features/target_recon/data/models/recon_dto.dart';
import 'package:kashf_osint/features/target_recon/data/data_sources/recon_remote_data_source.dart';
import 'package:kashf_osint/features/target_recon/data/repositories/recon_repository_impl.dart';

class MockReconRemoteDataSource extends Mock implements ReconRemoteDataSource {}

void main() {
  late ReconRepositoryImpl repository;
  late MockReconRemoteDataSource mockRemoteDataSource;

  setUp(() {
    mockRemoteDataSource = MockReconRemoteDataSource();
    repository = ReconRepositoryImpl(mockRemoteDataSource);
  });

  test('returns ReconEntity, trimming the query', () async {
    const query = '8.8.8.8';
    when(() => mockRemoteDataSource.getReconData(query)).thenAnswer(
      (_) async => ReconDto(
        status: 'success',
        country: 'United States',
        city: 'Ashburn',
        isp: 'Google LLC',
        query: query,
      ),
    );

    final result = await repository.getReconData('  $query ');

    expect(result.ip, query);
    expect(result.country, 'United States');
    expect(result.city, 'Ashburn');
    expect(result.isp, 'Google LLC');
  });

  test('missing fields fall back to "Bilinmiyor"', () async {
    when(() => mockRemoteDataSource.getReconData('example.com'))
        .thenAnswer((_) async => ReconDto(status: 'success'));
    final result = await repository.getReconData('example.com');
    expect(result.city, 'Bilinmiyor');
  });

  test('rejects invalid input without calling the network', () async {
    await expectLater(
      repository.getReconData('not a host'),
      throwsA(isA<Failure>()),
    );
    verifyNever(() => mockRemoteDataSource.getReconData(any()));
  });

  test('wraps data source errors into a single Failure', () async {
    when(() => mockRemoteDataSource.getReconData('example.com'))
        .thenThrow(const Failure('Hedef bulunamadı'));
    await expectLater(
      repository.getReconData('example.com'),
      throwsA(isA<Failure>()
          .having((f) => f.message, 'message', 'Hedef bulunamadı')),
    );
  });
}
