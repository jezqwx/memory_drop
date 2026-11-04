import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';
import 'package:memory_drop/presentation/providers/drop_providers.dart';
import 'package:memory_drop/presentation/providers/notification_providers.dart';
import 'package:memory_drop/presentation/services/app_notification_store.dart';
import 'package:memory_drop/presentation/screens/drop_details_screen.dart';
import 'package:memory_drop/presentation/screens/notifications_screen.dart';
import 'package:memory_drop/presentation/widgets/animated_favorite_button.dart';
import 'package:memory_drop/presentation/widgets/auth_required_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_service.dart';
import 'support/fake_drop_cloud_data_source.dart';
import 'support/fake_drop_local_data_source.dart';

void main() {
  testWidgets(
    'Create, details, favorite and uid isolation use the repository',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({});
      final auth = FakeAuthService(
        initialEmail: 'a@example.com',
        initialUid: 'user-a',
      );
      final cloud = FakeDropCloudDataSource();
      final local = FakeDropLocalDataSource();
      final container = ProviderContainer(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          dropCloudDataSourceProvider.overrideWithValue(cloud),
          dropLocalDataSourceProvider.overrideWithValue(local),
        ],
      );
      addTearDown(() {
        container.dispose();
        auth.dispose();
      });
      final router = container.read(appRouterProvider);
      router.go('/create');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MemoryDropApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Сохранить воспоминание'),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, 'Сохранить воспоминание'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Заполните это поле'), findsNWidgets(3));

      await tester.enterText(find.byKey(const Key('create_title')), 'A memory');
      await tester.enterText(
        find.byKey(const Key('create_message')),
        'A private message',
      );
      await tester.enterText(
        find.byKey(const Key('create_location')),
        'Almaty',
      );
      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Сохранить воспоминание'),
      );
      await tester.pumpAndSettle();
      cloud.readError = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unavailable',
        message: 'RAW OFFLINE ERROR',
      );
      await tester.tap(
        find.widgetWithText(FilledButton, 'Сохранить воспоминание'),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Не удалось сохранить воспоминание'),
        findsOneWidget,
      );
      expect(find.textContaining('RAW OFFLINE ERROR'), findsNothing);
      expect(cloud.find('user-a', 'drop-1'), isNull);
      cloud.readError = null;

      cloud.createError = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
        message: 'RAW FIRESTORE ERROR',
      );
      await tester.tap(
        find.widgetWithText(FilledButton, 'Сохранить воспоминание'),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Не удалось сохранить воспоминание. Проверьте соединение и повторите попытку.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('RAW FIRESTORE ERROR'), findsNothing);

      cloud.createError = null;
      await tester.tap(
        find.widgetWithText(FilledButton, 'Сохранить воспоминание'),
      );
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/drops');
      expect(find.text('A memory'), findsOneWidget);
      final created = cloud.find('user-a', 'drop-1');
      expect(created?.message, 'A private message');
      expect(cloud.find('user-b', 'drop-1'), isNull);
      final notifications = container.read(appNotificationStoreProvider);
      expect(
        (await notifications.load('user-a')).single.kind,
        AppNotificationKind.created,
      );
      await tester.tap(find.byKey(const Key('drops_notifications')));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsScreen), findsOneWidget);
      expect(find.text('A memory'), findsOneWidget);
      await tester.tap(find.text('A memory'));
      await tester.pumpAndSettle();
      expect(find.byType(DropDetailsScreen), findsOneWidget);
      expect((await notifications.load('user-a')).single.isRead, true);
      router.go('/drops');
      await tester.pumpAndSettle();

      router.go('/create');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('create_title')))
            .controller!
            .text,
        isEmpty,
      );
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('create_location')))
            .controller!
            .text,
        isEmpty,
      );
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('create_message')))
            .controller!
            .text,
        isEmpty,
      );
      router.go('/drops');
      await tester.pumpAndSettle();

      await tester.tap(find.text('A memory'));
      await tester.pumpAndSettle();
      expect(find.byType(DropDetailsScreen), findsOneWidget);
      expect(find.text('A private message'), findsOneWidget);
      final date = MaterialLocalizations.of(
        tester.element(find.byType(DropDetailsScreen)),
      ).formatMediumDate(DateTime.utc(2026, 10, 20));
      expect(find.text(date), findsOneWidget);
      await tester.tap(find.byType(AnimatedFavoriteButton));
      await tester.pumpAndSettle();
      expect(cloud.find('user-a', 'drop-1')?.isFavorite, isTrue);
      await tester.tap(find.byType(AnimatedFavoriteButton));
      await tester.pumpAndSettle();
      expect(cloud.find('user-a', 'drop-1')?.isFavorite, isFalse);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tester.tap(find.byType(AnimatedFavoriteButton));
      await tester.pumpAndSettle();
      expect(cloud.find('user-a', 'drop-1')?.isFavorite, isTrue);

      cloud.favoriteError = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unavailable',
      );
      await tester.tap(find.byType(AnimatedFavoriteButton));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AnimatedFavoriteButton>(find.byType(AnimatedFavoriteButton))
            .isFavorite,
        isFalse,
      );
      expect(local.getCachedDrops('user-a').single.isFavorite, isFalse);
      expect(local.getPendingFavorites('user-a')['drop-1'], isFalse);
      expect(cloud.find('user-a', 'drop-1')?.isFavorite, isTrue);
      expect(
        (await notifications.load('user-a')).first.kind,
        AppNotificationKind.favoritePending,
      );

      cloud.favoriteError = null;
      await container.read(dropsProvider.notifier).refreshDrops();
      await tester.pumpAndSettle();
      expect(cloud.find('user-a', 'drop-1')?.isFavorite, isFalse);
      expect(local.getPendingFavorites('user-a'), isEmpty);
      expect(
        (await notifications.load('user-a')).first.kind,
        AppNotificationKind.favoriteSynced,
      );

      router.go('/profile');
      await tester.pumpAndSettle();
      expect(find.text('1'), findsNWidgets(2));
      expect(find.text('0'), findsOneWidget);

      router.go('/drops');
      await tester.pumpAndSettle();

      router.go('/create');
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('create_title')),
        'Private unfinished draft',
      );
      router.go('/drops');
      await tester.pumpAndSettle();

      auth.setUser(null);
      await tester.pumpAndSettle();
      expect(find.byType(AuthRequiredView), findsOneWidget);
      expect(find.text('A memory'), findsNothing);

      auth.setUser('b@example.com', uid: 'user-b');
      await tester.pumpAndSettle();
      expect(find.text('A memory'), findsNothing);
      expect(container.read(dropsProvider).value, isEmpty);
      expect(await notifications.load('user-b'), isEmpty);
      router.go('/create');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('create_title')))
            .controller!
            .text,
        isEmpty,
      );
    },
  );
}
