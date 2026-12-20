import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:kashf_osint/core/errors/failures.dart';
import 'package:kashf_osint/features/audit_vault/presentation/providers/audit_providers.dart';
import 'package:kashf_osint/features/audit_vault/presentation/providers/history_notifier.dart';
import 'package:kashf_osint/features/target_recon/domain/entities/recon_entity.dart';
import 'package:kashf_osint/features/target_recon/domain/repositories/irecon_repository.dart';
import 'package:kashf_osint/features/target_recon/presentation/providers/recon_notifier.dart';
import 'package:kashf_osint/features/target_recon/presentation/providers/recon_providers.dart';

import '../../../helpers/fakes.dart';

class MockReconRepository extends Mock implements IReconRepository {}

void main() {
  late MockReconRepository repo;
  late FakeAuditRepository audit;
  late ProviderContainer container;

  final entity = ReconEntity(
      ip: '8.8.8.8', country: 'US', city: 'Ashburn', isp: 'Google');

  setUp(() {
    repo = MockReconRepository();
    audit = FakeAuditRepository();
    container = ProviderContainer(overrides: [
      reconRepositoryProvider.overrideWithValue(repo),
      auditRepositoryProvider.overrideWithValue(audit),
    ]);
    // autoDispose notifier'ı test boyunca canlı tut.
    container.listen(reconNotifierProvider, (_, _) {});
  });

  tearDown(() => container.dispose());

  test('success shows data, saves history and refreshes the history list',
      () async {
    when(() => repo.getReconData('8.8.8.8')).thenAnswer((_) async => entity);
    expect(await container.read(historyNotifierProvider.future), isEmpty);

    await container
        .read(reconNotifierProvider.notifier)
        .fetchReconData('8.8.8.8');

    expect(container.read(reconNotifierProvider).value, entity);
    final history = await container.read(historyNotifierProvider.future);
    expect(history.single.target, '8.8.8.8');
    expect(history.single.type, 'Recon');
  });

  test('a history write failure does not hide a successful result', () async {
    audit.failOnSave = true;
    when(() => repo.getReconData('8.8.8.8')).thenAnswer((_) async => entity);

    await container
        .read(reconNotifierProvider.notifier)
        .fetchReconData('8.8.8.8');

    final state = container.read(reconNotifierProvider);
    expect(state.hasError, isFalse);
    expect(state.value, entity);
  });

  test('errors surface as Failure and are not saved to history', () async {
    when(() => repo.getReconData('x'))
        .thenThrow(const Failure('Geçerli bir IP adresi veya alan adı girin.'));

    await container.read(reconNotifierProvider.notifier).fetchReconData('x');

    expect(container.read(reconNotifierProvider).error, isA<Failure>());
    expect(audit.entries, isEmpty);
  });
}
