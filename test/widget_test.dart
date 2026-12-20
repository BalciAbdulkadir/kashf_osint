import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kashf_osint/core/security/api_key_store.dart';
import 'package:kashf_osint/features/audit_vault/presentation/providers/audit_providers.dart';
import 'package:kashf_osint/main.dart';

import 'helpers/fakes.dart';

void main() {
  testWidgets('app boots with all four tabs', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          auditRepositoryProvider.overrideWithValue(FakeAuditRepository()),
          apiKeyStoreProvider.overrideWithValue(FakeApiKeyStore()),
        ],
        child: const KashfOsintApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kashf OSINT - Recon'), findsOneWidget);
    expect(find.text('Ayarlar'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    expect(find.text('[YOK]'), findsOneWidget);
    expect(find.text('HaveIBeenPwned'), findsNothing);
  });
}
