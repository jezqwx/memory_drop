import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/config/gift_capsules_feature.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/domain/entities/gift_failure.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';
import 'package:memory_drop/presentation/providers/drop_providers.dart';
import 'package:memory_drop/presentation/providers/gift_capsule_providers.dart';
import 'package:memory_drop/presentation/screens/create_drop_screen.dart';
import 'package:memory_drop/presentation/screens/create_gift_capsule_screen.dart';
import 'package:memory_drop/presentation/screens/gift_capsule_details_screen.dart';
import 'package:memory_drop/presentation/screens/my_gift_capsules_screen.dart';
import 'package:memory_drop/presentation/screens/capsule_inbox_screen.dart';
import 'package:memory_drop/presentation/screens/sent_gift_capsules_screen.dart';
import 'package:memory_drop/domain/entities/memory_drop.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_service.dart';
import 'support/fake_gift_capsule_repository.dart';

class _EmptyDropsNotifier extends DropsNotifier {
  @override
  Future<List<MemoryDrop>> build() async => const [];
}

Future<(ProviderContainer, GoRouter, FakeGiftCapsuleRepository)> _pumpGiftApp(
  WidgetTester tester, {
  String language = 'en',
  String theme = 'light',
  String route = '/gift-capsules/create',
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
  return (container, router, gifts);
}

Future<void> _chooseTomorrow(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('gift_date')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('gift_date')));
  await tester.pumpAndSettle();
  tester.widget<TextButton>(find.byType(TextButton).last).onPressed!();
  await tester.pumpAndSettle();
  tester.widget<TextButton>(find.byType(TextButton).last).onPressed!();
  await tester.pumpAndSettle();
}

Future<void> _fillForm(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('gift_title')), 'A visible gift');
  await tester.enterText(
    find.byKey(const Key('gift_message')),
    'A private message',
  );
  await _chooseTomorrow(tester);
}

