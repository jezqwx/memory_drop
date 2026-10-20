import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/domain/entities/memory_drop.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';
import 'package:memory_drop/presentation/providers/drop_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_service.dart';

class _TestDropsNotifier extends DropsNotifier {
  @override
  Future<List<MemoryDrop>> build() async => const [
    MemoryDrop(
      id: '1',
      title: 'Воспоминание об университете',
      location: 'AlmaU',
      locked: false,
    ),
  ];
}

void main() {
  testWidgets('Прямой маршрут показывает воспоминание и отсутствие записи', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final auth = FakeAuthService(initialEmail: 'user@example.com');
    addTearDown(auth.dispose);
    final container = ProviderContainer(
      overrides: [
        dropsProvider.overrideWith(_TestDropsNotifier.new),
        authServiceProvider.overrideWithValue(auth),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    router.go('/drops/1');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MemoryDropApp(),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Воспоминание об университете'), findsOneWidget);
    expect(find.text('AlmaU'), findsOneWidget);

    router.go('/drops/999');
    await tester.pumpAndSettle();
    expect(find.text('Воспоминание не найдено'), findsOneWidget);

    router.go('/drops/invalid');
    await tester.pumpAndSettle();
    expect(find.text('Воспоминание не найдено'), findsOneWidget);
  });
}
