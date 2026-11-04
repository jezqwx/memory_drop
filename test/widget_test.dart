import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';

import 'support/fake_auth_service.dart';

void main() {
  testWidgets('Главный экран Memory Drop отображается', (tester) async {
    final auth = FakeAuthService(initialEmail: 'user@example.com');
    addTearDown(auth.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authServiceProvider.overrideWithValue(auth)],
        child: const MemoryDropApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Memory Drop'), findsOneWidget);
    expect(find.text('Сохраняйте моменты'), findsOneWidget);
    expect(find.text('Недавние воспоминания'), findsOneWidget);
  });
}