Future<void> _tapAction(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('gift routes are available in the production configuration', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({'language_code': 'en'});
    final auth = FakeAuthService(
      initialEmail: 'a@example.com',
      initialUid: 'user-a',
    );
    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        dropsProvider.overrideWith(_EmptyDropsNotifier.new),
      ],
    );
    addTearDown(() {
      container.dispose();
      auth.dispose();
    });
    final router = container.read(appRouterProvider);
    router.go('/gift-capsules/create');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MemoryDropApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      '/gift-capsules/create',
    );
    expect(find.byType(CreateGiftCapsuleScreen), findsOneWidget);
  });

  testWidgets(
    'My Drops opens gift route and central plus still opens Create Drop',
    (tester) async {
      final (_, router, _) = await _pumpGiftApp(tester, route: '/drops');
      await tester.tap(find.byKey(const Key('gift_create_entry')));
      await tester.pumpAndSettle();
      expect(find.byType(CreateGiftCapsuleScreen), findsOneWidget);
      router.go('/drops');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('create-navigation-button')));
      await tester.pumpAndSettle();
      expect(find.byType(CreateDropScreen), findsOneWidget);
    },
  );

  testWidgets('all four My Drops gift entries open their existing screens', (
    tester,
  ) async {
    final (_, router, _) = await _pumpGiftApp(tester, route: '/drops');
    final destinations = [
      ('gift_create_entry', CreateGiftCapsuleScreen),
      ('gift_list_entry', MyGiftCapsulesScreen),
      ('gift_sent_entry', SentGiftCapsulesScreen),
      ('gift_inbox_entry', CapsuleInboxScreen),
    ];
    for (final (key, type) in destinations) {
      expect(find.byKey(Key(key)), findsOneWidget);
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      expect(find.byType(type), findsOneWidget);
      router.go('/drops');
      await tester.pumpAndSettle();
    }
  });

  for (final (theme, language) in [
    ('light', 'en'),
    ('dark', 'en'),
    ('light', 'ru'),
    ('dark', 'ru'),
  ]) {
    testWidgets(
      'gift form $theme/$language follows app theme and translation',
      (tester) async {
        await _pumpGiftApp(tester, theme: theme, language: language);
        final context = tester.element(find.byType(CreateGiftCapsuleScreen));
        expect(
          Theme.of(context).brightness,
          theme == 'dark' ? Brightness.dark : Brightness.light,
        );
        expect(
          find.text(language == 'ru' ? 'Создать капсулу' : 'Create capsule'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('validation keeps title and message and requires a future date', (
    tester,
  ) async {
    final (_, _, gifts) = await _pumpGiftApp(tester);
    await _tapAction(tester, 'gift_save_draft');
    expect(find.text('Enter a capsule title'), findsOneWidget);
    expect(find.text('Enter a secret message'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('gift_title')),
      'A visible gift',
    );
    await tester.enterText(
      find.byKey(const Key('gift_message')),
      'A private message',
    );
    await _tapAction(tester, 'gift_save_draft');
    expect(find.text('Choose an opening date and time'), findsOneWidget);
    expect(gifts.createCalls, 0);
  });

  testWidgets('draft saves and appears in own list, then can be edited', (
    tester,
  ) async {
    final (_, router, gifts) = await _pumpGiftApp(tester);
    await _fillForm(tester);
    await _tapAction(tester, 'gift_save_draft');
    expect(router.routeInformationProvider.value.uri.path, '/gift-capsules');
    expect(find.byType(MyGiftCapsulesScreen), findsOneWidget);
    expect(find.text('A visible gift'), findsOneWidget);
    expect(gifts.messages['gift-1'], 'A private message');
    expect(find.text('A private message'), findsNothing);
    await tester.tap(find.byKey(const Key('gift_card_gift-1')));
    await tester.pumpAndSettle();
    expect(find.byType(GiftCapsuleDetailsScreen), findsOneWidget);
    await tester.tap(find.byKey(const Key('gift_edit_draft')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('gift_title')))
          .controller!
          .text,
      'A visible gift',
    );
  });

  testWidgets('seal confirms server result and details show sealed status', (
    tester,
  ) async {
    final (_, router, gifts) = await _pumpGiftApp(tester);
    await _fillForm(tester);
    await _tapAction(tester, 'gift_seal');
    expect(
      router.routeInformationProvider.value.uri.path,
      '/gift-capsules/gift-1',
    );
    expect(find.text('Sealed'), findsOneWidget);
    expect(find.byKey(const Key('gift_edit_draft')), findsNothing);
    expect(gifts.sealCalls, 1);
  });

  testWidgets('permission denial retains form and never displays raw error', (
    tester,
  ) async {
    final (_, _, gifts) = await _pumpGiftApp(tester);
    gifts.createFailure = const PermissionDenied();
    await _fillForm(tester);
    await _tapAction(tester, 'gift_save_draft');
    expect(find.textContaining('You do not have access'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('gift_title')))
          .controller!
          .text,
      'A visible gift',
    );
    expect(gifts.capsules, isEmpty);
  });

  testWidgets('offline error keeps the form for retry', (tester) async {
    final (_, _, gifts) = await _pumpGiftApp(tester);
    gifts.createFailure = const NetworkUnavailable();
    await _fillForm(tester);
    await _tapAction(tester, 'gift_save_draft');
    expect(find.textContaining('No connection'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('gift_message')))
          .controller!
          .text,
      'A private message',
    );
    expect(gifts.capsules, isEmpty);
  });

  testWidgets(
    'in-flight submission disables both actions and prevents duplicate save',
    (tester) async {
      final (_, _, gifts) = await _pumpGiftApp(tester);
      gifts.createGate = Completer<void>();
      await _fillForm(tester);
      await tester.ensureVisible(find.byKey(const Key('gift_save_draft')));
      await tester.tap(find.byKey(const Key('gift_save_draft')));
      await tester.pump();
      expect(gifts.createCalls, 1);
      expect(
        tester
            .widget<OutlinedButton>(find.byKey(const Key('gift_save_draft')))
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('gift_seal')))
            .onPressed,
        isNull,
      );
      gifts.createGate!.complete();
      await tester.pumpAndSettle();
      expect(gifts.createCalls, 1);
    },
  );

  for (final size in [
    const Size(390, 844),
    const Size(412, 915),
    const Size(768, 1024),
    const Size(1024, 768),
    const Size(844, 390),
  ]) {
    testWidgets('gift form fits $size', (tester) async {
      final (container, router, gifts) = await _pumpGiftApp(tester, size: size);
      await tester.ensureVisible(find.byKey(const Key('gift_seal')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await gifts.createDraftWithContent(
        previewTitle: 'A visible gift',
        message: 'Private',
        unlockAt: DateTime.now().toUtc().add(const Duration(days: 1)),
      );
      container.invalidate(ownGiftCapsulesProvider);
      router.go('/gift-capsules');
      await tester.pumpAndSettle();
      expect(find.text('A visible gift'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
