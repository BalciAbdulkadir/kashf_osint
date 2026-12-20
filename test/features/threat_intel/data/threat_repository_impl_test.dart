import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:kashf_osint/core/errors/failures.dart';
import 'package:kashf_osint/features/threat_intel/data/models/pwned_dto.dart';
import 'package:kashf_osint/features/threat_intel/data/models/malware_dto.dart';
import 'package:kashf_osint/features/threat_intel/data/data_sources/threat_remote_data_source.dart';
import 'package:kashf_osint/features/threat_intel/data/repositories/threat_repository_impl.dart';
import 'package:kashf_osint/features/threat_intel/domain/entities/malware_entity.dart';

class MockThreatRemoteDataSource extends Mock implements ThreatRemoteDataSource {}

void main() {
  late ThreatRepositoryImpl repository;
  late MockThreatRemoteDataSource ds;

  setUp(() {
    ds = MockThreatRemoteDataSource();
    repository = ThreatRepositoryImpl(ds);
  });

  group('checkPwned', () {
    test('maps breaches', () async {
      when(() => ds.checkPwned('test@example.com')).thenAnswer(
          (_) async => [PwnedDto(name: 'Adobe'), PwnedDto(name: 'Canva')]);

      final result = await repository.checkPwned(' test@example.com ');

      expect(result.email, 'test@example.com');
      expect(result.isPwned, isTrue);
      expect(result.breaches, ['Adobe', 'Canva']);
    });

    test('no breaches is not pwned', () async {
      when(() => ds.checkPwned('safe@example.com'))
          .thenAnswer((_) async => <PwnedDto>[]);
      final result = await repository.checkPwned('safe@example.com');
      expect(result.isPwned, isFalse);
      expect(result.breaches, isEmpty);
    });

    test('invalid email never reaches the network', () async {
      await expectLater(
          repository.checkPwned('nope'), throwsA(isA<Failure>()));
      verifyNever(() => ds.checkPwned(any()));
    });
  });

  group('scanTarget', () {
    const stats = MalwareDto(
        malicious: 5, suspicious: 0, harmless: 50, undetected: 10);

    test('http(s) URL goes to scanUrl', () async {
      const url = 'http://malicious.com/x';
      when(() => ds.scanUrl(url)).thenAnswer((_) async => stats);

      final result = await repository.scanTarget(url);

      expect(result.target, url);
      expect(result.verdict, MalwareVerdict.malicious);
      expect(result.maliciousCount, 5);
      expect(result.totalScanners, 65);
    });

    test('bare domain goes to scanDomain', () async {
      when(() => ds.scanDomain('example.com')).thenAnswer((_) async => stats);
      await repository.scanTarget('example.com');
      verify(() => ds.scanDomain('example.com')).called(1);
      verifyNever(() => ds.scanUrl(any()));
    });

    test('scheme-less URL with a path gets http:// added', () async {
      when(() => ds.scanUrl('http://example.com/login'))
          .thenAnswer((_) async => stats);
      final result = await repository.scanTarget('example.com/login');
      expect(result.target, 'http://example.com/login');
    });

    test('garbage input is rejected', () async {
      await expectLater(
          repository.scanTarget('lol nope'), throwsA(isA<Failure>()));
    });
  });
}
