import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/config/gift_capsules_feature.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/data/models/memory_drop_model.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';
import 'package:memory_drop/presentation/providers/drop_providers.dart';
import 'package:memory_drop/presentation/providers/gift_capsule_providers.dart';
import 'package:memory_drop/presentation/screens/create_gift_capsule_screen.dart';
import 'package:memory_drop/presentation/widgets/memory_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_service.dart';
import 'support/fake_drop_cloud_data_source.dart';
import 'support/fake_drop_local_data_source.dart';
import 'support/fake_gift_capsule_repository.dart';

Future<(ProviderContainer, FakeDropCloudDataSource, FakeDropLocalDataSource)>
_pump(
  WidgetTester tester, {
  required String theme,
  required String language,
  required Size size,
  bool giftsEnabled = true,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({
    'theme_mode': theme,
    'language_code': language,
  });
  final auth = FakeAuthService(initialEmail: 'owner@example.test');
  addTearDown(auth.dispose);
  final cloud = FakeDropCloudDataSource();
  final local = FakeDropLocalDataSource();
  final gifts = FakeGiftCapsuleRepository();
  cloud.seed(
    'test-user',
    const MemoryDropModel(
      id: 'memory-1',
      title: 'Lake evening',
      message: 'A private evening',
      location: 'Almaty',
      locked: false,
    ),
  );
  await local.saveDrops('test-user', [
    MemoryDropModel(
      id: 'memory-1',
      title: 'Lake evening',
      message: 'A private evening',
      location: 'Almaty',
      locked: false,
      localPhotoBase64: 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVQIHWP4z8DwHwAFgAI/ScL/nwAAAABJRU5ErkJggg==',
    ),
  ]);
  final container = ProviderContainer(
    overrides: [
      authServiceProvider.overrideWithValue(auth),
      giftCapsulesEnabledProvider.overrideWithValue(giftsEnabled),
      giftCapsuleRepositoryProvider.overrideWithValue(gifts),
      dropCloudDataSourceProvider.overrideWithValue(cloud),
      dropLocalDataSourceProvider.overrideWithValue(local),
    ],
  );
  addTearDown(container.dispose);
  container.read(appRouterProvider).go('/drops/memory-1');
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MemoryDropApp(),
    ),
  );
  await tester.pumpAndSettle();
  return (container, cloud, local);
}

void main() {
  testWidgets(
    'More menu closes, locks, reopens and pre-fills a separate gift',
    (tester) async {
      final (container, cloud, local) = await _pump(
        tester,
        theme: 'dark',
        language: 'en',
        size: const Size(390, 844),
      );
      final router = container.read(appRouterProvider);

      await tester.tap(find.byKey(const Key('drop_more_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('drop_lock_action')), findsOneWidget);
      expect(find.byKey(const Key('drop_share_as_capsule')), findsOneWidget);
      await tester.tapAt(const Offset(180, 100));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('drop_lock_action')), findsNothing);

      await tester.tap(find.byKey(const Key('drop_more_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('drop_lock_action')));
      await tester.pumpAndSettle();
      expect(find.text('A private evening'), findsNothing);
      expect(
        find.text('The contents of this memory are hidden.'),
        findsOneWidget,
      );
      expect(cloud.find('test-user', 'memory-1')?.locked, isTrue);
      expect(local.getCachedDrops('test-user').single.locked, isTrue);

      await tester.tap(find.byKey(const Key('drop_more_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('drop_lock_action')));
      await tester.pumpAndSettle();
      expect(find.text('A private evening'), findsOneWidget);
      expect(cloud.find('test-user', 'memory-1')?.locked, isFalse);

      await tester.tap(find.byKey(const Key('drop_more_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('drop_lock_action')));
      await tester.pumpAndSettle();
      expect(find.text('A private evening'), findsNothing);

      router.go('/drops');
      await tester.pumpAndSettle();
      expect(find.text('Lake evening'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(MemoryCard),
          matching: find.byIcon(Icons.lock_rounded),
        ),
        findsOneWidget,
      );
      router.go('/drops/memory-1');
      await tester.pumpAndSettle();
      expect(find.text('A private evening'), findsNothing);

      await tester.tap(find.byKey(const Key('drop_more_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('drop_share_as_capsule')));
      await tester.pumpAndSettle();
      expect(find.text('Open this memory first?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/drops/memory-1');
      expect(cloud.find('test-user', 'memory-1')?.locked, isTrue);

      await tester.tap(find.byKey(const Key('drop_more_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('drop_share_as_capsule')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('drop_share_unlock_confirm')));
      await tester.pumpAndSettle();
      expect(cloud.find('test-user', 'memory-1')?.locked, isFalse);
      expect(find.byType(CreateGiftCapsuleScreen), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('gift_title')))
            .controller!
            .text,
        'Lake evening',
      );
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('gift_message')))
            .controller!
            .text,
        'A private evening',
      );
      expect(find.byKey(const Key('gift_local_photo_notice')), findsOneWidget);
      expect(cloud.find('test-user', 'memory-1')?.locked, isFalse);
      expect(cloud.find('test-user', 'memory-1')?.message, 'A private evening');
      expect(
        local.getCachedDrops('test-user').single.localPhotoBase64,
        isNotNull,
      );
    },
  );

  testWidgets('Gift form opens from a detail pushed over Dashboard', (
    tester,
  ) async {
    final (container, cloud, _) = await _pump(
      tester,
      theme: 'light',
      language: 'en',
      size: const Size(390, 844),
    );
    final router = container.read(appRouterProvider);
    router.go('/');
    await tester.pumpAndSettle();
    router.push('/drops/memory-1');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('drop_more_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('drop_share_as_capsule')));
    await tester.pumpAndSettle();
    expect(find.byType(CreateGiftCapsuleScreen), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('gift_title')))
          .controller!
          .text,
      'Lake evening',
    );
    expect(cloud.find('test-user', 'memory-1')?.message, 'A private evening');
  });

  for (final theme in ['light', 'dark']) {
    for (final language in ['en', 'ru']) {
      for (final size in [
        const Size(390, 844),
        const Size(768, 1024),
        const Size(844, 390),
      ]) {
        testWidgets('More menu fits $theme $language $size', (tester) async {
          await _pump(tester, theme: theme, language: language, size: size);
          await tester.tap(find.byKey(const Key('drop_more_button')));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('drop_lock_action')), findsOneWidget);
          expect(
            find.byKey(const Key('drop_share_as_capsule')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('Gift action stays hidden when the feature provider is disabled', (
    tester,
  ) async {
    await _pump(
      tester,
      theme: 'light',
      language: 'en',
      size: const Size(390, 844),
      giftsEnabled: false,
    );
    await tester.tap(find.byKey(const Key('drop_more_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('drop_lock_action')), findsOneWidget);
    expect(find.byKey(const Key('drop_share_as_capsule')), findsNothing);
  });
}
