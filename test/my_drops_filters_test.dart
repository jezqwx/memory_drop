import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/domain/entities/memory_drop.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';
import 'package:memory_drop/presentation/providers/drop_providers.dart';
import 'package:memory_drop/presentation/widgets/animated_favorite_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_service.dart';

class _TestDropsNotifier extends DropsNotifier {
  _TestDropsNotifier(this.drops);

  final List<MemoryDrop> drops;
  int refreshCount = 0;

  @override
  Future<List<MemoryDrop>> build() async => drops;

  @override
  Future<void> refreshDrops() async {
    refreshCount++;
    state = AsyncData(state.value ?? []);
  }

  @override
  Future<bool> toggleFavorite(MemoryDrop drop) async {
    state = AsyncData([
      for (final item in state.value ?? <MemoryDrop>[])
        item.id == drop.id ? item.copyWith(isFavorite: !item.isFavorite) : item,
    ]);
    return true;
  }
}

void main() {
  testWidgets('Search, filters, favorite and refresh use loaded drops', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({
      'language_code': 'ru',
      'theme_mode': 'dark',
    });
    final auth = FakeAuthService(initialEmail: 'user@example.com');
    addTearDown(auth.dispose);
    final drops = _TestDropsNotifier([
      MemoryDrop(
        id: '1',
        title: 'Озеро утром',
        location: 'Алматы',
        locked: false,
        isFavorite: true,
        createdAt: DateTime.utc(2024, 8, 12),
      ),
      const MemoryDrop(
        id: '2',
        title: 'Лесная тропа',
        location: 'Астана',
        locked: false,
      ),
      const MemoryDrop(
        id: '3',
        title: 'Озеро ночью',
        location: 'Шымбулак',
        locked: true,
        isFavorite: true,
      ),
    ]);
    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        dropsProvider.overrideWith(() => drops),
      ],
    );
    addTearDown(container.dispose);
    container.read(appRouterProvider).go('/drops');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MemoryDropApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Озеро утром'), findsOneWidget);
    expect(find.text('Лесная тропа'), findsOneWidget);
    expect(find.text('Озеро ночью'), findsOneWidget);
    expect(find.text('12 авг. 2024'), findsOneWidget);

    await tester.tap(find.text('Избранные'));
    await tester.pumpAndSettle();
    expect(find.text('Лесная тропа'), findsNothing);

    await tester.enterText(find.byType(TextField), 'озеро');
    await tester.pump(const Duration(milliseconds: 550));
    await tester.pumpAndSettle();
    expect(find.text('Озеро утром'), findsOneWidget);
    expect(find.text('Озеро ночью'), findsOneWidget);

    await tester.tap(find.text('Открытые'));
    await tester.pumpAndSettle();
    expect(find.text('Озеро утром'), findsOneWidget);
    expect(find.text('Озеро ночью'), findsNothing);

    await tester.tap(find.text('Закрытые'));
    await tester.pumpAndSettle();
    expect(find.text('Озеро утром'), findsNothing);
    expect(find.text('Озеро ночью'), findsOneWidget);
    await tester.tap(find.byType(AnimatedFavoriteButton));
    await tester.pumpAndSettle();
    expect(container.read(dropsProvider).value!.last.isFavorite, isFalse);

    await tester.tap(find.text('Избранные'));
    await tester.pumpAndSettle();
    expect(find.text('Озеро ночью'), findsNothing);
    expect(find.text('Озеро утром'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, 500));
    await tester.pumpAndSettle();
    expect(drops.refreshCount, 1);

    await tester.tap(find.byIcon(Icons.filter_alt_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Закрытые').last);
    await tester.pumpAndSettle();
    expect(find.text('Озеро ночью'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
