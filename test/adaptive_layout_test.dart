import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/domain/entities/memory_drop.dart';
import 'package:memory_drop/l10n/app_localizations.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';
import 'package:memory_drop/presentation/providers/drop_providers.dart';
import 'package:memory_drop/presentation/screens/create_drop_screen.dart';
import 'package:memory_drop/presentation/screens/about_screen.dart';
import 'package:memory_drop/presentation/screens/drop_details_screen.dart';
import 'package:memory_drop/presentation/screens/edit_profile_screen.dart';
import 'package:memory_drop/presentation/screens/help_screen.dart';
import 'package:memory_drop/presentation/screens/home_screen.dart';
import 'package:memory_drop/presentation/screens/login_screen.dart';
import 'package:memory_drop/presentation/screens/my_drops_screen.dart';
import 'package:memory_drop/presentation/screens/notifications_screen.dart';
import 'package:memory_drop/presentation/screens/privacy_screen.dart';
import 'package:memory_drop/presentation/screens/profile_screen.dart';
import 'package:memory_drop/presentation/screens/register_screen.dart';
import 'package:memory_drop/presentation/screens/welcome_screen.dart';
import 'package:memory_drop/presentation/screens/settings_screen.dart';
import 'package:memory_drop/presentation/screens/theme_settings_screen.dart';
import 'package:memory_drop/presentation/widgets/adaptive_content.dart';
import 'package:memory_drop/presentation/screens/language_settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_service.dart';

const _longTitle =
    'Очень длинное название воспоминания, которое должно помещаться в карточке на узком экране';
const _longLocation =
    'Очень длинное название локации, которое должно сокращаться в строке карточки';

class _TestDropsNotifier extends DropsNotifier {
  @override
  Future<List<MemoryDrop>> build() async => const [
    MemoryDrop(
      id: '2',
      title: _longTitle,
      location: _longLocation,
      locked: false,
    ),
  ];
}

