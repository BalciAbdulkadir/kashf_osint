import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:kashf_osint/features/threat_intel/data/models/pwned_dto.dart';
import 'package:kashf_osint/features/threat_intel/data/models/malware_dto.dart';
import 'package:kashf_osint/features/threat_intel/data/data_sources/threat_remote_data_source.dart';
import 'package:kashf_osint/features/threat_intel/data/repositories/threat_repository_impl.dart';

class MockThreatRemoteDataSource extends Mock implements ThreatRemoteDataSource {}

void main() {
  late ThreatRepositoryImpl repository;
  late MockThreatRemoteDataSource mockRemoteDataSource;

  setUp(() {
    mockRemoteDataSource = MockThreatRemoteDataSource();
    repository = ThreatRepositoryImpl(mockRemoteDataSource);
  });

  group('checkPwned', () {
    test('Should return PwnedEntity successfully when there are breaches', () async {
      // Arrange
      const email = 'test@example.com';
      final dtos = [PwnedDto(name: 'Adobe'), PwnedDto(name: 'Canva')];
      
      when(() => mockRemoteDataSource.checkPwned(email))
          .thenAnswer((_) async => dtos);

      // Act
      final result = await repository.checkPwned(email);

      // Assert
      expect(result.email, email);
      expect(result.isPwned, true);
      expect(result.breaches, ['Adobe', 'Canva']);
      verify(() => mockRemoteDataSource.checkPwned(email)).called(1);
    });

    test('Should return PwnedEntity with isPwned=false when no breaches', () async {
      // Arrange
      const email = 'safe@example.com';
      when(() => mockRemoteDataSource.checkPwned(email))
          .thenAnswer((_) async => <PwnedDto>[]);

      // Act
      final result = await repository.checkPwned(email);

      // Assert
      expect(result.email, email);
      expect(result.isPwned, false);
      expect(result.breaches, isEmpty);
      verify(() => mockRemoteDataSource.checkPwned(email)).called(1);
    });
  });

  group('scanUrl', () {
    test('Should return MalwareEntity successfully', () async {
      // Arrange
      const url = 'http://malicious.com';
      final dto = MalwareDto(malicious: 5, undetected: 60);
      
      when(() => mockRemoteDataSource.scanUrl(url))
          .thenAnswer((_) async => dto);

      // Act
      final result = await repository.scanUrl(url);

      // Assert
      expect(result.url, url);
      expect(result.isMalicious, true);
      expect(result.maliciousCount, 5);
      expect(result.totalScanners, 65);
      verify(() => mockRemoteDataSource.scanUrl(url)).called(1);
    });
  });
}
