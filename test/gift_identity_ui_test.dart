import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/config/gift_capsules_feature.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/domain/entities/gift_capsule.dart';
import 'package:memory_drop/domain/entities/memory_drop.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';
import 'package:memory_drop/presentation/providers/drop_providers.dart';
import 'package:memory_drop/presentation/providers/gift_capsule_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_service.dart';
import 'support/fake_gift_capsule_repository.dart';

class _EmptyDropsNotifier extends DropsNotifier {
  @override
  Future<List<MemoryDrop>> build() async => const [];
}

Future<
  (ProviderContainer, GoRouter, FakeAuthService, FakeGiftCapsuleRepository)
>
_pump(
  WidgetTester tester, {
  String route = '/profile',
  String language = 'en',
  String theme = 'light',
  Size size = const Size(390, 844),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({
    'language_code': language,
    'theme_mode': theme,
  });
  final auth = FakeAuthService(
    initialEmail: 'a@example.com',
    initialUid: 'user-a',
  );
  final gifts = FakeGiftCapsuleRepository();
  final container = ProviderContainer(
    overrides: [
      authServiceProvider.overrideWithValue(auth),
      giftCapsulesEnabledProvider.overrideWithValue(true),
      giftCapsuleRepositoryProvider.overrideWithValue(gifts),
      dropsProvider.overrideWith(_EmptyDropsNotifier.new),
    ],
  );
  addTearDown(() {
    container.dispose();
    auth.dispose();
  });
  final router = container.read(appRouterProvider);
  router.go(route);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MemoryDropApp(),
    ),
  );
  await tester.pumpAndSettle();
  return (container, router, auth, gifts);
}

void main() {
  testWidgets('ID setup remains hidden when the feature provider is disabled', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'language_code': 'en'});
    final auth = FakeAuthService(
      initialEmail: 'a@example.com',
      initialUid: 'user-a',
    );
    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        giftCapsulesEnabledProvider.overrideWithValue(false),
        dropsProvider.overrideWith(_EmptyDropsNotifier.new),
      ],
    );
    addTearDown(() {
      container.dispose();
      auth.dispose();
    });
    final router = container.read(appRouterProvider);
    router.go('/profile/memory-drop-id');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MemoryDropApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/profile');
    expect(find.byKey(const Key('gift_id_handle')), findsNothing);
    expect(
      find.byKey(const Key('profile_create_memory_drop_id')),
      findsNothing,
    );
  });

  testWidgets('profile creates an optional public ID once', (tester) async {
    final (_, router, _, gifts) = await _pump(tester);
    await tester.ensureVisible(
      find.byKey(const Key('profile_create_memory_drop_id')),
    );
    await tester.tap(find.byKey(const Key('profile_create_memory_drop_id')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gift_id_handle')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('gift_id_handle')), 'Alice_01');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('gift_id_create')));
    await tester.pumpAndSettle();
    expect(gifts.profileCreateCalls, 1);
    expect(gifts.profiles['alice_01']?.uid, 'user-a');
    expect(router.routeInformationProvider.value.uri.path, '/profile');
    expect(find.text('@alice_01'), findsOneWidget);
  });

  testWidgets('exact ID search selects another account without sending', (
    tester,
  ) async {
    final (container, router, _, gifts) = await _pump(tester);
    gifts.profiles['bekzat'] = PublicProfile(
      uid: 'user-b',
      handle: 'bekzat',
      displayName: 'Bekzat',
      createdAt: DateTime.now().toUtc(),
    );
    await gifts.createDraftWithContent(
      previewTitle: 'A memory',
      message: 'Secret',
      unlockAt: DateTime.now().toUtc().add(const Duration(days: 2)),
    );
    router.go('/gift-capsules/gift-1');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('gift_choose_recipient')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('gift_recipient_query')),
      '@BEKZAT',
    );
    await tester.tap(find.byKey(const Key('gift_recipient_search')));
    await tester.pumpAndSettle();
    expect(find.text('@bekzat'), findsOneWidget);
    await tester.tap(find.byKey(const Key('gift_recipient_select')));
    await tester.pumpAndSettle();
    expect(find.text('Recipient selected'), findsOneWidget);
    expect(
      container.read(selectedGiftRecipientProvider(('user-a', 'gift-1')))?.uid,
      'user-b',
    );
    expect(find.textContaining('not been sent yet'), findsOneWidget);
  });

  testWidgets('self selection is disabled and auth change hides recipient', (
    tester,
  ) async {
    final (container, router, auth, gifts) = await _pump(tester);
    gifts.profiles['alice'] = PublicProfile(
      uid: 'user-a',
      handle: 'alice',
      displayName: '',
      createdAt: DateTime.now().toUtc(),
    );
    await gifts.createDraftWithContent(
      previewTitle: 'A memory',
      message: 'Secret',
      unlockAt: DateTime.now().toUtc().add(const Duration(days: 2)),
    );
    router.go('/gift-capsules/gift-1/recipient');
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('gift_recipient_query')),
      '@alice',
    );
    await tester.tap(find.byKey(const Key('gift_recipient_search')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('gift_recipient_select')))
          .onPressed,
      isNull,
    );
    container
        .read(selectedGiftRecipientProvider(('user-a', 'gift-1')).notifier)
        .select(gifts.profiles['alice']!);
    auth.setUser('b@example.com', uid: 'user-b');
    await tester.pumpAndSettle();
    expect(find.text('@alice'), findsNothing);
    expect(
      container.read(selectedGiftRecipientProvider(('user-b', 'gift-1'))),
      isNull,
    );
  });

  testWidgets('Russian labels appear on both ID screens', (tester) async {
    final (_, router, _, gifts) = await _pump(tester, language: 'ru');
    expect(find.text('Создать ID'), findsOneWidget);
    router.go('/profile/memory-drop-id');
    await tester.pumpAndSettle();
    expect(find.text('Ваш уникальный ID'), findsOneWidget);
    gifts.profiles['bekzat'] = PublicProfile(
      uid: 'user-b',
      handle: 'bekzat',
      displayName: 'Бекзат',
      createdAt: DateTime.now().toUtc(),
    );
    router.go('/gift-capsules/gift-1/recipient');
    await tester.pumpAndSettle();
    expect(find.text('Кому отправить воспоминание?'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('gift_recipient_query')),
      '@bekzat',
    );
    await tester.tap(find.byKey(const Key('gift_recipient_search')));
    await tester.pumpAndSettle();
    expect(find.text('Выбрать'), findsOneWidget);
  });

  for (final theme in ['light', 'dark']) {
    for (final size in [
      const Size(390, 844),
      const Size(412, 915),
      const Size(768, 1024),
      const Size(1024, 768),
      const Size(844, 390),
    ]) {
      testWidgets('ID and recipient screens fit $theme $size', (tester) async {
        final (_, router, _, gifts) = await _pump(
          tester,
          route: '/profile/memory-drop-id',
          theme: theme,
          size: size,
        );
        expect(find.byKey(const Key('gift_id_handle')), findsOneWidget);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        gifts.profiles['bekzat'] = PublicProfile(
          uid: 'user-b',
          handle: 'bekzat',
          displayName: 'Bekzat',
          createdAt: DateTime.now().toUtc(),
        );
        router.go('/gift-capsules/gift-1/recipient');
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('gift_recipient_query')),
          '@bekzat',
        );
        await tester.tap(find.byKey(const Key('gift_recipient_search')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