void main() {
  for (final size in [
    const Size(390, 844),
    const Size(412, 915),
    const Size(768, 1024),
    const Size(1024, 768),
    const Size(844, 390),
  ]) {
    for (final mode in [ThemeMode.dark, ThemeMode.light]) {
      for (final language in ['ru', 'en']) {
        testWidgets(
          'Основные экраны: ${size.width}x${size.height}, ${mode.name}, $language',
          (tester) async {
            await tester.binding.setSurfaceSize(size);
            addTearDown(() => tester.binding.setSurfaceSize(null));
            SharedPreferences.setMockInitialValues({
              'theme_mode': mode.name,
              'language_code': language,
            });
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
            router.go('/');
            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: container,
                child: const MemoryDropApp(),
              ),
            );
            await tester.pumpAndSettle();

            for (final routeAndScreen in <(String, Type)>[
              ('/', HomeScreen),
              ('/drops', MyDropsScreen),
              ('/create', CreateDropScreen),
              ('/profile', ProfileScreen),
              ('/drops/2', DropDetailsScreen),
            ]) {
              router.go(routeAndScreen.$1);
              await tester.pumpAndSettle();
              expect(find.byType(routeAndScreen.$2), findsOneWidget);
              final context = tester.element(find.byType(routeAndScreen.$2));
              expect(
                Theme.of(context).brightness,
                mode == ThemeMode.dark ? Brightness.dark : Brightness.light,
              );
              expect(AppLocalizations.of(context)!.localeName, language);
              expect(tester.takeException(), isNull);
              if (routeAndScreen.$2 == CreateDropScreen &&
                  size == const Size(844, 390)) {
                final list = find.descendant(
                  of: find.byType(CreateDropScreen),
                  matching: find.byType(ListView),
                );
                final scrollable = tester.state<ScrollableState>(
                  find
                      .descendant(of: list, matching: find.byType(Scrollable))
                      .first,
                );
                expect(scrollable.position.maxScrollExtent, greaterThan(0));
                tester.view.viewInsets = const FakeViewPadding(bottom: 240);
                await tester.pumpAndSettle();
                expect(tester.takeException(), isNull);
                expect(scrollable.position.maxScrollExtent, greaterThan(0));
                tester.view.resetViewInsets();
                await tester.pumpAndSettle();
              }
            }

            auth.setUser(null);
            await tester.pump();
            for (final routeAndScreen in <(String, Type)>[
              ('/welcome', WelcomeScreen),
              ('/login', LoginScreen),
              ('/register', RegisterScreen),
            ]) {
              router.go(routeAndScreen.$1);
              await tester.pumpAndSettle();
              expect(find.byType(routeAndScreen.$2), findsOneWidget);
              expect(tester.takeException(), isNull);
            }
          },
        );
      }
    }
  }

  for (final size in [
    const Size(390, 844),
    const Size(412, 915),
    const Size(768, 1024),
    const Size(1024, 768),
    const Size(844, 390),
  ]) {
    testWidgets('Экраны адаптируются к ${size.width}x${size.height}', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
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
      router.go('/');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MemoryDropApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(
        find.byType(size.width >= 700 ? NavigationRail : NavigationBar),
        findsOneWidget,
      );
      final constrainedContent = find
          .descendant(
            of: find.byType(AdaptiveContent),
            matching: find.byType(ConstrainedBox),
          )
          .first;
      expect(tester.getSize(constrainedContent).width, lessThanOrEqualTo(800));
      expect(tester.takeException(), isNull);

      if (size.width >= 700) {
        Future<void> selectRailTab(String label, int index) async {
          await tester.tap(
            find.descendant(
              of: find.byType(NavigationRail),
              matching: find.text(label),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<NavigationRail>(find.byType(NavigationRail))
                .selectedIndex,
            index,
          );
        }

        await selectRailTab('Мои воспоминания', 1);
        await tester.enterText(find.byType(TextField), 'Очень');
        await tester.pump(const Duration(milliseconds: 550));
        await tester.pumpAndSettle();
        await selectRailTab('Создать', 2);
        await selectRailTab('Мои воспоминания', 1);
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          'Очень',
        );
        expect(tester.takeException(), isNull);
      }

      for (final routeAndScreen in <(String, Type)>[
        ('/drops', MyDropsScreen),
        ('/create', CreateDropScreen),
        ('/profile', ProfileScreen),
        ('/drops/2', DropDetailsScreen),
        ('/settings', SettingsScreen),
        ('/edit-profile', EditProfileScreen),
        ('/help', HelpScreen),
        ('/notifications', NotificationsScreen),
        ('/about', AboutScreen),
        ('/privacy', PrivacyScreen),
        ('/login', LoginScreen),
        ('/register', RegisterScreen),
      ]) {
        if (routeAndScreen.$1 == '/login') {
          auth.setUser(null);
          await tester.pump();
        }
        router.go(routeAndScreen.$1);
        await tester.pumpAndSettle();
        expect(find.byType(routeAndScreen.$2), findsOneWidget);
        if (routeAndScreen.$2 == ProfileScreen) {
          expect(find.byKey(const Key('profile_stat_total')), findsOneWidget);
          expect(
            find.byKey(const Key('profile_stat_favorites')),
            findsOneWidget,
          );
          expect(find.byKey(const Key('profile_stat_open')), findsOneWidget);
        }
        if (size == const Size(844, 390) &&
            (routeAndScreen.$2 == EditProfileScreen ||
                routeAndScreen.$2 == HelpScreen ||
                routeAndScreen.$2 == NotificationsScreen ||
                routeAndScreen.$2 == AboutScreen ||
                routeAndScreen.$2 == PrivacyScreen)) {
          final scrollable = tester.state<ScrollableState>(
            find.byType(Scrollable).first,
          );
          expect(scrollable.position.maxScrollExtent, greaterThan(0));
        }
        expect(tester.takeException(), isNull);
      }

      router.go('/settings');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Тема'));
      await tester.pumpAndSettle();
      expect(find.byType(ThemeSettingsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Язык'));
      await tester.pumpAndSettle();
      expect(find.byType(LanguageSettingsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Длинный текст сокращается, детали прокручиваются в landscape', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(844, 390));
    addTearDown(() => tester.binding.setSurfaceSize(null));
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
    router.go('/drops');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MemoryDropApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.text(_longTitle)).overflow,
      TextOverflow.ellipsis,
    );
    expect(
      tester.widget<Text>(find.text(_longLocation)).overflow,
      TextOverflow.ellipsis,
    );
    expect(tester.takeException(), isNull);

    router.go('/drops/2');
    await tester.pumpAndSettle();
    expect(find.byType(ListView), findsOneWidget);
    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(scrollable.position.pixels, greaterThan(0));
    expect(tester.takeException(), isNull);
  });
}
