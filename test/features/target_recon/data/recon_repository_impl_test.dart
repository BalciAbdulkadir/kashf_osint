import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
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

  test('Should return ReconEntity when remote data source is successful', () async {
    // Arrange
    const query = '8.8.8.8';
    final dto = ReconDto(
      status: 'success',
      country: 'United States',
      city: 'Ashburn',
      isp: 'Google LLC',
      query: query,
    );
    
    when(() => mockRemoteDataSource.getReconData(query))
        .thenAnswer((_) async => dto);

    // Act
    final result = await repository.getReconData(query);

    // Assert
    expect(result.ip, query);
    expect(result.country, 'United States');
    expect(result.city, 'Ashburn');
    expect(result.isp, 'Google LLC');
    verify(() => mockRemoteDataSource.getReconData(query)).called(1);
  });

  test('Should throw Exception when remote data source throws an error', () async {
    // Arrange
    const query = 'invalid_ip';
    when(() => mockRemoteDataSource.getReconData(query))
        .thenThrow(Exception('Hedef bulunamadı veya geçersiz sorgu.'));

    // Act
    final call = repository.getReconData(query);

    // Assert
    await expectLater(() => call, throwsA(isA<Exception>()));
    verify(() => mockRemoteDataSource.getReconData(query)).called(1);
  });
}
